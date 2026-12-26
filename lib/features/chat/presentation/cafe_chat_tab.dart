import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/data/services/moderation_service.dart';
import '../../../core/data/services/remote_config_service.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../l10n/l10n_extension.dart';
import '../../social/presentation/social_providers.dart';
import '../data/chat_api.dart';
import '../domain/chat_filter.dart';

/// The shared cafe chat: filtered, rate limited, with report and block.
class CafeChatTab extends ConsumerStatefulWidget {
  const CafeChatTab({super.key});

  @override
  ConsumerState<CafeChatTab> createState() => _CafeChatTabState();
}

class _CafeChatTabState extends ConsumerState<CafeChatTab> {
  static const _storage = FlutterSecureStorage();
  static const _rulesKey = 'chat_rules_accepted';

  final _controller = TextEditingController();
  bool _accepted = false;
  bool _sending = false;
  DateTime? _lastSent;

  @override
  void initState() {
    super.initState();
    _loadAccepted();
  }

  Future<void> _loadAccepted() async {
    try {
      final value = await _storage.read(key: _rulesKey);
      if (mounted && value == 'true') setState(() => _accepted = true);
    } catch (_) {}
  }

  Future<void> _accept() async {
    setState(() => _accepted = true);
    try {
      await _storage.write(key: _rulesKey, value: 'true');
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _notify(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send() async {
    if (_sending) return;
    final l10n = context.l10n;
    final text = _controller.text.trim();
    switch (chatIssue(text)) {
      case ChatIssue.empty:
        return;
      case ChatIssue.tooLong:
        return _notify(l10n.chatTooLong);
      case ChatIssue.link:
      case ChatIssue.contact:
        return _notify(l10n.chatNoContact);
      case ChatIssue.profanity:
        return _notify(l10n.chatProfanity);
      case null:
        break;
    }
    final last = _lastSent;
    if (last != null && DateTime.now().difference(last) < chatCooldown) {
      return _notify(l10n.chatTooFast);
    }
    setState(() => _sending = true);
    final result = await ref.read(chatApiProvider).send(text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (result == ChatSendResult.success) {
      _lastSent = DateTime.now();
      _controller.clear();
    } else {
      _notify(result == ChatSendResult.tooFast
          ? l10n.chatTooFast
          : l10n.somethingWentWrong);
    }
  }

  Future<void> _actions(ChatMessage message) async {
    final l10n = context.l10n;
    final api = ref.read(chatApiProvider);
    final mine = message.uid == api.myUid;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: ZyraColors.surface,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mine)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(l10n.chatDelete),
                onTap: () => Navigator.pop(sheet, 'delete'),
              )
            else ...[
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: Text(l10n.chatReport),
                onTap: () => Navigator.pop(sheet, 'report'),
              ),
              ListTile(
                leading: const Icon(Icons.block),
                title: Text(l10n.chatBlock),
                onTap: () => Navigator.pop(sheet, 'block'),
              ),
            ],
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'delete':
        await api.delete(message.id);
      case 'report':
        final sent = await api.report(message);
        if (mounted) {
          _notify(sent ? l10n.chatReported : l10n.chatAlreadyReported);
        }
      case 'block':
        await ModerationService.hidePlayer(message.uid);
        ref.invalidate(hiddenSendersProvider);
        if (mounted) _notify(l10n.chatBlocked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (RemoteConfigService.cafeChatDisabled) {
      return _Notice(icon: Icons.chat_bubble_outline, text: l10n.chatClosed);
    }
    if (!ref.watch(signedInProvider)) {
      return _Notice(icon: Icons.login_rounded, text: l10n.chatSignIn);
    }
    if (!_accepted) {
      return _Notice(
        icon: Icons.handshake_outlined,
        title: l10n.chatRulesTitle,
        text: l10n.chatRulesBody,
        action: FilledButton(onPressed: _accept, child: Text(l10n.chatAccept)),
      );
    }

    final hidden = ref.watch(hiddenSendersProvider).value ?? const <String>{};
    final myUid = ref.watch(chatApiProvider).myUid;
    return Column(
      children: [
        Expanded(
          child: ref.watch(chatMessagesProvider).when(
                data: (all) {
                  final messages = [
                    for (final m in all)
                      if (!hidden.contains(m.uid)) m,
                  ];
                  if (messages.isEmpty) {
                    return _Notice(
                      icon: Icons.chat_bubble_outline,
                      text: l10n.chatEmpty,
                    );
                  }
                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    itemCount: messages.length,
                    itemBuilder: (_, i) => _MessageTile(
                      message: messages[i],
                      mine: messages[i].uid == myUid,
                      onActions: () => _actions(messages[i]),
                    ),
                  );
                },
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (_, __) => _Notice(
                  icon: Icons.cloud_off_outlined,
                  text: l10n.somethingWentWrong,
                ),
              ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  maxLength: chatMaxLength,
                  textInputAction: TextInputAction.send,
                  decoration: InputDecoration(
                    hintText: l10n.chatHint,
                    counterText: '',
                    isDense: true,
                    filled: true,
                    fillColor: ZyraColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: l10n.chatSend,
                onPressed: _sending ? null : _send,
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.mine,
    required this.onActions,
  });

  final ChatMessage message;
  final bool mine;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = message.createdAt;
    final time = at == null
        ? ''
        : MaterialLocalizations.of(context)
            .formatTimeOfDay(TimeOfDay.fromDateTime(at));
    // Filtered again on display: an altered app could skip the check on send.
    final clean = chatIssue(message.text) == null;
    final name = containsProfanity(message.name) ? '***' : message.name;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onActions,
        onTap: mine ? null : onActions,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.8,
          ),
          decoration: BoxDecoration(
            color: mine ? ZyraColors.surfaceElevated : ZyraColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ZyraColors.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$name  $time',
                style: ZyraTypography.labelSmall.copyWith(
                  color: ZyraColors.primaryBright,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                clean ? message.text : l10n.chatHidden,
                style: ZyraTypography.bodyMedium.copyWith(
                  fontStyle: clean ? FontStyle.normal : FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.text,
    this.title,
    this.action,
  });

  final IconData icon;
  final String text;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 36, color: ZyraColors.primary),
            const SizedBox(height: 12),
            if (title != null) ...[
              Text(title!, style: ZyraTypography.titleLarge),
              const SizedBox(height: 8),
            ],
            Text(
              text,
              textAlign: TextAlign.center,
              style: ZyraTypography.bodyMedium.copyWith(height: 1.5),
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
