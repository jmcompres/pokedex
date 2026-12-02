import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/presentation/motion.dart';
import 'package:pokedex/core/presentation/placeholder_view.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/core/presentation/responsive/breakpoints.dart';
import 'package:pokedex/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_detail.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/domain/usecases/calculate_type_matchups.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/moves_filter.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_detail_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/pokemon_moves_controller.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';
import 'package:pokedex/features/pokemon/presentation/screens/pokemon_card_screen.dart';
import 'package:pokedex/features/pokemon/presentation/theme/type_colors.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/abilities_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/evolution_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/detail/moves_section.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/type_chip.dart';

class PokemonDetailScreen extends ConsumerStatefulWidget {
  const PokemonDetailScreen({
    super.key,
    required this.pokemonId,
    this.origin = DetailOrigin.catalog,
    this.initialPokemon,
  });

  final int pokemonId;
  final DetailOrigin origin;
  final Pokemon? initialPokemon;

  @override
  ConsumerState<PokemonDetailScreen> createState() =>
      _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends ConsumerState<PokemonDetailScreen> {
  late int _selecteId = widget.pokemonId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(pokemonDetailStateProvider(_selecteId));

    final preview = _selecteId == widget.pokemonId
        ? widget.initialPokemon
        : null;
    final heroTag = pokemonArtworkHeroTag(widget.origin, widget.pokemonId);

    final title = switch (state) {
      DetailLoaded(:final detail) => displayName(detail.pokemon.name),
      DetailLoading() when preview != null => displayName(preview.name),
      _ => 'Pokémon #${_selecteId.toString().padLeft(4, '0')}',
    };

    final scaffold = PokedexScaffold(
      title: title,
      actions: [
        if (state is DetailLoaded) ...[
          IconButton(
            tooltip: l10n?.detailShareCardTooltip ?? 'Compartir tarjeta',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute<void>(
                fullscreenDialog: true,
                builder: (_) =>
                    PokemonCardScreen(pokemon: state.detail.pokemon),
              ),
            ),
          ),
          FavoriteButton(pokemonId: _selecteId, inactiveColor: Colors.white),
        ],
      ],
      body: switch (state) {
        DetailLoading() when preview != null => _DetailContent(
          pokemon: preview,
          detail: null,
          matchups: null,
          heroTag: heroTag,
          onRefresh: () async => refreshPokemonDetail(ref, _selecteId),
          onVarietySelected: (id) => setState(() => _selecteId = id),
        ),
        DetailLoading() => Center(
          child: CircularProgressIndicator(
            semanticsLabel: l10n?.detailLoadingSemantics ?? 'Cargando Pokémon',
          ),
        ),
        DetailLoaded(:final detail, :final matchups) => _DetailContent(
          pokemon: detail.pokemon,
          detail: detail,
          matchups: matchups,
          heroTag: heroTag,
          onRefresh: () async => refreshPokemonDetail(ref, _selecteId),
          onVarietySelected: (id) => setState(() => _selecteId = id),
        ),
        DetailUnavailable(offline: true) => PlaceholderView(
          icon: Icons.wifi_off_outlined,
          title: l10n?.detailOfflineTitle ?? 'Sin datos offline',
          message: l10n?.detailOfflineMessage ?? 'Este Pokémon todavía no está guardado en el dispositivo. Conéctate a internet para descargarlo.',
        ),
        DetailUnavailable() => PlaceholderView(
          icon: Icons.search_off_outlined,
          title: l10n?.detailUnavailableTitle ?? 'Pokémon no disponible',
          message:
              l10n?.detailUnavailableMessage ??
              'Este Pokémon todavía no está en el catálogo local.',
        ),
        DetailError() => PlaceholderView(
          icon: Icons.error_outline,
          title: l10n?.detailErrorTitle ?? 'No se pudo cargar el detalle',
          message:
              l10n?.detailErrorMessage ??
              'Ocurrió un error al leer los datos guardados.',
        ),
      },
    );

