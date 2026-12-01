import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/trivia/domain/entities/achievement.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/l10n/achievement_l10n.dart';

const _navy = Color(0xFF1F2B42);
const _buttonBlue = Color(0xFF344E7D);

class TriviaAchievementsView extends ConsumerWidget {
  const TriviaAchievementsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final unlockedAsync = ref.watch(unlockedAchievementsProvider);

    return unlockedAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.triviaAchievementsError,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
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
                    l10n.triviaAchievementsSummary(unlockedCount, total),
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
    final l10n = context.l10n;
    final localeName = Localizations.localeOf(context).toLanguageTag();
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
                        achievement.titleFor(l10n),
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
                        isUnlocked
                            ? l10n.triviaAchievementUnlockedBadge
                            : l10n.triviaAchievementLockedBadge,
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
                      ? achievement.descriptionFor(l10n)
                      : l10n.triviaAchievementRequirementLabel(
                          achievement.requirementFor(l10n),
                        ),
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
                    l10n.triviaAchievementUnlockedOn(
                      DateFormat.yMd(localeName).format(unlockedAt!),
                    ),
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
}
