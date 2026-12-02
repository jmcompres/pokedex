import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/trivia/domain/entities/trivia_candidate.dart';
import 'package:pokedex/features/trivia/domain/rules/trivia_scoring.dart';
import 'package:pokedex/features/trivia/presentation/controllers/trivia_controller.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_achievements_view.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_insufficient_data_view.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_ranking_view.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_result_view.dart';
import 'package:pokedex/features/trivia/presentation/widgets/trivia_silhouette_image.dart';

enum _TriviaSection { play, ranking, achievements }

class TriviaScreen extends ConsumerStatefulWidget {
  const TriviaScreen({super.key});

  @override
  ConsumerState<TriviaScreen> createState() => _TriviaScreenState();
}

class _TriviaScreenState extends ConsumerState<TriviaScreen> {
  _TriviaSection _section = _TriviaSection.play;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref.read(triviaControllerProvider.notifier).refreshPoolIfIdle(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(triviaControllerProvider);
    final isPlaying = state is TriviaPlaying;
    final activeSection = isPlaying ? _TriviaSection.play : _section;

    final Widget content = switch (activeSection) {
      _TriviaSection.ranking => const TriviaRankingView(),
      _TriviaSection.achievements => const TriviaAchievementsView(),
      _TriviaSection.play => switch (state) {
        TriviaLoading() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(
                l10n.triviaPreparing,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
        TriviaInsufficientData(
          :final availableCount,
          :final requiredCount,
          :final isOffline,
        ) =>
          TriviaInsufficientDataView(
            availableCount: availableCount,
            requiredCount: requiredCount,
            isOffline: isOffline,
            onGoToCatalog: () => context.go(AppRoutes.catalog),
            onRetry: () => ref.read(triviaControllerProvider.notifier).load(),
          ),
        TriviaReady(:final availableCount) => _TriviaReadyView(
          availableCount: availableCount,
          onStart: () =>
              ref.read(triviaControllerProvider.notifier).startGame(),
        ),
        TriviaPlaying() => _TriviaPlayingView(
          state: state,
          onSelectOption: (id) =>
              ref.read(triviaControllerProvider.notifier).selectOption(id),
        ),
        TriviaFinished(
          :final result,
          :final isSaving,
          :final saveError,
          :final newlyUnlockedAchievements,
        ) =>
          TriviaResultView(
            result: result,
            isSaving: isSaving,
            saveError: saveError,
            newlyUnlockedAchievements: newlyUnlockedAchievements,
            onPlayAgain: () =>
                ref.read(triviaControllerProvider.notifier).startGame(),
            onViewRanking: () =>
                setState(() => _section = _TriviaSection.ranking),
            onViewAchievements: () =>
                setState(() => _section = _TriviaSection.achievements),
          ),
      },
    };

    return PokedexScaffold(
      title: l10n.navTrivia,
      body: Column(
        children: [
          if (!isPlaying)
            _TriviaSectionBar(
              selected: activeSection,
              onChanged: (next) => setState(() => _section = next),
            ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _TriviaSectionBar extends StatelessWidget {
  const _TriviaSectionBar({required this.selected, required this.onChanged});

  final _TriviaSection selected;
  final ValueChanged<_TriviaSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.pokedexPalette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        border: Border(bottom: BorderSide(color: palette.cardBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SectionTabButton(
              key: const Key('trivia_tab_play'),
              icon: Icons.quiz_outlined,
              selectedIcon: Icons.quiz,
              label: l10n.triviaTabPlay,
              selected: selected == _TriviaSection.play,
              onTap: () => onChanged(_TriviaSection.play),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SectionTabButton(
              key: const Key('trivia_tab_ranking'),
              icon: Icons.leaderboard_outlined,
              selectedIcon: Icons.leaderboard,
              label: l10n.triviaTabRanking,
              selected: selected == _TriviaSection.ranking,
              onTap: () => onChanged(_TriviaSection.ranking),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SectionTabButton(
              key: const Key('trivia_tab_achievements'),
              icon: Icons.emoji_events_outlined,
              selectedIcon: Icons.emoji_events,
              label: l10n.triviaTabAchievements,
              selected: selected == _TriviaSection.achievements,
              onTap: () => onChanged(_TriviaSection.achievements),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTabButton extends StatelessWidget {
  const _SectionTabButton({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = selected ? colorScheme.primary : colorScheme.surfaceContainer;
    final fg = selected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(selected ? selectedIcon : icon, size: 16, color: fg),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TriviaReadyView extends StatelessWidget {
  const _TriviaReadyView({required this.availableCount, required this.onStart});

  final int availableCount;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.quiz_outlined,
                  size: 40,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.triviaReadyTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.triviaReadyAvailableCount(availableCount),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.cardBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _RuleLine(
                      icon: Icons.format_list_numbered,
                      text: l10n.triviaRuleQuestions(
                        TriviaRules.questionsPerGame,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RuleLine(
                      icon: Icons.timer_outlined,
                      text: l10n.triviaRuleSeconds(
                        TriviaRules.secondsPerQuestion,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _RuleLine(
                      icon: Icons.stars_outlined,
                      text: l10n.triviaRuleScoring(
                        TriviaRules.basePoints,
                        TriviaRules.bonusPerSecond,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const Key('trivia_start_button'),
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accentButton,
                  minimumSize: const Size(220, 48),
                ),
                icon: const Icon(Icons.play_arrow, size: 22),
                label: Text(l10n.triviaStartGame),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleLine extends StatelessWidget {
  const _RuleLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _TriviaPlayingView extends StatelessWidget {
  const _TriviaPlayingView({required this.state, required this.onSelectOption});

  final TriviaPlaying state;
  final ValueChanged<int> onSelectOption;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeName = Localizations.localeOf(context).toLanguageTag();
    final formattedScore = NumberFormat.decimalPattern(localeName)
        .format(state.score);
    final isUrgent = state.remainingSeconds <= 5;
    final timerColor = isUrgent
        ? (isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626))
        : colorScheme.primary;
    final timerBg = isUrgent
        ? (isDark ? const Color(0xFF3F1515) : const Color(0xFFFEE2E2))
        : colorScheme.primaryContainer;
    final timerProgress =
        (state.remainingSeconds / TriviaRules.secondsPerQuestion).clamp(
          0.0,
          1.0,
        );
    final targetName = _displayPokemonName(state.question.target.name);
    final silhouetteLabel = state.isRevealed
        ? l10n.triviaRevealedSemantics(targetName)
        : l10n.triviaSilhouetteSemantics;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Semantics(
              key: ValueKey('trivia_counter_${state.questionIndex}'),
              container: true,
              liveRegion: true,
              child: Text(
                l10n.triviaQuestionCounter(
                  state.questionIndex + 1,
                  state.totalQuestions,
                ),
                key: const Key('trivia_question_counter'),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            Text(
              l10n.triviaPointsValue(formattedScore),
              key: const Key('trivia_score_text'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: colorScheme.primary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: timerBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.timer_outlined, size: 15, color: timerColor),
                  const SizedBox(width: 4),
                  Text(
                    l10n.triviaSecondsShort(state.remainingSeconds),
                    key: const Key('trivia_timer_text'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: timerColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: timerProgress,
            minHeight: 6,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(timerColor),
          ),
        ),
      ],
    );

    final optionsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in state.question.options) ...[
          _OptionButton(
            option: option,
            isTarget: option.pokemonId == state.question.target.pokemonId,
            isSelected: option.pokemonId == state.selectedOptionId,
            isRevealed: state.isRevealed,
            onPressed: state.isRevealed
                ? null
                : () => onSelectOption(option.pokemonId),
          ),
          const SizedBox(height: 10),
        ],
        if (state.isRevealed) _RevealFeedback(state: state),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 18),
              if (isLandscape)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    TriviaSilhouetteImage(
                      imageUrl: state.question.target.imageUrl,
                      isRevealed: state.isRevealed,
                      semanticLabel: silhouetteLabel,
                      size: 160,
                    ),
                    const SizedBox(width: 20),
                    Expanded(child: optionsColumn),
                  ],
                )
              else ...[
                Center(
                  child: TriviaSilhouetteImage(
                    imageUrl: state.question.target.imageUrl,
                    isRevealed: state.isRevealed,
                    semanticLabel: silhouetteLabel,
                    size: 190,
                  ),
                ),
                const SizedBox(height: 20),
                optionsColumn,
              ],
            ],
          ),
        );
      },
    );
  }
}

class _RevealFeedback extends StatelessWidget {
  const _RevealFeedback({required this.state});

  final TriviaPlaying state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final name = _displayPokemonName(state.question.target.name);
    final selected = state.selectedOptionId;

    final (text, icon) = switch (selected) {
      null => (l10n.triviaFeedbackTimeout(name), Icons.timer_off_outlined),
      final id when id == state.question.target.pokemonId => (
        l10n.triviaFeedbackCorrect(name),
        Icons.check_circle,
      ),
      _ => (l10n.triviaFeedbackWrong(name), Icons.cancel),
    };

    return Semantics(
      key: const Key('trivia_feedback'),
      container: true,
      liveRegion: true,
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurface),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.option,
    required this.isTarget,
    required this.isSelected,
    required this.isRevealed,
    required this.onPressed,
  });

  final TriviaCandidate option;
  final bool isTarget;
  final bool isSelected;
  final bool isRevealed;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color background = palette.cardBackground;
    Color border = palette.cardBorder;
    Color foreground = colorScheme.onSurface;
    IconData? trailingIcon;

    if (isRevealed) {
      if (isTarget) {
        background = isDark ? const Color(0xFF0F2E1E) : const Color(0xFFDCFCE7);
        border = isDark ? const Color(0xFF22C55E) : const Color(0xFF16A34A);
        foreground = isDark ? const Color(0xFF86EFAC) : const Color(0xFF14532D);
        trailingIcon = Icons.check_circle;
      } else if (isSelected) {
        background = isDark ? const Color(0xFF3F1515) : const Color(0xFFFEE2E2);
        border = isDark ? const Color(0xFFEF4444) : const Color(0xFFDC2626);
        foreground = isDark ? const Color(0xFFFCA5A5) : const Color(0xFF7F1D1D);
        trailingIcon = Icons.cancel;
      }
    }

    return OutlinedButton(
      key: Key('trivia_option_${option.pokemonId}'),
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background,
        disabledForegroundColor: foreground,
        side: BorderSide(
          color: border,
          width: isRevealed && (isTarget || isSelected) ? 2 : 1,
        ),
        minimumSize: const Size(double.infinity, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _displayPokemonName(option.name),
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (trailingIcon != null)
            Icon(
              trailingIcon,
              size: 20,
              semanticLabel: isTarget
                  ? context.l10n.triviaOptionCorrectSemantics
                  : context.l10n.triviaOptionWrongSemantics,
            ),
        ],
      ),
    );
  }
}

String _displayPokemonName(String raw) {
  if (raw.isEmpty) return raw;
  return raw
      .split('-')
      .map(
        (part) => part.isEmpty
            ? part
            : '${part[0].toUpperCase()}${part.substring(1)}',
      )
      .join(' ');
}
