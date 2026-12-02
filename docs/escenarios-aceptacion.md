# Escenarios de aceptación (`PA-01` a `PA-16`) y evidencia de rendimiento (`RNF-REN-05`)

Este documento centraliza la lista de verificación de los **16 escenarios de aceptación** de la Pokédex Offline-First, indicando para cada uno su preparación, pasos de ejecución, resultado esperado, cobertura de pruebas automatizadas en CI y resultado de verificación en el dispositivo de demo.

- **Dispositivo de demostración:** Samsung Galaxy S25 Ultra (One UI 9 / Android)

---

## 1. Matriz resumen (`PA-01` a `PA-16`)

| ID | Escenario | Prueba automática | Estado en demo |
|---|---|---|---|
| `PA-01` | Primera ejecución con Internet (UI inmediata, lotes progresivos y última sync) | Sí (`first_launch_screen_test.dart`, `bootstrap_sync_test.dart`, `catalog_sync_coordinator_test.dart`) | Aprobado |
| `PA-02` | Arranque posterior sin Internet (lectura instantánea desde SQLite) | Sí (`pokemon_dao_test.dart`, `catalog_controller_test.dart`) | Aprobado |
| `PA-03` | Detalle de Pokémon ya consultado sin Internet | Sí (`pokemon_detail_screen_test.dart`, `offline_and_empty_states_test.dart`) | Aprobado |
| `PA-04` | Detalle de Pokémon no descargado sin Internet (aviso claro sin crash) | Sí (`pokemon_detail_screen_test.dart`, `offline_and_empty_states_test.dart`) | Aprobado |
| `PA-05` | Búsqueda, filtro por tipo/generación y ordenación sin red | Sí (`pokemon_dao_test.dart`, `catalog_filters_screen_test.dart`) | Aprobado |
| `PA-06` | Favoritos sin red (alta, baja, reactividad y persistencia tras reinicio) | Sí (`favorites_repository_data_test.dart`, `favorites_reactivity_test.dart`, `offline_and_empty_states_test.dart`) | Aprobado |
| `PA-07` | Reconexión automática y sincronización en segundo plano | Sí (`bootstrap_sync_test.dart`) | Aprobado |
| `PA-08` | Internet activo con API no disponible (`Servicio no disponible`) | Sí (`settings_screen_test.dart`, `service_availability_monitor_test.dart`, `graphql_service_test.dart`) | Aprobado |
| `PA-09` | Interrupción de red a mitad de sincronización y reanudación limpia | Sí (`pokemon_sync_integration_test.dart`, `catalog_sync_coordinator_test.dart`) | Aprobado |
| `PA-10` | Reintentos automáticos con backoff exponencial ante fallos transitorios | Sí (`retry_policy_test.dart`, `catalog_sync_coordinator_test.dart`) | Aprobado |
| `PA-11` | Trivia completa de 10 preguntas sin conexión + guardado local de ranking y logros | Sí (`trivia_controller_test.dart`, `trivia_screen_test.dart`, `trivia_dao_test.dart`) | Aprobado |
| `PA-12` | Indicador global de conectividad reactivo en las 4 pestañas (`IND-01` – `IND-05`) | Sí (`main_navigation_test.dart`, `connectivity_banner_test.dart`) | Aprobado |
| `PA-13` | Tres sincronizaciones completas seguidas sin duplicación de filas | Sí (`pokemon_sync_integration_test.dart`, `pokemon_dao_test.dart`, `detail_sync_coordinator_test.dart`) | Aprobado |
| `PA-14` | Persistencia de preferencias (tema, idioma, filtros y orden) tras reiniciar | Sí (`theme_provider_test.dart`, `settings_repository_impl_test.dart`, `catalog_controller_test.dart`) | Aprobado |
| `PA-15` | Estados vacíos sin datos en Catálogo, Favoritos y Trivia (sin errores ni pantallas en blanco) | Sí (`first_launch_screen_test.dart`, `trivia_screen_test.dart`, `offline_and_empty_states_test.dart`) | Aprobado |
| `PA-16` | Restauración automática de datos locales alterados tras resincronización (sin tocar datos del usuario) | Sí (`debug_tamper_data_test.dart`, `settings_screen_test.dart`, `catalog_sync_coordinator_test.dart`, `catalog_verifier_test.dart`, `pokemon_dao_test.dart`) | Aprobado |

