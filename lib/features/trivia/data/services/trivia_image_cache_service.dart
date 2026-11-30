import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:pokedex/core/images/pokemon_image_cache.dart';

abstract interface class TriviaImageCacheService {
  Future<bool> isCached(String url);
  Future<void> preload(String url);
}

class PokemonTriviaImageCacheService implements TriviaImageCacheService {
  PokemonTriviaImageCacheService({BaseCacheManager? cacheManager})
    : _cacheManager = cacheManager ?? PokemonImageCache.instance;

  final BaseCacheManager _cacheManager;

  @override
  Future<bool> isCached(String url) async {
    try {
      final fileInfo = await _cacheManager.getFileFromCache(url);
      return fileInfo != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> preload(String url) async {
    try {
      await _cacheManager.downloadFile(url);
    } catch (_) {
      // Una precarga fallida en segundo plano no debe interrumpir la partida.
    }
  }
}
