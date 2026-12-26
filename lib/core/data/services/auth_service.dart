import '../../../features/room/data/room_api.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../features/social/data/gift_api.dart';
import '../../../features/pomodoro/domain/pomodoro_rules.dart';
import '../../utils/global_exception_handler.dart';

class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<AuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final name = leaderboardName(displayName, maxLength: 30);
      await credential.user?.updateDisplayName(name);

      await _firestore.collection('users').doc(credential.user?.uid).set({
        'displayName': name,
        'createdAt': FieldValue.serverTimestamp(),
        'totalPoints': 0,
        'totalStudyMinutes': 0,
        'currentStreak': 0,
        'longestStreak': 0,
        'lifetimePointsEarned': 0,
      });

      return AuthResult.success;
    } on FirebaseAuthException catch (e) {
      GlobalExceptionHandler.logError(e, e.stackTrace, 'Sign up failed');
      return AuthResult.error(_mapAuthError(e.code));
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Sign up failed');
      return AuthResult.error('unknown');
    }
  }

  static Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return AuthResult.success;
    } on FirebaseAuthException catch (e) {
      GlobalExceptionHandler.logError(e, e.stackTrace, 'Sign in failed');
      return AuthResult.error(_mapAuthError(e.code));
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Sign in failed');
      return AuthResult.error('unknown');
    }
  }

  static bool _googleInitialized = false;

  static bool get signedInWithGoogle =>
      _auth.currentUser?.providerData
          .any((p) => p.providerId == 'google.com') ??
      false;

  /// Shows the Google account picker and returns a Firebase credential.
  /// The web client ID comes from `default_web_client_id`, which the
  /// google-services plugin generates from google-services.json.
  static Future<AuthCredential> _googleCredential() async {
    final google = GoogleSignIn.instance;
    if (!_googleInitialized) {
      await google.initialize();
      _googleInitialized = true;
    }
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw FirebaseAuthException(code: 'missing-id-token');
    }
    return GoogleAuthProvider.credential(idToken: idToken);
  }

  static Future<AuthResult> signInWithGoogle() async {
    try {
      final credential = await _googleCredential();
      final result = await _auth.signInWithCredential(credential);
      final user = result.user;
      if (user != null && (result.additionalUserInfo?.isNewUser ?? false)) {
        await _firestore.collection('users').doc(user.uid).set({
          'displayName': leaderboardName(user.displayName, maxLength: 30),
          'createdAt': FieldValue.serverTimestamp(),
          'totalPoints': 0,
          'totalStudyMinutes': 0,
          'currentStreak': 0,
          'longestStreak': 0,
          'lifetimePointsEarned': 0,
        });
      }
      return AuthResult.success;
    } on GoogleSignInException catch (e, stack) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return AuthResult.error(AuthResult.cancelled);
      }
      GlobalExceptionHandler.logError(e, stack, 'Google sign in failed');
      return AuthResult.error('google-sign-in-failed');
    } on FirebaseAuthException catch (e) {
      GlobalExceptionHandler.logError(e, e.stackTrace, 'Google sign in failed');
      return AuthResult.error(_mapAuthError(e.code));
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Google sign in failed');
      return AuthResult.error('google-sign-in-failed');
    }
  }

  static bool get signedInWithApple =>
      _auth.currentUser?.providerData.any((p) => p.providerId == 'apple.com') ??
      false;

  static AppleAuthProvider get _appleProvider => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  static bool _isCancel(FirebaseAuthException e) =>
      e.code == 'canceled' ||
      e.code == 'web-context-canceled' ||
      (e.message?.contains('1001') ?? false);

  static Future<AuthResult> signInWithApple() async {
    try {
      final result = await _auth.signInWithProvider(_appleProvider);
      final user = result.user;
      if (user != null && (result.additionalUserInfo?.isNewUser ?? false)) {
        await _firestore.collection('users').doc(user.uid).set({
          'displayName': leaderboardName(user.displayName, maxLength: 30),
          'createdAt': FieldValue.serverTimestamp(),
          'totalPoints': 0,
          'totalStudyMinutes': 0,
          'currentStreak': 0,
          'longestStreak': 0,
          'lifetimePointsEarned': 0,
        });
      }
      return AuthResult.success;
    } on FirebaseAuthException catch (e) {
      if (_isCancel(e)) return AuthResult.error(AuthResult.cancelled);
      GlobalExceptionHandler.logError(e, e.stackTrace, 'Apple sign in failed');
      return AuthResult.error(_mapAuthError(e.code));
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Apple sign in failed');
      return AuthResult.error('generic');
    }
  }

  static Future<void> signOut() async {
    try {
      // Stop advertising a running focus session before the account goes away.
      await FirebaseGiftApi().stopFocus();
      if (_googleInitialized) await GoogleSignIn.instance.signOut();
      await _auth.signOut();
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Sign out failed');
    }
  }

  static Future<AuthResult> deleteAccount({
    String? email,
    String? password,
    bool reauthWithGoogle = false,
    bool reauthWithApple = false,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult.error('user-not-found');
      }

      if (reauthWithApple) {
        final again = await user.reauthenticateWithProvider(_appleProvider);
        // Apple asks apps to revoke the token when the account is deleted.
        final code = again.additionalUserInfo?.authorizationCode;
        if (code != null) {
          try {
            await _auth.revokeTokenWithAuthorizationCode(code);
          } catch (e, stack) {
            GlobalExceptionHandler.logError(e, stack, 'Token revoke failed');
          }
        }
      } else if (reauthWithGoogle) {
        await user.reauthenticateWithCredential(await _googleCredential());
      } else if (email != null && password != null) {
        final credential = EmailAuthProvider.credential(
          email: email,
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
      }

      await _deleteSocialData(user.uid);
      await _firestore.collection('leaderboard').doc(user.uid).delete();
      await _firestore.collection('users').doc(user.uid).delete();
      await user.delete();

      return AuthResult.success;
    } on GoogleSignInException catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Delete account failed');
      return AuthResult.error('delete-failed');
    } on FirebaseAuthException catch (e) {
      GlobalExceptionHandler.logError(e, e.stackTrace, 'Delete account failed');

      if (e.code == 'requires-recent-login') {
        return AuthResult.error('requires-recent-login');
      }
      return AuthResult.error('delete-failed');
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Delete account failed');
      return AuthResult.error('delete-failed');
    }
  }

  /// Removes everything social tied to this account: focus status, treats sent
  /// to and from it, its invite code and its referral record. Each step is
  /// independent and a failure must not block deleting the account itself.
  static Future<void> _deleteSocialData(String uid) async {
    Future<void> step(Future<void> Function() action) async {
      try {
        await action();
      } catch (_) {}
    }

    await step(() => _firestore.collection('presence').doc(uid).delete());
    await step(() async {
      // The rules cap list queries, so messages are removed page by page.
      while (true) {
        final messages = await _firestore
            .collection('chat')
            .where('uid', isEqualTo: uid)
            .limit(50)
            .get();
        if (messages.docs.isEmpty) break;
        final batch = _firestore.batch();
        for (final message in messages.docs) {
          batch.delete(message.reference);
        }
        await batch.commit();
      }
    });
    await step(() => _firestore.collection('chat_throttle').doc(uid).delete());
    await step(() => RoomApi().leave());
    for (final field in const ['toUid', 'fromUid']) {
      await step(() async {
        final gifts = await _firestore
            .collection('gifts')
            .where(field, isEqualTo: uid)
            .get();
        for (final gift in gifts.docs) {
          await gift.reference.delete();
        }
      });
    }
    await step(() async {
      final codes = await _firestore
          .collection('invite_codes')
          .where('ownerUid', isEqualTo: uid)
          .get();
      for (final code in codes.docs) {
        await code.reference.delete();
      }
    });
    await step(() => _firestore.collection('referrals').doc(uid).delete());
  }

  static Future<AuthResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult.success;
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapAuthError(e.code));
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Password reset failed');
      return AuthResult.error('reset-failed');
    }
  }

  static const _legalBase = 'https://cynorra.github.io/studycafe/';

  /// Legal pages exist in English and Turkish; [languageCode] picks one.
  static String _legalUrl(String page, String languageCode) =>
      '$_legalBase$page${languageCode == 'tr' ? '-tr' : ''}.html';

  static String accountDeletionWebUrl(String languageCode) =>
      _legalUrl('delete-account', languageCode);
  static String privacyPolicyUrl(String languageCode) =>
      _legalUrl('privacy', languageCode);
  static String termsOfServiceUrl(String languageCode) =>
      _legalUrl('terms', languageCode);

  static String _mapAuthError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'email-already-in-use';
      case 'invalid-email':
        return 'invalid-email';
      case 'weak-password':
        return 'weak-password';
      case 'user-not-found':
        return 'user-not-found';
      case 'wrong-password':
      case 'invalid-credential':
      case 'invalid-login-credentials':
        return 'wrong-password';
      case 'too-many-requests':
        return 'too-many-requests';
      default:
        return 'generic';
    }
  }
}

class AuthResult {
  final bool isSuccess;
  final String? errorMessage;

  AuthResult._({required this.isSuccess, this.errorMessage});

  /// Error code for a user-dismissed sign-in; callers should not show it.
  static const cancelled = 'cancelled';

  static final success = AuthResult._(isSuccess: true);
  static AuthResult error(String message) =>
      AuthResult._(isSuccess: false, errorMessage: message);
}
