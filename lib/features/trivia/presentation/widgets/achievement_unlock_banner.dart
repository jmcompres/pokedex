import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/presentation/l10n/achievement_l10n.dart';

class AchievementUnlockBanner extends StatelessWidget {
  const AchievementUnlockBanner({super.key, required this.achievements});

  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    if (achievements.isEmpty) return const SizedBox.shrink();

    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF2E220D) : const Color(0xFFFFFBEB);
    final borderColor = isDark
        ? const Color(0xFFD97706)
        : const Color(0xFFF59E0B);
    final iconColor = isDark
        ? const Color(0xFFFBBF24)
        : const Color(0xFFB45309);
    final titleColor = isDark
        ? const Color(0xFFFDE68A)
        : const Color(0xFF92400E);
    final itemTitleColor = isDark
        ? const Color(0xFFFEF3C7)
        : const Color(0xFF78350F);
    final itemDescColor = isDark
        ? const Color(0xFFFCD34D)
        : const Color(0xFF92400E);
    final heading = achievements.length == 1
        ? l10n.triviaAchievementUnlockedSingle
        : l10n.triviaAchievementUnlockedMultiple(achievements.length);

    return TweenAnimationBuilder<double>(
      key: const Key('achievement_unlock_banner'),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: motionDuration(context, const Duration(milliseconds: 500)),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        final clampedOpacity = value.clamp(0.0, 1.0);
        return Opacity(
          opacity: clampedOpacity,
          child: Transform.translate(
            offset: Offset(0, (1 - clampedOpacity) * -14),
            child: Transform.scale(scale: 0.92 + (0.08 * value), child: child),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.workspace_premium, size: 20, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  heading,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < achievements.length; i++) ...[
              if (i > 0) const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: borderColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievements[i].titleFor(l10n),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: itemTitleColor,
                          ),
                        ),
                        Text(
                          achievements[i].descriptionFor(l10n),
                          style: TextStyle(fontSize: 12, color: itemDescColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
