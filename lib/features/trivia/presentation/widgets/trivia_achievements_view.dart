import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';

const _navy = Color(0xFF1F2B42);
const _buttonBlue = Color(0xFF344E7D);

class TriviaAchievementsView extends ConsumerWidget {
  const TriviaAchievementsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlockedAsync = ref.watch(unlockedAchievementsProvider);

    return unlockedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No se pudieron cargar los logros locales.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF64748B)),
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
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$unlockedCount de $total logros desbloqueados',
                    key: const Key('trivia_achievements_summary'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: const Color(0xFFE2E8F0),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        _buttonBlue,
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
    final isUnlocked = unlockedAt != null;

    return Container(
      key: Key('achievement_card_${achievement.key}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isUnlocked ? Colors.white : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUnlocked ? const Color(0xFFF59E0B) : const Color(0xFFCBD5E1),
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
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFFE2E8F0),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUnlocked ? Icons.emoji_events : Icons.lock_outline,
              size: 22,
              color: isUnlocked
                  ? const Color(0xFFB45309)
                  : const Color(0xFF64748B),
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
                        achievement.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked ? _navy : const Color(0xFF475569),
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
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isUnlocked ? 'Desbloqueado' : 'Bloqueado',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked
                              ? const Color(0xFF166534)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlocked
                      ? achievement.description
                      : 'Requisito: ${achievement.requirement}',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isUnlocked
                        ? const Color(0xFF475569)
                        : const Color(0xFF64748B),
                  ),
                ),
                if (unlockedAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Obtenido el ${_formatDate(unlockedAt!)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF92400E),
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

  String _formatDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd/$mm/${date.year}';
  }
}
