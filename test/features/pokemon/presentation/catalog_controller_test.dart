import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/settings/data/datasources/local/user_setting_dao.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';

class _InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> _values = {};
  int setCalls = 0;

  @override
  Stream<T> watch<T>(Preference<T> preference) {
    final raw = _values[preference.key];
    final decoded = raw == null
        ? preference.defaultValue
        : (preference.decode(raw) ?? preference.defaultValue);
    return Stream<T>.value(decoded);
  }

  @override
  Future<void> set<T>(Preference<T> preference, T value) async {
    setCalls++;
    _values[preference.key] = preference.encode(value);
  }
}

const pikachu = Pokemon(
  id: 25,
  speciesId: 25,
  name: 'pikachu',
  speciesName: 'pikachu',
  isDefault: true,
  types: [],
  baseStats: BaseStats(
    hp: 35,
    attack: 55,
    defense: 40,
    specialAttack: 50,
    specialDefense: 50,
    speed: 90,
  ),
  images: PokemonImages(),
);

void main() {
  test('combina la lista y la sync en los 4 estados de la pantalla', () {
    expect(
      resolveCatalogState(const AsyncLoading(), null),
      isA<CatalogLoading>(),
    );
    expect(
      resolveCatalogState(const AsyncData([]), const SyncInProgress(synced: 0)),
      isA<CatalogLoading>(),
    );

    expect(
      resolveCatalogState(
        const AsyncData([pikachu]),
        const SyncFailed(NetworkFailure()),
      ),
      isA<CatalogLoaded>(),
    );

    expect(
      resolveCatalogState(
        const AsyncData([]),
        const SyncFailed(NetworkFailure()),
      ),
      isA<CatalogEmpty>().having((s) => s.offline, 'offline', isTrue),
    );

    expect(
      resolveCatalogState(
        const AsyncData([]),
        const SyncFailed(ServerFailure()),
      ),
      isA<CatalogError>(),
    );
  });

  test('PA-15: resuelve CatalogEmpty(offline: true) de inmediato cuando no hay red ni datos locales', () {
    expect(
      resolveCatalogState(
        const AsyncData([]),
        const SyncIdle(),
        ServiceAvailability.offline,
      ),
      isA<CatalogEmpty>().having((s) => s.offline, 'offline', isTrue),
    );

    expect(
      resolveCatalogState(
        const AsyncData([]),
        null,
        ServiceAvailability.offline,
      ),
      isA<CatalogEmpty>().having((s) => s.offline, 'offline', isTrue),
    );
  });

  group('PFL-26: CatalogQueryController y resolveCatalogState', () {
    test('resolveCatalogState devuelve CatalogNoResults cuando hay filtros activos y lista vacía', () {
      final state = resolveCatalogState(
        const AsyncData([]),
        const SyncCompleted(),
        ServiceAvailability.offline,
        true,
        (synced: 50, total: 120),
      );

      expect(
        state,
        isA<CatalogNoResults>().having(
          (s) => s.partialProgress,
          'partialProgress',
          (synced: 50, total: 120),
        ),
      );
    });

    test('setSearchQuery aplica debounce de 400 ms y evita múltiples consultas al escribir rápido', () async {
      final settings = _InMemorySettingsRepository();
      final container = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(catalogQueryProvider.notifier);
      await Future<void>.delayed(Duration.zero);

      notifier.setSearchQuery('c');
      notifier.setSearchQuery('ch');
      notifier.setSearchQuery('cha');
      notifier.setSearchQuery('char');

      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(container.read(catalogQueryProvider).searchQuery, '');
      expect(settings.setCalls, 0);

      await Future<void>.delayed(const Duration(milliseconds: 260));
      expect(container.read(catalogQueryProvider).searchQuery, 'char');
      expect(settings.setCalls, 1);
    });

    test('persiste búsqueda, filtros y orden en user_setting y los restaura tras reiniciar (RF-FIL-04)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final settingsRepo = SettingsRepositoryImpl(UserSettingDao(db));

      final container1 = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
      );
      final notifier1 = container1.read(catalogQueryProvider.notifier);
      notifier1.setSearchImmediate('char');
      notifier1.toggleType(10);
      notifier1.toggleGeneration(1);
      notifier1.setSort(CatalogSortField.baseStatTotal, SortDirection.desc);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      container1.dispose();

      final container2 = ProviderContainer(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
        ],
      );
      addTearDown(container2.dispose);
      final sub = container2.listen(
        catalogQueryProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 40));

      expect(
        sub.read(),
        const CatalogQuery(
          searchQuery: 'char',
          typeIds: [10],
          generationIds: [1],
          sortField: CatalogSortField.baseStatTotal,
          sortDirection: SortDirection.desc,
        ),
      );
    });
  });
}