    final activePokemon = switch (state) {
      DetailLoaded(:final detail) => detail.pokemon,
      _ => preview,
    };
    final dynamicTheme = activePokemon == null
        ? Theme.of(context)
        : AppTheme.forTypeSeed(
            typeSeedColorOf(
              activePokemon.types.isEmpty
                  ? 'normal'
                  : activePokemon.types.first.name,
            ),
            brightness: Theme.of(context).brightness,
          );

    return Theme(data: dynamicTheme, child: scaffold);
  }
}

class _DetailContent extends ConsumerStatefulWidget {
  const _DetailContent({
    required this.pokemon,
    required this.detail,
    required this.matchups,
    required this.heroTag,
    required this.onRefresh,
    required this.onVarietySelected,
  });

  final Pokemon pokemon;
  final PokemonDetail? detail;
  final TypeMatchups? matchups;
  final Object heroTag;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onVarietySelected;

  @override
  ConsumerState<_DetailContent> createState() => _DetailContentState();
}

class _DetailContentState extends ConsumerState<_DetailContent> {
  MoveMethodFilter _method = MoveMethodFilter.levelUp;
  MoveSort _sort = MoveSort.level;

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;
    final types = pokemon.types;
    final colors = typeColorsOf(
      types.isEmpty ? 'normal' : types.first.name,
      brightness: Theme.of(context).brightness,
    );

    final header = SliverToBoxAdapter(
      child: Container(
        color: colors.background,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: _IdentifyHeader(
          pokemon: pokemon,
          heroTag: widget.heroTag,
          colors: colors,
        ),
      ),
    );

    final detail = widget.detail;

