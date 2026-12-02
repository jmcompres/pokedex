# ADR-0004: Caché de imágenes con `cached_network_image`

## Contexto

La base guarda solo las **URLs** de las imágenes. Sin caché, no habría imágenes offline y se
volverían a descargar cada vez que una tarjeta reaparece. Cada *artwork* pesa unos 130 KB y
mide 475 px, pero en la lista se muestra a 64 px: decodificarlo completo desperdicia memoria.

## Decisión

Usamos **`cached_network_image`** con un `CacheManager` propio
(`lib/core/images/pokemon_image_cache.dart`):

- **Dónde:** en el directorio de caché de la app.
- **Límite:** 400 imágenes (≈ 50 MB).
- **Limpieza:** al pasar el límite se borran primero las menos usadas, y las que llevan
  30 días sin usarse se eliminan.
- **Offline:** se usa la copia guardada aunque esté vencida. Si no existe, se muestra un
  icono de reemplazo.
- **Memoria:** como máximo 300 imágenes / 50 MB, decodificadas al tamaño en que se muestran
  (`memCacheWidth`).

## Alternativas

- **`Image.network`:** solo guarda en memoria; al reiniciar sin conexión no hay imágenes.
- **Descargar todas en la sync** (a `artwork_local_path`): ≈ 175 MB en la primera ejecución,
  aunque el usuario no vea la mayoría. La columna queda reservada por si la final lo
  necesita, por ejemplo para los favoritos.
- **BLOB en SQLite:** la base crecería mucho y se volvería lenta.

## Consecuencias

- Las imágenes ya vistas salen offline, también tras reiniciar, con disco y memoria
  acotados.
- Solo están offline las imágenes que se vieron antes con conexión, y Android puede vaciar
  la caché.
