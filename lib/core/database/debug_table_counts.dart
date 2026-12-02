import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/core/database/app_database.dart';
import 'package:pokedex/core/database/database_providers.dart';

const debugTrackedTables = <String>[
  'pokemon',
  'pokemon_species',
  'type',
  'pokemon_type',
  'generation',
  'ability',
  'move',
  'favorite',
  'trivia_result',
  'user_achievement',
  'user_setting',
  'sync_metadata',
];

Future<Map<String, int>> queryDebugTableCounts(AppDatabase db) async {
  final counts = <String, int>{};
  for (final table in debugTrackedTables) {
    final row = await db
        .customSelect('SELECT COUNT(*) AS row_count FROM $table')
        .getSingle();
    counts[table] = row.read<int>('row_count');
  }
  return counts;
}

final debugTableCountsProvider = FutureProvider<Map<String, int>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return queryDebugTableCounts(db);
});
