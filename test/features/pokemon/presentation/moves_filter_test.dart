import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/moves_filter.dart';

PokemonMove _m(
  int id,
  String nameEs, {
  required int vg,
  required String method,
  int level = 0,
}) => PokemonMove(
  id: id,
  name: 'move-$id',
  nameEs: nameEs,
  versionGroupId: vg,
  learnMethod: method,
  level: level,
);

final _moves = [
  _m(85, 'Rayo', vg: 20, method: 'level-up', level: 36),
  _m(84, 'Impactrueno', vg: 20, method: 'level-up', level: 1),
  _m(98, 'Ataque Rápido', vg: 20, method: 'level-up', level: 1),
  _m(85, 'Rayo', vg: 20, method: 'machine'),
  _m(85, 'Rayo', vg: 1, method: 'machine'),
  _m(344, 'Placaje Eléctrico', vg: 20, method: 'egg'),
];

void main() {
  group('filterMoves', () {
    test('solo el juego y el método elegidos', () {
      final r = filterMoves(
        _moves,
        versionGroupId: 20,
        method: MoveMethodFilter.machine,
        sort: MoveSort.level,
      );

      expect(r.map((m) => m.nameEs), ['Rayo']);
    });

    test('por nivel: menor a mayor, y empates por nombre', () {
      final r = filterMoves(
        _moves,
        versionGroupId: 20,
        method: MoveMethodFilter.levelUp,
        sort: MoveSort.level,
      );

      expect(r.map((m) => m.nameEs), ['Ataque Rápido', 'Impactrueno', 'Rayo']);
    });

    test('por nombre', () {
      final r = filterMoves(
        _moves,
        versionGroupId: 20,
        method: MoveMethodFilter.levelUp,
        sort: MoveSort.name,
      );

      expect(r.map((m) => m.nameEs), ['Ataque Rápido', 'Impactrueno', 'Rayo']);
    });

    test('un método sin movimientos da una lista vacía', () {
      final r = filterMoves(
        _moves,
        versionGroupId: 20,
        method: MoveMethodFilter.tutor,
        sort: MoveSort.level,
      );

      expect(r, isEmpty);
    });
  });

  group('defaultVersionGroup', () {
    const juegos = [
      VersionGroup(id: 1, name: 'red-blue'),
      VersionGroup(id: 20, name: 'sword-shield'),
    ];

    test('usa el preferido si el Pokémon aparece en él', () {
      expect(defaultVersionGroup(juegos, preferred: 1), 1);
    });

    test('si el preferido no está, usa el más reciente', () {
      expect(defaultVersionGroup(juegos, preferred: 99), 20);
      expect(defaultVersionGroup(juegos), 20);
    });

    test('sin juegos, null', () {
      expect(defaultVersionGroup(const []), isNull);
    });
  });
}
