import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/core/database/debug_tamper_data.dart';
import 'package:pokedex/core/network/api_outage_simulator.dart';
import 'package:pokedex/core/network/graphql_service.dart';
import 'package:pokedex/core/network/network_contracts.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';
import 'package:pokedex/features/settings/presentation/screens/settings_screen.dart';

import '../../../helpers/in_memory_settings_repository.dart';

class _FakeConnectivitySource implements NetworkConnectivitySource {
  final _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get hasNetworkConnection async => true;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  Future<void> dispose() async {
    await _controller.close();
  }
}

GraphQLClient _buildHealthyClient() {
  return GraphQLClient(
    cache: GraphQLCache(),
    link: Link.function(
      (request, [forward]) => Stream.value(
        const Response(
          response: <String, dynamic>{},
          data: <String, dynamic>{'__typename': 'query_root'},
        ),
      ),
    ),
    defaultPolicies: DefaultPolicies(
      query: Policies(fetch: FetchPolicy.noCache),
    ),
  );
}

void main() {
  group('SettingsScreen (PFL-19)', () {
    testWidgets(
      'oculta las herramientas de depuración cuando debugModeOverride es false',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(
                InMemorySettingsRepository(),
              ),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.online,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: false),
            ),
          ),
        );

        expect(
          find.byKey(const Key('simulate_api_outage_switch')),
          findsNothing,
        );
        expect(find.text('Simular API caída'), findsNothing);
        expect(
          find.byKey(const Key('settings_language_selector')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'en modo debug activar el switch simula API caída, ejecuta recheck y actualiza el banner (PA-08)',
      (tester) async {
        final fakeConnectivity = _FakeConnectivitySource();
        final mockClient = _buildHealthyClient();

        final container = ProviderContainer(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(),
            ),
            networkConnectivitySourceProvider.overrideWithValue(
              fakeConnectivity,
            ),
            graphqlClientProvider.overrideWithValue(mockClient),
            globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
            globalLastSyncProvider.overrideWithValue(null),
          ],
        );
        addTearDown(() async {
          container.dispose();
          await fakeConnectivity.dispose();
        });

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final switchFinder = find.byKey(
          const Key('simulate_api_outage_switch'),
        );
        expect(switchFinder, findsOneWidget);
        expect(find.text('Simular API caída'), findsOneWidget);
        expect(find.text('Online'), findsOneWidget);
        expect(container.read(simulateApiOutageProvider), isFalse);

        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(container.read(simulateApiOutageProvider), isTrue);
        expect(
          container.read(serviceAvailabilityProvider),
          ServiceAvailability.serviceUnavailable,
        );
        expect(find.text('Servicio no disponible'), findsOneWidget);

        await tester.tap(switchFinder);
        await tester.pumpAndSettle();

        expect(container.read(simulateApiOutageProvider), isFalse);
        expect(
          container.read(serviceAvailabilityProvider),
          ServiceAvailability.online,
        );
        expect(find.text('Online'), findsOneWidget);
      },
    );

    testWidgets(
      'cambiar el selector de idioma guarda la preferencia en SettingsRepository (PFL-29)',
      (tester) async {
        final settingsRepo = InMemorySettingsRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.online,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Inglés'));
        await tester.pumpAndSettle();

        final saved = await settingsRepo.watch(Preferences.language).first;
        expect(saved, AppLanguage.en);
      },
    );

    testWidgets(
      'cambiar el selector de tema guarda Oscuro/Claro en SettingsRepository (PFL-32)',
      (tester) async {
        final settingsRepo = InMemorySettingsRepository();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.online,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('settings_theme_selector')),
          findsOneWidget,
        );

        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        expect(
          await settingsRepo.watch(Preferences.theme).first,
          AppThemeMode.dark,
        );

        await tester.tap(find.text('Claro'));
        await tester.pumpAndSettle();
        expect(
          await settingsRepo.watch(Preferences.theme).first,
          AppThemeMode.light,
        );
      },
    );

    testWidgets(
      'oculta el botón de alterar datos PA-16 en release y lo ejecuta en debug',
      (tester) async {
        final settingsRepo = InMemorySettingsRepository();
        var called = false;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.online,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
              debugTamperDataActionProvider.overrideWithValue(() async {
                called = true;
                return 4;
              }),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: false),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('debug_tamper_data_tile')), findsNothing);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('debug_tamper_scope'),
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              serviceAvailabilityProvider.overrideWithValue(
                ServiceAvailability.online,
              ),
              globalSyncStatusProvider.overrideWithValue(const SyncIdle()),
              globalLastSyncProvider.overrideWithValue(null),
              debugTamperDataActionProvider.overrideWithValue(() async {
                called = true;
                return 4;
              }),
            ],
            child: const MaterialApp(
              locale: Locale('es'),
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SettingsScreen(debugModeOverride: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final tile = find.byKey(const Key('debug_tamper_data_tile'));
        await tester.scrollUntilVisible(tile, 200);
        await tester.pumpAndSettle();
        expect(tile, findsOneWidget);

        await tester.tap(tile);
        await tester.pumpAndSettle();

        expect(called, isTrue);
        expect(
          find.text(
            'Datos de prueba alterados (4 registros). Sincroniza para restaurarlos.',
          ),
          findsOneWidget,
        );
      },
    );
  });
}
