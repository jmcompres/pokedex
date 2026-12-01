import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_ranking_entry.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';

const _navy = Color(0xFF1F2B42);
const _buttonBlue = Color(0xFF344E7D);

class TriviaRankingView extends ConsumerWidget {
  const TriviaRankingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final rankingAsync = ref.watch(triviaRankingProvider);

    return rankingAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.triviaRankingError,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF64748B)),
          ),
        ),
      ),
      data: (entries) {
        if (entries.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.leaderboard_outlined,
                    size: 48,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.triviaRankingEmptyTitle,
                    key: const Key('trivia_ranking_empty'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: _navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.triviaRankingEmptyMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.separated(
          key: const Key('trivia_ranking_list'),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          itemCount: entries.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  l10n.triviaRankingHeader,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
              );
            }
            final position = index;
            final entry = entries[index - 1];
            return _RankingTile(position: position, entry: entry);
          },
        );
      },
    );
  }
}

class _RankingTile extends StatelessWidget {
  const _RankingTile({required this.position, required this.entry});

  final int position;
  final TriviaRankingEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final formattedScore = NumberFormat.decimalPattern(localeName)
        .format(entry.score);
    final formattedDate = DateFormat.yMd(localeName)
        .add_Hm()
        .format(entry.playedAt);

    final badgeColors = switch (position) {
      1 => (bg: const Color(0xFFFEF3C7), fg: const Color(0xFFB45309)),
      2 => (bg: const Color(0xFFE2E8F0), fg: const Color(0xFF475569)),
      3 => (bg: const Color(0xFFFFEDD5), fg: const Color(0xFFC2410C)),
      _ => (bg: const Color(0xFFE7EFFA), fg: _buttonBlue),
    };

    return Container(
      key: Key('trivia_ranking_item_$position'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeColors.bg,
              shape: BoxShape.circle,
            ),
            child: Text(
              '#$position',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: badgeColors.fg,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.triviaRankingCorrectCount(
                    entry.correctAnswers,
                    entry.totalQuestions,
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _navy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          Text(
            l10n.triviaPointsValue(formattedScore),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _buttonBlue,
            ),
          ),
        ],
      ),
    );
  }
}
