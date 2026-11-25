import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/animated_setting_tile.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/features/setting/presentation/providers/setting_providers.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_api_key_dialog.dart';
import 'package:habit_tracker/features/setting/presentation/widget/ai_model_selection_dialog.dart';
import 'package:habit_tracker/generated/l10n.dart';

class AiSection extends ConsumerWidget {
  final AnimationController animationController;

  const AiSection({super.key, required this.animationController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aiState = ref.watch(aiSettingsNotifierProvider);
    final isCustom = aiState.isCustom;
    final keyStatus = aiState.apiKeyStatus;

    final s = S.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseSurface = theme.cardColor;

    final Color statusColor;
    final String statusSvgPath;
    final String badgeText;
    final String subtitleText;

    switch (keyStatus) {
      case ApiKeyStatus.valid:
        statusColor = theme.primaryColor;
        statusSvgPath = 'assets/svg/habitstats/stat_check.svg';
        badgeText = s.apiKeyValid;
        subtitleText = isCustom
            ? '${s.customApiKeyActive} (${aiState.maskedKey}) • ${s.apiKeyValid}'
            : '${s.defaultApiKeyActive} • ${s.apiKeyValid}';
        break;
      case ApiKeyStatus.invalid:
        statusColor = theme.colorScheme.error;
        statusSvgPath = 'assets/svg/habitstats/stat_error.svg';
        badgeText = s.apiKeyNotWorking;
        subtitleText = isCustom
            ? '${s.customApiKeyActive} (${aiState.maskedKey}) • ${s.apiKeyNotWorking}'
            : s.apiKeyRequired;
        break;
      case ApiKeyStatus.validating:
        statusColor = theme.colorScheme.secondary;
        statusSvgPath = 'assets/svg/setting/setting_sync.svg';
        badgeText = s.apiKeyChecking;
        subtitleText = s.apiKeyChecking;
        break;
      case ApiKeyStatus.unknown:
        statusColor = theme.colorScheme.onSurfaceVariant;
        statusSvgPath = isCustom
            ? 'assets/svg/habitstats/stat_check.svg'
            : 'assets/svg/setting/setting_tune.svg';
        badgeText = isCustom ? s.customApiKeyActive : s.tapToEdit;
        subtitleText = isCustom
            ? '${s.customApiKeyActive} (${aiState.maskedKey})'
            : s.defaultApiKeyActive;
        break;
    }

    return Column(
      children: [
        AnimatedSettingTile(
          animationController: animationController,
          index: 7,
          svgPath: 'assets/svg/habitstats/stat_ai_sparkle.svg',
          title: s.aiApiKeyTitle,
          subtitle: subtitleText,
          trailing: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                statusColor.withValues(alpha: isDark ? 0.18 : 0.10),
                baseSurface,
              ),
              borderRadius: AppRadius.badgeRadius,
              boxShadow: AppShadows.dotIndicator(isDark: isDark),
              border: Border.all(
                color: statusColor.withValues(alpha: isDark ? 0.35 : 0.25),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (keyStatus == ApiKeyStatus.validating)
                  SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: statusColor,
                    ),
                  )
                else
                  SvgPicture.asset(
                    statusSvgPath,
                    width: 14,
                    height: 14,
                    colorFilter: ColorFilter.mode(statusColor, BlendMode.srcIn),
                  ),
                const SizedBox(width: 5),
                Text(
                  badgeText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          onTap: () => AiApiKeyDialog.show(context),
        ),
        AnimatedSettingTile(
          animationController: animationController,
          index: 8,
          svgPath: 'assets/svg/setting/setting_brain.svg',
          title: s.aiModelTitle,
          subtitle: aiState.selectedModel,
          trailing: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                theme.primaryColor.withValues(alpha: isDark ? 0.18 : 0.10),
                baseSurface,
              ),
              borderRadius: AppRadius.badgeRadius,
              boxShadow: AppShadows.dotIndicator(isDark: isDark),
              border: Border.all(
                color: theme.primaryColor.withValues(
                  alpha: isDark ? 0.35 : 0.25,
                ),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/svg/setting/setting_tune.svg',
                  width: 14,
                  height: 14,
                  colorFilter: ColorFilter.mode(
                    theme.primaryColor,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  _formatModelBadge(aiState.selectedModel),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
          onTap: () => AiModelSelectionDialog.show(context),
        ),
      ],
    );
  }

  String _formatModelBadge(String modelId) {
    switch (modelId) {
      case 'gemini-4-hydrogen':
        return '4 Hydrogen';
      case 'gemini-3.5-flash-lite':
        return '3.5 Flash Lite';
      case 'gemini-3.5-flash':
        return '3.5 Flash';
      case 'gemini-3.8-flash':
        return '3.8 Flash';
      case 'gemini-3.7-flash':
        return '3.7 Flash';
      case 'gemini-3.6-flash':
        return '3.6 Flash';
      case 'gemini-flash-lite-latest':
        return 'Flash Lite';
      case 'gemini-flash-latest':
        return 'Flash Latest';
      default:
        if (modelId.startsWith('gemini-')) {
          return modelId.replaceFirst('gemini-', '');
        }
        return modelId.isEmpty ? 'Default' : modelId;
    }
  }
}

Widget buildAiSection(AnimationController animationController) {
  return AiSection(animationController: animationController);
}
