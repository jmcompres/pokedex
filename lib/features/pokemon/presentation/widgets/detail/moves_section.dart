import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/moves_filter.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/type_chip.dart';

class MovesHeader extends StatelessWidget {
  const MovesHeader({
    super.key,
    required this.versionGroups,
    required this.selectedVersionGroup,
    required this.onVersionGroupChanged,
    required this.method,
    required this.onMethodChanged,
    required this.sort,
    required this.onSortChanged,
    required this.count,
  });

  final List<VersionGroup> versionGroups;
  final int selectedVersionGroup;
  final ValueChanged<int> onVersionGroupChanged;
  final MoveMethodFilter method;
  final ValueChanged<MoveMethodFilter> onMethodChanged;
  final MoveSort sort;
  final ValueChanged<MoveSort> onSortChanged;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButton<int>(
          value: selectedVersionGroup,
          isExpanded: true,
          items: [
            for (final vg in versionGroups)
              DropdownMenuItem(value: vg.id, child: Text(displayName(vg.name))),
          ],
          onChanged: (id) {
            if (id != null) onVersionGroupChanged(id);
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final m in MoveMethodFilter.values)
              ChoiceChip(
                label: Text(m.label),
                selected: m == method,
                onSelected: (_) => onMethodChanged(m),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                '$count ${count == 1 ? 'movimiento' : 'movimientos'}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SegmentedButton(
              segments: const [
                ButtonSegment(value: MoveSort.level, label: Text('Nivel')),
                ButtonSegment(value: MoveSort.name, label: Text('Nombre')),
              ],
              selected: {sort},
              onSelectionChanged: (s) => onSortChanged(s.first),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class MoveTile extends StatelessWidget {
  const MoveTile({
    super.key,
    required this.move,
    required this.type,
    required this.showLevel,
  });

  static const height = 64.0;

  final PokemonMove move;
  final PokemonType? type;
  final bool showLevel;

  @override
  Widget build(BuildContext context) {
    final clase = switch (move.damageClass) {
      'physical' => 'Físico',
      'special' => 'Especial',
      'status' => 'Estado',
      _ => null,
    };

    final nombre = localizedName(
      context,
      fallbackEn: move.name,
      spanish: move.nameEs,
    );
    final detalles = [
      ?clase,
      'Poder ${move.power ?? '—'}',
      'Precisión ${move.accuracy == null ? '—' : '${move.accuracy}%'}',
      'PP ${move.pp ?? '—'}',
    ].join(' · ');
    final nivel = move.level == 0 ? 'Inicial' : 'Nv. ${move.level}';

    return Semantics(
      label: [if (showLevel) nivel, nombre, detalles].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            if (showLevel)
              SizedBox(
                width: 64,
                child: Text(
                  nivel,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    detalles,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (type != null) TypeChip(type: type!),
          ],
        ),
      ),
    );
  }
}
