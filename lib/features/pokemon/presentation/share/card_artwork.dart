import 'dart:async';
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_images.dart';

typedef CardArtworkLoader = Future<ImageProvider?> Function(
  PokemonImages images,
);

final cardArtworkLoaderProvider = Provider<CardArtworkLoader>(
  (ref) =>
      (images) => loadCardArtwork(images, PokemonImageCache.instance),
);

Future<ImageProvider?> loadCardArtwork(
  PokemonImages images,
  BaseCacheManager cache,
) async {
  final urls = [images.artworkUrl, images.spriteUrl].nonNulls.toList();

  for (final url in urls) {
    final cached = await cache.getFileFromCache(url);
    if (cached != null) return FileImage(File(cached.file.path));
  }

  for (final url in urls) {
    try {
      final file = await cache
          .getSingleFile(url)
          .timeout(const Duration(seconds: 8));
      return FileImage(File(file.path));
    } on Exception {
      //se prueba la siguiente
    }
  }

  return null;
}
