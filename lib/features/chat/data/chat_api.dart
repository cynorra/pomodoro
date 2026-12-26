import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/global_exception_handler.dart';
import '../../social/domain/display_name.dart';
import '../domain/chat_filter.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.uid,
    required this.name,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String uid;
  final String name;
  final String text;

  /// Null for the moment between sending and the server stamping it.
  final DateTime? createdAt;
}

enum ChatSendResult { success, notSignedIn, tooFast, error }

/// The shared cafe chat. An interface so the screen can be tested without
/// Firebase.
abstract class ChatApi {
  /// How many of the newest messages are loaded; the rules cap list queries.
  static const pageSize = 50;

  String? get myUid;

  /// Newest first.
  Stream<List<ChatMessage>> messages();

  /// The caller has already checked the text with [chatIssue].
  Future<ChatSendResult> send(String text);

  Future<void> delete(String messageId);

  /// Returns false when this player was already reported.
  Future<bool> report(ChatMessage message);
}

class FirebaseChatApi implements ChatApi {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  String? get myUid => _user?.uid;

  @override
  Stream<List<ChatMessage>> messages() => _db
      .collection('chat')
      .orderBy('createdAt', descending: true)
      .limit(ChatApi.pageSize)
      .snapshots()
      .map((snap) => [
            for (final d in snap.docs)
              ChatMessage(
                id: d.id,
                uid: d.data()['uid'] as String? ?? '',
                name: displayNameOrFallback(d.data()['name'] as String?),
                text: d.data()['text'] as String? ?? '',
                createdAt: (d.data()['createdAt'] as Timestamp?)?.toDate(),
              ),
          ]);

  @override
  Future<ChatSendResult> send(String text) async {
    final user = _user;
    if (user == null) return ChatSendResult.notSignedIn;
    final message = _db.collection('chat').doc();
    // The rules require both writes together, which is what limits how often
    // one account can post.
    final batch = _db.batch()
      ..set(message, {
        'uid': user.uid,
        'name': displayNameOrFallback(user.displayName),
        'text': text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..set(_db.collection('chat_throttle').doc(user.uid), {
        'lastAt': FieldValue.serverTimestamp(),
        'lastId': message.id,
      });
    try {
      await batch.commit().timeout(const Duration(seconds: 10));
      return ChatSendResult.success;
    } on FirebaseException catch (e, stack) {
      if (e.code == 'permission-denied') return ChatSendResult.tooFast;
      GlobalExceptionHandler.logError(e, stack, 'Send chat message failed');
      return ChatSendResult.error;
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Send chat message failed');
      return ChatSendResult.error;
    }
  }

  @override
  Future<void> delete(String messageId) async {
    try {
      await _db.collection('chat').doc(messageId).delete();
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Delete chat message failed');
    }
  }

  @override
  Future<bool> report(ChatMessage message) async {
    final me = myUid;
    if (me == null || me == message.uid) return false;
    try {
      // The text is kept with the report, since its author may delete it.
      await _db.collection('reports').doc('${me}_${message.uid}').set({
        'reportedUid': message.uid,
        'reporterUid': me,
        'reason': 'inappropriateMessage',
        'message': message.text,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Report message failed');
      return false;
    }
  }
}

final chatApiProvider = Provider<ChatApi>((ref) => FirebaseChatApi());

final chatMessagesProvider = StreamProvider.autoDispose<List<ChatMessage>>(
  (ref) => ref.watch(chatApiProvider).messages(),
);
