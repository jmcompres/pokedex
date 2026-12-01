import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/presentation/motion.dart';

void main() {
  testWidgets('motionDuration devuelve cero si el sistema reduce animaciones', (
    tester,
  ) async {
    Future<Duration> medir({required bool reducir}) async {
      late Duration resultado;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(disableAnimations: reducir),
          child: Builder(
            builder: (context) {
              resultado = motionDuration(
                context,
                const Duration(milliseconds: 300),
              );
              return const SizedBox();
            },
          ),
        ),
      );
      return resultado;
    }

    expect(await medir(reducir: false), const Duration(milliseconds: 300));
    expect(await medir(reducir: true), Duration.zero);
  });

  testWidgets(
    'la transición de página se apaga si el sistema reduce animaciones',
    (tester) async {
      const builder = ReducedMotionPageTransitionsBuilder(
        FadeUpwardsPageTransitionsBuilder(),
      );
      final route = MaterialPageRoute<void>(builder: (_) => const SizedBox());
      const pagina = SizedBox(key: Key('pagina'));

      Future<Widget> construir({required bool reducir}) async {
        late Widget resultado;
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reducir),
            child: Builder(
              builder: (context) {
                resultado = builder.buildTransitions(
                  route,
                  context,
                  kAlwaysCompleteAnimation,
                  kAlwaysDismissedAnimation,
                  pagina,
                );
                return const SizedBox();
              },
            ),
          ),
        );
        return resultado;
      }

      expect(await construir(reducir: true), same(pagina));
      expect(await construir(reducir: false), isNot(same(pagina)));
    },
  );
}
