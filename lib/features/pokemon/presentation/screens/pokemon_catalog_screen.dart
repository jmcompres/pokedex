import 'dart:math' show pi;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/errors/failures.dart';
import 'package:pokedex/core/presentation/pokedex_scaffold.dart';
import 'package:pokedex/core/presentation/responsive/breakpoints.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_controller.dart';
import 'package:pokedex/features/pokemon/presentation/controllers/catalog_query_controller.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/catalog_filter_bar.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_list_tile.dart';

const _listPadding = EdgeInsets.fromLTRB(12, 10, 12, 24);

typedef _Tone = ({Color foreground, Color background, Color label});

const _emptyTone = (
  foreground: Color(0xFF51647F),
  background: Color(0xFFE7EDF6),
  label: Color(0xFF506785),
);

const _errorTone = (
  foreground: Color(0xFF805044),
  background: Color(0xFFF5E4DF),
  label: Color(0xFF8C4D3D),
);

class PokemonCatalogScreen extends ConsumerWidget {
  const PokemonCatalogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(catalogStateProvider);
    final retryButton = _RetryButton(onPressed: () => refreshCatalog(ref));

    final Widget body;
    if (state is CatalogLoaded || state is CatalogNoResults) {
      final partialProgress = switch (state) {
        CatalogLoaded(:final partialProgress) => partialProgress,
        CatalogNoResults(:final partialProgress) => partialProgress,
        _ => null,
      };
      final syncing = state is CatalogLoaded ? state.syncing : null;

      body = Column(
        children: [
          const CatalogFilterBar(key: ValueKey('catalog_filter_bar')),
          if (partialProgress != null)
            CatalogPartialBanner(
              progress: partialProgress,
              isSyncing: syncing != null,
            ),
          Expanded(
            child: switch (state) {
              CatalogLoaded(:final pokemon) => _CatalogList(
                pokemon: pokemon,
                onRefresh: () async => refreshCatalog(ref),
              ),
              CatalogNoResults() => _MessageView(
                tone: _emptyTone,
                icon: Icons.search_off,
                label: l10n?.catalogNoResultsLabel ?? 'Sin resultados',
                title:
                    l10n?.catalogNoResultsTitle ?? 'No se encontraron Pokémon',
                message:
                    l10n?.catalogNoResultsMessage ??
                    'Prueba ajustando el texto de búsqueda o quitando alguno de '
                        'los filtros activos.',
                action: FilledButton.icon(
                  key: const Key('catalog_clear_filters_button'),
                  onPressed: () =>
                      ref.read(catalogQueryProvider.notifier).clearFilters(),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.pokedexPalette.accentButton,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    textStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.filter_alt_off, size: 19),
                  label: Text(l10n?.catalogClearFilters ?? 'Limpiar filtros'),
                ),
              ),
              _ => const SizedBox.shrink(),
            },
          ),
        ],
      );
    } else {
      body = switch (state) {
        CatalogLoading() => const _SkeletonList(),
        CatalogEmpty(offline: true) => _MessageView(
          tone: _emptyTone,
          icon: Icons.cloud_off,
          withPokeball: true,
          label: l10n?.catalogEmptyOfflineLabel ?? 'Catálogo aún no descargado',
          title:
              l10n?.catalogEmptyOfflineTitle ??
              'Conéctate a Internet para descargar el catálogo',
          message:
              l10n?.catalogEmptyOfflineMessage ??
              'Cuando recuperes la conexión, la descarga comenzará '
                  'automáticamente. Después podrás consultarlo sin conexión.',
          action: _WaitingForConnection(onRetry: () => refreshCatalog(ref)),
        ),
        CatalogEmpty() => _MessageView(
          tone: _emptyTone,
          icon: Icons.inbox_outlined,
          label: l10n?.catalogEmptyOnlineLabel ?? 'Catálogo vacío',
          title:
              l10n?.catalogEmptyOnlineTitle ??
              'Todavía no hay Pokémon guardados',
          message:
              l10n?.catalogEmptyOnlineMessage ??
              'Vuelve a intentar la descarga del catálogo.',
          action: retryButton,
        ),
        CatalogError(:final failure) => _MessageView(
          tone: _errorTone,
          icon: Icons.cloud_off,
          label: l10n?.catalogErrorLabel ?? 'No se pudo cargar',
          title: l10n?.catalogErrorTitle ?? 'No podemos acceder al catálogo',
          message: _failureMessage(l10n, failure),
          action: retryButton,
        ),
        CatalogLoaded() || CatalogNoResults() => const SizedBox.shrink(),
      };
    }

    return PokedexScaffold(
      toolbarHeight: 80,
      titleWidget: _buildCatalogTitle(l10n),
      body: body,
    );
  }
}

Widget _buildCatalogTitle(AppLocalizations? l10n) => Row(
  children: [
    const _Pokeball(size: 32, dark: Color(0xFF121B2D)),
    const SizedBox(width: 8),
    Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.catalogEyebrow ?? 'POKÉDEX NACIONAL',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFFBFCBED),
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            l10n?.catalogTitle ?? 'Catálogo Pokémon',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    ),
  ],
);

class _CatalogList extends StatelessWidget {
  const _CatalogList({required this.pokemon, required this.onRefresh});

