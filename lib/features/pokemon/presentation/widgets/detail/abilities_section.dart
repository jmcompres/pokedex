import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';

class AbilitiesSection extends StatelessWidget {
  const AbilitiesSection({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!detail.isDownloaded) {
      return Text(l10n?.detailPendingDownload ?? 'Pendiente de descarga');
    }
    if (detail.abilities.isEmpty) return const Text('—');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final ability in detail.abilities) _AbilityTile(ability: ability),
      ],
    );
  }
}

class _AbilityTile extends StatelessWidget {
  const _AbilityTile({required this.ability});

  final PokemonAbility ability;

  @override
  Widget build(BuildContext context) {
    final nombre = localizedName(
      context,
      fallbackEn: ability.name,
      spanish: ability.nameEs,
    );
    final efecto = localizedEffect(
      context,
      spanish: ability.effectEs,
      english: ability.effectEn,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (ability.isHidden) ...[
                const SizedBox(width: 8),
                const _HiddenBadge(),
              ],
            ],
          ),
          if (efecto != null) ...[
            const SizedBox(height: 4),
            Text(
              summarize(efecto),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HiddenBadge extends StatelessWidget {
  const _HiddenBadge();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        AppLocalizations.of(context)?.detailAbilityHidden ?? 'Oculta',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
