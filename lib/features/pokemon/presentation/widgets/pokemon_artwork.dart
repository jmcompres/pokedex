import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/images/image_retry_provider.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';

class PokemonArtwork extends ConsumerWidget {
  const PokemonArtwork({
    super.key,
    required this.images,
    this.shiny = false,
    this.size = defaultSize,
    this.semanticsLabel,
  });

  static const defaultSize = 200.0;

  final PokemonImages images;
  final bool shiny;
  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final retryTick = ref.watch(imageRetryRickProvider);

    final artwork = shiny ? images.artworkShinyUrl : images.artworkUrl;
    final sprite = shiny ? images.spriteShinyUrl : images.spriteUrl;

    final image = SizedBox.square(
      dimension: size,
      child: _NetworkImage(
        key: ValueKey('$artwork|$retryTick'),
        url: artwork,
        size: size,
        onFail: _NetworkImage(
          key: ValueKey('$sprite|$retryTick'),
          url: sprite,
          size: size,
          onFail: _Fallback(size: size),
        ),
      ),
    );

    final label = semanticsLabel;
    if (label == null) return image;
    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: image,
    );
  }
}

class _NetworkImage extends StatelessWidget {
  const _NetworkImage({
    super.key,
    required this.url,
    required this.size,
    required this.onFail,
  });

  final String? url;
  final double size;
  final Widget onFail;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) return onFail;

    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: PokemonImageCache.instance,
      width: size,
      height: size,
      fit: BoxFit.contain,
      memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (context, url, error) => onFail,
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.catching_pokemon,
        size: size * 0.5,
        color: const Color(0xFFC9CED6),
        semanticLabel: 'Imagen no disponible',
      ),
    );
  }
}

void warmUpArtwork(
  BuildContext context,
  PokemonImages images, {
  double size = PokemonArtwork.defaultSize,
  bool shiny = false,
}) {
  final url = shiny
      ? images.artworkShinyUrl ?? images.spriteShinyUrl
      : images.artworkUrl ?? images.spriteUrl;
  if (url == null) return;

  final decodeWidth = (size * MediaQuery.devicePixelRatioOf(context)).round();
  final provider = ResizeImage.resizeIfNeeded(
    decodeWidth,
    null,
    CachedNetworkImageProvider(url, cacheManager: PokemonImageCache.instance),
  );
  unawaited(precacheImage(provider, context, onError: (error, stackTrace) {}));
}
