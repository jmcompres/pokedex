import 'package:equatable/equatable.dart';

class GenerationOption extends Equatable {
  const GenerationOption({
    required this.id,
    required this.name,
    this.mainRegion,
  });

  final int id;
  final String name;
  final String? mainRegion;

  @override
  List<Object?> get props => [id, name, mainRegion];
}
