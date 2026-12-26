import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import '../../../core/data/database/database_service.dart';
import '../../../core/data/models/user_stats.dart';
import '../../../core/data/state/streak_notifier.dart';
import '../../../core/data/state/user_notifier.dart';
import '../../../core/ui/widgets/glass_card.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../l10n/l10n_extension.dart';
import '../domain/progress.dart';

/// The numbers the badges are measured against.
final badgeStatsProvider =
    FutureProvider<({int streak, int points, int minutes})>((ref) async {
  ref.watch(userProvider);
  final streak = await ref.watch(streakProvider.future);
  final UserStats? stats =
      await DatabaseService.instance.userStats.where().findFirst();
  return (
    streak: streak,
    points: stats?.lifetimePointsEarned ?? 0,
    minutes: stats?.totalStudyMinutes ?? 0,
  );
});

/// Thin bar with "current/target" under a badge.
class BadgeProgressBar extends ConsumerWidget {
  final String achievementId;

  const BadgeProgressBar({super.key, required this.achievementId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(badgeStatsProvider).value;
    if (stats == null) return const SizedBox.shrink();
    final p = badgeProgress(
      achievementId,
      streak: stats.streak,
      lifetimePoints: stats.points,
      studyMinutes: stats.minutes,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LinearProgressIndicator(
          value: p.current / p.target,
          minHeight: 5,
          borderRadius: BorderRadius.circular(99),
          color: ZyraColors.primary,
          backgroundColor: ZyraColors.hairline,
        ),
        const SizedBox(height: 3),
        Text(
          '${p.current}/${p.target}',
          style: ZyraTypography.dataMono.copyWith(
            fontSize: 10,
            color: ZyraColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

/// "3-day streak" with the distance to the next milestone.
class StreakMilestoneCard extends ConsumerWidget {
  const StreakMilestoneCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final streak = ref.watch(streakProvider).value ?? 0;
    final next = nextStreakMilestone(streak);
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🔥 ${l10n.streakDays(streak)}',
            style: ZyraTypography.titleLarge.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: streak / next,
            minHeight: 8,
            borderRadius: BorderRadius.circular(99),
            color: ZyraColors.primary,
            backgroundColor: ZyraColors.hairline,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.streakNextMilestone(streak, next),
            style: ZyraTypography.bodySmall,
          ),
        ],
      ),
    );
  }
}
