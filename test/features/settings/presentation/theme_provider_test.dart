import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/features/settings/data/datasources/local/user_setting_dao.dart';
import 'package:pokedex/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:pokedex/features/settings/domain/entities/app_settings.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';
import 'package:pokedex/features/settings/presentation/providers/theme_provider.dart';

void main() {
  group('ThemeProvider (PFL-32, RF-COM-06)', () {
    test('usa ThemeMode.system por defecto y recuerda ThemeMode.dark tras reiniciar', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = SettingsRepositoryImpl(UserSettingDao(db));

      final container1 = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      );
      final sub1 = container1.listen(
        flutterThemeModeProvider,
        (_, _) {},
        fireImmediately: true,
      );
      expect(sub1.read(), ThemeMode.system);

      await repo.set(Preferences.theme, AppThemeMode.dark);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(sub1.read(), ThemeMode.dark);
      container1.dispose();

      final container2 = ProviderContainer(
        overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container2.dispose);
      final sub2 = container2.listen(
        flutterThemeModeProvider,
        (_, _) {},
        fireImmediately: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(container2.read(appThemeModeProvider), AppThemeMode.dark);
      expect(sub2.read(), ThemeMode.dark);
    });
  });
}
