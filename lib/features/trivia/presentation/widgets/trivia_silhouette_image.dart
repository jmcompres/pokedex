import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/core/presentation/motion.dart';

class TriviaSilhouetteImage extends StatelessWidget {
  const TriviaSilhouetteImage({
    super.key,
    required this.imageUrl,
    required this.isRevealed,
    this.size = 200,
  });

  final String imageUrl;
  final bool isRevealed;
  final double size;

  @override
  Widget build(BuildContext context) {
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
            color: const Color(0xFF94A3B8),
          ),
        ),
      ),
    );

    return Container(
      width: size + 24,
      height: size + 24,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: AnimatedCrossFade(
        duration: motionDuration(context, const Duration(milliseconds: 450)),
        crossFadeState: isRevealed
            ? CrossFadeState.showSecond
            : CrossFadeState.showFirst,
        firstChild: ColorFiltered(
          key: const Key('trivia_silhouette_filter'),
          colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          child: image,
        ),
        secondChild: KeyedSubtree(
          key: const Key('trivia_revealed_image'),
          child: image,
        ),
      ),
    );
  }
}
