import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/data/services/sfx_service.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../core/ui/widgets/glass_card.dart';
import '../domain/okey_engine.dart';
import 'okey_rack.dart';
import 'okey_tile.dart';
import 'okey_scorecard_sheet.dart';

/// Playable Nocturne Atelier 101 Okey table with wooden rack, draw/discard flow,
/// live per point calculator, and end-of-hand receipt.
class OkeyTableScreen extends StatefulWidget {
  const OkeyTableScreen({super.key});

  @override
  State<OkeyTableScreen> createState() => _OkeyTableScreenState();
}

class _OkeyTableScreenState extends State<OkeyTableScreen> {
  late List<OkeyTile> _deck;
  late OkeyTile _indicator;
  late OkeyTile _okeyRef;
  late List<OkeyTile> _rack;
  OkeyTile? _leftDiscard;
  OkeyTile? _rightDiscard;

  int? _selectedIndex;
  bool _hasDrawnThisTurn = true; // Dealer starts with 15 tiles, must discard
  int _handNumber = 1;
  String _statusText = 'Sıra Sende: Bir taş seç ve Sağa Taş At kutusuna bırak.';

  /// Opponents are moving: the player can neither draw nor open.
  bool _opponentsPlaying = false;
  int _opponent = -1; // 0 right, 1 top, 2 left
  final Set<int> _flying = {};
  int _deal = 0;

  final _deckKey = GlobalKey();
  final _leftKey = GlobalKey();
  final _rightKey = GlobalKey();
  final _topKey = GlobalKey();
  final _rackKey = GlobalKey();

  bool get _canDraw =>
      !_hasDrawnThisTurn && !_opponentsPlaying && _deck.isNotEmpty;

  /// Top-left a tile needs so that it is centred on the widget with [key].
  Offset _spot(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.localToGlobal(box.size.center(Offset.zero)) -
        const Offset(OkeyRack.tileWidth / 2, OkeyRack.tileHeight / 2);
  }

  Offset _rackSpot(int index) {
    final box = _rackKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return Offset.zero;
    return box.localToGlobal(OkeyRack.slotOffset(box.size.width, index));
  }

  @override
  void initState() {
    super.initState();
    _dealNewHand();
  }

  void _dealNewHand() {
    final full = OkeyEngine.createShuffledDeck();
    // Pick a non-joker indicator
    final indIdx = full.indexWhere((t) => !t.isFalseJoker);
    _indicator = full.removeAt(indIdx);
    _okeyRef = OkeyEngine.okeyForIndicator(_indicator);
    _rack = OkeyEngine.sortBySeries(full.sublist(0, 15));
    _leftDiscard = full[15];
    _rightDiscard = null;
    _deck = full.sublist(16);
    _selectedIndex = null;
    _hasDrawnThisTurn = true;
    _opponentsPlaying = false;
    _opponent = -1;
    _flying.clear();
    _deal++;
    _statusText = 'Sıra Sende: 15 taşla başladın, bir taşı sağa at.';
  }

  /// Takes a tile into the rack. [at] is the slot it was dropped on; a tap has
  /// none, so the tile flies to the end of the rack.
  Future<void> _take(OkeyTile tile, GlobalKey source, int? at) async {
    final index = (at ?? _rack.length).clamp(0, _rack.length);
    final from = _spot(source);
    HapticFeedback.selectionClick();
    setState(() {
      _rack.insert(index, tile);
      _hasDrawnThisTurn = true;
      _selectedIndex = index;
      if (at == null) _flying.add(tile.id);
      _statusText = 'Taşı aldın. Şimdi bir taşı sağa at.';
    });
    if (at != null) return;
    await flyTile(
      context,
      child: OkeyTileChip(tile: tile, okeyRef: _okeyRef),
      from: from,
      to: _rackSpot(index),
    );
    if (!mounted) return;
    SfxService.play(Sfx.tile);
    setState(() => _flying.remove(tile.id));
  }

  void _drawFromDeck([int? at]) {
    if (!_canDraw) return;
    _take(_deck.removeLast(), _deckKey, at);
  }

  void _takeLeftDiscard([int? at]) {
    final tile = _leftDiscard;
    if (_hasDrawnThisTurn || _opponentsPlaying || tile == null) return;
    _leftDiscard = null;
    _take(tile, _leftKey, at);
  }

