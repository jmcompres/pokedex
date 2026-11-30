import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/favorites/domain/repositories/favorites_repository.dart';

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => throw UnimplementedError(
    'favoritesRepositoryProvider no está conectado, falta el override en bootstrap.dart (presentación no importa a data)',
  ),
);
