import 'dart:math';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/sync/sync_metadata_dao.dart';
import 'package:pokedex/core/sync/sync_resource_keys.dart';
import 'package:pokedex/core/utils/result.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_detail_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_detail_dtos.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_dtos.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_remote_mappers.dart';
import 'package:pokedex/features/pokemon/data/sync/catalog_verifier.dart';
import 'package:pokedex/features/pokemon/data/sync/detail_sync_coordinator.dart';

const _total = 5;

const _referencia = ReferenceDataDto(
  types: [
    TypeDto(id: 1, name: 'normal'),
    TypeDto(id: 2, name: 'fighting'),
  ],
  typeEfficacy: [],
  generations: [GenerationDto(id: 1, name: 'generation-i')],
  versionGroups: [],
  eggGroups: [],
);

PokemonDto _dto(int id) => PokemonDto(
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
  types: const [PokemonTypeSlotDto(slot: 1, typeId: 1)],
  stats: [
    for (final stat in PokemonDto.requiredStats)
      PokemonStatDto(baseStat: 50, name: stat),
  ],
  sprites: const PokemonSpritesDto(),
);

class _PokeApiFalsa implements PokemonRemoteDataSource {
  final llamadas = <String>[];
  Failure? fallo;

  void _quizasFallar() {
    final f = fallo;
    if (f != null) throw f;
  }

  @override
  Future<ReferenceDataDto> fetchReferenceData() async {
    llamadas.add('reference');
    _quizasFallar();
    return _referencia;
  }

  @override
  Future<int> fetchPokemonCount() async => _total;

  @override
  Future<List<PokemonDto>> fetchPokemonPage({
    int limit = PokemonRemoteDataSource.defaultPageSize,
    required int offset,
  }) async {
    llamadas.add('page:$offset');
    _quizasFallar();
    return [
      for (var id = offset + 1; id <= min(offset + limit, _total); id++)
        _dto(id),
    ];
  }

  @override
  Future<PokemonDto> fetchPokemonById(int pokemonId) async {
    llamadas.add('pokemon:$pokemonId');
    _quizasFallar();
    return _dto(pokemonId);
  }

  @override
  Future<PokemonDetailDto> fetchPokemonDetail(int pokemonId) =>
      throw UnimplementedError();
}

class _DetalleFalso extends DetailSyncCoordinator {
  _DetalleFalso(AppDatabase db)
    : super(
        remote: _PokeApiFalsa(),
        detailDao: PokemonDetailDao(db),
        syncMetadataDao: SyncMetadataDao(db),
      );

  final llamadas = <String>[];

  @override
  Future<Result<void, Failure>> syncDetail(
    int pokemonid, {
    bool force = false,
  }) async {
    llamadas.add('detail:$pokemonid${force ? ' (force)' : ''}');
    return const Ok(null);
  }
}

