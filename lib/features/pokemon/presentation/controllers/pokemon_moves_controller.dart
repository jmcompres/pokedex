import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';

final preferredVersionGroupProvider = StreamProvider<int>(
  (ref) =>
      ref.watch(settingsRepositoryProvider).watch(Preferences.versionGroupId),
);

void setPreferredVersionGroup(WidgetRef ref, int versionGroupId) => unawaited(
  ref
      .read(settingsRepositoryProvider)
      .set(Preferences.versionGroupId, versionGroupId),
);
