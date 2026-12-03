import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_dtos.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_remote_mappers.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_page_writer.dart';

const _referencia = ReferenceDataDto(
  types: [TypeDto(id: 1, name: 'normal')],
  typeEfficacy: [],
  generations: [GenerationDto(id: 1, name: 'generation-i')],
  versionGroups: [],
  eggGroups: [],
);

PokemonDto _dto(int id, {TypeDto? tipo}) => PokemonDto(
  id: id,
  name: 'pokemon-$id',
  isDefault: true,
  species: SpeciesDto(id: id, name: 'especie-$id', generationId: 1),
  forms: [
    PokemonFormDto(
      id: id,
      name: 'pokemon-$id',
      isDefault: true,
      isMega: false,
      isBattleOnly: false,
    ),
  ],
  types: [PokemonTypeSlotDto(slot: 1, typeId: 1, type: tipo)],
  stats: [
    for (final stat in PokemonDto.requiredStats)
      PokemonStatDto(baseStat: 50, name: stat),
  ],
  sprites: const PokemonSpritesDto(),
);

void main() {
  late AppDatabase db;
  late PokemonDao dao;
  late CatalogPageWriter writer;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dao = PokemonDao(db);
    writer = CatalogPageWriter(dao);
    await dao.upsertReferenceData(_referencia.toLocal());
  });

  tearDown(() => db.close());

  Future<String> nombre(int id) async => (await (db.select(
    db.pokemonTable,
  )..where((p) => p.id.equals(id))).getSingle()).name;

  test('en la primera descarga guarda la página sin comparar', () async {
    final diffs = await writer.write([_dto(1), _dto(2)].toCatalogPage());

    expect(diffs, isEmpty);
    expect(await nombre(2), 'pokemon-2');
  });

  test('detecta, registra y restaura un dato alterado (PS-12)', () async {
    await writer.write([_dto(1), _dto(2)].toCatalogPage());
    await (db.update(db.pokemonTable)..where((p) => p.id.equals(2))).write(
      const PokemonTableCompanion(name: Value('alterado')),
    );

    final diffs = await writer.write([_dto(1), _dto(2)].toCatalogPage());

    expect(diffs, hasLength(1));
    expect(diffs.single, contains('name <<alterado>> -> <<pokemon-2>>'));
    expect(await nombre(2), 'pokemon-2');
  });

  test('sin alteraciones no registra nada', () async {
    await writer.write([_dto(1)].toCatalogPage());

    final diffs = await writer.write([_dto(1)].toCatalogPage());

    expect(diffs, isEmpty);
  });

  Future<TypeRow> tipoNormal() =>
      (db.select(db.typesTable)..where((t) => t.id.equals(1))).getSingle();

  Future<void> alterarTipoNormal() =>
      (db.update(db.typesTable)..where((t) => t.id.equals(1))).write(
        const TypesTableCompanion(
          name: Value('alterado'),
          nameEs: Value('Alterado'),
        ),
      );

  test(
    'restaura y registra un tipo alterado en la tabla type (PFL-43)',
    () async {
      const normal = TypeDto(id: 1, name: 'normal', nameEs: 'Normal');
      await writer.write([_dto(1, tipo: normal)].toCatalogPage());
      await alterarTipoNormal();

      final diffs = await writer.write([_dto(1, tipo: normal)].toCatalogPage());

      expect(diffs.single, contains('tipos <<alterado>> -> <<normal>>'));
      final tipo = await tipoNormal();
      expect(tipo.name, 'normal');
      expect(tipo.nameEs, 'Normal');
    },
  );

  test('si la respuesta no trae el tipo, no inventa diferencias', () async {
    await writer.write([_dto(1)].toCatalogPage());
    await alterarTipoNormal();

    final diffs = await writer.write([_dto(1)].toCatalogPage());

    expect(diffs, isEmpty);
    expect((await tipoNormal()).name, 'alterado');
  });
}
