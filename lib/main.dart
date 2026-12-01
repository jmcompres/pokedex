import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/router/app_router.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/features/settings/presentation/providers/language_provider.dart';

void main() {
  bootstrap(() => const PokedexApp());
}

class PokedexApp extends ConsumerWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'Pokédex Offline-First',
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ReducedMotionPageTransitionsBuilder(
              FadeUpwardsPageTransitionsBuilder(),
            ),
          },
        ),
      ),
    );
  }
}
