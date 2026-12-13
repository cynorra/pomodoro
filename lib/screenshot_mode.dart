import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/data/database/database_service.dart';
import 'core/data/models/study_session.dart';
import 'core/data/models/user_stats.dart';

/// On only in the simulator build that captures the store images
/// (`--dart-define=SCREENSHOTS=true`): sample data, no prompts, no ads.
const screenshotMode = bool.fromEnvironment('SCREENSHOTS');

Future<void> seedScreenshotData() async {
  await const FlutterSecureStorage()
      .write(key: 'onboarding_completed', value: 'true');
  final isar = DatabaseService.instance;
  if (await isar.studySessions.count() > 0) return;
  final now = DateTime.now();
  const perDay = [4, 3, 5, 2, 6, 4, 3, 5, 4, 2, 3, 4];
  var minutes = 0;
  for (var day = 0; day < perDay.length; day++) {
    for (var i = 0; i < perDay[day]; i++) {
      await DatabaseService.saveSession(StudySession(
        date: DateTime(now.year, now.month, now.day - day, 9 + i),
        durationSeconds: 25 * 60,
        pointsEarned: 25,
        sessionType: 'focus',
      ));
      minutes += 25;
    }
  }
  await isar.writeTxn(() => isar.userStats.put(UserStats(
        currentStreak: perDay.length,
        longestStreak: perDay.length,
        totalPoints: 1240,
        totalStudyMinutes: minutes,
        lifetimePointsEarned: minutes,
        lastStudyDate: now.toUtc(),
        isUtcMigrated: true,
      )));
}