---

## 2. Fichas de verificación detallada

### `PA-01` — Primera ejecución con Internet
- **Preparación:** Desinstalar la app (o borrar datos locales) y activar Wi-Fi/datos móviles.
- **Pasos:**
  1. Abrir la app por primera vez.
  2. Observar la cabecera, la píldora de conectividad y `CatalogPartialBanner`.
  3. Hacer scroll por la lista mientras continúa la descarga de lotes.
  4. Esperar a que finalice la sincronización.
- **Resultado esperado:** La UI aparece de inmediato (sin pantalla bloqueante), los Pokémon se incorporan progresivamente en lotes de 50 permitiendo scroll fluido, la píldora muestra `Sincronizando... · X / Y` y al finalizar pasa a `Online · Local · HH:MM`.
- **Prueba automática:** `test/features/pokemon/presentation/first_launch_screen_test.dart`, `test/app/bootstrap_sync_test.dart`, `test/features/pokemon/data/sync/catalog_sync_coordinator_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-02` — Arranque posterior sin Internet
- **Preparación:** Haber sincronizado el catálogo previamente; cerrar completamente la app y activar **Modo avión**.
- **Pasos:**
  1. Abrir la app sin conexión.
  2. Desplazarse por el catálogo.
- **Resultado esperado:** El catálogo carga de inmediato desde SQLite y la píldora muestra `Offline · Local · HH:MM` con la hora de la última sincronización.
- **Prueba automática:** `test/features/pokemon/data/pokemon_dao_test.dart`, `test/features/pokemon/presentation/catalog_controller_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-03` — Detalle de Pokémon ya consultado sin Internet
- **Preparación:** Con Internet, abrir el detalle de un Pokémon (por ejemplo, Bulbasaur o Pikachu) para descargar sus habilidades, evoluciones y movimientos. Luego activar **Modo avión**.
- **Pasos:**
  1. Abrir nuevamente el detalle del mismo Pokémon sin red.
  2. Revisar stats, habilidades, debilidades, cadena evolutiva y movimientos.
- **Resultado esperado:** Toda la información y el artwork se muestran completos desde caché local sin errores ni spinners colgados.
- **Prueba automática:** `test/features/pokemon/presentation/pokemon_detail_screen_test.dart`, `test/features/pokemon/presentation/offline_and_empty_states_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-04` — Detalle de Pokémon no descargado sin Internet
- **Preparación:** Activar **Modo avión** y elegir un Pokémon cuyo detalle nunca se haya abierto (o un ID inexistente en caché).
- **Pasos:**
  1. Abrir el detalle de ese Pokémon sin conexión.
- **Resultado esperado:** Se muestra la información básica disponible del catálogo con el aviso claro `Pendiente de descarga` (o `Sin datos offline` si no existe localmente), sin excepciones ni pantallas rotas.
- **Prueba automática:** `test/features/pokemon/presentation/pokemon_detail_screen_test.dart`, `test/features/pokemon/presentation/offline_and_empty_states_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-05` — Búsqueda, filtros y ordenación sin red
- **Preparación:** Catálogo descargado localmente y dispositivo en **Modo avión**.
- **Pasos:**
  1. Escribir `char` en el buscador (verificar que el teclado no se cierra ni pierde el foco).
  2. Abrir **Filtros**, seleccionar tipo **Fuego** y **Gen 1 · Kanto**, y pulsar **Listo**.
  3. Abrir el selector de ordenación y elegir **Total base (mayor a menor)**.
