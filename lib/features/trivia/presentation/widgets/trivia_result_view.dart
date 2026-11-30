import 'package:material_ui/material_ui.dart';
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
              const Text(
                '¡Partida finalizada!',
                key: Key('trivia_result_title'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2B42),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Precisión del $accuracyPercent %',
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
                      label: 'Puntuación',
                      value: '${result.score}',
                      valueKey: const Key('trivia_result_score'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Aciertos',
                      value:
                          '${result.correctAnswers}/${result.totalQuestions}',
                      valueKey: const Key('trivia_result_correct'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatCard(
                      label: 'Tiempo',
                      value: _formatElapsed(result.totalElapsedSeconds),
                      valueKey: const Key('trivia_result_time'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isSaving)
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Guardando resultado...',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                )
              else if (saveError != null)
                const Text(
                  'No se pudo guardar el resultado en la base local.',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFFB91C1C)),
                )
              else
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: Color(0xFF15803D),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Resultado guardado localmente',
                      key: Key('trivia_result_saved_label'),
                      style: TextStyle(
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
                label: const Text('Jugar de nuevo'),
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
                        label: const Text('Ver ranking'),
                      ),
                    if (onViewAchievements != null)
                      OutlinedButton.icon(
                        key: const Key('trivia_result_achievements_button'),
                        onPressed: onViewAchievements,
                        icon: const Icon(Icons.emoji_events_outlined, size: 18),
                        label: const Text('Ver logros'),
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

  String _formatElapsed(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) return '${seconds}s';
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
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
