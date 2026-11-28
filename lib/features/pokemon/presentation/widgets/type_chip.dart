import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';

import '../theme/type_colors.dart';

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    final colors = typeColorsOf(type.name);
    final label = type.nameEs ?? type.name;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.border),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        '${label[0].toUpperCase()}${label.substring(1)}',
        style: TextStyle(
          color: colors.text,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
