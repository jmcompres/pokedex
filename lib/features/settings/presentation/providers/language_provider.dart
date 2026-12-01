import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';

final appLanguageStreamProvider = StreamProvider<AppLanguage>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(Preferences.language),
);

final appLanguageProvider = Provider<AppLanguage>((ref) {
  return switch (ref.watch(appLanguageStreamProvider)) {
    AsyncData(:final value) => value,
    _ => AppLanguage.system,
  };
});

final appLocaleProvider = Provider<Locale?>((ref) {
  return switch (ref.watch(appLanguageProvider)) {
    AppLanguage.system => null,
    AppLanguage.es => const Locale('es'),
    AppLanguage.en => const Locale('en'),
  };
});

Future<void> setAppLanguage(WidgetRef ref, AppLanguage language) {
  return ref
      .read(settingsRepositoryProvider)
      .set(Preferences.language, language);
}