- **Resultado esperado:** La consulta SQL local devuelve los resultados ordenados correctamente (Charizard antes que Charmander), el buscador conserva el foco y todo funciona sin Internet.
- **Prueba automática:** `test/features/pokemon/data/pokemon_dao_test.dart`, `test/features/pokemon/presentation/catalog_filters_screen_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-06` — Favoritos sin red y persistencia tras reinicio
- **Preparación:** Catálogo descargado; marcar 2 Pokémon como favoritos con conexión y luego activar **Modo avión**.
- **Pasos:**
  1. Ir a la pestaña **Favoritos** y verificar los 2 Pokémon ordenados del más reciente al más antiguo.
  2. Desmarcar uno desde Favoritos y marcar otro desde Catálogo.
  3. Cerrar por completo la app y volver a abrirla sin conexión.
- **Resultado esperado:** Cada cambio se refleja de inmediato en Catálogo, Detalle y Favoritos, y el estado final sobrevive al reinicio sin conexión.
- **Prueba automática:** `test/features/favorites/data/favorites_repository_data_test.dart`, `test/features/favorites/presentation/favorites_reactivity_test.dart`, `test/features/pokemon/presentation/offline_and_empty_states_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-07` — Reconexión automática
- **Preparación:** App abierta en **Modo avión** (píldora en `Offline`).
- **Pasos:**
  1. Desactivar **Modo avión** sin tocar nada en la app.
  2. Observar la píldora de conectividad.
- **Resultado esperado:** El monitor detecta la red, verifica PokeAPI (`Verificando...`), pasa a `Sincronizando...` automáticamente y actualiza la hora de última sincronización al volver a `Online`.
- **Prueba automática:** `test/app/bootstrap_sync_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-08` — Internet activo con API no disponible
- **Preparación:** App corriendo en modo debug con Internet activo.
- **Pasos:**
  1. Ir a **Ajustes → Herramientas de depuración** y activar **Simular API caída**.
  2. Observar la píldora de conectividad y navegar al Catálogo.
  3. Volver a Ajustes y desactivar **Simular API caída**.
- **Resultado esperado:** La píldora pasa a `Servicio no disponible` (`Internet disponible · API sin respuesta`), el catálogo sigue navegable desde SQLite sin perder datos, y al desactivar el switch recupera `Online` automáticamente.
- **Prueba automática:** `test/features/settings/presentation/settings_screen_test.dart`, `test/core/network/service_availability_monitor_test.dart`, `test/core/network/graphql_service_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-09` — Interrupción a mitad de sincronización y reanudación limpia
- **Preparación:** Instalación limpia con Internet activo.
- **Pasos:**
  1. Iniciar la app y esperar a que aparezca `Catálogo parcial: X de Y descargados` con los primeros lotes cargados.
  2. Activar **Modo avión** a mitad de la descarga.
  3. Navegar y filtrar sobre los Pokémon ya descargados.
  4. Desactivar **Modo avión** y esperar a que termine.
- **Resultado esperado:** Los lotes ya guardados permanecen intactos y consultables con el banner de catálogo parcial; al reconectar, la sincronización reanuda desde el último offset y completa el catálogo sin duplicar filas.
- **Prueba automática:** `test/features/pokemon/data/pokemon_sync_integration_test.dart`, `test/features/pokemon/data/sync/catalog_sync_coordinator_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-10` — Reintentos con backoff exponencial
- **Preparación:** Simular fallo transitorio de red o API caída durante sincronización.
- **Pasos:**
  1. Observar los logs de consola (`[Sync] intento 2/5 · espera ...`) y la píldora (`Reintento N s`).
  2. Restaurar la conectividad antes de agotar el máximo de intentos.
