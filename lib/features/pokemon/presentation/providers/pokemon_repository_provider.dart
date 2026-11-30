import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/domain/repositories/pokemon_repository.dart';

final pokemonRepositoryProvider = Provider<PokemonRepository>(
  (ref) => throw UnimplementedError(
    'pokemonRepositoryProvider no está conectado, falta el override en bootstrap.dart (presentación no importa a data)',
  ),
);
