import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';

enum MoveMethodFilter {
  levelUp('level-up', 'Nivel'),
  machine('machine', 'MT'),
  tutor('tutor', 'Tutor'),
  egg('egg', 'Huevo');

  const MoveMethodFilter(this.apiName, this.label);

  final String apiName;
  final String label;
}

enum MoveSort { level, name }

//moviemientos de un juego y un method, ordenados
List<PokemonMove> filterMoves(
  List<PokemonMove> moves, {
  required int versionGroupId,
  required MoveMethodFilter method,
  required MoveSort sort,
}) {
  final resultado = moves
      .where(
        (m) =>
            m.versionGroupId == versionGroupId &&
            m.learnMethod == method.apiName,
      )
      .toList();

  int porNombre(PokemonMove a, PokemonMove b) =>
      (a.nameEs ?? a.name).compareTo(b.nameEs ?? b.name);

  int porNivel(PokemonMove a, PokemonMove b) {
    final c = a.level.compareTo(b.level);
    return c != 0 ? c : porNombre(a, b);
  }

  resultado.sort(sort == MoveSort.level ? porNivel : porNombre);
  return List.unmodifiable(resultado);
}

int? defaultVersionGroup(List<VersionGroup> available, {int? preferred}) {
  //el preferido es según las settings
  if (available.isEmpty) return null;
  final preferidoExiste = available.any((vg) => vg.id == preferred);
  return preferidoExiste ? preferred : available.last.id;
}
