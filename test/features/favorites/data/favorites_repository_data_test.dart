import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/favorites/data/datasources/local/favorites_dao.dart';
import 'package:pokedex/features/favorites/data/repositories/favorites_repository_impl.dart';
import 'package:pokedex/features/pokemon/data/datasources/local/pokemon_dao.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_dtos.dart';
import 'package:pokedex/features/pokemon/data/mappers/pokemon_remote_mappers.dart';

const _referencia = ReferenceDataDto(
  types: [TypeDto(id: 1, name: 'normal')],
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

void main() {
  late AppDatabase db;
  late FavoritesRepositoryImpl repo;
  late List<int> detalles;
  late List<String> imagenes;
  var hayServicio = true;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final pokemonDao = PokemonDao(db);
    await pokemonDao.upsertReferenceData(_referencia.toLocal());
    await pokemonDao.upsertCatalogPage(
      [for (var id = 1; id <= 3; id++) _dto(id)].toCatalogPage(),
    );
    await (db.update(db.pokemonTable)..where((p) => p.id.equals(3))).write(
      const PokemonTableCompanion(
        artworkUrl: Value('https://img/3.png'),
        artworkShinyUrl: Value('https://img/3-shiny.png'),
      ),
    );

    detalles = [];
    imagenes = [];
    hayServicio = true;
    repo = FavoritesRepositoryImpl(
      dao: FavoritesDao(db),
      downloadDetail: (id) async => detalles.add(id),
      precacheImage: (url) async => imagenes.add(url),
      isServiceAvailable: () => hayServicio,
    );
  });

  tearDown(() => db.close());

  Future<void> marcarEn(int id, DateTime cuando) => db
      .into(db.favoritesTable)
      .insert(
        FavoritesTableCompanion.insert(
          pokemonId: Value(id),
          createdAt: Value(cuando),
        ),
      );

  Future<List<FavoriteRow>> filas() => db.select(db.favoritesTable).get();

  Future<void> segundoPlano() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  group('toggle (RF-FAV-01)', () {
    test('agrega y quita, devuelve el estado nuevo y persiste', () async {
      expect(await repo.toggle(2), isTrue);
      expect((await filas()).map((f) => f.pokemonId), [2]);

      expect(await repo.toggle(2), isFalse);
      expect(await filas(), isEmpty);
    });

    test('no se puede marcar un Pokémon que no existe (PS-11)', () async {
      await expectLater(repo.toggle(999), throwsA(isA<Exception>()));
      expect(await filas(), isEmpty);
    });
  });

  group('watchFavorites (RF-FAV-02)', () {
    test('del más reciente al más antiguo, con sus datos y tipos', () async {
      await marcarEn(1, DateTime(2026, 11, 1));
      await marcarEn(3, DateTime(2026, 11, 3));
      await marcarEn(2, DateTime(2026, 11, 2));

      final lista = await repo.watchFavorites().first;

      expect(lista.map((p) => p.id), [3, 2, 1]);
      expect(lista.first.name, 'pokemon-3');
      expect(lista.first.types.map((t) => t.name), ['normal']);
    });

    test('si se marcaron en el mismo segundo, desempata por número', () async {
      final mismoSegundo = DateTime(2026, 11, 1, 10);
      await marcarEn(3, mismoSegundo);
      await marcarEn(1, mismoSegundo);

      final lista = await repo.watchFavorites().first;

      expect(lista.map((p) => p.id), [1, 3]);
    });
  });

  group('reactividad (RF-FAV-04)', () {
    test('watchFavoriteIds emite con cada alta y baja', () async {
      final ids = StreamIterator(repo.watchFavoriteIds());
      addTearDown(ids.cancel);

      expect(await ids.moveNext(), isTrue);
      expect(ids.current, <int>{});

      await repo.toggle(1);
      expect(await ids.moveNext(), isTrue);
      expect(ids.current, {1});

      await repo.toggle(2);
      expect(await ids.moveNext(), isTrue);
      expect(ids.current, {1, 2});

      await repo.toggle(1);
      expect(await ids.moveNext(), isTrue);
      expect(ids.current, {2});
    });

    test('la lista se actualiza si cambian los datos de un favorito', () async {
      await repo.toggle(1);
      final lista = StreamIterator(repo.watchFavorites());
      addTearDown(lista.cancel);

      expect(await lista.moveNext(), isTrue);
      expect(lista.current.single.name, 'pokemon-1');

      await (db.update(db.pokemonTable)..where((p) => p.id.equals(1))).write(
        const PokemonTableCompanion(name: Value('cambiado')),
      );

      expect(await lista.moveNext(), isTrue);
      expect(lista.current.single.name, 'cambiado');
    });
  });

  group('datos offline (RF-FAV-03)', () {
    test(
      'al marcar con servicio descarga el detalle y precarga las imágenes',
      () async {
        await repo.toggle(3);
        await segundoPlano();

        expect(detalles, [3]);
        expect(imagenes, ['https://img/3.png', 'https://img/3-shiny.png']);
      },
    );

    test('al quitar no descarga nada', () async {
      await repo.toggle(3);
      await segundoPlano();
      await repo.toggle(3);
      await segundoPlano();

      expect(detalles, [3]);
    });

    test('sin servicio marca igual pero no descarga (PA-06)', () async {
      hayServicio = false;

      expect(await repo.toggle(3), isTrue);
      await segundoPlano();

      expect(detalles, isEmpty);
      expect(imagenes, isEmpty);
      expect(await filas(), hasLength(1));
    });

    test('si la descarga falla, el favorito queda guardado', () async {
      final conFallo = FavoritesRepositoryImpl(
        dao: FavoritesDao(db),
        downloadDetail: (id) async => throw Exception('sin red'),
        precacheImage: (url) async {},
        isServiceAvailable: () => true,
      );

      expect(await conFallo.toggle(2), isTrue);
      await segundoPlano();

      expect(await filas(), hasLength(1));
    });
  });
}
