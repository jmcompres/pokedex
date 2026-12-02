import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/presentation/theme/type_colors.dart';

const _types = [
  'normal',
  'fire',
  'water',
  'electric',
  'grass',
  'ice',
  'fighting',
  'poison',
  'ground',
  'flying',
  'psychic',
  'bug',
  'rock',
  'ghost',
  'dragon',
  'dark',
  'steel',
  'fairy',
];

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

void main() {
  for (final brightness in Brightness.values) {
    test(
      'el texto de cada tipo sobre su fondo cumple 4,5:1 (${brightness.name}, RNF-ACC-02)',
      () {
        for (final type in _types) {
          final colors = typeColorsOf(type, brightness: brightness);
          expect(
            _contrast(colors.text, colors.background),
            greaterThanOrEqualTo(4.5),
            reason: type,
          );
        }
      },
    );
  }
}
