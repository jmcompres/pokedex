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
- Al pasar de `serviceUnavailable` a `online`, `ServiceAvailabilityMonitor` invoca `onReconnected`, que lanza el refresco Online-Preferred del catálogo: el indicador pasa por **Sincronizando** y termina en **Online · Datos remotos · actualizado HH:MM**.

> **Nota sobre caídas reales:** si PokeAPI falla temporalmente (sin usar el interruptor de debug), `CatalogSyncCoordinator` y `CatalogVerifier` piden un `recheck()` en cuanto falla una petición. Además, el monitor comprueba el servicio de forma periódica según el estado: cada **30 s** en *Servicio no disponible*, para notar rápido cuando vuelve, y cada **3 min** en *Online*. La comprobación periódica es silenciosa: no pasa por *Verificando*, así que el indicador no parpadea mientras todo va bien (IND-06).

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

---

## 6. Online-Preferred al iniciar y al reconectar (P-02, PA-01, PA-07)

1. Con conexión y el catálogo ya descargado, cerrar la aplicación por completo y volver a
   abrirla.
2. Navegar de inmediato por el catálogo, sin esperar.
3. Con la app abierta, activar el modo avión y, unos segundos después, desactivarlo sin
   tocar la app.
4. Dejar la app abierta en **Online** un par de minutos y observar el indicador.

### Resultado esperado

- Al abrir, el indicador pasa por **Sincronizando** y termina en **Online · Datos remotos
  · actualizado HH:MM**, con la hora actual, aunque los datos estuvieran vigentes. La
  consola muestra `[Sync] refresco Online-Preferred…`. La navegación no se bloquea.
- Con el modo avión, el indicador muestra **Offline · Datos locales · última
  sincronización HH:MM**.
- Al quitarlo, sin ninguna acción, el indicador pasa por **Sincronizando** y vuelve a
  **Online · Datos remotos** con la hora nueva.
- En **Online**, el indicador no cambia por sí solo: la comprobación de salud periódica
  es silenciosa (IND-06).

> El presupuesto de llamadas a PokeAPI y el motivo de estos intervalos están en el README
> («Presupuesto de llamadas a PokeAPI») y en
> [ADR-0007](adr/0007-online-preferred-refresco-al-iniciar-y-reconectar.md).


---

## 7. Accesibilidad (RF-COM-04, RNF-ACC-01 a 05)

1. Activar TalkBack (Ajustes › Accesibilidad › TalkBack; conviene configurar antes el
   atajo de las teclas de volumen).
2. En el catálogo, deslizar a la derecha por las tarjetas y marcar un favorito con doble
   toque.
3. Abrir la Trivia, comenzar una partida y responder una pregunta.
4. Desactivar TalkBack, subir el tamaño de fuente del sistema al máximo y recorrer el
   catálogo, el detalle y una partida.

### Resultado esperado

- Cada tarjeta se lee como «Bulbasaur, número 1, tipo Planta y Veneno», y el corazón como
  «Agregar a favoritos» o «Quitar de favoritos».
- En la trivia, TalkBack anuncia «Pregunta 1 de 10» y, tras responder, «¡Correcto! Es …»
  o «Incorrecto. Era …», sin mover el foco. La silueta nunca dice el nombre.
- Con la fuente al máximo, los textos bajan de línea; en la partida, el tiempo pasa a una
  segunda línea si no cabe. No se pierde contenido.
- Las pruebas automáticas están en `test/accessibility/accessibility_test.dart`:
  `flutter test test/accessibility`.
---

## 8. Sincronizaciones repetidas sin duplicados (PA-13)

1. Con conexión y el catálogo descargado, anotar el número de registros por tabla:
   [dónde se ven los conteos: Ajustes › … o DevTools › drift].
2. En el catálogo, deslizar hacia abajo para forzar una sincronización completa y esperar a
   que el indicador vuelva a *Online*. Repetir **tres veces**.
3. Volver a anotar el número de registros por tabla.

### Resultado esperado

- El número de registros por tabla es **el mismo** antes y después: `pokemon`, `species`,
  `pokemon_type`, `pokemon_form`, `type`, `generation`, etc.
- Las claves no cambian: el *upsert* por id (`insertAllOnConflictUpdate`) actualiza las filas
  existentes y los tipos de cada Pokémon se reemplazan dentro de la misma transacción
  (PS-05, PS-06).
- Hay una prueba automática de lo mismo: [nombre de la prueba de PFL-34].