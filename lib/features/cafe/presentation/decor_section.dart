import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/data/services/sfx_service.dart';
import '../../../core/data/state/user_notifier.dart';
import '../../../core/ui/widgets/glass_card.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../l10n/l10n_extension.dart';
import '../domain/decor.dart';

/// Ids of the decor the player paid for.
final decorProvider =
    AsyncNotifierProvider<DecorNotifier, Set<String>>(DecorNotifier.new);

class DecorNotifier extends AsyncNotifier<Set<String>> {
  static const _key = 'owned_decor';
  static const _storage = FlutterSecureStorage();
  bool _buying = false;

  @override
  Future<Set<String>> build() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return {};
      return (jsonDecode(raw) as List).whereType<String>().toSet();
    } catch (_) {
      return {};
    }
  }

  /// False when the points are not enough or the item is already owned.
  Future<bool> buy(DecorEntry entry) async {
    if (_buying) return false;
    _buying = true;
    try {
      final owned = await future;
      if (ownsDecor(entry, owned)) return false;
      if (ref.read(userProvider).totalPoints < entry.cost) return false;
      final next = {...owned, entry.id};
      // Saved before charging: a failed write must not cost points.
      await _storage.write(key: _key, value: jsonEncode(next.toList()));
      await ref.read(userProvider.notifier).deductPoints(entry.cost);
      state = AsyncData(next);
      return true;
    } catch (_) {
      return false;
    } finally {
      _buying = false;
    }
  }
}

class DecorSection extends ConsumerWidget {
  const DecorSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final owned = ref.watch(decorProvider).value ?? const <String>{};
    final isTr = l10n.localeName == 'tr';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.cafeDecor, style: ZyraTypography.titleLarge),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 600 ? 4 : 2;
              final width =
                  (constraints.maxWidth - 12 * (columns - 1)) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final entry in decorCatalog)
                    SizedBox(
                      width: width,
                      child: _DecorCard(
                        entry: entry,
                        name: isTr ? entry.nameTr : entry.nameEn,
                        owned: ownsDecor(entry, owned),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DecorCard extends ConsumerWidget {
  final DecorEntry entry;
  final String name;
  final bool owned;

  const _DecorCard({
    required this.entry,
    required this.name,
    required this.owned,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Opacity(
            opacity: owned ? 1 : 0.55,
            child: Text(entry.icon, style: const TextStyle(fontSize: 40)),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ZyraTypography.titleMedium.copyWith(fontSize: 13),
          ),
          const SizedBox(height: 8),
          if (owned)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                '✓ ${l10n.decorOwned}',
                style: ZyraTypography.bodySmall,
              ),
            )
          else
            FilledButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final bought =
                    await ref.read(decorProvider.notifier).buy(entry);
                if (bought) SfxService.play(Sfx.purchase);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      bought ? l10n.purchaseSuccess : l10n.decorNotEnough,
                    ),
                  ),
                );
              },
              child: Text(l10n.decorPrice(entry.cost)),
            ),
        ],
      ),
    );
  }
}
