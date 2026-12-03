import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/l10n/achievement_l10n.dart';

class TriviaAchievementsView extends ConsumerWidget {
  const TriviaAchievementsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final unlockedAsync = ref.watch(unlockedAchievementsProvider);

    return unlockedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.triviaAchievementsError,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.mutedText),
          ),
        ),
      ),
      data: (unlockedMap) {
        final total = Achievement.values.length;
        final unlockedCount = unlockedMap.length;
        final progress = total > 0
            ? (unlockedCount / total).clamp(0.0, 1.0)
            : 0.0;

        return ListView(
          key: const Key('trivia_achievements_list'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.cardBackground,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: palette.cardBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.triviaAchievementsSummary(unlockedCount, total),
                    key: const Key('trivia_achievements_summary'),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final achievement in Achievement.values) ...[
              _AchievementCard(
                achievement: achievement,
                unlockedAt: unlockedMap[achievement],
              ),
              const SizedBox(height: 10),
            ],
          ],
        );
      },
    );
  }
}

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({required this.achievement, required this.unlockedAt});

  final Achievement achievement;
  final DateTime? unlockedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final isUnlocked = unlockedAt != null;

    return Container(
      key: Key('achievement_card_${achievement.key}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnlocked
            ? palette.cardBackground
            : colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUnlocked ? const Color(0xFFF59E0B) : palette.cardBorder,
          width: isUnlocked ? 1.5 : 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isUnlocked
                  ? (isDark ? const Color(0xFF453314) : const Color(0xFFFEF3C7))
                  : colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnlocked ? Icons.emoji_events : Icons.lock_outline,
              size: 22,
              color: isUnlocked
                  ? (isDark ? const Color(0xFFFBBF24) : const Color(0xFFB45309))
                  : palette.mutedText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        achievement.titleFor(l10n),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? colorScheme.onSurface
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isUnlocked
                            ? (isDark
                                  ? const Color(0xFF0F2E1E)
                                  : const Color(0xFFDCFCE7))
                            : colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isUnlocked
                            ? l10n.triviaAchievementUnlockedBadge
                            : l10n.triviaAchievementLockedBadge,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? (isDark
                                    ? const Color(0xFF86EFAC)
                                    : const Color(0xFF166534))
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlocked
                      ? achievement.descriptionFor(l10n)
                      : l10n.triviaAchievementRequirementLabel(
                          achievement.requirementFor(l10n),
                        ),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isUnlocked
                        ? colorScheme.onSurfaceVariant
                        : palette.mutedText,
                  ),
                ),
                if (unlockedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.triviaAchievementUnlockedOn(
                      DateFormat.yMd(localeName).format(unlockedAt!),
                    ),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFF92400E),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
