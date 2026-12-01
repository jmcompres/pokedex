import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_game_result.dart';
import 'package:pokedex/features/trivia/presentation/widgets/achievement_unlock_banner.dart';

const _buttonBlue = Color(0xFF344E7D);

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
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final formattedScore = NumberFormat.decimalPattern(localeName)
        .format(result.score);
    final accuracyPercent = result.totalQuestions > 0
        ? ((result.correctAnswers / result.totalQuestions) * 100).round()
        : 0;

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
                decoration: const BoxDecoration(
                  color: Color(0xFFE7EFFA),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_outlined,
                  size: 40,
                  color: _buttonBlue,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.triviaResultTitle,
                key: const Key('trivia_result_title'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2B42),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.triviaResultAccuracy(accuracyPercent),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF51647F),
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
                    Text(
                      l10n.triviaResultSaving,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                )
              else if (saveError != null)
                Text(
                  l10n.triviaResultSaveError,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFB91C1C),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: Color(0xFF15803D),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.triviaResultSaved,
                      key: const Key('trivia_result_saved_label'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('trivia_play_again_button'),
                onPressed: onPlayAgain,
                style: FilledButton.styleFrom(
                  backgroundColor: _buttonBlue,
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
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(
            value,
            key: valueKey,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1F2B42),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
