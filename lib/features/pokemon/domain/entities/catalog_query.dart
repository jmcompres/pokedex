import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:pokedex/features/settings/domain/entities/preference.dart';

enum CatalogSortField { number, name, baseStatTotal }

enum SortDirection { asc, desc }

class CatalogQuery extends Equatable {
  const CatalogQuery({
    this.searchQuery = '',
    this.typeIds = const [],
    this.generationIds = const [],
    this.sortField = CatalogSortField.number,
    this.sortDirection = SortDirection.asc,
  });

  factory CatalogQuery.fromJson(Map<String, dynamic> json) {
    final rawTypeIds = json['typeIds'];
    final rawGenerationIds = json['generationIds'];

    return CatalogQuery(
      searchQuery: json['searchQuery'] is String
          ? json['searchQuery'] as String
          : '',
      typeIds: rawTypeIds is List
          ? rawTypeIds.whereType<num>().map((e) => e.toInt()).toList()
          : const [],
      generationIds: rawGenerationIds is List
          ? rawGenerationIds.whereType<num>().map((e) => e.toInt()).toList()
          : const [],
      sortField:
          CatalogSortField.values.asNameMap()[json['sortField'] as String?] ??
          CatalogSortField.number,
      sortDirection:
          SortDirection.values.asNameMap()[json['sortDirection'] as String?] ??
          SortDirection.asc,
    );
  }

  final String searchQuery;
  final List<int> typeIds;
  final List<int> generationIds;
  final CatalogSortField sortField;
  final SortDirection sortDirection;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      typeIds.isNotEmpty ||
      generationIds.isNotEmpty;

  bool get isDefault =>
      !hasActiveFilters &&
      sortField == CatalogSortField.number &&
      sortDirection == SortDirection.asc;

  CatalogQuery copyWith({
    String? searchQuery,
    List<int>? typeIds,
    List<int>? generationIds,
    CatalogSortField? sortField,
    SortDirection? sortDirection,
  }) {
    return CatalogQuery(
      searchQuery: searchQuery ?? this.searchQuery,
      typeIds: typeIds ?? this.typeIds,
      generationIds: generationIds ?? this.generationIds,
      sortField: sortField ?? this.sortField,
      sortDirection: sortDirection ?? this.sortDirection,
    );
  }

  CatalogQuery clearFilters() =>
      CatalogQuery(sortField: sortField, sortDirection: sortDirection);

  Map<String, dynamic> toJson() => {
    'searchQuery': searchQuery,
    'typeIds': typeIds,
    'generationIds': generationIds,
    'sortField': sortField.name,
    'sortDirection': sortDirection.name,
  };

  @override
  List<Object?> get props => [
    searchQuery,
    typeIds,
    generationIds,
    sortField,
    sortDirection,
  ];
}

final catalogQueryPreference = Preference<CatalogQuery>(
  key: 'catalog_query',
  defaultValue: const CatalogQuery(),
  encode: (value) => jsonEncode(value.toJson()),
  decode: (raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return CatalogQuery.fromJson(decoded);
    } on FormatException {
      return null;
    }
  },
);
