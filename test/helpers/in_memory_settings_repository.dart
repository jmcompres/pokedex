import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

class InMemorySettingsRepository implements SettingsRepository {
  final Map<String, String> _values = {};
  int setCalls = 0;

  @override
  Stream<T> watch<T>(Preference<T> preference) {
    final raw = _values[preference.key];
    final decoded = raw == null
        ? preference.defaultValue
        : (preference.decode(raw) ?? preference.defaultValue);
    return Stream<T>.value(decoded);
  }

  @override
  Future<void> set<T>(Preference<T> preference, T value) async {
    setCalls++;
    _values[preference.key] = preference.encode(value);
  }
}
