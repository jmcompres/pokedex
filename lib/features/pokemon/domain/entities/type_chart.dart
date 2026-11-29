import 'package:equatable/equatable.dart';

import 'pokemon_type.dart';

class TypeChart extends Equatable {
  const TypeChart({required this.types, required this.factors});

  final List<PokemonType> types;
  final Map<(int, int), int> factors;

  int factorOf(int attackingTypeId, int defendingTypeId) =>
      factors[(attackingTypeId, defendingTypeId)] ?? 100;

  @override
  List<Object?> get props => [types, factors];
}
