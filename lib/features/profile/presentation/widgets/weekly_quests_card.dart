import 'package:flutter_svg/flutter_svg.dart';
import 'package:habit_tracker/core/components/neu_surface.dart';
import 'package:habit_tracker/core/components/neumorphic_progress_bar.dart';
import 'package:habit_tracker/core/components/soft_card.dart';
import 'package:habit_tracker/core/theme/app_radius.dart';
import 'package:habit_tracker/generated/l10n.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/weekly_quest_entity.dart';
import 'profile_ui_helpers.dart';

class WeeklyQuestsCard extends StatelessWidget {
  final List<WeeklyQuestEntity> quests;

  const WeeklyQuestsCard({super.key, required this.quests});

  @override
  Widget build(BuildContext context) {
    if (quests.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = S.of(context);
    const Color accentColor = Color(0xFF06B6D4);
    final int doneCount = quests.where((q) => q.isCompleted).length;

    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgSectionHeader(
            svgPath: ProfileUiHelpers.lightningSvg,
            accentColor: accentColor,
            title: l10n.weeklyQuestsTitle,
            trailing: NeuChip(
              label: l10n.weeklyQuestsProgress(doneCount, quests.length),
              color: doneCount == quests.length
                  ? const Color(0xFF10B981)
                  : accentColor,
            ),
          ),
          Column(
            children: quests.map((quest) {
              final meta = ProfileUiHelpers.questMeta(context, quest.id);
              final Color itemColor = quest.isCompleted
                  ? const Color(0xFF10B981)
                  : accentColor;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NeuSurface(
                  depth: quest.isCompleted ? NeuDepth.raised : NeuDepth.inset,
                  highlighted: quest.isCompleted,
                  accentColor: itemColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  borderRadius: AppRadius.wellRadius,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width:  40,
                            height: 40,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: itemColor.withValues(alpha: 0.14),
                            ),
                            child: SvgPicture.asset(quest.svgPath),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  meta.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                  ),
                                ),
                                Text(
                                  meta.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (quest.isCompleted)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFF10B981),
                              size: 20,
                            )
                          else
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${quest.currentValue}/${quest.targetValue}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: itemColor,
                                  ),
                                ),
                                if (quest.rewardXp > 0)
                                  Text(
                                    l10n.questRewardXpLabel(quest.rewardXp),
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFF59E0B),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      NeumorphicProgressBar(
                        value: quest.progress,
                        height: 6,
                        accentColor: itemColor,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 4),
          NeuSurface(
            depth: NeuDepth.inset,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: AppRadius.wellRadius,
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/svg/frames/frame_routine_clockwork.svg',
                  width: 24,
                  height: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.weeklyQuestsAllRewardHint,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: doneCount == quests.length
                          ? const Color(0xFF10B981)
                          : colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
