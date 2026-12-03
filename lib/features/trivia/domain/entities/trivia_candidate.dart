import 'package:equatable/equatable.dart';

class TriviaCandidate extends Equatable {
  const TriviaCandidate({
    required this.pokemonId,
    required this.name,
    required this.imageUrl,
  });

  final int pokemonId;
  final String name;
  final String imageUrl;

  @override
  List<Object?> get props => [pokemonId, name, imageUrl];
}
