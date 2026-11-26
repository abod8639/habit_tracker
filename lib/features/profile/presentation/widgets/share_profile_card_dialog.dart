import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_button.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/core/theme/app_shadows.dart';
import 'package:habit_tracker/core/theme/theme_utils.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/user_profile_entity.dart';
import 'profile_ui_helpers.dart';

class ShareProfileCardDialog extends StatelessWidget {
  final UserProfileEntity profile;

  const ShareProfileCardDialog({super.key, required this.profile});

  static Future<void> show(BuildContext context, UserProfileEntity profile) {
    return showDialog<void>(
      context: context,
      builder: (_) => ShareProfileCardDialog(profile: profile),
    );
  }

  void _copySummary(BuildContext context) {
    final l10n = S.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      profile.equippedTitleId,
    );
    final code = (!profile.isGuest && profile.friendCode != null)
        ? profile.friendCode!
        : '';

    final codeLineAr = code.isNotEmpty ? '\n🤝 كود الصديق للمنافسة: $code' : '';
    final codeLineEn = code.isNotEmpty
        ? '\n🤝 Add me with Friend Code: $code'
        : '';

    final text = isAr
        ? '''🏆 ${profile.displayName} — ${titleMeta.title}
🎖️ ${leagueMeta.title} • ${l10n.profileLevelLabel(profile.level)}
⚡ ${profile.weeklyXp} XP أسبوعياً | ${profile.totalXp} XP إجمالي
🔥 السلسلة الحالية: ${profile.currentStreak} يوم (الأفضل: ${profile.bestStreak})$codeLineAr'''
        : '''🏆 ${profile.displayName} — ${titleMeta.title}
🎖️ ${leagueMeta.title} • ${l10n.profileLevelLabel(profile.level)}
⚡ ${profile.weeklyXp} Weekly XP | ${profile.totalXp} Total XP
🔥 Streak: ${profile.currentStreak}d (Best: ${profile.bestStreak}d)$codeLineEn''';

    Clipboard.setData(ClipboardData(text: text));
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.profileShareCopied),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = S.of(context);
    final leagueMeta = ProfileUiHelpers.leagueMeta(context, profile.league);
    final titleMeta = ProfileUiHelpers.titleMeta(
      context,
      profile.equippedTitleId,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 370),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: AppRadius.dialogRadius,
          gradient: ThemeUtils.softGradient(
            baseColor: theme.cardColor,
            isDark: isDark,
          ),
          border: Border.all(
            color: leagueMeta.color.withValues(alpha: isDark ? 0.50 : 0.35),
            width: 1.4,
          ),
          boxShadow: AppShadows.softCard(isDark: isDark),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(Icons.share_rounded, color: colorScheme.primary, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.profileShareCardTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              RepaintBoundary(
                child: NeuSurface(
                  depth: NeuDepth.inset,
                  padding: const EdgeInsets.all(16),
                  borderRadius: AppRadius.cardRadius,
                  child: Column(
                    children: [
                      FramedProfileAvatar(
                        displayName: profile.displayName,
                        photoUrl: profile.photoUrl,
                        level: profile.level,
                        equippedFrameId: profile.equippedFrameId,
                        league: profile.league,
                        size: 74,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        profile.displayName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          SvgNeuPill(
                            label: titleMeta.title,
                            svgPath: titleMeta.svgPath,
                            color: titleMeta.color,
                          ),
                          SvgNeuPill(
                            label: leagueMeta.title,
                            svgPath: leagueMeta.svgPath,
                            color: leagueMeta.color,
                          ),
                        ],
                      ),
                      if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          '"${profile.bio!}"',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _ShareStatColumn(
                              label: l10n.profileLevelLabel(profile.level),
                              value: '${profile.totalXp} XP',
                            ),
                          ),
                          Expanded(
                            child: _ShareStatColumn(
                              label: l10n.profileWeeklyXp,
                              value: '${profile.weeklyXp}',
                            ),
                          ),
                          Expanded(
                            child: _ShareStatColumn(
                              label: l10n.profileCurrentStreak,
                              value: l10n.streakDayShort(profile.currentStreak),
                            ),
                          ),
                        ],
                      ),
                      if (profile.pinnedBadgeIds.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: profile.pinnedBadgeIds.map((id) {
                            final meta = ProfileUiHelpers.badgeMeta(
                              context,
                              id,
                            );
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                              ),
                              child: SvgPicture.asset(
                                meta.svgPath,
                                width: 26,
                                height: 26,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (!profile.isGuest && profile.friendCode != null) ...[
                        const SizedBox(height: 10),
                        NeuChip(
                          label: l10n.profileFriendCodeLabel(
                            profile.friendCode!,
                          ),
                          icon: Icons.qr_code_2_rounded,
                          color: colorScheme.primary,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.close,
                      isPrimary: false,
                      height: 44,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: NeumorphicButton(
                      text: l10n.profileShareCopySummary,
                      icon: Icons.copy_rounded,
                      height: 44,
                      onPressed: () => _copySummary(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShareStatColumn extends StatelessWidget {
  final String label;
  final String value;

  const _ShareStatColumn({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
