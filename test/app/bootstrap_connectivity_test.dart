import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphql/client.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/database_providers.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/api_outage_simulator.dart';
import 'package:pokedex/core/network/graphql_service.dart';
import 'package:pokedex/core/network/network_contracts.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/core/sync/retry_policy.dart';
import 'package:pokedex/core/sync/sync_providers.dart';
import 'package:pokedex/core/utils/result.dart';
import 'package:pokedex/features/pokemon/data/pokemon_data_providers.dart';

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
  test('createBootstrapContainer no lanza CircularDependencyError cuando falla sync con API simulada caída', () async {
    final fakeConnectivity = _FakeConnectivitySource();
    final mockClient = _buildHealthyClient();

    final container = createBootstrapContainer(
      additionalOverrides: [
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
        networkConnectivitySourceProvider.overrideWithValue(fakeConnectivity),
        graphqlClientProvider.overrideWithValue(mockClient),
        retryPolicyProvider.overrideWithValue(
          const RetryPolicy(
            initialDelay: Duration(milliseconds: 20),
            maxAttempts: 2,
            jitterRatio: 0,
          ),
        ),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await fakeConnectivity.dispose();
    });

    final availabilitySub = container.listen(
      serviceAvailabilityProvider,
      (_, _) {},
      fireImmediately: true,
    );
    final emittedStatuses = <SyncStatus>[];
    final statusSub = container.listen(
      catalogSyncStatusProvider,
      (_, next) => emittedStatuses.add(next),
      fireImmediately: true,
    );

    final monitor = container.read(serviceAvailabilityMonitorProvider);
    if (monitor.currentStatus != ServiceAvailability.online) {
      await monitor.statusStream.firstWhere(
        (status) => status == ServiceAvailability.online,
      );
    }
    await Future<void>.delayed(Duration.zero);
    expect(availabilitySub.read(), ServiceAvailability.online);

    container.read(simulateApiOutageProvider.notifier).setSimulated(true);
    await monitor.recheck();
    await Future<void>.delayed(Duration.zero);
    expect(availabilitySub.read(), ServiceAvailability.serviceUnavailable);

    final result = await container
        .read(catalogSyncCoordinatorProvider)
        .syncCatalog(force: true);
    await Future<void>.delayed(Duration.zero);

    expect(result, isA<Err<void, Failure>>());
    expect((result as Err<void, Failure>).error, isA<ServerFailure>());
    expect(emittedStatuses.any((s) => s is SyncWaitingRetry), isTrue);
    expect(statusSub.read(), isA<SyncFailed>());
    expect(availabilitySub.read(), ServiceAvailability.serviceUnavailable);
  });
}