  /// Throws the tile at [index]. A tap makes it fly there; a drag already did.
  Future<void> _discard(int index, {required bool fly}) async {
    if (!_hasDrawnThisTurn || _opponentsPlaying) return;
    final from = _rackSpot(index);
    final hand = _deal;
    HapticFeedback.mediumImpact();
    final thrown = _rack[index];
    setState(() {
      _rack.removeAt(index);
      _selectedIndex = null;
      _hasDrawnThisTurn = false;
      _opponentsPlaying = true;
      _statusText = 'Rakipler oynuyor...';
    });
    if (fly) {
      await flyTile(
        context,
        child: OkeyTileChip(tile: thrown, okeyRef: _okeyRef),
        from: from,
        to: _spot(_rightKey),
      );
      if (!mounted || hand != _deal) return;
    }
    SfxService.play(Sfx.tile);
    setState(() => _rightDiscard = thrown);
    await _playOpponents(thrown, hand);
  }

  void _discardSelected() {
    final index = _selectedIndex;
    if (index != null) _discard(index, fly: true);
  }

  /// Three quiet turns, shown one after another: each opponent takes a tile
  /// from the deck, and the last one throws to our left.
  Future<void> _playOpponents(OkeyTile thrown, int hand) async {
    bool stale() => !mounted || hand != _deal;

    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (stale()) return;
    if (_deck.length <= 3) {
      _finishHand(userWon: false, finishingTile: thrown.label);
      return;
    }
    final seats = [_rightKey, _topKey, _leftKey];
    for (var i = 0; i < seats.length; i++) {
      final tile = _deck.removeLast();
      if (!mounted) return;
      setState(() => _opponent = i);
      await flyTile(
        context,
        child: const OkeyTileBack(),
        from: _spot(_deckKey),
        to: _spot(seats[i]),
      );
      if (stale()) return;
      if (i == 2) {
        SfxService.play(Sfx.tile);
        setState(() => _leftDiscard = tile);
      }
      await Future<void>.delayed(const Duration(milliseconds: 140));
      if (stale()) return;
    }
    HapticFeedback.lightImpact();
    setState(() {
      _opponent = -1;
      _opponentsPlaying = false;
      _statusText =
          'Sıra Sende: Ortadan taş çek veya soldaki ${_leftDiscard!.label} taşını al.';
    });
  }

