import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/share/card_capture.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_card.dart';

const _pikachu = Pokemon(
  id: 25,
  speciesId: 25,
  name: 'pikachu',
  speciesName: 'pikachu',
  isDefault: true,
  types: [PokemonType(id: 13, name: 'electric', nameEs: 'eléctrico')],
  baseStats: BaseStats(
    hp: 35,
    attack: 55,
    defense: 40,
    specialAttack: 50,
    specialDefense: 50,
    speed: 90,
  ),
  images: PokemonImages(),
);

int _u32(Uint8List b, int o) =>
    (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];

void main() {
  testWidgets('muestra nombre, número, tipos, estadísticas y el respaldo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: PokemonCard(pokemon: _pikachu)),
      ),
    );

    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('#0025'), findsOneWidget);
    expect(find.text('Eléctrico'), findsOneWidget);
    expect(find.text('Velocidad'), findsOneWidget);
    expect(find.text('320'), findsOneWidget);
    expect(find.byIcon(Icons.catching_pokemon), findsOneWidget);
  });

  testWidgets('mide lo mismo en distintos tamaños de pantalla', (tester) async {
    addTearDown(tester.view.reset);

    for (final (size, ratio) in [
      (const Size(640, 1136), 2.0),
      (const Size(1080, 2400), 3.0),
      (const Size(1600, 2560), 2.0),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = ratio;
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: FittedBox(child: PokemonCard(pokemon: _pikachu)),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(PokemonCard)), PokemonCard.size);
    }
  });

  testWidgets('el texto no crece con la letra grande del sistema', (
    tester,
  ) async {
    Future<double> altoDelNombre(double escala) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(escala)),
            child: const Center(child: PokemonCard(pokemon: _pikachu)),
          ),
        ),
      );
      return tester.getSize(find.text('Pikachu')).height;
    }

    expect(await altoDelNombre(2), await altoDelNombre(1));
  });

  testWidgets('la captura es un PNG de 1080 × 1512', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: const PokemonCard(pokemon: _pikachu),
          ),
        ),
      ),
    );

    final png = (await tester.runAsync(() => captureCardPng(key)))!;

    expect(png.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
    expect(_u32(png, 16), 1080);
    expect(_u32(png, 20), 1512);
  });
}
