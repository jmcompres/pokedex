import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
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

  String _methodLabel(AppLocalizations? l10n, MoveMethodFilter m) {
    return switch (m) {
      MoveMethodFilter.levelUp => l10n?.detailMovesMethodLevelUp ?? m.label,
      MoveMethodFilter.machine => l10n?.detailMovesMethodMachine ?? m.label,
      MoveMethodFilter.egg => l10n?.detailMovesMethodEgg ?? m.label,
      MoveMethodFilter.tutor => l10n?.detailMovesMethodTutor ?? m.label,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                label: Text(_methodLabel(l10n, m)),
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
                count == 1
                    ? (l10n?.detailMovesCountSingle ?? '1 movimiento')
                    : (l10n?.detailMovesCountPlural(count) ??
                          '$count movimientos'),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            SegmentedButton(
              segments: [
                ButtonSegment(
                  value: MoveSort.level,
                  label: Text(l10n?.detailMovesSortLevel ?? 'Nivel'),
                ),
                ButtonSegment(
                  value: MoveSort.name,
                  label: Text(l10n?.detailMovesSortName ?? 'Nombre'),
                ),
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
    final l10n = AppLocalizations.of(context);
    final clase = switch (move.damageClass) {
      'physical' => l10n?.detailMoveClassPhysical ?? 'Físico',
      'special' => l10n?.detailMoveClassSpecial ?? 'Especial',
      'status' => l10n?.detailMoveClassStatus ?? 'Estado',
      _ => null,
    };

    final nombre = localizedName(
      context,
      fallbackEn: move.name,
      spanish: move.nameEs,
    );
    final powerValue = '${move.power ?? '—'}';
    final accuracyValue = move.accuracy == null ? '—' : '${move.accuracy}%';
    final detalles = [
      ?clase,
      l10n?.detailMovePower(powerValue) ?? 'Poder $powerValue',
      l10n?.detailMoveAccuracy(accuracyValue) ?? 'Precisión $accuracyValue',
      'PP ${move.pp ?? '—'}',
    ].join(' · ');
    final nivel = move.level == 0
        ? (l10n?.detailMoveInitialLevel ?? 'Inicial')
        : (l10n?.detailMoveLevel(move.level) ?? 'Nv. ${move.level}');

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
