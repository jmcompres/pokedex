import 'package:material_ui/material_ui.dart';

const _buttonBlue = Color(0xFF344E7D);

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
    final progress = requiredCount > 0
        ? (availableCount / requiredCount).clamp(0.0, 1.0)
        : 0.0;

    final message = isOffline
        ? 'Estás sin conexión y solo hay $availableCount de $requiredCount '
              'Pokémon con imagen guardada en caché. Conéctate a Internet y '
              'explora el catálogo para guardar más imágenes antes de jugar offline.'
        : 'Se necesitan al menos $requiredCount Pokémon con imagen disponible '
              'en caché para iniciar la trivia (actualmente hay $availableCount). '
              'Abre el catálogo para sincronizar más Pokémon o vuelve a intentarlo.';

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
                decoration: const BoxDecoration(
                  color: Color(0xFFE7EDF6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.collections_outlined,
                  size: 36,
                  color: Color(0xFF51647F),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Datos insuficientes para la trivia',
                key: Key('trivia_insufficient_title'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2B42),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: Color(0xFF475569),
                ),
              ),
              const SizedBox(height: 18),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: const AlwaysStoppedAnimation<Color>(_buttonBlue),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$availableCount / $requiredCount Pokémon disponibles en caché',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF51647F),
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
                      backgroundColor: _buttonBlue,
                      minimumSize: const Size(48, 46),
                    ),
                    icon: const Icon(Icons.catching_pokemon, size: 18),
                    label: const Text('Ir al catálogo'),
                  ),
                  OutlinedButton.icon(
                    key: const Key('trivia_retry_button'),
                    onPressed: onRetry,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 46),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Reintentar'),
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