- **Resultado esperado:** Los reintentos respetan progresión exponencial acotada (con tope de 60 s y respeto a `Retry-After` en HTTP 429) y completan sin requerir reinicio.
- **Prueba automática:** `test/core/sync/retry_policy_test.dart`, `test/features/pokemon/data/sync/catalog_sync_coordinator_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-11` — Trivia completa sin conexión + ranking y logros
- **Preparación:** Al menos 20 Pokémon con imagen cacheada en el dispositivo; activar **Modo avión**.
- **Pasos:**
  1. Ir a **Trivia** y pulsar **Comenzar partida**.
  2. Responder las 10 preguntas (probar rotar el dispositivo durante una pregunta para comprobar que el temporizador no se reinicia).
  3. Revisar la pantalla de resultados, el aviso de logros desbloqueados y las pestañas **Ranking** y **Logros**.
  4. Reiniciar la app sin conexión y volver a revisar Ranking y Logros.
- **Resultado esperado:** La partida funciona al 100% offline, guarda resultado y logros en SQLite, y ambos persisten tras reiniciar.
- **Prueba automática:** `test/features/trivia/presentation/trivia_controller_test.dart`, `test/features/trivia/presentation/trivia_screen_test.dart`, `test/features/trivia/data/trivia_dao_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-12` — Indicador global reactivo en las 4 pestañas (`IND-01` – `IND-05`)
- **Preparación:** App abierta con Internet activo.
- **Pasos:**
  1. Recorrer las 4 pestañas (**Catálogo**, **Favoritos**, **Trivia**, **Ajustes**) verificando la píldora en el `AppBar`.
  2. Activar y desactivar **Modo avión** observando el cambio en vivo.
- **Resultado esperado:** La píldora está visible en las 4 pestañas, cambia de forma reactiva (`Online` ↔ `Offline` ↔ `Sincronizando...`), muestra ícono + texto + hora local y expone `Semantics(liveRegion: true)`.
- **Prueba automática:** `test/app/main_navigation_test.dart`, `test/core/presentation/connectivity/connectivity_banner_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-13` — Tres sincronizaciones seguidas sin duplicación
- **Preparación:** App corriendo en modo debug con el catálogo ya sincronizado y al menos un favorito guardado.
- **Pasos:**
  1. Ir a **Ajustes → Herramientas de depuración → Conteo de tablas SQLite (PA-13)** y anotar el número de filas de `pokemon`, `species`, `pokemon_type`, `type`, `favorite`.
  2. Volver al Catálogo y realizar **3 refrescos completos** seguidos (*pull-to-refresh*).
  3. Volver a Ajustes y pulsar **Actualizar conteos**.
- **Resultado esperado:** El conteo por tabla es **exactamente idéntico** tras las 3 sincronizaciones y los favoritos no se alteran.
- **Prueba automática:** `test/features/pokemon/data/pokemon_sync_integration_test.dart`, `test/features/pokemon/data/pokemon_dao_test.dart`, `test/features/pokemon/data/sync/detail_sync_coordinator_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-14` — Persistencia de preferencias (tema, idioma y filtros)
- **Preparación:** App abierta.
- **Pasos:**
  1. En **Ajustes**, cambiar **Tema** a **Oscuro** e **Idioma** a **Inglés**.
  2. En **Catálogo**, aplicar un filtro o búsqueda.
  3. Cerrar la app por completo y volver a abrirla.
- **Resultado esperado:** Al abrir nuevamente, la app conserva el tema oscuro, el idioma inglés y los filtros/orden del catálogo.
- **Prueba automática:** `test/features/settings/presentation/theme_provider_test.dart`, `test/features/settings/data/settings_repository_impl_test.dart`, `test/features/pokemon/presentation/catalog_controller_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-15` — Estados vacíos sin datos (Catálogo, Favoritos y Trivia)
- **Preparación:** Instalación limpia (sin datos locales) y dispositivo en **Modo avión**.
- **Pasos:**
  1. Abrir la app y revisar la pestaña **Catálogo**.
  2. Ir a **Favoritos**.
  3. Ir a **Trivia**.
