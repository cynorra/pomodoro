// Pure badge targets and streak milestones, shared by the unlock check, the
// badge cards and the tests.

const streakMilestones = [3, 5, 7, 14, 30, 60, 100];

/// The next streak length worth celebrating after [streak] days.
int nextStreakMilestone(int streak) => streakMilestones.firstWhere(
      (m) => m > streak,
      orElse: () => (streak ~/ 100 + 1) * 100,
    );

/// How far a badge is. [current] never exceeds [target].
({int current, int target}) badgeProgress(
  String achievementId, {
  required int streak,
  required int lifetimePoints,
  required int studyMinutes,
}) {
  final (value, target) = switch (achievementId) {
    'streak_3' => (streak, 3),
    'streak_7' => (streak, 7),
    'points_100' => (lifetimePoints, 100),
    'points_500' => (lifetimePoints, 1000),
    // Focus Master: ten hours of study. The id predates the hour target.
    'sessions_10' => (studyMinutes ~/ 60, 10),
    _ => (0, 1),
  };
  return (current: value.clamp(0, target), target: target);
}

bool badgeEarned(
  String achievementId, {
  required int streak,
  required int lifetimePoints,
  required int studyMinutes,
}) {
  final p = badgeProgress(
    achievementId,
    streak: streak,
    lifetimePoints: lifetimePoints,
    studyMinutes: studyMinutes,
  );
  return p.current >= p.target;
}
