import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_repository_provider.dart';

import '../../../helpers/fake_pokemon_repository.dart';

class _Status extends Notifier<ServiceAvailability> {
  @override
  ServiceAvailability build() => ServiceAvailability.offline;

  void set(ServiceAvailability value) => state = value;
}

final _statusProvider = NotifierProvider<_Status, ServiceAvailability>(
  _Status.new,
);

void main() {
  test(
    'con el detalle abierto, al volver el servicio se descarga (OF-12)',
    () async {
      final repo = FakePokemonRepository();
      addTearDown(repo.dispose);
      final container = ProviderContainer(
        overrides: [
          pokemonRepositoryProvider.overrideWithValue(repo),
          serviceAvailabilityProvider.overrideWith(
            (ref) => ref.watch(_statusProvider),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(pokemonDetailStreamProvider(1), (_, _) {});
      addTearDown(sub.close);
      expect(repo.refreshDetailCalls, 0);

      container
          .read(_statusProvider.notifier)
          .set(ServiceAvailability.verifying);
      await Future<void>.delayed(Duration.zero);
      expect(repo.refreshDetailCalls, 0);

      container.read(_statusProvider.notifier).set(ServiceAvailability.online);
      await Future<void>.delayed(Duration.zero);
      expect(repo.refreshDetailCalls, 1);
    },
  );
}
