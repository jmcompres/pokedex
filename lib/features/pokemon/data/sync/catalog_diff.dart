import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/catalog_local_models.dart';

//esto compara las filas locales con las que llegan de pokeapi y solo describe lo que cambió
//la restauración la hace el upsert del PokemonDao con el CatalogPage recibido, que sobrescribe todas las columnas que tiene pase lo que pase
List<String> describeCatalogDiffs({
  required List<PokemonWithTypes> local,
  required CatalogPage remote,
  required Map<int, String> typeNames,
}) {
  final localById = {for (final p in local) p.pokemon.id: p};
  final remoteSpecies = {for (final s in remote.species) s.id.value: s};
  final remoteTypes = <int, List<PokemonTypesTableCompanion>>{};
  for (final t in remote.pokemonTypes) {
    remoteTypes.putIfAbsent(t.pokemonId.value, () => []).add(t);
  }

  final lines = <String>[];
  for (final r in remote.pokemon) {
    final l = localById[r.id.value];
    if (l == null) continue; //pokemon nuevo por lo que no hay nada alterado

    final changes = <String>[];

    void compare<T>(String field, T before, Value<T> after) {
      if (before != after.value) {
        changes.add('$field <<$before>> -> <<${after.value}>>');
      }
    }

    compare('name', l.pokemon.name, r.name);
    compare('species_id', l.pokemon.speciesId, r.speciesId);
    compare('is_default', l.pokemon.isDefault, r.isDefault);
    compare('height', l.pokemon.height, r.height);
    compare('weight', l.pokemon.weight, r.weight);
    compare('hp', l.pokemon.hp, r.hp);
    compare('attack', l.pokemon.attack, r.attack);
    compare('defense', l.pokemon.defense, r.defense);
    compare('special_attack', l.pokemon.specialAttack, r.specialAttack);
    compare('special_defense', l.pokemon.specialDefense, r.specialDefense);
    compare('speed', l.pokemon.speed, r.speed);

    final species = remoteSpecies[r.speciesId.value];
    if (species != null) {
      compare('species.name', l.species.name, species.name);
    }

    //tipos por nombre y orden en slots
    final before = l.types.map((t) => t.name).toList();
    final after =
        ([...?remoteTypes[r.id.value]]
              ..sort((a, b) => a.slot.value.compareTo(b.slot.value)))
            .map((t) => typeNames[t.typeId.value] ?? '#${t.typeId.value}')
            .toList();
    if (!listEquals(before, after)) {
      changes.add('tipos <<${before.join(', ')}>> -> <<${after.join(', ')}>>');
    }

    for (final change in changes) {
      lines.add('[Verificación] ${r.name.value} (#${r.id.value}): $change');
    }
  }

  return lines;
}
