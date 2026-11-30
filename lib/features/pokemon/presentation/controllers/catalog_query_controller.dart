import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/settings/presentation/providers/settings_repository_provider.dart';

final catalogSearchDebounceProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 400),
);

class CatalogQueryController extends Notifier<CatalogQuery> {
  Timer? _searchDebounceTimer;
  bool _hasUserInteracted = false;
  bool _disposed = false;

  @override
  CatalogQuery build() {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = null;
    _hasUserInteracted = false;
    _disposed = false;

    ref.onDispose(() {
      _disposed = true;
      _searchDebounceTimer?.cancel();
      _searchDebounceTimer = null;
    });

    unawaited(_restoreSavedQuery());
    return const CatalogQuery();
  }

  Future<void> _restoreSavedQuery() async {
    try {
      final saved = await ref
          .read(settingsRepositoryProvider)
          .watch(catalogQueryPreference)
          .first;
      if (_disposed || _hasUserInteracted) return;
      state = saved;
    } catch (_) {
      // Si el contenedor se cerró antes de completar la lectura, ignorar.
    }
  }

  void setSearchQuery(String value) {
    _hasUserInteracted = true;
    _searchDebounceTimer?.cancel();
    final delay = ref.read(catalogSearchDebounceProvider);
    _searchDebounceTimer = Timer(delay, () {
      if (_disposed) return;
      final next = state.copyWith(searchQuery: value);
      state = next;
      _persist(next);
    });
  }

  void setSearchImmediate(String value) {
    _hasUserInteracted = true;
    _searchDebounceTimer?.cancel();
    final next = state.copyWith(searchQuery: value);
    state = next;
    _persist(next);
  }

  void toggleType(int typeId) {
    _hasUserInteracted = true;
    final updated = List<int>.of(state.typeIds);
    if (updated.contains(typeId)) {
      updated.remove(typeId);
    } else {
      updated.add(typeId);
    }
    final next = state.copyWith(typeIds: List<int>.unmodifiable(updated));
    state = next;
    _persist(next);
  }

  void toggleGeneration(int generationId) {
    _hasUserInteracted = true;
    final updated = List<int>.of(state.generationIds);
    if (updated.contains(generationId)) {
      updated.remove(generationId);
    } else {
      updated.add(generationId);
    }
    final next = state.copyWith(generationIds: List<int>.unmodifiable(updated));
    state = next;
    _persist(next);
  }

  void setSort(CatalogSortField field, SortDirection direction) {
    _hasUserInteracted = true;
    final next = state.copyWith(sortField: field, sortDirection: direction);
    state = next;
    _persist(next);
  }

  void clearFilters() {
    _hasUserInteracted = true;
    _searchDebounceTimer?.cancel();
    final next = state.clearFilters();
    state = next;
    _persist(next);
  }

  void _persist(CatalogQuery query) {
    unawaited(
      ref
          .read(settingsRepositoryProvider)
          .set(catalogQueryPreference, query)
          .catchError((_) {}),
    );
  }
}

final catalogQueryProvider =
    NotifierProvider<CatalogQueryController, CatalogQuery>(
      CatalogQueryController.new,
    );
