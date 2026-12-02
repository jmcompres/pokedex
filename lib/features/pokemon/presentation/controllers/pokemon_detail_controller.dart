import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/network/network_providers.dart';
import 'package:pokedex/core/network/service_availability.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_repository_provider.dart';

sealed class PokemonDetailState {
  const PokemonDetailState();
}

final class DetailLoading extends PokemonDetailState {
  const DetailLoading();
}

final class DetailLoaded extends PokemonDetailState {
  const DetailLoaded(this.detail, {this.matchups});
  final PokemonDetail detail;
  final TypeMatchups? matchups;
}

final class DetailUnavailable extends PokemonDetailState {
  const DetailUnavailable({required this.offline});
  final bool offline;
}

final class DetailError extends PokemonDetailState {
  const DetailError(this.failure);
  final Failure failure;
}

// decisión de qué mostrar en pantalla del detalle

const _calculateMatchups = CalculateTypeMatchups();

PokemonDetailState resolvePokemonDetailState({
  required AsyncValue<PokemonDetail?> detail,
  required AsyncValue<TypeChart> chart,
  required ServiceAvailability availability,
}) {
  return switch (detail) {
    AsyncData(value: final d?) => DetailLoaded(
      d,
      matchups: switch (chart) {
        AsyncData(value: final c) => _calculateMatchups(
          defenderTypes: d.pokemon.types,
          chart: c,
        ),
        _ => null,
      },
    ),
    AsyncData() => DetailUnavailable(
      offline: availability == ServiceAvailability.offline,
    ),
    AsyncError(:final error) => DetailError(
      error is Failure ? error : CacheFailure(debugMessage: '$error'),
    ),
    _ => const DetailLoading(),
  };
}

// providers

final pokemonDetailStreamProvider = StreamProvider.autoDispose
    .family<PokemonDetail?, int>(
      //uno para cada pokemon
      (ref, id) {
        final repository = ref.watch(pokemonRepositoryProvider);

        ref.listen<ServiceAvailability>(serviceAvailabilityProvider, (
          previous,
          next,
        ) {
          if (previous != ServiceAvailability.online &&
              next == ServiceAvailability.online) {
            unawaited(repository.refreshPokemonDetail(id));
          }
        });
        return repository.watchPokemonDetail(id);
      },
    );

final typeChartProvider = StreamProvider<TypeChart>(
  (ref) => ref.watch(pokemonRepositoryProvider).watchTypeChart(),
);

final pokemonDetailStateProvider = Provider.autoDispose
    .family<PokemonDetailState, int>(
      (ref, id) => resolvePokemonDetailState(
        detail: ref.watch(pokemonDetailStreamProvider(id)),
        chart: ref.watch(typeChartProvider),
        availability: ref.watch(serviceAvailabilityProvider),
      ),
    );

//
void refreshPokemonDetail(WidgetRef ref, int id) =>
    unawaited(ref.read(pokemonRepositoryProvider).refreshPokemonDetail(id));
