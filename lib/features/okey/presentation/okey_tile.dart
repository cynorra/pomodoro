import 'package:flutter/material.dart';
import '../../../core/ui/zyra_theme.dart';
import '../domain/okey_engine.dart';

class OkeyTileChip extends StatelessWidget {
  final OkeyTile tile;
  final OkeyTile okeyRef;
  final bool selected;
  final bool inMeld;
  final bool small;

  const OkeyTileChip({
    super.key,
    required this.tile,
    required this.okeyRef,
    this.selected = false,
    this.inMeld = false,
    this.small = false,
  });

  Color get _inkColor => switch (tile.color) {
        TileColor.red => const Color(0xFFB72B2B),
        TileColor.blue => const Color(0xFF1E5AA8),
        TileColor.black => const Color(0xFF1A1614),
        TileColor.yellow => const Color(0xFFC27A14),
      };

  @override
  Widget build(BuildContext context) {
    final isOkey = tile.matchesOkey(okeyRef);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      transform: Matrix4.translationValues(0, selected ? -6 : 0, 0),
      width: small ? 42 : 38,
      height: small ? 56 : 52,
      decoration: BoxDecoration(
        color: ZyraColors.tileIvory,
        boxShadow: [
          BoxShadow(
            color: inMeld
                ? ZyraColors.secondary.withValues(alpha: 0.55)
                : Colors.black.withValues(alpha: 0.35),
            blurRadius: inMeld ? 9 : 3,
            offset: Offset(0, inMeld ? 0 : 2),
          ),
        ],
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: selected
              ? ZyraColors.primary
              : (inMeld ? ZyraColors.secondary : const Color(0xFFD6CBB9)),
          width: selected ? 2.2 : (inMeld ? 1.5 : 1),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            tile.isFalseJoker ? '★' : '${tile.number}',
            style: ZyraTypography.dataMono.copyWith(
              fontSize: small ? 16 : 15,
              fontWeight: FontWeight.w700,
              color: _inkColor,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: isOkey ? ZyraColors.primary : _inkColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

/// A face-down tile: the deck and the opponents' moves.
class OkeyTileBack extends StatelessWidget {
  const OkeyTileBack({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 54,
      decoration: BoxDecoration(
        color: ZyraColors.surfaceElevated,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: ZyraColors.primary, width: 1.4),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: const Icon(Icons.local_cafe, size: 16, color: ZyraColors.primary),
    );
  }
}
