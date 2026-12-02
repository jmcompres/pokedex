import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/core/presentation/motion.dart';

class TriviaSilhouetteImage extends StatelessWidget {
  const TriviaSilhouetteImage({
    super.key,
    required this.imageUrl,
    required this.isRevealed,
    required this.semanticLabel,
    this.size = 200,
  });

  final String imageUrl;
  final bool isRevealed;
  final String semanticLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.pokedexPalette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = CachedNetworkImage(
      imageUrl: imageUrl,
      cacheManager: PokemonImageCache.instance,
      width: size,
      height: size,
      fit: BoxFit.contain,
      placeholder: (context, url) => SizedBox.square(
        dimension: size,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, url, error) => SizedBox.square(
        dimension: size,
        child: Center(
          child: Icon(
            Icons.catching_pokemon,
            size: size * 0.45,
            color: palette.mutedText,
          ),
        ),
      ),
    );

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Container(
        width: size + 24,
        height: size + 24,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? palette.cardBackground : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.cardBorder),
        ),
        child: AnimatedCrossFade(
          duration: motionDuration(context, const Duration(milliseconds: 450)),
          crossFadeState: isRevealed
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: ColorFiltered(
            key: const Key('trivia_silhouette_filter'),
            colorFilter: ColorFilter.mode(
              isDark ? const Color(0xFFCBD5E1) : Colors.black,
              BlendMode.srcIn,
            ),
            child: image,
          ),
          secondChild: KeyedSubtree(
            key: const Key('trivia_revealed_image'),
            child: image,
          ),
        ),
      ),
    );
  }
}
