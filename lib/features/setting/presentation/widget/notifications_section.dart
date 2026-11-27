import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/core/components/animated_setting_tile.dart';
import 'package:habit_tracker/core/components/neumorphic_switch.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/features/setting/presentation/dialogs/notification_dialogs.dart';
import 'package:habit_tracker/features/setting/presentation/providers/setting_providers.dart';
import 'package:habit_tracker/generated/l10n.dart';

class NotificationsSection extends ConsumerWidget {
  final AnimationController animationController;

  const NotificationsSection({super.key, required this.animationController});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationState = ref.watch(notificationNotifierProvider);
    final isEnabled = notificationState.isNotificationEnabled;
    final isStreakEnabled = notificationState.isStreakNotificationEnabled;
    final time = notificationState.notificationTime;

    final s = S.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final baseSurface = theme.cardColor;
    final primaryColor = theme.primaryColor;

    final subtitleText = s.setDailyReminder;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSettingTile(
          animationController: animationController,
          index: 8,
          svgPath: isEnabled
              ? 'assets/svg/setting/setting_bell_active.svg'
              : 'assets/svg/setting/setting_bell.svg',
          title: s.dailyReminder,
          subtitle: subtitleText,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isEnabled && time != null) ...[
                GestureDetector(
                  onTap: () => NotificationDialogs.showReminderTimePicker(
                    context,
                    ref,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Color.alphaBlend(
                        primaryColor.withValues(alpha: isDark ? 0.14 : 0.08),
                        baseSurface,
                      ),
                      borderRadius: AppRadius.badgeRadius,
                      border: Border.all(
                        color: primaryColor.withValues(
                          alpha: isDark ? 0.25 : 0.18,
                        ),
                        width: 0.9,
                      ),
                      boxShadow: AppShadows.badge(isDark: isDark),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          'assets/svg/setting/setting_alarm.svg',
                          width: 14,
                          height: 14,
                          colorFilter: ColorFilter.mode(
                            primaryColor,
                            BlendMode.srcIn,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          time.format(context),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              NeumorphicSwitch(
                value: isEnabled,
                onChanged: (value) => NotificationDialogs.handleToggle(
                  context,
                  ref,
                  value,
                ),
              ),
            ],
          ),
          onTap: () => NotificationDialogs.showReminderTimePicker(
            context,
            ref,
          ),
        ),
        if (isEnabled)
          AnimatedSettingTile(
            animationController: animationController,
            index: 9,
            svgPath: 'assets/svg/badges/streak_flame.svg',
            preserveSvgColors: true,
            title: s.streakSaverTitle,
            subtitle: s.streakSaverSubtitle,
            trailing: NeumorphicSwitch(
              value: isStreakEnabled,
              onChanged: (value) => ref
                  .read(notificationNotifierProvider.notifier)
                  .toggleStreakNotification(value),
            ),
            onTap: () => ref
                .read(notificationNotifierProvider.notifier)
                .toggleStreakNotification(!isStreakEnabled),
          ),
      ],
    );
  }
}