    final preferido = switch (ref.watch(preferredVersionGroupProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final versionGroup = detail == null
        ? null
        : defaultVersionGroup(detail.versionGroups, preferred: preferido);

    final moves = detail == null || versionGroup == null
        ? const <PokemonMove>[]
        : filterMoves(
            detail.moves,
            versionGroupId: versionGroup,
            method: _method,
            sort: _sort,
          );

    final typesById = switch (ref.watch(typeChartProvider)) {
      AsyncData(:final value) => {for (final t in value.types) t.id: t},
      _ => const <int, PokemonType>{},
    };

    final l10n = AppLocalizations.of(context);
    final movesSlivers = detail == null
        ? const <Widget>[]
        : <Widget>[
            if (!detail.isDownloaded)
              _SliverMessage(
                l10n?.detailPendingDownload ?? 'Pendiente de descarga',
              )
            else if (versionGroup == null)
              _SliverMessage(
                l10n?.detailNoMoves ??
                    'Este Pokémon no tiene movimientos registrados.',
              )
            else ...[
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverToBoxAdapter(
                  child: MovesHeader(
                    versionGroups: detail.versionGroups,
                    selectedVersionGroup: versionGroup,
                    onVersionGroupChanged: (id) =>
                        setPreferredVersionGroup(ref, id),
                    method: _method,
                    onMethodChanged: (m) => setState(() => _method = m),
                    sort: _sort,
                    onSortChanged: (s) => setState(() => _sort = s),
                    count: moves.length,
                  ),
                ),
              ),
              if (moves.isEmpty)
                _SliverMessage(
                  l10n?.detailNoMovesForMethod ??
                      'Sin movimientos con este método en este juego.',
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList.builder(
                    itemCount: moves.length,
                    itemBuilder: (context, index) {
                      final move = moves[index];
                      return MoveTile(
                        move: move,
                        type: typesById[move.typeId],
                        showLevel: _method == MoveMethodFilter.levelUp,
                      );
                    },
                  ),
                ),
            ],
          ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= kDetailTwoColumnBreakpoint) {
          return Row(
            key: const Key('detail_two_column_layout'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('detail_left_scroll'),
                  padding: const EdgeInsets.fromLTRB(16, 16, 8, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: colors.background,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                        child: _IdentifyHeader(
                          pokemon: pokemon,
                          heroTag: widget.heroTag,
                          colors: colors,
                        ),
                      ),
                      if (detail != null) ...[
                        if (detail.varieties.length > 1) ...[
                          _SectionTitle(l10n?.detailSectionForms ?? 'Formas'),
                          _VarietiesSelector(
                            varieties: detail.varieties,
                            selectedId: detail.pokemon.id,
                            onSelected: widget.onVarietySelected,
                          ),
                        ],
                        _StatsSection(
                          stats: detail.pokemon.baseStats,
                          color: colors.text,
                        ),
                        _MetadataSection(detail: detail),
                      ],
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 6,
                child: detail == null
                    ? Center(
                        child: CircularProgressIndicator(
                          semanticsLabel:
                              l10n?.detailLoadingSemantics ??
                              'Cargando Pokémon',
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: widget.onRefresh,
                        child: CustomScrollView(
                          key: const PageStorageKey<String>(
                            'detail_right_scroll',
                          ),
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _SectionTitle(
                                      l10n?.detailSectionAbilities ??
                                          'Habilidades',
                                    ),
                                    AbilitiesSection(detail: detail),
                                    _MatchupsSection(matchups: widget.matchups),
                                    _SectionTitle(
                                      l10n?.detailSectionEvolutions ??
                                          'Evoluciones',
                                    ),
                                    EvolutionSection(detail: detail),
                                    if (detail.versionGroups.isNotEmpty) ...[
                                      _SectionTitle(
                                        l10n?.detailSectionGames ?? 'Juegos',
                                      ),
                                      _GamesSection(
                                        versionGroups: detail.versionGroups,
                                      ),
                                    ],
                                    _SectionTitle(
                                      l10n?.detailSectionMoves ?? 'Movimientos',
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            ...movesSlivers,
                            const SliverToBoxAdapter(
                              child: SizedBox(height: 24),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: widget.onRefresh,
          child: CustomScrollView(
            key: const PageStorageKey<String>('detail_single_scroll'),
            slivers: [
              header,
              if (detail == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(
                      semanticsLabel:
                          l10n?.detailLoadingSemantics ?? 'Cargando Pokémon',
                    ),
                  ),
                )
              else ...[
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (detail.varieties.length > 1) ...[
                          _SectionTitle(l10n?.detailSectionForms ?? 'Formas'),
                          _VarietiesSelector(
                            varieties: detail.varieties,
                            selectedId: detail.pokemon.id,
                            onSelected: widget.onVarietySelected,
                          ),
                        ],
                        _StatsSection(
                          stats: detail.pokemon.baseStats,
                          color: colors.text,
                        ),
                        _SectionTitle(
                          l10n?.detailSectionAbilities ?? 'Habilidades',
                        ),
                        AbilitiesSection(detail: detail),
                        _MatchupsSection(matchups: widget.matchups),
                        _SectionTitle(
                          l10n?.detailSectionEvolutions ?? 'Evoluciones',
                        ),
                        EvolutionSection(detail: detail),
                        _MetadataSection(detail: detail),
                        if (detail.versionGroups.isNotEmpty) ...[
                          _SectionTitle(l10n?.detailSectionGames ?? 'Juegos'),
                          _GamesSection(versionGroups: detail.versionGroups),
                        ],
                        _SectionTitle(
                          l10n?.detailSectionMoves ?? 'Movimientos',
                        ),
                      ],
                    ),
                  ),
                ),
                ...movesSlivers,
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SliverMessage extends StatelessWidget {
  const _SliverMessage(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(child: Text(text)),
    );
  }
}

class _IdentifyHeader extends StatefulWidget {
  const _IdentifyHeader({
    required this.pokemon,
    required this.heroTag,
    required this.colors,
  });

  final Pokemon pokemon;
  final Object heroTag;
  final TypeColors colors;

  @override
  State<_IdentifyHeader> createState() => _IdentifyHeaderState();
}

class _IdentifyHeaderState extends State<_IdentifyHeader> {
  bool _shiny = false;

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;
    final number = '#${pokemon.nationalDexNumber.toString().padLeft(4, '0')}';
    final canShiny = pokemon.images.hasShiny;

    return Column(
      children: [
        Stack(
          children: [
            Center(
              child: PokemonArtworkHero(
                tag: widget.heroTag,
                child: AnimatedSwitcher(
                  duration: motionDuration(
                    context,
                    const Duration(milliseconds: 300),
                  ),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(
                        begin: 0.85,
                        end: 1,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: PokemonArtwork(
                    key: ValueKey('${pokemon.id}-${_shiny && canShiny}'),
                    images: pokemon.images,
                    shiny: _shiny && canShiny,
                    semanticsLabel: _shiny && canShiny
                        ? (AppLocalizations.of(context)?.detailArtworkSemantics(
                                displayName(pokemon.name),
                              ) ??
                              'Ilutración shiny de ${displayName(pokemon.name)}')
                        : (AppLocalizations.of(context)?.detailArtworkSemantics(
                                displayName(pokemon.name),
                              ) ??
                              'Ilutración de ${displayName(pokemon.name)}'),
                  ),
                ),
              ),
            ),
            if (canShiny)
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  tooltip:
                      AppLocalizations.of(context)?.detailShinyToggleTooltip ??
                      (_shiny
                          ? 'Ver apariencia normal'
                          : 'Ver apariencia shiny'),
                  isSelected: _shiny,
                  icon: const Icon(Icons.auto_awesome_outlined),
                  selectedIcon: const Icon(Icons.auto_awesome),
                  onPressed: () {
                    if (!_shiny) {
                      warmUpArtwork(context, pokemon.images, shiny: true);
                    }
                    setState(() => _shiny = !_shiny);
                  },
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(number, style: TextStyle(fontSize: 14, color: widget.colors.text)),
        Text(
          displayName(pokemon.name),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, children: [_AppearingTypeChips(types: pokemon.types)]),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 12),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.stats, required this.color});

  final BaseStats stats;
  final Color color;

  static const _max = 255;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n?.detailStatHp ?? 'PS', stats.hp),
      (l10n?.detailStatAttack ?? 'Ataque', stats.attack),
      (l10n?.detailStatDefense ?? 'Defensa', stats.defense),
      (l10n?.detailStatSpAtk ?? 'At. Esp.', stats.specialAttack),
      (l10n?.detailStatSpDef ?? 'Def. Esp.', stats.specialDefense),
      (l10n?.detailStatSpeed ?? 'Velocidad', stats.speed),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n?.detailSectionStats ?? 'Estadísticas base'),
        for (final (label, value) in rows)
          _StatRow(label: label, value: value, max: _max, color: color),
        const SizedBox(height: 8),
        Text(
          l10n?.detailStatsTotal(stats.total) ?? 'Total: ${stats.total}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.max,
    required this.color,
  });

  final String label;
  final int value;
  final int max;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final percent = ((value / max) * 100);
    final percentText = NumberFormat(
      '0.0',
      Localizations.localeOf(context).toLanguageTag(),
    ).format(percent);

    return Semantics(
      label:
          AppLocalizations.of(context)
              ?.detailStatSemantics(label, value, percentText, max) ??
          '$label: $value, $percentText por ciento del máximo de $max',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            SizedBox(width: 80, child: Text(label)),
            SizedBox(
              width: 36,
              child: Text(
                '$value',
                textAlign: TextAlign.end,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (value / max).clamp(0, 1),
                  minHeight: 8,
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.15),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 40,
              child: Text(
                '$percentText%',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchupsSection extends StatelessWidget {
  const _MatchupsSection({required this.matchups});

  final TypeMatchups? matchups;

  String _labelFor(AppLocalizations? l10n, double multiplier) {
    return switch (multiplier) {
      4.0 => l10n?.detailMatchupWeak4 ?? '×4 Muy débil',
      2.0 => l10n?.detailMatchupWeak2 ?? '×2 Débil',
      0.5 => l10n?.detailMatchupResistHalf ?? '×½ Resiste',
      0.25 => l10n?.detailMatchupResistQuarter ?? '×¼ Resiste mucho',
      _ => l10n?.detailMatchupImmune ?? '×0 Inmune',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final matchups = this.matchups;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          l10n?.detailSectionMatchups ?? 'Debilidades y Resistencias',
        ),
        if (matchups == null)
          const Text('...')
        else
          for (final multiplier in CalculateTypeMatchups.groups)
            if (matchups.at(multiplier).isNotEmpty)
              _MatchupGroup(
                label: _labelFor(l10n, multiplier),
                types: matchups.at(multiplier),
              ),
      ],
    );
  }
}

class _MatchupGroup extends StatelessWidget {
  const _MatchupGroup({required this.label, required this.types});

  final String label;
  final List<PokemonType> types;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final type in types) TypeChip(type: type)],
          ),
        ],
      ),
    );
  }
}

class _MetadataSection extends StatelessWidget {
  const _MetadataSection({required this.detail});

