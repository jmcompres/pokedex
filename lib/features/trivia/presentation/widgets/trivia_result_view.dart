import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/presentation/widgets/achievement_unlock_banner.dart';

class TriviaResultView extends StatelessWidget {
  const TriviaResultView({
    super.key,
    required this.result,
    required this.isSaving,
    this.saveError,
    this.newlyUnlockedAchievements = const [],
    required this.onPlayAgain,
    this.onViewRanking,
    this.onViewAchievements,
  });

  final TriviaGameResult result;
  final bool isSaving;
  final String? saveError;
  final List<Achievement> newlyUnlockedAchievements;
  final VoidCallback onPlayAgain;
  final VoidCallback? onViewRanking;
  final VoidCallback? onViewAchievements;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final formattedScore = NumberFormat.decimalPattern(localeName)
        .format(result.score);
    final accuracyPercent = result.totalQuestions > 0
        ? ((result.correctAnswers / result.totalQuestions) * 100).round()
        : 0;
    final successColor = isDark
        ? const Color(0xFF86EFAC)
        : const Color(0xFF15803D);
    final errorColor = isDark
        ? const Color(0xFFFCA5A5)
        : const Color(0xFFB91C1C);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (newlyUnlockedAchievements.isNotEmpty) ...[
                AchievementUnlockBanner(
                  achievements: newlyUnlockedAchievements,
                ),
                const SizedBox(height: 18),
              ],
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  size: 40,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                container: true,
                liveRegion: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.triviaResultTitle,
                      key: const Key('trivia_result_title'),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.triviaResultAccuracy(accuracyPercent),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: l10n.triviaResultScoreLabel,
                      value: formattedScore,
                      valueKey: const Key('trivia_result_score'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: l10n.triviaResultCorrectLabel,
                      value:
                          '${result.correctAnswers}/${result.totalQuestions}',
                      valueKey: const Key('trivia_result_correct'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: l10n.triviaResultTimeLabel,
                      value: _formatElapsed(l10n, result.totalElapsedSeconds),
                      valueKey: const Key('trivia_result_time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isSaving)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l10n.triviaResultSaving,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: palette.mutedText,
                        ),
                      ),
                    ),
                  ],
                )
              else if (saveError != null)
                Text(
                  l10n.triviaResultSaveError,
                  style: TextStyle(fontSize: 12.5, color: errorColor),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: successColor,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        l10n.triviaResultSaved,
                        key: const Key('trivia_result_saved_label'),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: successColor,
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('trivia_play_again_button'),
                onPressed: onPlayAgain,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accentButton,
                  minimumSize: const Size(200, 48),
                ),
                icon: const Icon(Icons.replay, size: 19),
                label: Text(l10n.triviaPlayAgain),
              ),
              if (onViewRanking != null || onViewAchievements != null) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (onViewRanking != null)
                      OutlinedButton.icon(
                        key: const Key('trivia_result_ranking_button'),
                        onPressed: onViewRanking,
                        icon: const Icon(Icons.leaderboard_outlined, size: 18),
                        label: Text(l10n.triviaViewRanking),
                      ),
                    if (onViewAchievements != null)
                      OutlinedButton.icon(
                        key: const Key('trivia_result_achievements_button'),
                        onPressed: onViewAchievements,
                        icon: const Icon(Icons.emoji_events_outlined, size: 18),
                        label: Text(l10n.triviaViewAchievements),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatElapsed(AppLocalizations l10n, int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) return l10n.triviaElapsedSeconds(seconds);
    return l10n.triviaElapsedMinutesSeconds(
      minutes,
      seconds.toString().padLeft(2, '0'),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, this.valueKey});

  final String label;
  final String value;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            key: valueKey,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: palette.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
