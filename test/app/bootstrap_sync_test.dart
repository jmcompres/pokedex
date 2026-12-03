import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/database_providers.dart';
import 'package:pokedex/core/database/tables/sync/sync_metadata_table.dart';
import 'package:pokedex/core/network/network_contracts.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_metadata_dao.dart';
import 'package:pokedex/core/sync/sync_resource_keys.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_detail_dtos.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_datasource.dart';
import 'package:pokedex/features/pokemon/data/datasources/remote/pokemon_remote_dtos.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';

const _total = 120;

class _RedFalsa implements NetworkConnectivitySource {
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get hasNetworkConnection async => true;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  Future<void> dispose() => _controller.close();
}

class _SaludFalsa implements GraphQLHealthCheck {
  bool sana = true;

  Completer<bool>? respuestaPendiente;

  @override
  Future<bool> checkHealth() =>
      respuestaPendiente?.future ?? Future.value(sana);
}

class _PokeApiFalsa implements PokemonRemoteDataSource {
  final llamadas = <String>[];

  @override
  Future<ReferenceDataDto> fetchReferenceData() async {
    llamadas.add('reference');
    return const ReferenceDataDto(
      types: [TypeDto(id: 1, name: 'normal')],
      typeEfficacy: [],
      generations: [GenerationDto(id: 1, name: 'generation-i')],
      versionGroups: [],
      eggGroups: [],
    );
  }

  @override
  Future<int> fetchPokemonCount() async {
    llamadas.add('count');
    return _total;
  }

  @override
  Future<List<PokemonDto>> fetchPokemonPage({
    int limit = PokemonRemoteDataSource.defaultPageSize,
    required int offset,
  }) async {
    llamadas.add('page:$offset');
    return [
      for (var id = offset + 1; id <= min(offset + limit, _total); id++)
        PokemonDto(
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
        ),
    ];
  }

  @override
  Future<PokemonDto> fetchPokemonById(int pokemonId) =>
      throw UnimplementedError();

  @override
  Future<PokemonDetailDto> fetchPokemonDetail(int pokemonId) =>
      throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late _RedFalsa red;
  late _SaludFalsa salud;
  late _PokeApiFalsa api;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    red = _RedFalsa();
    salud = _SaludFalsa();
    api = _PokeApiFalsa();
    addTearDown(() async {
      await red.dispose();
      await db.close();
    });
  });

  ProviderContainer crearApp() {
    final container = createBootstrapContainer(
      additionalOverrides: [
        appDatabaseProvider.overrideWithValue(db),
        networkConnectivitySourceProvider.overrideWithValue(red),
        graphQLHealthCheckProvider.overrideWithValue(salud),
        pokemonRemoteDataSourceProvider.overrideWithValue(api),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<void> catalogoVigente() async {
    final meta = SyncMetadataDao(db);
    final haceUnaHora = DateTime.now().subtract(const Duration(hours: 1));
    for (final key in [SyncResourceKeys.reference, SyncResourceKeys.catalog]) {
      await meta.save(
        SyncMetadataTableCompanion(
          resourceKey: Value(key),
          status: const Value(SyncStatusDb.completed),
          nextOffset: Value(key == SyncResourceKeys.catalog ? _total : 0),
          totalCount: Value(key == SyncResourceKeys.catalog ? _total : null),
          lastAttemptAt: Value(haceUnaHora),
          lastSuccessAt: Value(haceUnaHora),
        ),
      );
    }
  }

  test('al iniciar con servicio refresca aunque esté vigente (P-02)', () async {
    await catalogoVigente();
    final container = crearApp();

    await syncOnStart(container);

    expect(api.llamadas, ['reference', 'count', 'page:0']);
  });

  test('al iniciar sin servicio no pide nada si está vigente', () async {
    await catalogoVigente();
    salud.sana = false;
    final container = crearApp();

    await syncOnStart(container);

    expect(
      container.read(serviceAvailabilityMonitorProvider).currentStatus,
      ServiceAvailability.serviceUnavailable,
    );
    expect(api.llamadas, isEmpty);
  });

  test('primera ejecución con servicio: una sola descarga, en páginas de 50 (PA-01)', () async {
    final container = crearApp();

    await syncOnStart(container);

    expect(api.llamadas, [
      'reference',
      'count',
      'page:0',
      'page:50',
      'page:100',
    ]);
  });

  test(
    'al volver el servicio refresca solo, sin acción del usuario (PA-07)',
    () async {
      await catalogoVigente();
      salud.sana = false;
      final container = crearApp();
      await syncOnStart(container);
      expect(api.llamadas, isEmpty);

      final terminado = container
          .read(catalogSyncCoordinatorProvider)
          .watchStatus()
          .firstWhere((s) => s is SyncCompleted);

      salud.sana = true;
      await container.read(serviceAvailabilityMonitorProvider).recheck();
      await terminado.timeout(const Duration(seconds: 5));

      expect(api.llamadas, ['reference', 'count', 'page:0']);
    },
  );

  group('el monitor decide después del límite de espera (PFL-42)', () {
    const limiteCorto = Duration(milliseconds: 50);

    test('si decide Online, refresca igual', () async {
      await catalogoVigente();
      salud.respuestaPendiente = Completer<bool>();
      final container = crearApp();

      await syncOnStart(container, decisionTimeout: limiteCorto);

      expect(
        container.read(serviceAvailabilityMonitorProvider).currentStatus,
        ServiceAvailability.verifying,
      );
      expect(api.llamadas, isEmpty);

      final terminado = container
          .read(catalogSyncCoordinatorProvider)
          .watchStatus()
          .firstWhere((s) => s is SyncCompleted);

      salud.respuestaPendiente!.complete(true);
      await terminado.timeout(const Duration(seconds: 5));

      expect(api.llamadas, ['reference', 'count', 'page:0']);
    });

    test('si decide Servicio no disponible, no pide nada', () async {
      await catalogoVigente();
      salud.respuestaPendiente = Completer<bool>();
      final container = crearApp();
      final monitor = container.read(serviceAvailabilityMonitorProvider);

      await syncOnStart(container, decisionTimeout: limiteCorto);

      final decidido = monitor.statusStream.firstWhere(
        (s) => s != ServiceAvailability.verifying,
      );
      salud.respuestaPendiente!.complete(false);
      expect(await decidido, ServiceAvailability.serviceUnavailable);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(api.llamadas, isEmpty);
    });

    test(
      'si el monitor se cierra sin decidir, no queda ningún error',
      () async {
        await catalogoVigente();
        salud.respuestaPendiente = Completer<bool>();
        final container = crearApp();

        await syncOnStart(container, decisionTimeout: limiteCorto);
        await container.read(serviceAvailabilityMonitorProvider).dispose();

        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(api.llamadas, isEmpty);
      },
    );
  });
}

class ProviderContainerHolder {
  ProviderContainer? container;
}
