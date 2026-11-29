import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';

const normal = PokemonType(id: 1, name: 'normal');
const fighting = PokemonType(id: 2, name: 'fighting');
const flying = PokemonType(id: 3, name: 'flying');
const poison = PokemonType(id: 4, name: 'poison');
const ground = PokemonType(id: 5, name: 'ground');
const rock = PokemonType(id: 6, name: 'rock');
const bug = PokemonType(id: 7, name: 'bug');
const ghost = PokemonType(id: 8, name: 'ghost');
const steel = PokemonType(id: 9, name: 'steel');
const fire = PokemonType(id: 10, name: 'fire');
const water = PokemonType(id: 11, name: 'water');
const grass = PokemonType(id: 12, name: 'grass');
const electric = PokemonType(id: 13, name: 'electric');
const psychic = PokemonType(id: 14, name: 'psychic');
const ice = PokemonType(id: 15, name: 'ice');
const dragon = PokemonType(id: 16, name: 'dragon');
const dark = PokemonType(id: 17, name: 'dark');
const fairy = PokemonType(id: 18, name: 'fairy');

const allTypes = [
  normal,
  fighting,
  flying,
  poison,
  ground,
  rock,
  bug,
  ghost,
  steel,
  fire,
  water,
  grass,
  electric,
  psychic,
  ice,
  dragon,
  dark,
  fairy,
];

final chart = TypeChart(
  types: allTypes,
  factors: {
    (fire.id, grass.id): 200,
    (ice.id, grass.id): 200,
    (poison.id, grass.id): 200,
    (flying.id, grass.id): 200,
    (bug.id, grass.id): 200,
    (water.id, grass.id): 50,
    (electric.id, grass.id): 50,
    (grass.id, grass.id): 50,
    (ground.id, grass.id): 50,
    (ground.id, poison.id): 200,
    (psychic.id, poison.id): 200,
    (fighting.id, poison.id): 50,
    (poison.id, poison.id): 50,
    (bug.id, poison.id): 50,
    (grass.id, poison.id): 50,
    (fairy.id, poison.id): 50,
    (normal.id, ghost.id): 0,
    (fighting.id, ghost.id): 0,
    (ghost.id, ghost.id): 200,
    (dark.id, ghost.id): 200,
    (poison.id, ghost.id): 50,
    (bug.id, ghost.id): 50,
  },
);

void main() {
  const calculate = CalculateTypeMatchups();

  test('Bulbasaur (Planta/Veneno): ×2 Fuego, Hielo, Volador y Psíquico; ×0.25 Planta', () {
    final m = calculate(defenderTypes: [grass, poison], chart: chart);

    expect(m.at(2), unorderedEquals([fire, ice, flying, psychic]));
    expect(m.at(0.25), [grass]);
    expect(m.at(4), isEmpty);
    expect(m.at(0), isEmpty);
    expect(m.byMultiplier.values.expand((t) => t), isNot(contains(ground)));
  });

  test('Gengar (Fantasma/Veneno): ×0 Normal y Lucha', () {
    final m = calculate(defenderTypes: [ghost, poison], chart: chart);

    expect(m.at(0), unorderedEquals([normal, fighting]));
    expect(m.at(2), unorderedEquals([ground, psychic, ghost, dark]));
    expect(m.at(0.25), unorderedEquals([poison, bug]));
  });

  test('un solo tipo: no hay ×4 ni ×0.25', () {
    final m = calculate(defenderTypes: [grass], chart: chart);

    expect(m.at(2), unorderedEquals([fire, ice, poison, flying, bug]));
    expect(m.at(0.5), unorderedEquals([water, electric, grass, ground]));
    expect(m.at(4), isEmpty);
    expect(m.at(0.25), isEmpty);
  });
}
