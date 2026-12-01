import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/features/pokemon/domain/entities/catalog_query.dart';
import 'package:pokedex/features/pokemon/domain/entities/generation_option.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';

const _barBackground = Color(0xFFFFFFFF);
const _barBorder = Color(0xFFE2E6EE);
const _accentNavy = Color(0xFF274C7F);
const _chipBackground = Color(0xFFF3F6FA);

class CatalogFilterBar extends ConsumerStatefulWidget {
  const CatalogFilterBar({super.key});

  @override
  ConsumerState<CatalogFilterBar> createState() => _CatalogFilterBarState();
}

class _CatalogFilterBarState extends ConsumerState<CatalogFilterBar> {
  late final TextEditingController _searchController;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    final initialSearch = ref.read(catalogQueryProvider).searchQuery;
    _searchController = TextEditingController(text: initialSearch);
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _syncControllerText(String nextText) {
    if (_searchController.text == nextText) return;
    if (_focusNode.hasFocus && nextText.isNotEmpty) return;
    _searchController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: nextText.length),
    );
  }

  Future<void> _openFiltersSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _FiltersBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<CatalogQuery>(catalogQueryProvider, (_, next) {
      _syncControllerText(next.searchQuery);
    });

    final query = ref.watch(catalogQueryProvider);
    final activeFilterCount = query.typeIds.length + query.generationIds.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(
        color: _barBackground,
        border: Border(bottom: BorderSide(color: _barBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('catalog_search_field'),
            controller: _searchController,
            focusNode: _focusNode,
            textInputAction: TextInputAction.search,
            onChanged: (value) {
              setState(() {});
              ref.read(catalogQueryProvider.notifier).setSearchQuery(value);
            },
            decoration: InputDecoration(
              hintText: 'Buscar Pokémon por nombre...',
              hintStyle: const TextStyle(
                color: Color(0xFF7B8499),
                fontSize: 13,
              ),
              prefixIcon: const Icon(
                Icons.search,
                size: 20,
                color: Color(0xFF5A657D),
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      key: const Key('catalog_search_clear_button'),
                      tooltip: 'Limpiar búsqueda',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        ref
                            .read(catalogQueryProvider.notifier)
                            .setSearchImmediate('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: _chipBackground,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ActionChipButton(
                  key: const Key('catalog_filters_button'),
                  icon: Icons.tune,
                  label: activeFilterCount > 0
                      ? 'Filtros ($activeFilterCount)'
                      : 'Filtros',
                  highlighted: activeFilterCount > 0,
                  onTap: _openFiltersSheet,
                ),
                const SizedBox(width: 8),
                _SortMenuButton(query: query),
                if (query.hasActiveFilters) ...[
                  const SizedBox(width: 8),
                  _ActionChipButton(
                    key: const Key('catalog_quick_clear_filters'),
                    icon: Icons.filter_alt_off,
                    label: 'Limpiar',
                    highlighted: false,
                    onTap: () {
                      _searchController.clear();
                      setState(() {});
                      ref.read(catalogQueryProvider.notifier).clearFilters();
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CatalogPartialBanner extends StatelessWidget {
  const CatalogPartialBanner({
    super.key,
    required this.progress,
    this.isSyncing = false,
  });

  final ({int synced, int total}) progress;
  final bool isSyncing;

  @override
  Widget build(BuildContext context) {
    final ratio = progress.total > 0
        ? (progress.synced / progress.total).clamp(0.0, 1.0)
        : null;

    return Container(
      key: const Key('catalog_partial_banner'),
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Color(0xFFFFF8E7),
        border: Border(bottom: BorderSide(color: Color(0xFFF3DFB3))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                Icon(
                  isSyncing ? Icons.sync : Icons.info_outline,
                  size: 15,
                  color: const Color(0xFF7A4100),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Catálogo parcial: ${progress.synced} de ${progress.total} descargados',
                    style: const TextStyle(
                      color: Color(0xFF7A4100),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isSyncing)
            LinearProgressIndicator(
              value: ratio,
              minHeight: 3,
              color: const Color(0xFFD97706),
              backgroundColor: const Color(0xFFFDE68A),
            ),
        ],
      ),
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  const _ActionChipButton({
    super.key,
    required this.icon,
    required this.label,
    required this.highlighted,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = highlighted ? const Color(0xFFE7EFFA) : _chipBackground;
    final border = highlighted ? _accentNavy : const Color(0xFFD5DCE8);
    final fg = highlighted ? _accentNavy : const Color(0xFF3A4458);

    return Material(
      color: bg,
      borderRadius: const BorderRadius.all(Radius.circular(999)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(color: border),
            borderRadius: const BorderRadius.all(Radius.circular(999)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef _SortOption = ({
  CatalogSortField field,
  SortDirection direction,
  String label,
});

const _sortOptions = <_SortOption>[
  (
    field: CatalogSortField.number,
    direction: SortDirection.asc,
    label: 'Número (ascendente)',
  ),
  (
    field: CatalogSortField.number,
    direction: SortDirection.desc,
    label: 'Número (descendente)',
  ),
  (
    field: CatalogSortField.name,
    direction: SortDirection.asc,
    label: 'Nombre (A → Z)',
  ),
  (
    field: CatalogSortField.name,
    direction: SortDirection.desc,
    label: 'Nombre (Z → A)',
  ),
  (
    field: CatalogSortField.baseStatTotal,
    direction: SortDirection.desc,
    label: 'Total base (mayor a menor)',
  ),
  (
    field: CatalogSortField.baseStatTotal,
    direction: SortDirection.asc,
    label: 'Total base (menor a mayor)',
  ),
];

class _SortMenuButton extends ConsumerWidget {
  const _SortMenuButton({required this.query});

  final CatalogQuery query;

  String _shortLabel() {
    final arrow = query.sortDirection == SortDirection.asc ? '↑' : '↓';
    return switch (query.sortField) {
      CatalogSortField.number => 'Número $arrow',
      CatalogSortField.name => 'Nombre $arrow',
      CatalogSortField.baseStatTotal => 'Total base $arrow',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCustomSort =
        query.sortField != CatalogSortField.number ||
        query.sortDirection != SortDirection.asc;
    final bg = isCustomSort ? const Color(0xFFE7EFFA) : _chipBackground;
    final border = isCustomSort ? _accentNavy : const Color(0xFFD5DCE8);
    final fg = isCustomSort ? _accentNavy : const Color(0xFF3A4458);

    return PopupMenuButton<_SortOption>(
      key: const Key('catalog_sort_button'),
      tooltip: 'Ordenar catálogo',
      onSelected: (option) {
        ref
            .read(catalogQueryProvider.notifier)
            .setSort(option.field, option.direction);
      },
      itemBuilder: (context) => [
        for (final option in _sortOptions)
          PopupMenuItem<_SortOption>(
            value: option,
            child: Row(
              children: [
                Icon(
                  query.sortField == option.field &&
                          query.sortDirection == option.direction
                      ? Icons.check
                      : Icons.swap_vert,
                  size: 18,
                  color:
                      query.sortField == option.field &&
                          query.sortDirection == option.direction
                      ? _accentNavy
                      : const Color(0xFF7B8499),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    option.label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: const BorderRadius.all(Radius.circular(999)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort, size: 16, color: fg),
            const SizedBox(width: 6),
            Text(
              _shortLabel(),
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltersBottomSheet extends ConsumerWidget {
  const _FiltersBottomSheet();

  String _typeLabel(BuildContext context, PokemonType type) {
    return localizedName(context, fallbackEn: type.name, spanish: type.nameEs);
  }

  String _generationLabel(GenerationOption gen) {
    final region = gen.mainRegion;
    if (region != null && region.isNotEmpty) {
      final capRegion = '${region[0].toUpperCase()}${region.substring(1)}';
      return 'Gen ${gen.id} · $capRegion';
    }
    return 'Generación ${gen.id}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(catalogQueryProvider);
    final types = ref.watch(availableTypesProvider).value ?? const [];
    final generations =
        ref.watch(availableGenerationsProvider).value ?? const [];

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, scrollController) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Filtrar catálogo',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2B42),
                        ),
                      ),
                    ),
                    if (query.hasActiveFilters)
                      TextButton(
                        onPressed: () {
                          ref
                              .read(catalogQueryProvider.notifier)
                              .clearFilters();
                        },
                        child: const Text('Limpiar'),
                      ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: _accentNavy,
                      ),
                      child: const Text('Listo'),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tipos',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3A4458),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (types.isEmpty)
                        const Text(
                          'Aún no hay tipos descargados.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7B8499),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final type in types)
                              FilterChip(
                                label: Text(_typeLabel(context, type)),
                                selected: query.typeIds.contains(type.id),
                                onSelected: (_) {
                                  ref
                                      .read(catalogQueryProvider.notifier)
                                      .toggleType(type.id);
                                },
                              ),
                          ],
                        ),
                      const SizedBox(height: 18),
                      const Text(
                        'Generación',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF3A4458),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (generations.isEmpty)
                        const Text(
                          'Aún no hay generaciones descargadas.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF7B8499),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final gen in generations)
                              FilterChip(
                                label: Text(_generationLabel(gen)),
                                selected: query.generationIds.contains(gen.id),
                                onSelected: (_) {
                                  ref
                                      .read(catalogQueryProvider.notifier)
                                      .toggleGeneration(gen.id);
                                },
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
