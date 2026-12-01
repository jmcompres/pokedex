# Guía de demostración — API no disponible y recuperación periódica (PFL-19)

Esta guía describe cómo demostrar los escenarios **PA-08**, **IND-02** e **IND-03** sin necesidad de bloquear PokeAPI a nivel de red externa.

## Requisitos previos

- Ejecutar la aplicación en **modo debug** (`flutter run` o botón Run/Debug del IDE).
- Contar con conexión a Internet activa (Wi-Fi o datos móviles) y haber cargado al menos una vez el catálogo para observar la continuidad offline-first.

> En compilaciones **release** (`flutter run --release`, `flutter build apk --release`), `kDebugMode` es `false` y la sección de herramientas de depuración se oculta automáticamente en **Ajustes**.

---

## 1. Simular API no disponible con red activa (PA-08, IND-02)

1. Con Internet activo, abrir la aplicación y comprobar que el indicador global (`ConnectivityBanner`) muestra **Online**.
2. Ir a la pestaña **Ajustes** en la barra de navegación inferior.
3. En la sección **Herramientas de depuración (PA-08)**, activar el interruptor **«Simular API caída»**.

### Resultado esperado

- `simulateApiOutageProvider` cambia a `true`.
- El interruptor dispara `serviceAvailabilityMonitorProvider.recheck()` de forma inmediata.
- `PokeApiGraphQLHealthCheck` reporta que el servicio no está saludable y `GraphQLService` lanza `ServerFailure` (HTTP `503`) en cualquier consulta mientras la red del dispositivo sigue activa.
- El indicador global transiciona a **Servicio no disponible** (`Internet disponible · API sin respuesta`).
- Al volver al **Catálogo**, los Pokémon ya guardados en SQLite siguen visibles y navegables; un intento de actualización manual falla sin borrar datos locales.

---

## 2. Recuperación de la API y verificación periódica (IND-03)

1. Con la red activa y el banner en **Servicio no disponible**, volver a la pestaña **Ajustes**.
2. Desactivar el interruptor **«Simular API caída»**.

### Resultado esperado

- `recheck()` ejecuta una nueva comprobación GraphQL real (`__typename`).
- El monitor pasa por `verifying` y recupera el estado **Online**.
- Al pasar de `serviceUnavailable` a `online`, `ServiceAvailabilityMonitor` invoca `onReconnected` para reanudar cualquier sincronización pendiente.

> **Nota sobre caídas reales:** si PokeAPI falla temporalmente en producción (sin usar el interruptor de debug), `CatalogSyncCoordinator` llama a `onSyncFailed` para ejecutar `recheck()` al fallar la sincronización, y `ServiceAvailabilityMonitor` vuelve a comprobar el servicio automáticamente cada **30 segundos** (`periodicCheckInterval`) mientras haya red activa hasta detectar la recuperación.

---

## 3. Favoritos sin conexión (PA-06, RF-FAV-03)

1. Con conexión, marcar como favoritos dos o tres Pokémon desde el catálogo (corazón de
   la tarjeta) y uno desde su detalle (corazón de la barra superior).
2. Activar el modo avión. El indicador pasa a **Offline**.
3. Ir a la pestaña **Favoritos**: aparecen los marcados, del más reciente al más antiguo.
4. Desmarcar uno desde esa pantalla y marcar otro desde el catálogo.
5. Abrir el detalle de un favorito marcado con conexión.
6. Cerrar la aplicación por completo y volver a abrirla, todavía sin conexión.

### Resultado esperado

- Cada cambio se refleja al instante en el catálogo, el detalle y la pestaña Favoritos.
- En modo debug, la consola muestra el tiempo de cada escritura
  (`[Favoritos] #25 agregado en … ms`), por debajo de 150 ms (RF-FAV-04).
- El detalle y la imagen del favorito marcado con conexión se ven sin conexión.
- Después de reiniciar, los favoritos siguen tal como se dejaron.
---

## 4. Pokémon Card compartible (RF-COM-01, RF-DET-10)

1. Con conexión, abrir el detalle de un Pokémon y tocar **Compartir** (barra superior).
2. En la vista previa, revisar la tarjeta: imagen, nombre, número, tipos y estadísticas,
   con el color de su tipo.
3. Tocar **Compartir imagen** y elegir una app (por ejemplo, guardar en Drive o enviar
   por mensajería).
4. Activar el modo avión y repetir con el mismo Pokémon.
5. Sin conexión, repetir con un Pokémon que nunca se haya abierto ni visto en la lista.

### Resultado esperado

- Se abre la hoja de compartir del sistema con un PNG de 1080 × 1512 llamado
  `pokemon-<id>.png` y un texto que describe la tarjeta.
- Sin conexión, el Pokémon ya consultado sale con su imagen (desde la caché).
- El Pokémon nunca visto sale con el icono de respaldo, sin errores.
- En un teléfono pequeño la vista previa se ve reducida, pero la imagen compartida es
  idéntica a la de un teléfono grande.
---

## 5. Animaciones y fluidez (RF-COM-02, RF-COM-03, PA-14)

1. En el catálogo, tocar un Pokémon: la imagen viaja de la tarjeta al detalle.
   Volver: la imagen regresa a su tarjeta. Repetir desde Favoritos.
2. En el detalle, tocar el botón *shiny* y elegir otra forma (si tiene): la imagen cambia
   con un fundido; los chips de tipo aparecen escalonados al abrir.
3. Activar en el teléfono **Ajustes › Accesibilidad › Quitar animaciones** y repetir:
   las pantallas aparecen de inmediato, sin vuelo ni fundidos, y todo funciona igual.
4. Desactivar la opción. Deslizar el catálogo hacia abajo para forzar una sincronización
   y, mientras el indicador muestra «Sincronizando», desplazar la lista rápido, abrir
   detalles y cambiar de pestaña.

### Resultado esperado

- El vuelo de la imagen no tiene saltos ni parpadeos, en los dos sentidos.
- Con animaciones reducidas no hay transiciones.
- Durante la sincronización la interacción responde sin bloqueos (con el *overlay* de
  rendimiento activado en modo *profile*, las barras quedan bajo la línea de 16 ms).