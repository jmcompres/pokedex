import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/images/image_retry_provider.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_artwork_hero.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/type_chip.dart';

class PokemonListTile extends StatelessWidget {
  const PokemonListTile({
    super.key,
    required this.pokemon,
    this.onTap,
    this.trailing,
    this.grid = false,
    this.heroTag,
  });

  final Pokemon pokemon;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool grid;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final name = displayName(pokemon.speciesName);
    final number = pokemon.nationalDexNumber;
    final types = [
      for (final t in pokemon.types)
        localizedName(context, fallbackEn: t.name, spanish: t.nameEs),
    ];
    final trailing = this.trailing;

    final colorScheme = Theme.of(context).colorScheme;
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (grid) {
      return _buildGridCard(
        context: context,
        name: name,
        number: number,
        types: types,
        trailing: trailing,
        colorScheme: colorScheme,
        palette: palette,
        isDark: isDark,
      );
    }

    final l10n = AppLocalizations.of(context);
    final typesJoined = types.join(', ');
    final semanticsLabel =
        l10n?.pokemonTileSemantics(name, number, typesJoined) ??
        '$name, número $number, tipo ${types.join(' y ')}';

    final info = Semantics(
      label: semanticsLabel,
      button: onTap != null,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 10, trailing == null ? 18 : 0, 10),
          child: Row(
            children: [
              _PokemonImage(url: pokemon.images.preferredUrl, heroTag: heroTag),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${number.toString().padLeft(4, '0')}',
                      style: TextStyle(
                        color: palette.mutedText,
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      name,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final type in pokemon.types) TypeChip(type: type),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Container(
      constraints: const BoxConstraints(minHeight: 90),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.cardBackground,
        border: Border.all(color: palette.cardBorder),
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D252D3D),
                  blurRadius: 7,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned(
            top: -38,
            right: -36,
            child: SizedBox.square(
              dimension: 110,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(
                      color: isDark
                          ? colorScheme.surfaceContainerHigh
                          : const Color(0xFFF6F7FA),
                      width: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(child: info),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: trailing,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridCard({
    required BuildContext context,
    required String name,
    required int number,
    required List<String> types,
    required Widget? trailing,
    required ColorScheme colorScheme,
    required PokedexPalette palette,
    required bool isDark,
  }) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.cardBackground,
        border: Border.all(color: palette.cardBorder),
        borderRadius: const BorderRadius.all(Radius.circular(18)),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0D252D3D),
                  blurRadius: 7,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -36,
            right: -34,
            child: SizedBox.square(
              dimension: 100,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.fromBorderSide(
                    BorderSide(
                      color: isDark
                          ? colorScheme.surfaceContainerHigh
                          : const Color(0xFFF6F7FA),
                      width: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            label:
                AppLocalizations.of(context)
                    ?.pokemonTileSemantics(name, number, types.join(', ')) ??
                '$name, número $number, tipo ${types.join(' y ')}',
            button: onTap != null,
            onTap: onTap,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _PokemonImage(
                      url: pokemon.images.preferredUrl,
                      boxSize: 76,
                      heroTag: heroTag,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '#${number.toString().padLeft(4, '0')}',
                      style: TextStyle(
                        color: palette.mutedText,
                        fontFamily: 'monospace',
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 4,
                      runSpacing: 4,
                      children: [
                        for (final type in pokemon.types) TypeChip(type: type),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (trailing != null) Positioned(top: 2, right: 2, child: trailing),
        ],
      ),
    );
  }
}

class _PokemonImage extends ConsumerWidget {
  const _PokemonImage({required this.url, this.boxSize = 68.0, this.heroTag});

  final String? url;
  final double boxSize;
  final Object? heroTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = this.url;
    final heroTag = this.heroTag;
    final imageSize = boxSize - 4;
    final retryTick = ref.watch(imageRetryRickProvider);
    final decodeSize = (imageSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Widget image = url == null
        ? _imageFallback
        : CachedNetworkImage(
            key: ValueKey(retryTick),
            imageUrl: url,
            cacheManager: PokemonImageCache.instance,
            width: imageSize,
            height: imageSize,
            fit: BoxFit.contain,
            memCacheWidth: decodeSize,
            placeholder: (context, url) => _imageLoading,
            errorWidget: (context, url, error) => _imageFallback,
          );

    return Container(
      width: boxSize,
      height: boxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerHigh
            : const Color(0xFFF7F8FA),
        borderRadius: const BorderRadius.all(Radius.circular(15)),
      ),
      child: heroTag == null
          ? image
          : PokemonArtworkHero(tag: heroTag, child: image),
    );
  }
}

const _imageLoading = Icon(
  Icons.image_outlined,
  size: 26,
  color: Color(0xFF98A1B1),
);

const _imageFallback = Icon(
  Icons.catching_pokemon,
  size: 42,
  color: Color(0xFF818A9A),
);
