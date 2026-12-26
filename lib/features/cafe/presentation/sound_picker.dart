import 'package:flutter/material.dart';
import '../../../core/data/services/audio_service.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../l10n/generated/app_localizations.dart';

/// Every ambient sound the app knows; only bundled files are offered.
List<({String file, String icon, String label})> soundChoices(
  AppLocalizations l10n,
) =>
    [
      (file: 'rain.mp3', icon: '🌧️', label: l10n.rain),
      (file: 'brown_noise.mp3', icon: '🎧', label: l10n.brownNoise),
      (file: 'fireplace.mp3', icon: '🔥', label: l10n.fireplace),
      (file: 'coffee_shop.mp3', icon: '☕', label: l10n.coffeeShop),
      (file: 'lofi_beats.mp3', icon: '🎵', label: l10n.lofiBeats),
    ];

Future<void> showSoundSelector(BuildContext context) async {
  final bundled = await AudioService.bundledSounds();
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final current = AudioService.currentSound;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: ZyraColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: ZyraColors.hairlineStrong)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.selectAmbientSound, style: ZyraTypography.titleLarge),
              const SizedBox(height: 14),
              for (final sound in soundChoices(l10n))
                if (bundled.contains(sound.file))
                  _SoundOption(
                    icon: sound.icon,
                    label: sound.label,
                    isSelected: current == sound.file,
                    onTap: () async {
                      final navigator = Navigator.of(sheetContext);
                      await AudioService.playAmbient(sound.file);
                      navigator.pop();
                      if (AudioService.currentSound != sound.file) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(l10n.somethingWentWrong)),
                        );
                      }
                    },
                  ),
              const SizedBox(height: 10),
              if (current != null)
                TextButton(
                  onPressed: () {
                    AudioService.stopAmbient();
                    Navigator.pop(sheetContext);
                  },
                  child: Text(l10n.turnOffSound),
                ),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(
                  l10n.close,
                  style: ZyraTypography.labelLarge.copyWith(
                    color: ZyraColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SoundOption extends StatelessWidget {
  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SoundOption({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(icon, style: const TextStyle(fontSize: 22)),
      title: Text(
        label,
        style: ZyraTypography.titleMedium.copyWith(
          color: isSelected ? ZyraColors.primary : ZyraColors.onSurface,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check_circle_rounded, color: ZyraColors.primary)
          : null,
      onTap: onTap,
    );
  }
}
