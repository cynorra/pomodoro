import 'package:cynora_focus/features/achievements/domain/progress.dart';
import 'package:cynora_focus/features/cafe/domain/decor.dart';
import 'package:cynora_focus/features/pomodoro/domain/pomodoro_rules.dart';
import 'package:cynora_focus/features/pomodoro/domain/pomodoro_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session counter walks 1 to 4 and holds 4 on the long break', () {
    int n(SessionType type, int done) =>
        sessionInCycle(type: type, completedFocusSessions: done);
    expect(n(SessionType.focus, 0), 1);
    expect(n(SessionType.shortBreak, 1), 1);
    expect(n(SessionType.focus, 3), 4);
    expect(n(SessionType.longBreak, 4), 4);
    expect(n(SessionType.focus, 4), 1);
  });

  test('skip swaps focus and break without a long break', () {
    expect(skipTarget(SessionType.focus), SessionType.shortBreak);
    expect(skipTarget(SessionType.shortBreak), SessionType.focus);
    expect(skipTarget(SessionType.longBreak), SessionType.focus);
  });

  test('badge progress is measured in the units on the badge', () {
    final hours = badgeProgress('sessions_10',
        streak: 0, lifetimePoints: 0, studyMinutes: 250);
    expect((hours.current, hours.target), (4, 10));
    final points = badgeProgress('points_500',
        streak: 0, lifetimePoints: 1650, studyMinutes: 0);
    expect((points.current, points.target), (1000, 1000));
    expect(nextStreakMilestone(3), 5);
    expect(nextStreakMilestone(100), 200);
  });

  test('free decor is owned, paid decor only after buying', () {
    expect(decorCatalog.where((d) => ownsDecor(d, {})).length, 2);
    final lamp = decorCatalog.firstWhere((d) => d.id == 'desk_lamp');
    expect(ownsDecor(lamp, {'desk_lamp'}), isTrue);
  });
}