  final PokemonDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final eggGroups = detail.eggGroups
        .map(
          (g) => localizedName(context, fallbackEn: g.name, spanish: g.nameEs),
        )
        .join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n?.detailSectionMetadata ?? 'Datos'),
        _MetadataRow(
          label: l10n?.detailMetadataHeight ?? 'Altura',
          value: _formatHeight(detail.height),
        ),
        _MetadataRow(
          label: l10n?.detailMetadataWeight ?? 'Peso',
          value: _formatWeight(detail.weight),
        ),
        _MetadataRow(
          label: l10n?.detailMetadataEggGroups ?? 'Grupos huevo',
          value: !detail.isDownloaded
              ? (l10n?.detailPendingDownload ?? 'Pendiente de descarga')
              : (eggGroups.isEmpty ? '-' : eggGroups),
        ),
      ],
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _VarietiesSelector extends StatelessWidget {
  const _VarietiesSelector({
    required this.varieties,
    required this.selectedId,
    required this.onSelected,
  });

  final List<PokemonVariety> varieties;
  final int selectedId;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in varieties)
          ChoiceChip(
            label: Text(displayName(v.name)),
            selected: v.id == selectedId,
            onSelected: (_) => onSelected(v.id),
          ),
      ],
    );
  }
}

class _GamesSection extends StatelessWidget {
  const _GamesSection({required this.versionGroups});

