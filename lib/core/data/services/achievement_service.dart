import 'package:isar_community/isar.dart';
import '../database/database_service.dart';
import '../models/achievement.dart';
import '../models/user_stats.dart';
import '../../../features/achievements/domain/progress.dart';
import '../../utils/global_exception_handler.dart';

class AchievementService {
  static Future<void> seedDefaultAchievements() async {
    try {
      final existing =
          await DatabaseService.instance.achievements.where().findAll();
      if (existing.isNotEmpty) {
        await _refreshTexts(existing);
        return;
      }

      final defaults = [
        Achievement(
          achievementId: 'streak_3',
          nameTr: '3 Gün Seri',
          nameEn: '3 Day Streak',
          descriptionTr: 'Üst üste 3 gün çalış',
          descriptionEn: 'Study 3 days in a row',
          iconEmoji: '🔥',
        ),
        Achievement(
          achievementId: 'points_100',
          nameTr: 'İlk 100 Puan',
          nameEn: 'First 100 Points',
          descriptionTr: '100 puan topla',
          descriptionEn: 'Collect 100 points',
          iconEmoji: '⭐',
        ),
        Achievement(
          achievementId: 'sessions_10',
          nameTr: 'Odak Ustası',
          nameEn: 'Focus Master',
          descriptionTr: '10 saat çalış',
          descriptionEn: 'Study for 10 hours',
          iconEmoji: '🎯',
        ),
        Achievement(
          achievementId: 'streak_7',
          nameTr: '1 Hafta Seri',
          nameEn: '1 Week Streak',
          descriptionTr: 'Üst üste 7 gün çalış',
          descriptionEn: 'Study 7 days in a row',
          iconEmoji: '💎',
        ),
        Achievement(
          achievementId: 'points_500',
          nameTr: 'Puan Avcısı',
          nameEn: 'Point Hunter',
          descriptionTr: '1000 puan topla',
          descriptionEn: 'Collect 1000 points',
          iconEmoji: '🏆',
        ),
      ];

      await DatabaseService.instance.writeTxn(() async {
        await DatabaseService.instance.achievements.putAll(defaults);
      });
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Seed achievements failed');
    }
  }

  /// Installs seeded before the targets changed keep their unlocked badges but
  /// must show the new wording.
  static Future<void> _refreshTexts(List<Achievement> existing) async {
    const texts = {
      'sessions_10': ('10 saat çalış', 'Study for 10 hours'),
      'points_500': ('1000 puan topla', 'Collect 1000 points'),
    };
    final changed = <Achievement>[];
    for (final a in existing) {
      final text = texts[a.achievementId];
      if (text == null || a.descriptionEn == text.$2) continue;
      a.descriptionTr = text.$1;
      a.descriptionEn = text.$2;
      changed.add(a);
    }
    if (changed.isEmpty) return;
    await DatabaseService.instance.writeTxn(() async {
      await DatabaseService.instance.achievements.putAll(changed);
    });
  }

  static Future<List<Achievement>> checkAndUnlockAchievements() async {
    try {
      final stats =
          await DatabaseService.instance.userStats.where().findFirst();
      if (stats == null) return [];

      final achievements =
          await DatabaseService.instance.achievements.where().findAll();
      final newlyUnlocked = <Achievement>[];
      final toUpdate = <Achievement>[];

      for (final achievement in achievements) {
        if (achievement.isUnlocked) continue;

        final shouldUnlock = badgeEarned(
          achievement.achievementId,
          streak: stats.currentStreak,
          lifetimePoints: stats.lifetimePointsEarned,
          studyMinutes: stats.totalStudyMinutes,
        );

        if (shouldUnlock) {
          achievement.isUnlocked = true;
          achievement.unlockedAt = DateTime.now();
          toUpdate.add(achievement);
          newlyUnlocked.add(achievement);
        }
      }

      if (toUpdate.isNotEmpty) {
        await DatabaseService.instance.writeTxn(() async {
          await DatabaseService.instance.achievements.putAll(toUpdate);
        });
      }

      return newlyUnlocked;
    } catch (e, stack) {
      GlobalExceptionHandler.logError(e, stack, 'Check achievements failed');
      return [];
    }
  }
}