  void _onTileTap(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIndex == null) {
        _selectedIndex = index;
      } else if (_selectedIndex == index) {
        _selectedIndex = null;
      } else {
        // Swap tiles in rack
        final tmp = _rack[_selectedIndex!];
        _rack[_selectedIndex!] = _rack[index];
        _rack[index] = tmp;
        _selectedIndex = null;
      }
    });
  }

  Future<void> _finishHand({
    required bool userWon,
    required String finishingTile,
  }) async {
    final eval = OkeyEngine.evaluateRack(_rack, _okeyRef);
    final playAgain = await showOkeyScorecardSheet(
      context,
      winnerName: userWon ? 'Sen' : 'Selin M.',
      openedScore: eval.totalPoints,
      finishingTile: finishingTile,
      handNumber: _handNumber,
      potCoins: 60,
      userWon: userWon,
    );
    if (!mounted) return;
    if (playAgain == true) {
      setState(() {
        _handNumber = _handNumber >= 4 ? 1 : _handNumber + 1;
        _dealNewHand();
      });
    } else if (playAgain == false) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eval = OkeyEngine.evaluateRack(_rack, _okeyRef);
    return Scaffold(
      backgroundColor: ZyraColors.feltDark,
      appBar: AppBar(
        backgroundColor: ZyraColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Masa 08 · Okey Salonu',
              style: ZyraTypography.titleLarge.copyWith(fontSize: 16),
            ),
            Text(
              '101 SESSİZ MOD · EL $_handNumber/4 · POT 60 BAKIR',
              style: ZyraTypography.dataMono.copyWith(
                fontSize: 10,
                color: ZyraColors.textTertiary,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: NocturnePillBadge(
                label: 'OKEY: ${_okeyRef.label}',
                dotColor: ZyraColors.primary,
                textColor: ZyraColors.primaryBright,
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: [ZyraColors.feltMid, ZyraColors.feltDark],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              // Top opponent
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: _Turn(
                  key: _topKey,
                  active: _opponent == 1,
                  child: const _OpponentPill(
                    initials: 'SM',
                    name: 'Selin M.',
                    meta: '14 Taş · Çift Açmadı',
                  ),
                ),
              ),

              // Middle felt: Left opponent, Center deck/indicator, Right opponent
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LayoutBuilder(
                        builder: (context, box) => FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: box.maxWidth < 420 ? 420 : box.maxWidth,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _Turn(
                                  key: _leftKey,
                                  active: _opponent == 2,
                                  child: OkeyDraggable(
                                    data: const LeftDiscardDrag(),
                                    enabled: !_hasDrawnThisTurn &&
                                        !_opponentsPlaying &&
                                        _leftDiscard != null,
                                    feedback: _leftDiscard == null
                                        ? const SizedBox.shrink()
                                        : OkeyTileChip(
                                            tile: _leftDiscard!,
                                            okeyRef: _okeyRef,
                                          ),
                                    child: _SideDiscardSlot(
                                      label: 'SANA ATILAN',
                                      tile: _leftDiscard,
                                      okeyRef: _okeyRef,
                                      highlighted: !_hasDrawnThisTurn &&
                                          !_opponentsPlaying &&
                                          _leftDiscard != null,
                                      onTap: _takeLeftDiscard,
                                    ),
                                  ),
                                ),
                                // Center Indicator + Deck
                                GlassCard(
                                  color: ZyraColors.background
                                      .withValues(alpha: 0.85),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        children: [
                                          Text(
                                            'GÖSTERGE',
                                            style: ZyraTypography.dataMono
                                                .copyWith(
                                              fontSize: 9,
                                              color: ZyraColors.textTertiary,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          OkeyTileChip(
                                            tile: _indicator,
                                            okeyRef: _okeyRef,
                                            small: true,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 14),
                                      OkeyDraggable(
                                        data: const DeckDrag(),
                                        enabled: _canDraw,
                                        feedback: const OkeyTileBack(),
                                        child: GestureDetector(
                                          onTap: _drawFromDeck,
                                          child: Column(
                                            children: [
                                              Text(
                                                'ORTA DESTE',
                                                style: ZyraTypography.dataMono
                                                    .copyWith(
                                                  fontSize: 9,
                                                  color: !_hasDrawnThisTurn
                                                      ? ZyraColors.primary
                                                      : ZyraColors.textTertiary,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Container(
                                                key: _deckKey,
                                                width: 44,
                                                height: 58,
                                                decoration: BoxDecoration(
                                                  color: ZyraColors
                                                      .surfaceElevated,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: !_hasDrawnThisTurn
                                                        ? ZyraColors.primary
                                                        : ZyraColors
                                                            .hairlineStrong,
                                                    width: !_hasDrawnThisTurn
                                                        ? 1.8
                                                        : 1,
                                                  ),
                                                ),
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(
                                                      Icons.add_rounded,
                                                      size: 16,
                                                      color: ZyraColors.primary,
                                                    ),
                                                    Text(
                                                      '${_deck.length}',
                                                      style: ZyraTypography
                                                          .dataMono
                                                          .copyWith(
                                                              fontSize: 12),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                _Turn(
                                  key: _rightKey,
                                  active: _opponent == 0,
                                  child: DragTarget<OkeyDrag>(
                                    onWillAcceptWithDetails: (d) =>
                                        d.data is RackDrag &&
                                        _hasDrawnThisTurn &&
                                        !_opponentsPlaying,
                                    onAcceptWithDetails: (d) {
                                      final id = (d.data as RackDrag).tileId;
                                      final index =
                                          _rack.indexWhere((t) => t.id == id);
                                      if (index >= 0) {
                                        _discard(index, fly: false);
                                      }
                                    },
                                    builder: (context, hovering, _) =>
                                        AnimatedScale(
                                      scale: hovering.isNotEmpty ? 1.25 : 1,
                                      duration:
                                          const Duration(milliseconds: 160),
                                      curve: Curves.easeOutBack,
                                      child: _SideDiscardSlot(
                                        label: 'SAĞA TAŞ AT',
                                        tile: _rightDiscard,
                                        okeyRef: _okeyRef,
                                        highlighted: hovering.isNotEmpty ||
                                            (_hasDrawnThisTurn &&
                                                _selectedIndex != null),
                                        onTap: _discardSelected,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: ZyraColors.background.withValues(alpha: 0.78),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: ZyraColors.primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            _statusText,
                            key: ValueKey(_statusText),
                            textAlign: TextAlign.center,
                            style: ZyraTypography.bodySmall.copyWith(
                              fontSize: 12,
                              color: ZyraColors.primaryBright,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Action bar above wooden rack
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: eval.totalPoints.toDouble()),
                            duration: const Duration(milliseconds: 450),
                            curve: Curves.easeOut,
                            builder: (context, value, _) => Text(
                              'Per Toplamı: ${value.round()} Puan',
                              style: ZyraTypography.dataMono.copyWith(
                                fontSize: 12,
                                color: eval.canOpen101
                                    ? ZyraColors.secondaryBright
                                    : ZyraColors.primaryBright,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Text(
                            '101 Şartı · ${eval.meldCount} Per',
                            style: ZyraTypography.labelSmall.copyWith(
                              fontSize: 10,
                              color: ZyraColors.textTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _RackToolBtn(
                      label: 'Seri Diz',
                      onTap: () => setState(() {
                        _rack = OkeyEngine.sortBySeries(_rack);
                        _selectedIndex = null;
                      }),
                    ),
                    const SizedBox(width: 6),
                    _RackToolBtn(
                      label: 'Renk Diz',
                      onTap: () => setState(() {
                        _rack = OkeyEngine.sortByNumber(_rack);
                        _selectedIndex = null;
                      }),
                    ),
                    const SizedBox(width: 6),
                    _RackToolBtn(
                      label: 'Eli Aç',
                      primary: true,
                      onTap: () {
                        if (_opponentsPlaying) return;
                        _finishHand(
                          userWon: true,
                          finishingTile: _okeyRef.label,
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Espresso wood 2-row rack (Istaka)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
                decoration: const BoxDecoration(
                  color: ZyraColors.surfaceElevated,
                  border: Border(
                    top: BorderSide(
                        color: ZyraColors.hairlineStrong, width: 1.5),
                  ),
                ),
                child: OkeyRack(
                  key: _rackKey,
                  tiles: _rack,
                  okeyRef: _okeyRef,
                  meldedIds: eval.meldedTileIds,
                  selectedIndex: _selectedIndex,
                  hiddenIds: _flying,
                  dealKey: _deal,
                  canDraw: _canDraw,
                  onTap: _onTileTap,
                  onReorder: (from, to) => setState(() {
                    _rack = OkeyEngine.moveTile(_rack, from, to);
                    _selectedIndex = null;
                  }),
                  onDraw: (source, to) => source is DeckDrag
                      ? _drawFromDeck(to)
                      : _takeLeftDiscard(to),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Makes a seat swell and glow while that opponent is moving.
class _Turn extends StatelessWidget {
  final bool active;
  final Widget child;

  const _Turn({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: active ? 1.12 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (active)
              BoxShadow(
                color: ZyraColors.primary.withValues(alpha: 0.45),
                blurRadius: 18,
              ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _OpponentPill extends StatelessWidget {
  final String initials;
  final String name;
  final String meta;

  const _OpponentPill({
    required this.initials,
    required this.name,
    required this.meta,
  });

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: ZyraColors.background.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: ZyraColors.hairlineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: ZyraColors.secondaryContainer,
              child: Text(
                initials,
                style: ZyraTypography.dataMono.copyWith(
                  fontSize: 9,
                  color: ZyraColors.secondaryBright,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(name,
                style: ZyraTypography.titleMedium.copyWith(fontSize: 12)),
            const SizedBox(width: 8),
            Text(
              meta,
              style: ZyraTypography.dataMono.copyWith(
                fontSize: 10,
                color: ZyraColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SideDiscardSlot extends StatelessWidget {
  final String label;
  final OkeyTile? tile;
  final OkeyTile okeyRef;
  final bool highlighted;
  final VoidCallback onTap;

  const _SideDiscardSlot({
    required this.label,
    required this.tile,
    required this.okeyRef,
    required this.highlighted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: ZyraTypography.dataMono.copyWith(
              fontSize: 8.5,
              color: highlighted ? ZyraColors.primary : ZyraColors.textTertiary,
            ),
          ),
          const SizedBox(height: 6),
          if (tile != null)
            OkeyTileChip(
              tile: tile!,
              okeyRef: okeyRef,
              selected: highlighted,
              small: true,
            )
          else
            Container(
              width: 44,
              height: 58,
              decoration: BoxDecoration(
                color: ZyraColors.background.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: highlighted
                      ? ZyraColors.primary
                      : ZyraColors.hairlineStrong,
                  width: highlighted ? 1.8 : 1,
                ),
              ),
              child: Icon(
                Icons.arrow_downward_rounded,
                size: 16,
                color:
                    highlighted ? ZyraColors.primary : ZyraColors.textTertiary,
              ),
            ),
        ],
      ),
    );
  }
}

class _RackToolBtn extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _RackToolBtn({
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: primary ? ZyraColors.primary : ZyraColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: primary ? ZyraColors.primary : ZyraColors.hairlineStrong,
          ),
        ),
        child: Text(
          label,
          style: ZyraTypography.labelSmall.copyWith(
            fontSize: 11,
            color: primary ? ZyraColors.onPrimary : ZyraColors.onBackground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
