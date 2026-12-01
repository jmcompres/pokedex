import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_card_screen.dart';
import 'package:pokedex/features/pokemon/presentation/share/card_artwork.dart';
import 'package:pokedex/features/pokemon/presentation/share/share_card.dart';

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

class _Compartido {
  _Compartido(this.png, this.fileName, this.text);
  final Uint8List png;
  final String fileName;
  final String text;
}

void main() {
  late List<_Compartido> compartidos;

  setUp(() => compartidos = []);

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cardArtworkLoaderProvider.overrideWithValue((images) async => null),
          shareCardProvider.overrideWithValue(({
            required png,
            required fileName,
            required text,
          }) async {
            compartidos.add(_Compartido(png, fileName, text));
          }),
        ],
        child: const MaterialApp(home: PokemonCardScreen(pokemon: _pikachu)),
      ),
    );
    await tester.pump();
  }

  testWidgets('muestra la tarjeta con su descripción y habilita compartir', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.byType(PokemonCardScreen), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp(r'^Pikachu \(#0025\) · Tipo: Eléctrico')),
      findsOneWidget,
    );
    final boton = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(boton.onPressed, isNotNull);
  });

  testWidgets('compartir genera el PNG y lo pasa con nombre y texto', (
    tester,
  ) async {
    await pumpScreen(tester);

    await tester.tap(find.text('Compartir imagen'));
    for (var i = 0; i < 10 && compartidos.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }

    expect(compartidos, hasLength(1));
    final compartido = compartidos.single;
    expect(compartido.png.sublist(0, 4), [137, 80, 78, 71]);
    expect(compartido.fileName, 'pokemon-25.png');
    expect(compartido.text, contains('Pikachu (#0025)'));
    expect(compartido.text, contains('Total de estadísticas base: 320'));
  });
}