void main() {
  late AppDatabase db;
  late PokemonDao dao;
  late SyncMetadataDao meta;
  late _PokeApiFalsa api;
  late _DetalleFalso detalle;
  late CatalogVerifier verifier;
  var hayServicio = true;
  var fallosAvisados = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = PokemonDao(db);
    meta = SyncMetadataDao(db);
    api = _PokeApiFalsa();
    detalle = _DetalleFalso(db);
    hayServicio = true;
    fallosAvisados = 0;
    verifier = CatalogVerifier(
      remote: api,
      pokemonDao: dao,
      syncMetadataDao: meta,
      detailCoordinator: detalle,
      isServiceAvailable: () => hayServicio,
      isCatalogSyncRunning: () => false,
      onFailed: () async => fallosAvisados++,
      pageSize: 2,
    );
  });

  tearDown(() async {
    verifier.dispose();
    await db.close();
  });

  Future<void> catalogoDescargado({
    Duration hace = const Duration(hours: 1),
  }) async {
    await dao.upsertReferenceData(_referencia.toLocal());
    await dao.upsertCatalogPage(
      [for (var id = 1; id <= _total; id++) _dto(id)].toCatalogPage(),
    );
    final cuando = DateTime.now().subtract(hace);
    await meta.save(
      SyncMetadataTableCompanion(
        resourceKey: const Value(SyncResourceKeys.catalog),
        status: const Value(SyncStatusDb.completed),
        nextOffset: const Value(_total),
        totalCount: const Value(_total),
        lastAttemptAt: Value(cuando),
        lastSuccessAt: Value(cuando),
      ),
    );
  }

  Future<String> nombre(int id) async => (await (db.select(
    db.pokemonTable,
  )..where((p) => p.id.equals(id))).getSingle()).name;

  Future<void> alterarNombre(int id, String nuevo) =>
      (db.update(db.pokemonTable)..where((p) => p.id.equals(id))).write(
        PokemonTableCompanion(name: Value(nuevo)),
      );

  group('verifyPokemon (al abrir el detalle, OF-20)', () {
    test('restaura el catálogo alterado y fuerza el detalle', () async {
      await catalogoDescargado();
      await alterarNombre(1, 'alterado');

      await verifier.verifyPokemon(1);

      expect(await nombre(1), 'pokemon-1');
      expect(api.llamadas, ['pokemon:1']);
      expect(detalle.llamadas, ['detail:1 (force)']);
    });

    test('sin servicio no verifica y pide el detalle como siempre', () async {
      await catalogoDescargado();
      await alterarNombre(1, 'alterado');
      hayServicio = false;

      await verifier.verifyPokemon(1);

      expect(api.llamadas, isEmpty);
      expect(detalle.llamadas, ['detail:1']);
      expect(await nombre(1), 'alterado');
    });
  });

  group('verifyCatalog (al iniciar y al reconectar, OF-20)', () {
    test('recorre todas las páginas y restaura nombres y tipos', () async {
      await catalogoDescargado();
      await alterarNombre(2, 'alterado');
      await alterarNombre(5, 'otro');
      await (db.update(db.pokemonTypesTable)
            ..where((t) => t.pokemonId.equals(3)))
          .write(const PokemonTypesTableCompanion(typeId: Value(2)));

      await verifier.verifyCatalog();

      expect(api.llamadas, ['reference', 'page:0', 'page:2', 'page:4']);
      expect(await nombre(2), 'pokemon-2');
      expect(await nombre(5), 'pokemon-5');
      final tipos = await (db.select(
        db.pokemonTypesTable,
      )..where((t) => t.pokemonId.equals(3))).get();
      expect(tipos.map((t) => t.typeId), [1]);
    });

    test('no verifica si el catálogo se acaba de descargar', () async {
      await catalogoDescargado(hace: const Duration(minutes: 1));

      await verifier.verifyCatalog();

      expect(api.llamadas, isEmpty);
    });

    test('se detiene en la página que falla y avisa del fallo', () async {
      await catalogoDescargado();
      api.fallo = const NetworkFailure();

      await verifier.verifyCatalog();

      expect(api.llamadas, ['reference', 'page:0']);
      expect(fallosAvisados, 2);
    });
  });

  group('turno periódico (OF-20)', () {
    test(
      'avanza página por página, da la vuelta y no toca la vigencia',
      () async {
        await catalogoDescargado();
        final catalogoAntes = await meta.get(SyncResourceKeys.catalog);

        for (var i = 0; i < 4; i++) {
          await verifier.runTurn();
        }

        expect(api.llamadas, ['page:0', 'page:2', 'page:4', 'page:0']);
        expect((await meta.get(SyncResourceKeys.verification))!.nextOffset, 2);
        expect(await meta.get(SyncResourceKeys.catalog), catalogoAntes);
      },
    );

    test('sin servicio se pausa y un fallo no mueve el avance', () async {
      await catalogoDescargado();

      hayServicio = false;
      await verifier.runTurn();
      expect(api.llamadas, isEmpty);

      hayServicio = true;
      await verifier.runTurn();
      api.fallo = const NetworkFailure();
      await verifier.runTurn();
      api.fallo = null;
      await verifier.runTurn();

      expect(api.llamadas, ['page:0', 'page:2', 'page:2']);
    });
  });

  group('datos del usuario (OF-21, PS-11)', () {
    test(
      'ninguna verificación escribe favoritos, trivia, logros ni preferencias',
      () async {
        await catalogoDescargado();
        await db
            .into(db.favoritesTable)
            .insert(const FavoritesTableCompanion(pokemonId: Value(1)));
        final partida = await db
            .into(db.triviaResultsTable)
            .insert(
              TriviaResultsTableCompanion.insert(
                score: 3,
                correctAnswers: 3,
                totalQuestions: 5,
                playedAt: DateTime(2026, 11, 1),
              ),
            );
        await db
            .into(db.triviaAnswersTable)
            .insert(
              TriviaAnswersTableCompanion.insert(
                triviaResultId: partida,
                pokemonId: 1,
                correct: true,
              ),
            );
        await db
            .into(db.achievementsTable)
            .insert(
              AchievementsTableCompanion.insert(
                achievementKey: 'primer-favorito',
                unlockedAt: DateTime(2026, 11, 2),
              ),
            );
        await db
            .into(db.userSettingTable)
            .insert(
              UserSettingTableCompanion.insert(key: 'theme', value: 'dark'),
            );

        Future<List<Object>> datosDelUsuario() async => [
          ...await db.select(db.favoritesTable).get(),
          ...await db.select(db.triviaResultsTable).get(),
          ...await db.select(db.triviaAnswersTable).get(),
          ...await db.select(db.achievementsTable).get(),
          ...await db.select(db.userSettingTable).get(),
        ];
        final antes = await datosDelUsuario();

        await alterarNombre(1, 'alterado');
        await verifier.verifyPokemon(1);
        await verifier.verifyCatalog();
        await verifier.runTurn();

        expect(await nombre(1), 'pokemon-1');
        expect(await datosDelUsuario(), antes);
      },
    );
  });
}