  final List<Pokemon> pokemon;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = catalogColumnsForWidth(constraints.maxWidth);

        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            key: const PageStorageKey<String>('catalog_scroll'),
            slivers: [
              SliverPadding(
                padding: _listPadding,
                sliver: columns == 1
                    ? SliverList.separated(
                        itemCount: pokemon.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 9),
                        itemBuilder: (context, index) {
                          final selected = pokemon[index];
                          return PokemonListTile(
                            pokemon: selected,
                            heroTag: pokemonArtworkHeroTag(
                              DetailOrigin.catalog,
                              selected.id,
                            ),
                            onTap: () {
                              warmUpArtwork(context, selected.images);
                              context.go(
                                AppRoutes.catalogDetail(selected.id),
                                extra: selected,
                              );
                            },
                            trailing: FavoriteButton(pokemonId: selected.id),
                          );
                        },
                      )
                    : SliverGrid.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 198,
                        ),
                        itemCount: pokemon.length,
                        itemBuilder: (context, index) {
                          final selected = pokemon[index];
                          return PokemonListTile(
                            pokemon: selected,
                            grid: true,
                            heroTag: pokemonArtworkHeroTag(
                              DetailOrigin.catalog,
                              selected.id,
                            ),
                            onTap: () {
                              warmUpArtwork(context, selected.images);
                              context.go(
                                AppRoutes.catalogDetail(selected.id),
                                extra: selected,
                              );
                            },
                            trailing: FavoriteButton(pokemonId: selected.id),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n?.catalogLoadingSemantics ?? 'Cargando catálogo',
      child: ExcludeSemantics(
        child: ListView.builder(
          padding: _listPadding,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 6,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(bottom: 9),
            child: _SkeletonRow(),
          ),
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    final palette = context.pokedexPalette;
    return Container(
      height: 90,
      padding: const EdgeInsets.fromLTRB(12, 10, 18, 10),
      decoration: BoxDecoration(
        color: palette.cardBackground,
        border: Border.all(color: palette.cardBorder),
        borderRadius: const BorderRadius.all(Radius.circular(18)),
      ),
      child: Row(
        children: [
          _bar(68, 68, color: palette.skeleton, radius: 15),
          const SizedBox(width: 16),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(34, 6, color: palette.skeleton),
              const SizedBox(height: 8),
              _bar(115, 14, color: palette.skeleton),
              const SizedBox(height: 8),
              _bar(76, 19, color: palette.skeleton),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _bar(
  double width,
  double height, {
  required Color color,
  double radius = 999,
}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
  ),
);

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.tone,
    required this.icon,
    required this.label,
    required this.title,
    required this.message,
    required this.action,
    this.withPokeball = false,
  });

  final _Tone tone;
  final IconData icon;
  final String label;
  final String title;
  final String message;
  final Widget action;
  final bool withPokeball;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 42),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 390),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Illustration(tone: tone, icon: icon, withPokeball: withPokeball),
              const SizedBox(height: 26),
              Text(
                label.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? colorScheme.primary
                      : tone.label,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  height: 1.18,
                  letterSpacing: -0.55,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.mutedText,
                  fontSize: 12,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 22),
              action,
            ],
          ),
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({
    required this.tone,
    required this.icon,
    required this.withPokeball,
  });

  final _Tone tone;
  final IconData icon;
  final bool withPokeball;

  @override
  Widget build(BuildContext context) {
    const tilt = 4 * pi / 180;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -tilt,
          child: Container(
            width: 108,
            height: 108,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tone.background,
              borderRadius: const BorderRadius.all(Radius.circular(34)),
            ),
            child: Transform.rotate(
              angle: tilt,
              child: Icon(icon, size: 36, color: tone.foreground),
            ),
          ),
        ),
        if (withPokeball)
          Positioned(
            right: -8,
            bottom: -8,
            child: _Pokeball(size: 42, dark: tone.foreground, outlined: true),
          ),
      ],
    );
  }
}

class _WaitingForConnection extends StatelessWidget {
  const _WaitingForConnection({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.pokedexPalette;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: palette.badgeSurface,
            borderRadius: const BorderRadius.all(Radius.circular(999)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off, size: 18, color: palette.badgeForeground),
              const SizedBox(width: 7),
              Text(
                l10n?.catalogWaitingConnection ?? 'Esperando conexión',
                style: TextStyle(
                  color: palette.badgeForeground,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: onRetry,
          child: Text(l10n?.catalogRetryNow ?? 'Reintentar ahora'),
        ),
      ],
    );
  }
}

class _RetryButton extends StatelessWidget {
  const _RetryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.pokedexPalette;

    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.accentButton,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      icon: const Icon(Icons.refresh, size: 19),
      label: Text(l10n?.catalogRetry ?? 'Reintentar'),
    );
  }
}

class _Pokeball extends StatelessWidget {
  const _Pokeball({
    required this.size,
    required this.dark,
    this.outlined = false,
  });

  final double size;
  final Color dark;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    const red = Color(0xFFEC7777);
    final center = size * 0.4;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: outlined ? Border.all(color: dark, width: 4) : null,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [red, red, dark, dark, Colors.white, Colors.white],
          stops: const [0, 0.45, 0.45, 0.55, 0.55, 1],
        ),
      ),
      child: Container(
        width: center,
        height: center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: dark, width: 3),
        ),
      ),
    );
  }
}

String _failureMessage(
  AppLocalizations? l10n,
  Failure failure,
) => switch (failure) {
  NetworkFailure() =>
    l10n?.catalogFailureNetwork ?? 'No hay conexión a Internet.',
  TimeoutFailure() =>
    l10n?.catalogFailureTimeout ?? 'PokeAPI tardó demasiado en responder.',
  RateLimitFailure() =>
    l10n?.catalogFailureRateLimit ??
        'PokeAPI limitó las peticiones. Espera un momento.',
  ServerFailure() || GraphQLFailure() =>
    l10n?.catalogFailureServer ?? 'PokeAPI no está disponible en este momento.',
  ValidationFailure() || CacheFailure() =>
    l10n?.catalogFailureGeneric ?? 'Ocurrió un error al descargar los datos.',
};
