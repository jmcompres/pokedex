import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/bootstrap/bootstrap.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/router/app_router.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/features/settings/presentation/providers/language_provider.dart';
import 'package:pokedex/features/settings/presentation/providers/theme_provider.dart';

void main() {
  bootstrap(() => const PokedexApp());
}

class PokedexApp extends ConsumerWidget {
  const PokedexApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(appLocaleProvider);
    final themeMode = ref.watch(flutterThemeModeProvider);

    return MaterialApp.router(
      title: 'Pokédex Offline-First',
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ReducedMotionPageTransitionsBuilder(
              FadeUpwardsPageTransitionsBuilder(),
            ),
          },
        ),
      ),
      darkTheme: AppTheme.dark.copyWith(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ReducedMotionPageTransitionsBuilder(
              FadeUpwardsPageTransitionsBuilder(),
            ),
          },
        ),
      ),
      themeMode: themeMode,
    );
  }
}
