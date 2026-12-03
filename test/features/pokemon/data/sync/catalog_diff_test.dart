import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_diff.dart';

final _bulbasaur = PokemonRow(
  id: 1,
  speciesId: 1,
  name: 'bulbasaur',
  isDefault: true,
  height: 7,
  weight: 69,
  hp: 45,
  attack: 49,
  defense: 49,
  specialAttack: 65,
  specialDefense: 65,
  speed: 45,
  baseStatTotal: 318,
  updatedAt: DateTime(2026),
);
const _species = SpeciesRow(
  id: 1,
  name: 'bulbasaur',
  generationId: 1,
  evolutionChainId: 1,
);
const _grass = TypeRow(id: 12, name: 'grass');
const _poison = TypeRow(id: 4, name: 'poison');
const _fire = TypeRow(id: 10, name: 'fire');
const _typeNames = {12: 'grass', 4: 'poison', 10: 'fire'};

// Lo que "manda PokeAPI": el Bulbasaur correcto.
CatalogPage _remote() => CatalogPage(
  species: [_species.toCompanion(false)],
  pokemon: [_bulbasaur.toCompanion(false)],
  pokemonTypes: const [
    PokemonTypesTableCompanion(
      pokemonId: Value(1),
      typeId: Value(12),
      slot: Value(1),
    ),
    PokemonTypesTableCompanion(
      pokemonId: Value(1),
      typeId: Value(4),
      slot: Value(2),
    ),
  ],
  forms: const [],
  formTypes: const [],
);

List<String> _diff(List<PokemonWithTypes> local) => describeCatalogDiffs(
  local: local,
  remote: _remote(),
  typeNames: _typeNames,
);

void main() {
  group('describeCatalogDiffs (PS-12)', () {
    test(
      'si los datos locales son iguales a los remotos, no describe nada',
      () {
        expect(
          _diff([
            PokemonWithTypes(_bulbasaur, _species, [_grass, _poison]),
          ]),
          isEmpty,
        );
      },
    );

    test('detecta un nombre alterado', () {
      final alterado = _bulbasaur.copyWith(name: 'alterado');
      expect(
        _diff([
          PokemonWithTypes(alterado, _species, [_grass, _poison]),
        ]),
        ['[Verificación] bulbasaur (#1): name <<alterado>> -> <<bulbasaur>>'],
      );
    });

    test('detecta un tipo alterado y lo muestra por nombre', () {
      expect(
        _diff([
          PokemonWithTypes(_bulbasaur, _species, [_fire, _poison]),
        ]),
        [
          '[Verificación] bulbasaur (#1): tipos <<fire, poison>> -> <<grass, poison>>',
        ],
      );
    });

    test('detecta el nombre de la especie alterado', () {
      final especie = _species.copyWith(name: 'x');
      expect(
        _diff([
          PokemonWithTypes(_bulbasaur, especie, [_grass, _poison]),
        ]),
        ['[Verificación] bulbasaur (#1): species.name <<x>> -> <<bulbasaur>>'],
      );
    });

    test('un Pokémon que no existe localmente no se reporta como alterado', () {
      expect(_diff([]), isEmpty);
    });
  });
}
