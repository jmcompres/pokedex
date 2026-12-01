import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';

class TriviaInsufficientDataView extends StatelessWidget {
  const TriviaInsufficientDataView({
    super.key,
    required this.availableCount,
    required this.requiredCount,
    required this.isOffline,
    required this.onGoToCatalog,
    required this.onRetry,
  });

  final int availableCount;
  final int requiredCount;
  final bool isOffline;
  final VoidCallback onGoToCatalog;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final progress = requiredCount > 0
        ? (availableCount / requiredCount).clamp(0.0, 1.0)
        : 0.0;

    final message = isOffline
        ? l10n.triviaInsufficientOfflineMessage(availableCount, requiredCount)
        : l10n.triviaInsufficientOnlineMessage(availableCount, requiredCount);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.collections_outlined,
                  size: 36,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.triviaInsufficientTitle,
                key: const Key('trivia_insufficient_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 8),
              Text(
                l10n.triviaInsufficientProgress(availableCount, requiredCount),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    key: const Key('trivia_go_to_catalog_button'),
                    onPressed: onGoToCatalog,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accentButton,
                      minimumSize: const Size(48, 46),
                    ),
                    icon: const Icon(Icons.catching_pokemon, size: 18),
                    label: Text(l10n.triviaGoToCatalog),
                  ),
                  OutlinedButton.icon(
                    key: const Key('trivia_retry_button'),
                    onPressed: onRetry,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 46),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: Text(l10n.triviaRetry),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
