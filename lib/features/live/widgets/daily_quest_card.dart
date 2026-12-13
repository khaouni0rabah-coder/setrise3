import 'package:flutter/material.dart';
import '../../../core/theme/aurora.dart';
import '../models/daily_quest_model.dart';

class DailyQuestCard extends StatelessWidget {
  final DailyQuestModel quest;
  const DailyQuestCard({super.key, required this.quest});

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.ofContext(context);
    final completed = quest.isCompleted;
    final rawProgress = quest.target > 0 ? quest.progress / quest.target : 0.0;
    final progress = rawProgress.clamp(0.0, 1.0).toDouble();
    final rewardColor = quest.coinReward > 0 ? colors.warning : colors.brandViolet;
    final rewardLabel = quest.xpReward > 0
        ? '+${quest.xpReward} XP'
        : '+${quest.coinReward} 🪙';

    return AnimatedContainer(
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : AuroraMotion.standard,
      curve: AuroraMotion.standardCurve,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: completed
            ? colors.success.withOpacity(0.08)
            : colors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: completed ? colors.success.withOpacity(0.55) : colors.divider,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  quest.description,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: progress),
                    duration: MediaQuery.of(context).disableAnimations
                        ? Duration.zero
                        : AuroraMotion.standard,
                    curve: AuroraMotion.standardCurve,
                    builder: (context, value, _) => LinearProgressIndicator(
                      value: value,
                      minHeight: 6,
                      color: completed ? colors.success : colors.secondary,
                      backgroundColor: colors.divider.withOpacity(0.55),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            rewardLabel,
            style: TextStyle(
              color: rewardColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
