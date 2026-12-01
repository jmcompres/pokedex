import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';

const _tag = 'pokemon-artwork-catalog-1';

Future<void> _pumpDosPantallas(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(
                  body: Center(
                    child: PokemonArtworkHero(
                      tag: _tag,
                      child: SizedBox.square(
                        key: Key('destino'),
                        dimension: 200,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child: const PokemonArtworkHero(
              tag: _tag,
              child: SizedBox.square(key: Key('origen'), dimension: 64),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('el tag cambia según la pestaña de origen', () {
    expect(
      pokemonArtworkHeroTag(DetailOrigin.catalog, 25),
      isNot(pokemonArtworkHeroTag(DetailOrigin.favorites, 25)),
    );
  });

  testWidgets('durante el vuelo se ve la imagen de la tarjeta', (tester) async {
    await _pumpDosPantallas(tester);

    await tester.tap(find.byKey(const Key('origen')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.descendant(
        of: find.byType(FittedBox),
        matching: find.byKey(const Key('origen')),
      ),
      findsOneWidget,
    );

    await tester.pumpAndSettle();
    expect(find.byType(FittedBox), findsNothing);
    expect(find.byKey(const Key('destino')), findsOneWidget);
  });

  testWidgets('con animaciones reducidas no hay vuelo', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _pumpDosPantallas(tester);

    await tester.tap(find.byKey(const Key('origen')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(FittedBox), findsNothing);

    await tester.pumpAndSettle();
    expect(find.byKey(const Key('destino')), findsOneWidget);
  });
}
