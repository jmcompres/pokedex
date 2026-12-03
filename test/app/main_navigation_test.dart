import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/router/app_router.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/presentation/connectivity/connectivity_banner.dart';
import 'package:pokedex/features/favorites/data/favorites_data_providers.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';
import 'package:pokedex/features/settings/data/settings_data_providers.dart';

import '../helpers/fake_pokemon_repository.dart';
import '../helpers/in_memory_favorites_repository.dart';
import '../helpers/in_memory_settings_repository.dart';

Future<FakePokemonRepository> _pumpApp(WidgetTester tester) async {
  final fakeRepo = FakePokemonRepository();
  addTearDown(fakeRepo.dispose);

  final container = createBootstrapContainer(
    additionalOverrides: [
      pokemonRepositoryImplProvider.overrideWithValue(fakeRepo),
      settingsRepositoryImplProvider.overrideWithValue(
        InMemorySettingsRepository(),
      ),
      catalogSyncStatusStreamProvider.overrideWith(
        (ref) => fakeRepo.watchSyncStatus(),
      ),
      catalogLastSyncStreamProvider.overrideWith(
        (ref) => fakeRepo.watchLastSync(),
      ),
      serviceAvailabilityProvider.overrideWithValue(ServiceAvailability.online),
      favoritesRepositoryImplProvider.overrideWithValue(
        InMemoryFavoritesRepository(),
      ),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('es'),
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: container.read(routerProvider),
      ),
    ),
  );
  return fakeRepo;
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('IND-01: el indicador está en las cuatro pestañas', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.byType(ConnectivityBanner), findsOneWidget);

    for (final tab in ['Favoritos', 'Trivia', 'Ajustes']) {
      await tester.tap(find.widgetWithText(NavigationDestination, tab));
      await _settle(tester);

      expect(
        find.byType(ConnectivityBanner),
        findsOneWidget,
        reason: 'Falta el indicador en $tab',
      );
    }
  });
}
