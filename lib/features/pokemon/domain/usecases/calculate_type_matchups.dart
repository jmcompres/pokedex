import 'package:equatable/equatable.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/entities/type_chart.dart';

class TypeMatchups extends Equatable {
  const TypeMatchups(this.byMultiplier);

  final Map<double, List<PokemonType>> byMultiplier;

  List<PokemonType> at(double multiplier) =>
      byMultiplier[multiplier] ?? const [];

  @override
  List<Object?> get props => [byMultiplier];
}

class CalculateTypeMatchups {
  const CalculateTypeMatchups();

  static const groups = [4.0, 2.0, 0.5, 0.25, 0.0];

  TypeMatchups call({
    required List<PokemonType> defenderTypes,
    required TypeChart chart,
  }) {
    final result = {for (final g in groups) g: <PokemonType>[]};

    for (final atacker in chart.types) {
      double multiplier = 1.0;
      for (final defender in defenderTypes) {
        multiplier *= chart.factorOf(atacker.id, defender.id) / 100;
      }
      result[multiplier]?.add(atacker);
    }

    return TypeMatchups({
      for (final entry in result.entries)
        entry.key: List.unmodifiable(entry.value),
    });
  }
}
