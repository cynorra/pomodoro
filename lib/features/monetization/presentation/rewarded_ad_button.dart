import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/zyra_theme.dart';
import '../../../core/data/services/ad_service.dart';
import '../../../core/data/services/remote_config_service.dart';
import '../../../core/data/state/user_notifier.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../l10n/l10n_extension.dart';

class RewardedAdButton extends ConsumerWidget {
  const RewardedAdButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!AdService.hasRewardedAdUnit || !RemoteConfigService.enableRewardedAds) {
      return const SizedBox.shrink();
    }
    return ValueListenableBuilder<bool>(
      valueListenable: AdService.rewardedReady,
      builder: (context, isReady, _) => _buildButton(context, ref, isReady),
    );
  }

  Widget _buildButton(BuildContext context, WidgetRef ref, bool isReady) {
    final l10n = AppLocalizations.of(context);

    return Semantics(
      button: true,
      label: l10n.watchAdForPoints,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          // Tappable while loading too: the tap retries and says why.
          onTap: () => _watchAd(context, ref),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  ZyraColors.primary.withValues(alpha: isReady ? 0.2 : 0.1),
                  ZyraColors.secondary.withValues(alpha: isReady ? 0.2 : 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color:
                    ZyraColors.primary.withValues(alpha: isReady ? 0.5 : 0.2),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ZyraColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.play_circle_fill_rounded,
                    color: ZyraColors.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.watchAdForPoints,
                        style: ZyraTypography.titleMedium.copyWith(
                          color: ZyraColors.onSurface,
                        ),
                      ),
                      Text(
                        context.l10n.rewardedAdHint,
                        style: ZyraTypography.labelSmall.copyWith(
                          color: ZyraColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isReady ? Icons.arrow_forward : Icons.hourglass_empty,
                  color:
                      ZyraColors.primary.withValues(alpha: isReady ? 1 : 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _watchAd(BuildContext context, WidgetRef ref) async {
    final user = ref.read(userProvider.notifier);
    final result = await AdService.showRewardedAd();
    if (result == RewardedAdResult.rewarded) await user.addPoints(50);

    if (!context.mounted) return;

    switch (result) {
      case RewardedAdResult.rewarded:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.adRewardEarned),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
      case RewardedAdResult.notRewarded:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.adNotCompleted),
            backgroundColor: Colors.orange,
          ),
        );
        break;
      case RewardedAdResult.notReady:
      case RewardedAdResult.error:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.adUnavailable),
            backgroundColor: Colors.red,
          ),
        );
        break;
    }
  }
}
