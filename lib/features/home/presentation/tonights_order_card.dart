import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/services/audio_service.dart';
import '../../../core/ui/widgets/glass_card.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../l10n/l10n_extension.dart';
import '../../cafe/domain/cafe_rules.dart';
import '../../cafe/presentation/boost_notifier.dart';
import '../../cafe/presentation/sound_picker.dart';

/// The ambient sound and the brew for this sitting, with a volume slider.
class TonightsOrderCard extends ConsumerStatefulWidget {
  const TonightsOrderCard({super.key});

  @override
  ConsumerState<TonightsOrderCard> createState() => _TonightsOrderCardState();
}

class _TonightsOrderCardState extends ConsumerState<TonightsOrderCard> {
  @override
  void initState() {
    super.initState();
    AudioService.loadVolume().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final boost = ref.watch(activeBoostProvider);
    final brew = boost == null ? null : catalogEntry(boost.itemId);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.tonightsOrder,
            style: ZyraTypography.titleLarge.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<String?>(
            valueListenable: AudioService.playing,
            builder: (context, playing, _) {
              final sound = soundChoices(l10n)
                  .where((s) => s.file == playing)
                  .firstOrNull;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => showSoundSelector(context),
                      child: _OrderLine(
                        label: l10n.ambientSoundLabel,
                        value: sound?.label ?? l10n.soundOff,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _OrderLine(
                      label: l10n.brewChoice,
                      value: brew == null
                          ? l10n.noBrew
                          : l10n.localeName == 'tr'
                              ? brew.nameTr
                              : brew.nameEn,
                    ),
                  ),
                ],
              );
            },
          ),
          Row(
            children: [
              const Icon(
                Icons.volume_up_rounded,
                size: 18,
                color: ZyraColors.textSecondary,
              ),
              Expanded(
                child: Slider(
                  value: AudioService.volume,
                  label: l10n.volume,
                  semanticFormatterCallback: (v) =>
                      '${l10n.volume} ${(v * 100).round()}%',
                  onChanged: (v) {
                    AudioService.setVolume(v);
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrderLine extends StatelessWidget {
  final String label;
  final String value;

  const _OrderLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: ZyraTypography.sectionLabel.copyWith(fontSize: 10),
        ),
        const SizedBox(height: 4),
        Text(value, style: ZyraTypography.titleMedium.copyWith(fontSize: 14)),
      ],
    );
  }
}
