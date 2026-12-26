import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../core/ui/widgets/glass_card.dart';
import '../../../l10n/l10n_extension.dart';
import '../../chat/domain/chat_filter.dart';
import '../../social/domain/gift_rules.dart';
import '../../social/presentation/send_treat_sheet.dart';
import '../../social/presentation/social_providers.dart';

/// People who are in a focus session right now and chose to show it.
final hallPeopleProvider = FutureProvider.autoDispose<List<FocusingUser>>(
  (ref) async {
    if (!ref.watch(signedInProvider)) return const [];
    final hidden = await ref.watch(hiddenSendersProvider.future);
    final people = await ref.watch(giftApiProvider).focusingNow();
    return [
      for (final p in people)
        if (!hidden.contains(p.uid)) p,
    ];
  },
);

/// The cafe hall: who is studying now, with shortcuts to treats, chat and
/// games.
class CafeHallTab extends ConsumerWidget {
  final VoidCallback onOpenChat;
  final VoidCallback onOpenGames;

  const CafeHallTab({
    super.key,
    required this.onOpenChat,
    required this.onOpenGames,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final people = ref.watch(hallPeopleProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(hallPeopleProvider.future),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          Row(
            children: [
              _QuickAction(
                icon: Icons.local_cafe_outlined,
                label: l10n.sendTreat,
                onTap: () => showSendTreatSheet(context),
              ),
              const SizedBox(width: 8),
              _QuickAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: l10n.cafeTabChat,
                onTap: onOpenChat,
              ),
              const SizedBox(width: 8),
              _QuickAction(
                icon: Icons.casino_outlined,
                label: l10n.cafeTabGame,
                onTap: onOpenGames,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(l10n.hallTitle, style: ZyraTypography.titleLarge),
          const SizedBox(height: 10),
          ...people.when(
            data: (list) => list.isEmpty
                ? [Text(l10n.hallEmpty, style: ZyraTypography.bodySmall)]
                : [
                    for (final person in list)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: GlassCard(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              const Icon(Icons.local_cafe,
                                  size: 18, color: ZyraColors.primary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  containsProfanity(person.name)
                                      ? '***'
                                      : person.name,
                                  style: ZyraTypography.titleMedium,
                                ),
                              ),
                              Text(
                                l10n.hallMinutesLeft(
                                  person.endsAt
                                          .difference(DateTime.now())
                                          .inMinutes +
                                      1,
                                ),
                                style: ZyraTypography.labelSmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (_, __) =>
                [Text(l10n.somethingWentWrong, style: ZyraTypography.bodySmall)],
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          child: Column(
            children: [
              Icon(icon, size: 20, color: ZyraColors.primary),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZyraTypography.labelSmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
