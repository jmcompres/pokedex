import 'package:equatable/equatable.dart';

import 'pokemon_detail.dart';

class EvolutionNode extends Equatable {
  const EvolutionNode({
    required this.species,
    required this.steps,
    required this.children,
  });

  final EvolutionSpecies species;
  final List<EvolutionStep> steps; //formas de llegar a esta especie
  final List<EvolutionNode> children;

  @override
  List<Object?> get props => [species, steps, children];
}

EvolutionNode? buildEvolutionTree(
  List<EvolutionSpecies> chain,
  List<EvolutionStep> steps,
) {
  if (chain.isEmpty) return null;

  final speciesById = {for (final s in chain) s.id: s};

  //formas de llegaar a cada especie y especies que salen de cada una
  final stepsInto = <int, List<EvolutionStep>>{};
  final childrenOf = <int, List<int>>{};
  for (final step in steps) {
    stepsInto.putIfAbsent(step.toSpeciesId, () => []).add(step);
    final hijos = childrenOf.putIfAbsent(step.fromSpeciesId, () => []);
    if (!hijos.contains(step.toSpeciesId)) hijos.add(step.toSpeciesId);
  }

  final root = chain.firstWhere(
    (s) => !stepsInto.containsKey(s.id),
    orElse: () => chain.first,
  );

  EvolutionNode build(int id, Set<int> visitados) {
    final hijos = [
      for (final childId in childrenOf[id] ?? const <int>[])
        if (speciesById.containsKey(childId) && !visitados.contains(childId))
          build(childId, {...visitados, childId}),
    ];

    return EvolutionNode(
      species: speciesById[id]!,
      steps: List.unmodifiable(stepsInto[id] ?? const []),
      children: List.unmodifiable(hijos),
    );
  }

  return build(root.id, {root.id});
}