  final List<VersionGroup> versionGroups;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final vg in versionGroups)
          Chip(
            label: Text(
              displayName(vg.name),
              style: const TextStyle(fontSize: 12),
            ),
            visualDensity: VisualDensity.compact,
          ),
      ],
    );
  }
}

class _AppearingTypeChips extends StatelessWidget {
  const _AppearingTypeChips({required this.types});

  final List<PokemonType> types;

  static const _base = Duration(milliseconds: 280);
  static const _step = Duration(milliseconds: 90);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final (index, type) in types.indexed)
          TweenAnimationBuilder<double>(
            key: ValueKey(type.id),
            tween: Tween(begin: 0, end: 1),
            duration: motionDuration(context, _base + _step * index),
            curve: Interval(
              (_step * index).inMilliseconds /
                  (_base + _step * index).inMilliseconds,
              1,
              curve: Curves.easeOutBack,
            ),
            builder: (context, value, child) => Opacity(
              opacity: value.clamp(0.0, 1.0),
              child: Transform.scale(scale: 0.6 + 0.4 * value, child: child),
            ),
            child: TypeChip(type: type),
          ),
      ],
    );
  }
}

String _formatHeight(int? decimeters) =>
    decimeters == null ? '—' : '${_decimal(decimeters / 10)} m';

String _formatWeight(int? hectograms) =>
    hectograms == null ? '—' : '${_decimal(hectograms / 10)} kg';

String _decimal(double value) => value.toStringAsFixed(1).replaceAll('.', ',');
