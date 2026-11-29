import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/evolution_tree.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';

EvolutionSpecies _s(int id, String name) =>
    EvolutionSpecies(id: id, name: name);

EvolutionStep _paso(
  int from,
  int to,
  String trigger, {
  String? item,
  int? minLevel,
}) => EvolutionStep(
  fromSpeciesId: from,
  toSpeciesId: to,
  trigger: trigger,
  item: item,
  minLevel: minLevel,
);

void main() {
  test('Eevee: una raíz con 8 ramas, cada una con su trigger', () {
    final chain = [
      _s(133, 'eevee'),
      _s(134, 'vaporeon'),
      _s(135, 'jolteon'),
      _s(136, 'flareon'),
      _s(196, 'espeon'),
      _s(197, 'umbreon'),
      _s(470, 'leafeon'),
      _s(471, 'glaceon'),
      _s(700, 'sylveon'),
    ];
    final steps = [
      _paso(133, 134, 'use-item', item: 'water-stone'),
      _paso(133, 135, 'use-item', item: 'thunder-stone'),
      _paso(133, 136, 'use-item', item: 'fire-stone'),
      _paso(133, 196, 'level-up'),
      _paso(133, 197, 'level-up'),
      _paso(133, 470, 'use-item', item: 'leaf-stone'),
      _paso(133, 471, 'use-item', item: 'ice-stone'),
      _paso(133, 700, 'level-up'),
    ];

    final tree = buildEvolutionTree(chain, steps)!;

    expect(tree.species.name, 'eevee');
    expect(tree.steps, isEmpty);
    expect(tree.children, hasLength(8));
    expect(tree.children.every((c) => c.children.isEmpty), isTrue);
    expect(tree.children.every((c) => c.steps.isNotEmpty), isTrue);
    expect(
      tree.children.firstWhere((c) => c.species.id == 135).steps.single.item,
      'thunder-stone',
    );
  });

  test(
    'Pichu → Pikachu → Raichu: una línea, y dos formas de llegar a Raichu',
    () {
      final chain = [_s(25, 'pikachu'), _s(26, 'raichu'), _s(172, 'pichu')];
      final steps = [
        _paso(172, 25, 'level-up'),
        _paso(25, 26, 'use-item', item: 'thunder-stone'),
        _paso(25, 26, 'level-up', minLevel: 36),
      ];

      final tree = buildEvolutionTree(chain, steps)!;

      expect(tree.species.name, 'pichu');
      final pikachu = tree.children.single;
      expect(pikachu.species.name, 'pikachu');
      final raichu = pikachu.children.single;
      expect(raichu.species.name, 'raichu');
      expect(raichu.steps, hasLength(2));
      expect(raichu.children, isEmpty);
    },
  );

  test('sin evoluciones: un solo nodo, sin hijos', () {
    final tree = buildEvolutionTree([_s(128, 'tauros')], const [])!;

    expect(tree.species.name, 'tauros');
    expect(tree.children, isEmpty);
  });

  test('sin cadena: null', () {
    expect(buildEvolutionTree(const [], const []), isNull);
  });

  test('datos con un ciclo no cuelgan la app', () {
    final chain = [_s(1, 'a'), _s(2, 'b')];
    final steps = [_paso(1, 2, 'level-up'), _paso(2, 1, 'level-up')];

    final tree = buildEvolutionTree(chain, steps)!;

    expect(tree.species.id, 1);
    expect(tree.children.single.species.id, 2);
    expect(tree.children.single.children, isEmpty);
  });
}
