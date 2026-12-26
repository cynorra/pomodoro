import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/data/services/sfx_service.dart';
import '../../../core/ui/zyra_theme.dart';
import '../domain/okey_engine.dart';
import 'okey_tile.dart';

/// What is being dragged around the table.
sealed class OkeyDrag {
  const OkeyDrag();
}

class RackDrag extends OkeyDrag {
  final int tileId;
  const RackDrag(this.tileId);
}

class DeckDrag extends OkeyDrag {
  const DeckDrag();
}

class LeftDiscardDrag extends OkeyDrag {
  const LeftDiscardDrag();
}

/// A tile that lifts off the table and leans the way the finger moves.
class OkeyDraggable extends StatefulWidget {
  final OkeyDrag data;
  final Widget feedback;
  final Widget child;
  final Widget? childWhenDragging;
  final bool enabled;

  const OkeyDraggable({
    super.key,
    required this.data,
    required this.feedback,
    required this.child,
    this.childWhenDragging,
    this.enabled = true,
  });

  @override
  State<OkeyDraggable> createState() => _OkeyDraggableState();
}

class _OkeyDraggableState extends State<OkeyDraggable> {
  final _tilt = ValueNotifier<double>(0);

  @override
  void dispose() {
    _tilt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Draggable<OkeyDrag>(
      data: widget.data,
      maxSimultaneousDrags: widget.enabled ? 1 : 0,
      onDragStarted: () {
        _tilt.value = 0;
        HapticFeedback.selectionClick();
      },
      onDragUpdate: (d) => _tilt.value =
          (_tilt.value * 0.7 + d.delta.dx * 0.018).clamp(-0.3, 0.3),
      feedback: ValueListenableBuilder<double>(
        valueListenable: _tilt,
        builder: (_, tilt, child) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 1, end: 1.22),
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutBack,
          builder: (_, scale, __) => Transform.rotate(
            angle: tilt,
            child: Transform.scale(scale: scale, child: child),
          ),
        ),
        child: Material(color: Colors.transparent, child: widget.feedback),
      ),
      childWhenDragging: widget.childWhenDragging ?? widget.child,
      child: widget.child,
    );
  }
}

/// The two-row wooden rack. Tiles slide to their places, make room for the one
/// being dragged over them, and drop in one by one when a hand is dealt.
class OkeyRack extends StatefulWidget {
  static const perRow = 8;
  static const rowHeight = 64.0;
  static const rowGap = 8.0;
  static const side = 6.0;
  static const tileWidth = 38.0;
  static const tileHeight = 52.0;
  static const height = rowHeight * 2 + rowGap;

  /// Top-left of the tile in slot [index] for a rack [width] wide.
  static Offset slotOffset(double width, int index) {
    final slot = (width - side * 2) / perRow;
    return Offset(
      side + (index % perRow) * slot + (slot - tileWidth) / 2,
      (index ~/ perRow) * (rowHeight + rowGap) + (rowHeight - tileHeight) / 2,
    );
  }

  /// The slot under [point], limited to [count] positions.
  static int slotAt(double width, Offset point, int count) {
    final slot = (width - side * 2) / perRow;
    final column = ((point.dx - side) / slot).floor().clamp(0, perRow - 1);
    final row = point.dy > rowHeight + rowGap / 2 ? 1 : 0;
    return math.min(row * perRow + column, math.max(0, count - 1));
  }

  final List<OkeyTile> tiles;
  final OkeyTile okeyRef;
  final Set<int> meldedIds;
  final int? selectedIndex;

  /// Tiles that are still flying towards their slot.
  final Set<int> hiddenIds;
  final int dealKey;
  final bool canDraw;
  final ValueChanged<int> onTap;
  final void Function(int from, int to) onReorder;
  final void Function(OkeyDrag source, int to) onDraw;

  const OkeyRack({
    super.key,
    required this.tiles,
    required this.okeyRef,
    required this.meldedIds,
    required this.selectedIndex,
    required this.hiddenIds,
    required this.dealKey,
    required this.canDraw,
    required this.onTap,
    required this.onReorder,
    required this.onDraw,
  });

  @override
  State<OkeyRack> createState() => _OkeyRackState();
}

class _OkeyRackState extends State<OkeyRack> {
  int? _dragId;
  int? _hover;

  bool _accepts(OkeyDrag data) => data is RackDrag || widget.canDraw;

