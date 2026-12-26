import 'package:cynora_focus/features/okey/domain/okey_engine.dart';
import 'package:cynora_focus/features/okey/presentation/okey_rack.dart';
import 'package:cynora_focus/features/okey/presentation/okey_table_screen.dart';
import 'package:cynora_focus/features/okey/presentation/okey_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder _inRack() => find.descendant(
    of: find.byType(OkeyRack), matching: find.byType(OkeyTileChip));

List<int> _order(WidgetTester tester) => tester
    .widget<OkeyRack>(find.byType(OkeyRack))
    .tiles
    .map((t) => t.id)
    .toList();

Future<void> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: OkeyTableScreen()));
  await tester.pumpAndSettle();
}

Future<void> _drag(WidgetTester tester, Offset from, Offset to) async {
  final gesture = await tester.startGesture(from);
  await tester.pump(const Duration(milliseconds: 20));
  await gesture.moveBy(const Offset(0, -30));
  await tester.pump();
  await gesture.moveTo(to);
  await tester.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await tester.pumpAndSettle();
  // The opponents' turns wait on timers between their animations.
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

void main() {
  test('moving a tile slides the ones in between', () {
    final deck = OkeyEngine.createShuffledDeck().take(4).toList();
    final moved = OkeyEngine.moveTile(deck, 0, 2);
    expect(moved, [deck[1], deck[2], deck[0], deck[3]]);
  });

  test('slots cover both rows and stay inside the rack', () {
    expect(OkeyRack.slotAt(360, const Offset(2, 10), 15), 0);
    expect(OkeyRack.slotAt(360, const Offset(358, 100), 15), 14);
    expect(OkeyRack.slotAt(360, OkeyRack.slotOffset(360, 9), 15), 9);
  });

  testWidgets('dragging a tile onto another place reorders the rack',
      (tester) async {
    await _open(tester);
    final before = _order(tester);
    await _drag(tester, tester.getCenter(_inRack().at(0)),
        tester.getCenter(_inRack().at(3)));
    final after = _order(tester);
    expect(after.indexOf(before[0]), 3);
    expect(after.length, 15);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging to the right slot discards, then the deck can be drawn',
      (tester) async {
    await _open(tester);
    await _drag(tester, tester.getCenter(_inRack().at(2)),
        tester.getCenter(find.text('SAĞA TAŞ AT')) + const Offset(0, 36));
    expect(_order(tester).length, 14);

    await _drag(
        tester,
        tester.getCenter(find.text('ORTA DESTE')) + const Offset(0, 36),
        tester.getCenter(_inRack().at(5)));
    expect(_order(tester).length, 15);
    expect(tester.takeException(), isNull);
  });
}