- **Resultado esperado:** Las 3 vistas muestran estados vacíos explicativos con acción sugerida (`Reintentar ahora`, `Explorar el catálogo`, `Ir al catálogo` / `Reintentar`), sin pantallas en blanco ni excepciones.
- **Prueba automática:** `test/features/pokemon/presentation/first_launch_screen_test.dart`, `test/features/trivia/presentation/trivia_screen_test.dart`, `test/features/pokemon/presentation/offline_and_empty_states_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

### `PA-16` — Restauración de datos locales alterados sin afectar datos del usuario
- **Preparación:** Con el catálogo sincronizado y favoritos/trivia guardados, abrir **Ajustes → Herramientas de depuración → Alterar datos de prueba (PA-16)** (solo visible en modo debug). Esto modifica vía Drift el nombre de Bulbasaur (`#1`), los PS de Charmander (`#4`), el tipo Planta (`#12`) y el nombre de Pikachu (`#25`), reflejándose al instante en la app y en el visor de Drift en DevTools.
- **Pasos:**
  1. Verificar en el catálogo y en DevTools (extensión Drift) que los datos aparecen alterados.
  2. Con Internet activo: abrir el detalle de Bulbasaur (restaura su nombre y el tipo Planta, que comparten todos los de ese tipo), el de Charmander y el de Pikachu; o deslizar para refrescar (restaura todo de una vez); o esperar el turno periódico (cada 2 min, una página de 200).
  3. Comprobar que los 4 registros vuelven a su valor oficial de PokeAPI y que los datos de usuario (favoritos, ranking y logros) siguen intactos.
- **Resultado esperado:**  En la consola: `[Verificación] bulbasaur (#1): name <<alterado>> -> <<bulbasaur>>`, `tipos <<alterado, poison>> -> <<grass, poison>>`, `charmander (#4): hp <<999>> -> <<39>>` y `pikachu (#25): name <<alterado>> -> <<pikachu>>`.
- **Prueba automática:** `test/core/database/debug_tamper_data_test.dart`, `test/features/settings/presentation/settings_screen_test.dart`, `test/features/pokemon/data/sync/catalog_sync_coordinator_test.dart`, `test/features/pokemon/data/sync/catalog_verifier_test.dart`, `test/features/pokemon/data/pokemon_dao_test.dart`.
- **Resultado en demo:** `[x] Aprobado` (Samsung Galaxy S25 Ultra, One UI 9)

---

## 3. Procedimiento de conteo de tablas para `PA-13`

### Opción A — Panel integrado en Ajustes (modo debug)
1. Ejecutar la app en modo debug (`flutter run`).
2. Abrir **Ajustes → Herramientas de depuración → Conteo de tablas SQLite (PA-13)**.
3. Pulsar **Actualizar conteos** antes y después de las 3 sincronizaciones para comparar cada tabla en vivo.

### Opción B — Extensión de Drift en Flutter DevTools
1. Ejecutar la app en modo debug y abrir **Flutter DevTools**.
2. Seleccionar la pestaña **Drift** (o inspeccionar `pokedex.sqlite` con DB Browser / `sqlite3`).
3. Ejecutar:
   ```sql
   SELECT 'pokemon' AS tbl, COUNT(*) FROM pokemon
   UNION ALL SELECT 'species', COUNT(*) FROM species
   UNION ALL SELECT 'pokemon_type', COUNT(*) FROM pokemon_type
   UNION ALL SELECT 'type', COUNT(*) FROM type
   UNION ALL SELECT 'favorite', COUNT(*) FROM favorite
   UNION ALL SELECT 'sync_metadata', COUNT(*) FROM sync_metadata;
   ```

---

## 4. Evidencia de rendimiento (`RNF-REN-05`)

- **Dispositivo:** Samsung Galaxy S25 Ultra (One UI 9 / Android)
- **Modo de ejecución:** `flutter run --profile`
- **Escenario grabado:** Scroll continuo del catálogo y apertura/cierre de detalle durante una sincronización activa en segundo plano.
- **Criterio:** Frames UI y Raster por debajo de `16.6 ms` (60 fps) sin bloqueos visibles del hilo principal.
- **Captura:**

![Evidencia de rendimiento Flutter DevTools](capturas/evidencia-rendimiento-devtools.png)