  void _onMove(DragTargetDetails<OkeyDrag> details, double width) {
    if (!_accepts(details.data)) return;
    final box = context.findRenderObject() as RenderBox;
    // details.offset is the dragged tile's top-left corner.
    final point = box.globalToLocal(details.offset) +
        const Offset(OkeyRack.tileWidth / 2, OkeyRack.tileHeight / 2);
    final data = details.data;
    final count = widget.tiles.length + (data is RackDrag ? 0 : 1);
    final hover = OkeyRack.slotAt(width, point, count);
    final dragId = data is RackDrag ? data.tileId : null;
    if (hover != _hover || dragId != _dragId) {
      if (_hover != null) HapticFeedback.selectionClick();
      setState(() {
        _hover = hover;
        _dragId = dragId;
      });
    }
  }

  void _clear() {
    if (_hover == null && _dragId == null) return;
    setState(() {
      _hover = null;
      _dragId = null;
    });
  }

  /// Slot of every tile, leaving a gap where the dragged one would land.
  Map<int, int> _slots() {
    final ids = [for (final t in widget.tiles) t.id];
    final hover = _hover;
    if (hover == null) {
      return {for (var i = 0; i < ids.length; i++) ids[i]: i};
    }
    final dragged = _dragId;
    final order = <int?>[...ids];
    if (dragged != null) order.remove(dragged);
    order.insert(math.min(hover, order.length), dragged);
    return {
      for (var i = 0; i < order.length; i++)
        if (order[i] != null) order[i]!: i,
    };
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final slots = _slots();
        return DragTarget<OkeyDrag>(
          onWillAcceptWithDetails: (d) => _accepts(d.data),
          onMove: (d) => _onMove(d, width),
          onLeave: (_) => _clear(),
          onAcceptWithDetails: (d) {
            _onMove(d, width);
            final to = _hover ?? widget.tiles.length;
            final data = d.data;
            _clear();
            if (data is RackDrag) {
              final from = widget.tiles.indexWhere((t) => t.id == data.tileId);
              if (from >= 0) widget.onReorder(from, to);
            } else {
              widget.onDraw(data, to);
            }
            SfxService.play(Sfx.tile);
          },
          builder: (context, _, __) => SizedBox(
            height: OkeyRack.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var row = 0; row < 2; row++)
                  Positioned(
                    top: row * (OkeyRack.rowHeight + OkeyRack.rowGap),
                    left: 0,
                    right: 0,
                    height: OkeyRack.rowHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ZyraColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ZyraColors.hairline),
                      ),
                    ),
                  ),
                for (var i = 0; i < widget.tiles.length; i++)
                  _placed(i, slots, width, still),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _placed(int index, Map<int, int> slots, double width, bool still) {
    final tile = widget.tiles[index];
    // The dragged tile keeps its old place (invisible) until it is dropped.
    final at = OkeyRack.slotOffset(width, slots[tile.id] ?? index);
    final chip = OkeyTileChip(
      tile: tile,
      okeyRef: widget.okeyRef,
      selected: widget.selectedIndex == index,
      inMeld: widget.meldedIds.contains(tile.id),
    );
    final hidden = widget.hiddenIds.contains(tile.id);

    return AnimatedPositioned(
      key: ValueKey('tile-${tile.id}'),
      duration: still ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      left: at.dx,
      top: at.dy,
      width: OkeyRack.tileWidth,
      height: OkeyRack.tileHeight,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('deal-${widget.dealKey}'),
        tween: Tween(begin: 0, end: 1),
        duration:
            still ? Duration.zero : Duration(milliseconds: 320 + index * 45),
        // Each tile waits its turn, then drops in.
        curve: Interval(
          index * 45 / (320 + index * 45),
          1,
          curve: Curves.easeOutBack,
        ),
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, (1 - t) * -140),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        ),
        child: Opacity(
          opacity: hidden ? 0 : 1,
          child: OkeyDraggable(
            data: RackDrag(tile.id),
            feedback: chip,
            childWhenDragging: Opacity(opacity: 0, child: chip),
            child: GestureDetector(
              onTap: () => widget.onTap(index),
              child: chip,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sends [child] in an arc from one point of the screen to another.
Future<void> flyTile(
  BuildContext context, {
  required Widget child,
  required Offset from,
  required Offset to,
  Duration duration = const Duration(milliseconds: 360),
}) async {
  if (MediaQuery.of(context).disableAnimations) return;
  final overlay = Overlay.of(context);
  final entry = OverlayEntry(
    builder: (_) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (_, t, __) {
        final at = Offset.lerp(from, to, t)!;
        final lift = math.sin(t * math.pi);
        return Positioned(
          left: at.dx,
          top: at.dy - lift * 46,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: lift * 0.18,
              child: Transform.scale(
                scale: 1 + lift * 0.22,
                child: Material(color: Colors.transparent, child: child),
              ),
            ),
          ),
        );
      },
    ),
  );
  overlay.insert(entry);
  await Future<void>.delayed(duration);
  entry.remove();
  entry.dispose();
}
