import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/core/sync/domain/sync_status.dart';
import 'package:pokedex/features/pokemon/domain/entities/generation_option.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_repository_provider.dart';

import 'catalog_query_controller.dart';

sealed class CatalogState {
  const CatalogState();
}

final class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

final class CatalogLoaded extends CatalogState {
  const CatalogLoaded(this.pokemon, {this.syncing, this.partialProgress});

  final List<Pokemon> pokemon;
  final SyncInProgress? syncing;
  final ({int synced, int total})? partialProgress;
}

final class CatalogNoResults extends CatalogState {
  const CatalogNoResults({this.partialProgress});

  final ({int synced, int total})? partialProgress;
}

final class CatalogEmpty extends CatalogState {
  const CatalogEmpty({required this.offline});

  final bool offline;
}

final class CatalogError extends CatalogState {
  const CatalogError(this.failure);

  final Failure failure;
}

CatalogState resolveCatalogState(
  AsyncValue<List<Pokemon>> catalog,
  SyncStatus? sync, [
  ServiceAvailability? availability,
  bool hasActiveFilters = false,
  ({int synced, int total})? partialProgress,
]) {
  final effectivePartial =
      partialProgress ??
      (sync is SyncInProgress &&
              sync.total != null &&
              sync.total! > 0 &&
              sync.synced < sync.total!
          ? (synced: sync.synced, total: sync.total!)
          : null);

  if (catalog.hasValue) {
    final value = catalog.value!;
    if (value.isNotEmpty) {
      return CatalogLoaded(
        value,
        syncing: sync is SyncInProgress ? sync : null,
        partialProgress: effectivePartial,
      );
    }
    if (hasActiveFilters) {
      return CatalogNoResults(partialProgress: effectivePartial);
    }
    return switch (sync) {
      SyncFailed(failure: NetworkFailure()) ||
      SyncWaitingRetry() => const CatalogEmpty(offline: true),
      SyncFailed(:final failure) =>
        availability == ServiceAvailability.offline
            ? const CatalogEmpty(offline: true)
            : CatalogError(failure),
      SyncCompleted() => CatalogEmpty(
        offline: availability == ServiceAvailability.offline,
      ),
      SyncInProgress() => const CatalogLoading(),
      SyncIdle() || null =>
        availability == ServiceAvailability.offline
            ? const CatalogEmpty(offline: true)
            : const CatalogLoading(),
    };
  }

  return switch (catalog) {
    AsyncError(:final error) => CatalogError(
      CacheFailure(debugMessage: '$error'),
    ),
    _ => const CatalogLoading(),
  };
}

final catalogStreamProvider = StreamProvider<List<Pokemon>>((ref) {
  final query = ref.watch(catalogQueryProvider);
  return ref.watch(pokemonRepositoryProvider).watchCatalog(query);
});

final syncStatusProvider = StreamProvider<SyncStatus>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchSyncStatus(),
);

final availableTypesProvider = StreamProvider<List<PokemonType>>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchAvailableTypes(),
);

final availableGenerationsProvider = StreamProvider<List<GenerationOption>>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchAvailableGenerations(),
);

final catalogSyncProgressStreamProvider =
    StreamProvider<({int synced, int total})?>(
      (ref) => ref.watch(pokemonRepositoryProvider).watchCatalogSyncProgress(),
    );

final catalogPartialProgressProvider = Provider<({int synced, int total})?>((
  ref,
) {
  final sync = switch (ref.watch(syncStatusProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  if (sync is SyncInProgress) {
    final total = sync.total;
    if (total != null && total > 0 && sync.synced < total) {
      return (synced: sync.synced, total: total);
    }
  }
  return switch (ref.watch(catalogSyncProgressStreamProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
});

final catalogStateProvider = Provider<CatalogState>((ref) {
  final sync = switch (ref.watch(syncStatusProvider)) {
    AsyncData(:final value) => value,
    _ => null,
  };
  final availability = ref.watch(serviceAvailabilityProvider);
  final hasActiveFilters = ref.watch(
    catalogQueryProvider.select((query) => query.hasActiveFilters),
  );
  final partialProgress = ref.watch(catalogPartialProgressProvider);
  return resolveCatalogState(
    ref.watch(catalogStreamProvider),
    sync,
    availability,
    hasActiveFilters,
    partialProgress,
  );
});

void refreshCatalog(WidgetRef ref) =>
    unawaited(ref.read(pokemonRepositoryProvider).refreshCatalog());
