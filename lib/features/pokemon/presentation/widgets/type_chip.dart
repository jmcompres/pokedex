import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';

import '../theme/type_colors.dart';

class TypeChip extends StatelessWidget {
  const TypeChip({super.key, required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    final colors = typeColorsOf(
      type.name,
      brightness: Theme.of(context).brightness,
    );
    final label = localizedName(
      context,
      fallbackEn: type.name,
      spanish: type.nameEs,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.border),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: colors.text,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
