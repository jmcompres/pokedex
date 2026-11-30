import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'settingsRepositoryProvider no está conectado, falta el override en bootstrap.dart (presentación no importa a data)',
  ),
);
