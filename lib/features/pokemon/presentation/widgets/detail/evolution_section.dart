import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/pokemon/domain/entities/evolution_tree.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';

class EvolutionSection extends StatelessWidget {
  const EvolutionSection({super.key, required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!detail.isDownloaded && !detail.hasEvolutions) {
      return Text(l10n?.detailPendingDownload ?? 'Pendiente de descarga');
    }
    final tree = detail.evolutionTree;
    if (tree == null || !detail.hasEvolutions) {
      return Text(l10n?.detailNoEvolutions ?? 'No evoluciona');
    }
    return _Branch(
      node: tree,
      currentSpeciesId: detail.pokemon.speciesId,
      depth: 0,
    );
  }
}

//recursivo
class _Branch extends StatelessWidget {
  const _Branch({
    required this.node,
    required this.currentSpeciesId,
    required this.depth,
  });

  final EvolutionNode node;
  final int currentSpeciesId;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final methodColor = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: EdgeInsets.only(left: depth == 0 ? 0 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (node.steps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.subdirectory_arrow_right,
                        size: 15,
                        color: methodColor,
                      ),
                    ),
                    const TextSpan(text: ' '),
                    TextSpan(text: evolutionMethodText(node.steps)),
                  ],
                ),
                style: TextStyle(fontSize: 13, color: methodColor),
              ),
            ),
          _SpeciesTile(
            species: node.species,
            isCurrent: node.species.id == currentSpeciesId,
          ),
          for (final child in node.children)
            _Branch(
              node: child,
              currentSpeciesId: currentSpeciesId,
              depth: depth + 1,
            ),
        ],
      ),
    );
  }
}

class _SpeciesTile extends StatelessWidget {
  const _SpeciesTile({required this.species, required this.isCurrent});

  final EvolutionSpecies species;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = '#${species.id.toString().padLeft(4, '0')}';
    final name = displayName(species.name);

    return Semantics(
      button: !isCurrent,
      label: isCurrent
          ? (l10n?.detailEvolutionCurrentSemantics(name) ??
                '$name, el Pokémon actual')
          : (l10n?.detailEvolutionOpenSemantics(name) ?? 'Abrir $name'),
      excludeSemantics: true,
      child: InkWell(
        onTap: isCurrent ? null : () => _openDetail(context, species.id),
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, int speciesId) {
    final enFavoritos = GoRouterState.of(context).matchedLocation
        .startsWith(AppRoutes.favorites);
    final ruta = enFavoritos
        ? AppRoutes.favoriteDetail(speciesId)
        : AppRoutes.catalogDetail(speciesId);
    context.push(ruta);
  }
}

String evolutionMethodText(List<EvolutionStep> steps) {
  final textos = <String>{for (final s in steps) _metodo(s)};
  return textos.join(', ');
}

String _metodo(EvolutionStep s) {
  final hora = switch (s.timeOfDay) {
    'day' => ' (de día)',
    'night' => ' (de noche)',
    _ => '',
  };
  final texto = switch (s.trigger) {
    'level-up' when s.minLevel != null => 'Nivel ${s.minLevel}',
    'level-up' when s.minHappiness != null => 'Amistad ${s.minHappiness}',
    'level-up' => 'Subir de nivel',
    'use-item' when s.item != null => displayName(s.item!),
    'trade' when s.item != null => 'Intercambio con ${displayName(s.item!)}',
    'trade' => 'Intercambio',
    _ => displayName(s.trigger),
  };
  return '$texto$hora';
}
