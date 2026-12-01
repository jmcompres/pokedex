import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';

final appThemeModeStreamProvider = StreamProvider<AppThemeMode>(
  (ref) => ref.watch(settingsRepositoryProvider).watch(Preferences.theme),
);

final appThemeModeProvider = Provider<AppThemeMode>((ref) {
  return switch (ref.watch(appThemeModeStreamProvider)) {
    AsyncData(:final value) => value,
    _ => AppThemeMode.system,
  };
});

final flutterThemeModeProvider = Provider<ThemeMode>((ref) {
  return switch (ref.watch(appThemeModeProvider)) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
});

Future<void> setAppThemeMode(WidgetRef ref, AppThemeMode mode) {
  return ref.read(settingsRepositoryProvider).set(Preferences.theme, mode);
}
