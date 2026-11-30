# Demostración — Restauración de datos del catálogo alterados (PA-16)

Esta guía muestra cómo alterar un dato del catálogo en la base local y comprobar que la
aplicación lo detecta y lo restaura con la versión de PokeAPI (OF-19, OF-20, OF-21, PS-12).

## Requisitos previos

- Ejecutar la aplicación en **modo debug** (`flutter run` o Run/Debug del IDE).
- Red y API disponibles: el indicador debe mostrar **Online**.
- Catálogo ya descargado (al menos una ejecución completa).
- Para mostrar OF-21: marcar un Pokémon como favorito y jugar una partida de trivia antes
  de empezar.

### Abrir el inspector de la base (extensión de Drift para DevTools)

1. Al ejecutar `flutter run`, la consola muestra la línea
   *«The Flutter DevTools debugger and profiler … is available at: http://…»*. Abrir ese
   enlace. En Android Studio también se puede abrir desde **Flutter DevTools** en la ventana
   de ejecución.
2. En DevTools, pulsar el icono de **extensiones** (arriba a la derecha) y habilitar
   `package:drift` si es la primera vez.
3. Abrir la pestaña **drift** y seleccionar `AppDatabase`.

> El **Database Inspector** de Android Studio (App Inspection) **no ve** esta base: Drift usa
> su propia copia de SQLite (`sqlite3_flutter_libs`) en lugar de la del sistema Android.

Tablas útiles: `pokemon` (nombre, stats), `species` (nombre de la especie) y
`pokemon_types` (tipos de cada Pokémon; `type_id` debe ser un id que exista en `type`, por
ejemplo 10 = fire, 11 = water, 12 = grass).

## Escenario 1 — Abrir el detalle (restauración en segundos)

1. En la app, ubicar a Bulbasaur (#1) en el catálogo.
2. En DevTools → drift → `pokemon`, cambiar el `name` de la fila `id = 1` por `alterado`.
   La lista muestra el nombre alterado de inmediato, porque la interfaz observa la base.
3. Abrir el detalle de ese Pokémon.

**Resultado esperado**

- La consola registra la diferencia:
  `[Verificación] bulbasaur (#1): name <<alterado>> -> <<bulbasaur>>`
- En uno o dos segundos, el detalle y la lista vuelven a mostrar el nombre correcto, sin
  recargar nada.

Para un tipo: en `pokemon_types`, cambiar el `type_id` de la fila `pokemon_id = 1, slot = 1`
de 12 a 10 y abrir el detalle. La consola registra
`tipos <<fire, poison>> -> <<grass, poison>>` y el tipo vuelve a *Planta*.

## Escenario 2 — Sin abrir nada (comprobación periódica)

Mientras haya servicio, la app verifica **una página de 200 Pokémon cada 2 minutos**,
rotando por todo el catálogo (una vuelta completa tarda unos 14 minutos).

1. En la consola, buscar la última línea
   `[Verificación] próximo turno: desde la posición N`.
2. Alterar un Pokémon de ese rango (posiciones N a N+199). Para los primeros 1025, la
   posición coincide con el número de Pokédex.
3. Esperar como máximo 2 minutos sin tocar la app.

**Resultado esperado**

- La consola muestra `[Verificación] comprobando hasta 200 Pokémon desde la posición N…`
  seguida de la línea con la diferencia detectada.
- La lista se actualiza sola con el dato correcto.

## Escenario 3 — Al iniciar la app

1. Alterar cualquier Pokémon y cerrar la app por completo.
2. Volver a abrirla con `flutter run`.

**Resultado esperado:** la consola muestra
`[Verificación] verificación completa del catálogo (… Pokémon)` y la diferencia, y el dato
queda restaurado. Si el catálogo se descargó hace menos de 5 minutos, la verificación se
salta, porque esa descarga ya lo sobrescribió.

## Datos del usuario (OF-21)

Después de cualquiera de los escenarios, el favorito sigue marcado y el historial de la
trivia y los logros están intactos: la verificación solo escribe tablas del catálogo. Hay
una prueba automática para esto en `test/features/pokemon/data/sync/catalog_verifier_test.dart`.

## Qué no cubre

- Los datos del **detalle** (habilidades, movimientos, evoluciones) se verifican al abrir
  el detalle de ese Pokémon, no en la comprobación periódica.
- Una fila **inventada** que no existe en PokeAPI no se elimina (ver «Limitaciones
  conocidas» en el README).