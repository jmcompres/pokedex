# Pokédex Offline-First

Aplicación Flutter que muestra el catálogo de la Pokédex nacional con datos de la
[API GraphQL de PokeAPI](https://pokeapi.co/docs/graphql). La aplicación sigue el enfoque
**offline-first**: todo lo que se descarga se guarda en una base de datos local (SQLite con
Drift), y la interfaz **solo lee de esa base**. La red sirve únicamente para mantener la
base actualizada.

| Integrante | Usuario de GitHub |
|---|---|
| José Comprés | `jmcompres` |
| Adrian Cruz | `adriancruz1015` |

> **Entrega final** del proyecto de Desarrollo de Aplicaciones Móviles.

---

## Índice

1. [Descripción](#1-descripción)
2. [Requisitos de ejecución](#2-requisitos-de-ejecución)
3. [Instalación](#3-instalación)
4. [Tecnologías y justificación](#4-tecnologías-y-justificación)
5. [Arquitectura](#5-arquitectura)
6. [Estructura del proyecto](#6-estructura-del-proyecto)
7. [Estrategia Offline-First](#7-estrategia-offline-first)
8. [GraphQL y paginación](#8-graphql-y-paginación)
9. [Estrategia de sincronización](#9-estrategia-de-sincronización)
10. [Persistencia local](#10-persistencia-local)
11. [Gestión de conectividad](#11-gestión-de-conectividad)
12. [Funcionalidades implementadas](#12-funcionalidades-implementadas)
13. [Limitaciones conocidas](#13-limitaciones-conocidas)
14. [Decisiones de arquitectura (ADR)](#14-decisiones-de-arquitectura-adr)
15. [Uso de IA y código de terceros](#15-uso-de-ia-y-código-de-terceros)

---

## 1. Descripción

### La Pokédex

- **Catálogo** de los Pokémon por defecto de cada especie, con número de Pokédex nacional,
  nombre, imagen y tipos. Lista en teléfonos y cuadrícula en pantallas anchas. Los estados
  de carga, vacío y error tienen botón «Reintentar».
- **Búsqueda, filtros y orden:** búsqueda por nombre (con espera de 400 ms mientras se
  escribe), filtros por tipo y por generación, y orden por número, nombre o total de
  estadísticas base. Todo funciona sin conexión sobre los datos locales, se conserva entre
  sesiones y avisa si el catálogo local está incompleto.
- **Detalle de cada Pokémon:** identidad, estadísticas base con porcentaje y total,
  habilidades (con las ocultas marcadas), línea evolutiva con sus disparadores,
  movimientos filtrables por método y ordenables, debilidades y resistencias, altura, peso
  y grupos huevo, formas regionales, apariencia variocolor (*shiny*) y los juegos en que
  aparece.
- **Favoritos** que funcionan sin conexión: se marcan desde el catálogo o el detalle, se
  ven en su propia pestaña y el cambio aparece al instante en todas las vistas.
- **Trivia «¿Quién es este Pokémon?»:** silueta, cuatro opciones, 15 s por pregunta,
  puntuación, ranking local y logros. Funciona sin conexión con los Pokémon cuya imagen ya
  está guardada.
- **Pokémon Card compartible:** una tarjeta con la imagen, el nombre, el número, los tipos
  y las estadísticas, compartida como imagen PNG con la hoja de compartir del sistema.

### Offline-First + Online-Preferred

- **La base local es la única fuente de la interfaz.** Todo lo que llega de PokeAPI se
  guarda primero en SQLite (Drift), y la pantalla se actualiza desde ahí.
- **Con servicio, se prioriza la información actualizada:** al iniciar y al reconectar se
  vuelve a pedir el catálogo completo, aunque esté vigente. Sin servicio, la app funciona
  igual con los datos guardados, también después de cerrarla y volver a abrirla.
- **Sincronización resistente:** descarga paginada que se reanuda donde quedó si se corta,
  sin duplicados, con reintentos con espera exponencial y escrituras en transacción.
- **Indicador global de conectividad** en todas las pantallas, con cuatro estados
  (*Online*, *Offline*, *Servicio no disponible* y *Sincronizando*), la procedencia de los
  datos y la hora de la última actualización. Distingue «sin red» de «la API no responde».
- **Detección y restauración de datos alterados** en la base local: al iniciar, al
  reconectar, al abrir un detalle y cada 2 minutos, con registro en consola de cada
  diferencia.
- **Caché de imágenes** en memoria y en disco: las imágenes ya vistas se muestran sin
  conexión.
- **Simulación de API caída** en modo *debug*, para demostrar el estado *Servicio no
  disponible* con la red activa.

### La experiencia

- **Español e inglés** en toda la aplicación, con selector en Ajustes.
- **Tema claro y oscuro**, con selector en Ajustes, y color de cada detalle según el tipo
  del Pokémon.
- **Animaciones:** la imagen del Pokémon viaja de la lista al detalle (`Hero`), las
  pantallas entran con un fundido, y hay microinteracciones al marcar favoritos, cambiar a
  *shiny* o de forma, y en la trivia. Todo se desactiva si el sistema pide reducir
  animaciones.
- **Accesibilidad:** todos los elementos interactivos e imágenes importantes tienen
  etiqueta para TalkBack, el contraste cumple WCAG 2.1 AA en los dos temas, los objetivos
  táctiles miden al menos 48 × 48 dp y la interfaz se adapta al texto del sistema al
  200 %. Se puede jugar una partida completa de trivia con TalkBack.

### Capturas (ENT-11)

| Catálogo | Filtros | Detalle | Estadísticas |
|---|---|---|---|
| <img src="docs/capturas/01-catalogo.png" width="180" alt="Catálogo"> | <img src="docs/capturas/02-catalogo-filtros.png" width="180" alt="Catálogo con filtros"> | <img src="docs/capturas/03-detalle.png" width="180" alt="Detalle"> | <img src="docs/capturas/04-detalle-estadisticas.png" width="180" alt="Estadísticas y debilidades"> |

| Movimientos | Favoritos | Trivia | Resultado |
|---|---|---|---|
| <img src="docs/capturas/05-detalle-movimientos.png" width="180" alt="Movimientos"> | <img src="docs/capturas/06-favoritos.png" width="180" alt="Favoritos"> | <img src="docs/capturas/07-trivia-partida.png" width="180" alt="Partida de trivia"> | <img src="docs/capturas/08-trivia-resultado.png" width="180" alt="Resultado de la trivia"> |

| Logros | Pokémon Card | Ajustes | Tema oscuro |
|---|---|---|---|
| <img src="docs/capturas/09-trivia-logros.png" width="180" alt="Logros"> | <img src="docs/capturas/10-pokemon-card.png" width="180" alt="Pokémon Card"> | <img src="docs/capturas/11-ajustes.png" width="180" alt="Ajustes"> | <img src="docs/capturas/12-tema-oscuro.png" width="180" alt="Tema oscuro"> |

**El indicador global en sus cuatro estados**, en la misma pantalla:

| Online | Offline | Servicio no disponible | Sincronizando |
|---|---|---|---|
| <img src="docs/capturas/indicador-online.png" width="180" alt="Indicador Online"> | <img src="docs/capturas/indicador-offline.png" width="180" alt="Indicador Offline"> | <img src="docs/capturas/indicador-servicio-no-disponible.png" width="180" alt="Indicador Servicio no disponible"> | <img src="docs/capturas/indicador-sincronizando.png" width="180" alt="Indicador Sincronizando"> |

## 2. Requisitos de ejecución

| Requisito | Versión |
|---|---|
| Flutter | **3.50.0** (fijada en `pubspec.yaml`, la misma que usa la CI) |
| Dart | La que trae Flutter 3.50.0 (`sdk: ^3.13.5`) |
| Plataforma | Android (emulador o dispositivo) con el `minSdk` por defecto de Flutter |
| Red | Solo para la primera descarga y las actualizaciones; después funciona sin conexión |

## 3. Instalación

```bash
git clone https://github.com/jmcompres/pokedex.git
cd pokedex
flutter pub get
flutter run
```

Los archivos generados por Drift (`*.g.dart`) están en el repositorio, así que no hace falta
generarlos para ejecutar. Hay que regenerarlos solo si se modifica una tabla o un DAO:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Pruebas y análisis (lo mismo que ejecuta la CI en cada *pull request*):

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

## 4. Tecnologías y justificación

| Dependencia | Para qué se usa | Por qué esta y no otra |
|---|---|---|
| `drift` + `drift_flutter` | Base de datos local (SQLite) | Tablas y consultas con tipos verificados al compilar, claves foráneas, índices, transacciones y consultas **observables** (`watch()`), que es lo que permite que la interfaz se actualice sola. Ver [ADR-0001](docs/adr/0001-drift-como-persistencia-local.md). |
| `drift_dev` + `build_runner` *(dev)* | Generación de código de Drift | Drift genera las clases de filas, *companions* y DAOs a partir de las tablas escritas en Dart. |
| `graphql` | Cliente de la API GraphQL de PokeAPI | Cliente maduro, con soporte de variables y manejo de errores de red y de GraphQL. Se usa **sin caché** (`FetchPolicy.noCache`), porque la caché real es Drift. |
| `flutter_riverpod` | Estado e inyección de dependencias | Los *providers* conectan las capas sin que una cree las dependencias de otra, permiten sustituir implementaciones en pruebas y exponen *streams* a la interfaz. Ver [ADR-0002](docs/adr/0002-riverpod-para-estado-e-inyeccion.md). |
| `go_router` | Navegación | Rutas declarativas con una pila de navegación por pestaña (`StatefulShellRoute`), que conserva lo que había en cada pestaña al cambiar entre ellas. El detalle recibe el Pokémon de la tarjeta en `extra` para la animación `Hero`, y la URL lleva solo el id. |
| `connectivity_plus` | Detectar cambios de la interfaz de red | Avisa al instante cuando se pierde o recupera la red. Como tener Wi-Fi no garantiza que la API responda, se combina con una verificación real de la API. Ver [ADR-0006](docs/adr/0006-disponibilidad-real-del-servicio.md). |
| `cached_network_image` + `flutter_cache_manager` | Caché de imágenes en disco y memoria | Guarda las imágenes ya descargadas y las sirve sin conexión, con límite de espacio y limpieza automática. Ver [ADR-0004](docs/adr/0004-cache-de-imagenes.md). |
| `share_plus` | Hoja de compartir del sistema | Compartir es una función del sistema operativo (en Android, un `Intent.ACTION_SEND` con un `FileProvider` para que otra app lea el archivo), y Flutter no la trae. Es el *plugin* de Flutter Community Plus, mantenido y el más usado, y funciona en Android, iOS, web y escritorio. Permite compartir bytes en memoria (`XFile.fromData`) sin escribir el archivo a mano, con nombre y texto. No requirió cambios en la configuración de Android. |
| `equatable` | Igualdad por valor | Las entidades y estados se comparan por contenido, sin escribir `==` y `hashCode` a mano. |
| `material_ui` | Widgets de Material Design 3 | Desde Flutter 3.50, los widgets de Material están en este paquete en lugar de `package:flutter/material.dart`, que quedó obsoleto. |
| `flutter_localizations` | Internacionalización oficial (español / inglés) | Provee los delegados de localización de Material/Cupertino y permite generar `AppLocalizations` con `gen-l10n` desde `app_es.arb` y `app_en.arb` (`PFL-29`). |
| `intl` | Formato localizado de fechas y números | Formatea horas de sincronización, fechas de ranking/logros y puntuaciones según el idioma activo (`DateFormat`, `NumberFormat`). |
| `flutter_lints` + `riverpod_lint` *(dev)* | Análisis estático | Reglas de estilo y errores comunes de Riverpod. La CI falla ante cualquier aviso. |

## 5. Arquitectura

El código está organizado **por funcionalidad** y, dentro de cada una, **por capas**:

| Capa | Responsabilidad | Depende de |
|---|---|---|
| **presentation** | Pantallas, widgets y controladores. Observa *streams* y convierte su estado en lo que se dibuja. | domain |
| **domain** | Entidades de cada funcionalidad (`Pokemon`, `PokemonDetail`, `CatalogQuery`, `TriviaQuestion`, `Achievement`…), contratos de repositorio (`PokemonRepository`, `FavoritesRepository`, `TriviaRepository`, `SettingsRepository`), casos de uso con lógica propia y estados de sincronización. **Dart puro**: no conoce Flutter, Drift ni GraphQL. | nada |
| **data** | Implementa los contratos: DAOs de Drift, cliente GraphQL, DTOs, mappers y la sincronización (coordinador del catálogo, verificador, `CatalogPageWriter` y coordinador del detalle). | domain |

`test/architecture/layer_imports_test.dart` y `test/architecture_test.dart` revisan los
`import` de cada archivo y fallan si el dominio importa Flutter, Drift o GraphQL, o si la
presentación accede a la base o a la API.

```mermaid
flowchart LR
    subgraph P[presentation]
        SCR[Pantallas<br/>catálogo · detalle · favoritos<br/>trivia · ajustes]
        CTRL[Controladores<br/>y providers]
        IND[ConnectivityBanner]
    end
    subgraph D[domain]
        REPOS[[Contratos de repositorio<br/>Pokemon · Favorites · Trivia · Settings]]
        UC[Casos de uso<br/>CalculateTypeMatchups<br/>GenerateTriviaQuestion<br/>EvaluateAchievements]
    end
    subgraph DATA[data]
        IMPL[Implementaciones<br/>de los repositorios]
        SYNC[CatalogSyncCoordinator<br/>CatalogVerifier<br/>DetailSyncCoordinator]
        WRITER[CatalogPageWriter]
        DAO[DAOs de Drift]
        REMOTE[PokemonRemoteDataSource<br/>GraphQLService]
    end
    subgraph CORE[core/network]
        MON[ServiceAvailabilityMonitor]
    end
    APP[app/bootstrap<br/>raíz de composición]
    DB[(SQLite<br/>Drift)]
    API[(PokeAPI<br/>GraphQL)]

    SCR --> CTRL
    CTRL -- watch --> REPOS
    CTRL --> UC
    CTRL -- estado del servicio --> MON
    IND -- estado del servicio --> MON
    IMPL -. implementa .-> REPOS
    IMPL -- lee --> DAO
    IMPL -- pide --> SYNC
    SYNC -- consultas --> REMOTE
    SYNC -- catálogo --> WRITER
    SYNC -- detalle --> DAO
    WRITER -- compara y escribe --> DAO
    DAO <--> DB
    REMOTE --> API
    MON -- health check --> API
    MON -- onReconnected --> APP
    APP -- inicio y reconexión --> SYNC
```

**Recorrido de un dato, desde PokeAPI hasta la pantalla:**

1. `CatalogSyncCoordinator` pide una página a `PokemonRemoteDataSource`.
2. El datasource ejecuta la consulta GraphQL, valida la respuesta y devuelve DTOs.
3. Un mapper convierte los DTOs en filas de Drift (*companions*).
4. `CatalogPageWriter` compara con lo que hay guardado, registra en consola los datos
   alterados, y `PokemonDao.upsertCatalogPage` guarda la página en una sola transacción.
5. Drift detecta el cambio y `watchCatalog()` emite la lista nueva.
6. `PokemonRepositoryImpl` convierte esas filas en entidades `Pokemon`.
7. `catalogStateProvider` combina la lista con el estado de la sincronización y produce un
   `CatalogState` (cargando, con datos, vacío o error).
8. `PokemonCatalogScreen` se vuelve a dibujar.

La interfaz nunca recibe una respuesta de GraphQL. Solo ve lo que hay en la base.

Solo hay casos de uso (*use cases*) donde hay lógica de negocio propia: `CalculateTypeMatchups`
(debilidades y resistencias), `GenerateTriviaQuestion` y `EvaluateAchievements`. Donde serían
clases que solo reenvían la llamada al repositorio, la presentación usa el contrato
directamente; ver [ADR-0005](docs/adr/0005-sin-casos-de-uso-de-paso.md).

`app/bootstrap/bootstrap.dart` es la **raíz de composición**: conecta las implementaciones
de `data` con los contratos que usa la presentación (*overrides* de Riverpod) y une el
monitor de conectividad con la sincronización, para que `core` no dependa de `features`.

## 6. Estructura del proyecto

```text
lib/
├── main.dart                       # PokedexApp (MaterialApp.router, temas e idioma)
├── app/
│   ├── bootstrap/bootstrap.dart    # Raíz de composición: providers, monitor y sync al iniciar
│   ├── l10n/                       # app_es.arb, app_en.arb y AppLocalizations generado
│   ├── router/app_router.dart      # Rutas (go_router, StatefulShellRoute con 4 pestañas)
│   ├── shell/main_shell.dart       # Barra de navegación inferior
│   └── theme/app_theme.dart        # Temas claro y oscuro, PokedexPalette, tema por tipo
├── core/                           # Compartido entre funcionalidades
│   ├── database/                   # AppDatabase, 22 tablas (catalog/, user/, sync/) y migraciones
│   ├── errors/failures.dart        # Jerarquía sellada de errores (Failure)
│   ├── images/                     # Caché de imágenes y reintento de carga
│   ├── network/                    # GraphQLService, health check, monitor y simulación de API caída
│   ├── presentation/               # Indicador de conectividad, PokedexScaffold, motion, breakpoints
│   ├── router/                     # Nombres de las rutas
│   ├── sync/                       # SyncStatus, LastSync, RetryPolicy y metadatos de sincronización
│   └── utils/result.dart           # Result<T, E> = Ok | Err
└── features/
    ├── pokemon/                    # Catálogo, detalle, búsqueda y filtros, Pokémon Card
    │   ├── domain/                 # entities/, repositories/ (contrato), usecases/
    │   ├── data/
    │   │   ├── datasources/local/  # PokemonDao, PokemonDetailDao y modelos de lectura/escritura
    │   │   ├── datasources/remote/ # Consultas GraphQL, DTOs, datasource remoto
    │   │   ├── mappers/            # DTO → fila de Drift → entidad
    │   │   ├── repositories/       # PokemonRepositoryImpl
    │   │   └── sync/               # CatalogSyncCoordinator, CatalogVerifier, CatalogPageWriter, DetailSyncCoordinator
    │   └── presentation/           # controllers/, screens/, widgets/, share/, theme/
    ├── favorites/                  # Favoritos: FavoritesDao, repositorio, pantalla y botón
    ├── trivia/                     # Trivia offline: preguntas, puntuación, ranking y logros
    └── settings/                   # Preferencias (user_setting): tema, idioma, juego preferido; herramientas debug (PA-08)
test/                               # Misma estructura que lib/, más:
├── accessibility/                  # Pruebas de accesibilidad (guidelines, 200 %, semántica)
├── architecture/                   # Reglas de dependencia entre capas
├── drift/                          # Esquemas guardados para probar las migraciones
└── helpers/                        # Repositorios falsos y en memoria para las pruebas
docs/
├── modelo-datos.md                 # Diagrama entidad-relación completo e índices
├── demo-restauracion.md            # Alterar y restaurar datos del catálogo (PA-16)
├── guia-demo.md                    # Guía de demostración (PA-08, favoritos, card, animaciones, Online-Preferred, accesibilidad)
└── adr/                            # Architecture Decision Records (0001 a 0007)
```

## 7. Estrategia Offline-First

La regla central: **la base local es la única fuente de lectura de la interfaz** (OF-16, OF-17).

- **Una sola vía de escritura.** El catálogo solo lo escribe la sincronización
  (`CatalogSyncCoordinator` y `CatalogVerifier`), y siempre a través de
  `CatalogPageWriter`. La interfaz no espera a la red: observa la base, y cuando la
  sincronización escribe, la pantalla se actualiza sola.
- **Online-Preferred (P-02, OF-01).** Con servicio, al iniciar y al reconectar se vuelve a
  pedir todo a PokeAPI aunque los datos estén vigentes. La respuesta se valida, se guarda y
  llega a la pantalla a través de la base. Ver
  [ADR-0007](docs/adr/0007-online-preferred-refresco-al-iniciar-y-reconectar.md).
- **Abre de inmediato (OF-03, PA-01).** `bootstrap()` dibuja la aplicación primero, y
  después del primer cuadro (`addPostFrameCallback`) arranca el monitor de conectividad y
  la sincronización en segundo plano (`unawaited`), sin esperarlos. Si ya hay datos
  guardados, se ven al instante.
- **Sin trabajo pesado en el hilo de la interfaz (RNF-REN-03).** La lectura del JSON de
  cada página y su conversión a filas de Drift se ejecutan en *isolates* secundarios
  (`Isolate.run`), así que la lista se puede desplazar con fluidez mientras se descarga.
- **Sin conexión (OF-05, OF-10).** Los datos están en un archivo SQLite que persiste entre
  ejecuciones, y las imágenes vistas están en la caché de disco. Si la red falla, la
  sincronización termina en error, pero **nunca borra datos locales** (OF-04).
- **Estados de la pantalla.** `resolveCatalogState` combina tres fuentes: la lista de la
  base, el estado de la sincronización y la disponibilidad del servicio.

| Lista en la base | Estado de la sync | Pantalla |
|---|---|---|
| Con datos | Cualquiera | Lista (con barra de progreso si está sincronizando) |
| Vacía | En curso | Esqueleto de carga |
| Vacía | Sin iniciar, con red | Esqueleto de carga |
| Vacía | Sin iniciar, **sin red** | «Catálogo aún no descargado» de inmediato, sin esperar a que falle una petición |
| Vacía | Falló por red, espera reintento o falló estando offline | «Catálogo aún no descargado» + «Reintentar» |
| Vacía | Falló por otro motivo, con red | Error con el mensaje + «Reintentar» |
| Vacía | Terminó bien | «Catálogo vacío» |

Con datos en pantalla, un error de red no cambia la pantalla a «Error»: el usuario sigue
viendo lo que ya tenía, y el indicador global informa que está offline.

## 8. GraphQL y paginación

- **Endpoint:** `https://graphql.pokeapi.co/v1beta2`, con un tiempo límite de 15 s por
  petición.
- **Consultas** (`pokemon_queries.dart`):
    - `GetReferenceData`: tipos (con su nombre en español), tabla de efectividades,
      generaciones, grupos de versiones y grupos huevo. Se descarga una vez porque casi
      nunca cambia.
    - `GetPokemonCount`: número total de Pokémon (`pokemon_aggregate`), para saber cuántas
      páginas hay.
    - `GetPokemonPage($limit, $offset)`: una página de Pokémon ordenada por `id`, con su
      especie, formas, tipos, estadísticas base y URLs de imágenes.
    - `GetPokemonById($id)`: los mismos campos que una página, para un solo Pokémon. Lo usa
      la verificación al abrir el detalle.
    - `GetPokemonDetail($id)`: habilidades (nombre en español, efecto y si es oculta),
      movimientos por grupo de versiones y método de aprendizaje, grupos huevo y la cadena
      evolutiva con sus disparadores. Se pide bajo demanda, al abrir el detalle.
- **Comprobación de salud** (`graphql_health_check.dart`): `query HealthCheck { __typename }`,
  con un tiempo límite de 4 s. Solo confirma que la API responde.
- **Nombres en español:** las consultas filtran las traducciones con `language_id: 7`
  (español) en la misma petición, así que no hace falta una consulta por idioma.
- **Paginación por *offset*** con páginas de **50** Pokémon en la primera descarga y de
  **200** en los refrescos, ordenadas por `id` para que el orden sea estable entre
  peticiones (RF-CAT-02). Se eligió *offset* porque es lo que
  ofrece la API de PokeAPI (Hasura), y porque guardar el *offset* permite reanudar.
  Ver [ADR-0003](docs/adr/0003-paginacion-por-offset-con-reanudacion.md).
- **Validación (OF-04).** El datasource rechaza con `ValidationFailure` cualquier página con
  id inválido, sin especie, sin tipos o sin las 6 estadísticas base. Una página mala nunca
  llega a la base.
- **Errores tipados.** `GraphQLService` traduce cada problema a un `Failure`: sin red
  (`NetworkFailure`), tiempo agotado (`TimeoutFailure`), HTTP 429 (`RateLimitFailure`),
  otro error HTTP (`ServerFailure`) o error de la consulta (`GraphQLFailure`).

## 9. Estrategia de sincronización

```mermaid
flowchart TD
    START([Disparador:<br/>inicio · reconexión · deslizar/Reintentar]) --> SVC{¿Inicio o reconexión<br/>con servicio, o manual?}
    SVC -- sí --> REFRESH[refresh: forzada,<br/>Online-Preferred]
    SVC -- no --> NORMAL[syncCatalog: según vigencia]
    REFRESH --> RUN{¿Ya hay una<br/>sync en curso?}
    NORMAL --> RUN
    RUN -- sí --> JOIN[Se reutiliza la misma<br/>sincronización]
    RUN -- no --> FRESH{¿Datos vigentes<br/>y no es forzada?}
    FRESH -- sí --> END0([Nada que hacer])
    FRESH -- no --> REF{¿Forzada o referencia<br/>vencida, más de 30 días?}
    REF -- sí --> DLREF[Descargar tipos, generaciones,<br/>efectividades… y guardarlos]
    REF -- no --> COUNT
    DLREF --> COUNT[Pedir el total de Pokémon]
    COUNT --> OFF[Offset inicial:<br/>nextOffset si quedó cortada, si no 0]
    OFF --> LOOP{offset menor que total?}
    LOOP -- sí --> PAGE[Pedir página:<br/>50 primera descarga · 200 refresco]
    PAGE --> TX[CatalogPageWriter: comparar y registrar<br/>diferencias · transacción con upsert<br/>+ nextOffset]
    TX --> EMIT[Emitir progreso<br/>X de Y]
    EMIT --> LOOP
    LOOP -- no --> DONE[Marcar completed<br/>y lastSuccessAt]
    DONE --> OK([SyncCompleted])
    PAGE -. error .-> FAIL[Guardar status failed,<br/>lastError y lastAttemptAt]
    COUNT -. error .-> FAIL
    FAIL --> ERR([SyncFailed: la próxima<br/>vez reanuda desde nextOffset])
```

| Decisión (§11)                  | Cómo se resolvió                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
|---------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **PS-02 Carga inicial**         | En la primera ejecución se descargan los datos de referencia y **todo el catálogo** (todas las páginas), para que funcione sin conexión. Los datos de detalle (habilidades, movimientos, evoluciones) se descargan bajo demanda, al abrir cada Pokémon.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        |
| **PS-03 Vigencia**              | El catálogo se considera vigente durante **24 h** desde su última sincronización exitosa, la referencia durante **30 días** y el detalle de cada Pokémon durante **7 días**. La vigencia es **informativa** (ADR-0007): se muestra en el indicador y decide la primera descarga y la reanudación cuando no hay servicio confirmado. Con servicio, la app prioriza la versión remota aunque los datos estén vigentes (P-02).                                                                                                                                                                                                                                                                                                                                                                                                                    |
| **PS-04 Disparadores**          | (1) **Al iniciar la app:** se espera a saber si hay servicio; con servicio, refresco completo aunque esté vigente; sin servicio, solo lo que la vigencia pida. (2) **Al recuperar el servicio** (de *Offline* o *Servicio no disponible* a *Online*): refresco completo. (3) **Manual:** deslizando la lista o con «Reintentar». (4) **Comprobación periódica** del verificador, cada 2 min con servicio. (5) **Detalle abierto al recuperar el servicio:** se descarga ese detalle, sin salir de la pantalla.                                                                                                                                                                                                                                                                                                                                 |                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| **PS-05 Identificación**        | Se usan los ids de PokeAPI como claves primarias: `species.id` es el número de Pokédex, `pokemon.id` identifica cada Pokémon (incluidas las formas regionales) y `pokemon_form.id` cada forma. Son estables entre sincronizaciones.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| **PS-06 Sin duplicados**        | `insertAllOnConflictUpdate` (*upsert*): si la fila ya existe, se actualizan todas sus columnas. Para los tipos de cada Pokémon se borran los anteriores y se insertan los nuevos dentro de la misma transacción. Las claves primarias impiden duplicados.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                      |
| **PS-07 Interrupciones**        | Cada página se guarda en una transacción junto con el `nextOffset`. Si la app se cierra o falla la red a mitad, la página en curso no se guarda a medias, y la próxima sincronización **continúa desde `nextOffset`**.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         |
| **PS-09 Última sincronización** | `sync_metadata` guarda, por recurso (`reference`, `catalog`), el estado, `lastSuccessAt`, `lastAttemptAt`, `nextOffset`, `totalCount` y `lastError`. El indicador muestra la hora de `lastSuccessAt` y la procedencia: «Datos remotos» si se confirmaron contra PokeAPI en esta sesión, «Datos locales» si no.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 |
| **PS-10 Fallos**                | Cada error queda registrado en `sync_metadata` (`failed`, mensaje, hora). La política de reintentos (`RetryPolicy`) usa *backoff* exponencial con espera inicial de **2 s**, factor **2**, tope de **60 s**, *jitter* de **±20 %** y un máximo de **5 intentos totales** (1 inicial + hasta 4 reintentos). Se reintentan `NetworkFailure`, `TimeoutFailure`, `ServerFailure` 5xx (o fallo de transporte sin código) y `RateLimitFailure` (esperando al menos su `Retry-After`); no se reintentan `ValidationFailure`, `GraphQLFailure`, `CacheFailure` ni `ServerFailure` 4xx. Si se pierde la red se cancela la espera y el contador se reinicia al reconectar o refrescar manualmente. El esquema está en la versión 2, con su estrategia de migración ya declarada en `AppDatabase`.                                                        |
| **PS-11 Datos del usuario**     | La sincronización y la verificación de alteraciones nunca escriben en `favorite`, `trivia_*`, `achievement_unlocked` ni `user_setting`. La clave foránea de `favorite` **no tiene borrado en cascada**: la base impide borrar un Pokémon que esté en favoritos. Hay pruebas para ambas cosas.                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  |
| **PS-12 Alteraciones**          | **Sobrescritura en cada comprobación.** Cada página que llega de PokeAPI se escribe con `CatalogPageWriter`: primero compara las filas locales con las remotas y registra en consola cada diferencia (`[Verificación] bulbasaur (#1): name <<alterado>> -> <<bulbasaur>>`), y después hace el *upsert*, que actualiza todas las columnas y reinserta las relaciones. La comparación solo informa; la restauración la garantiza la sobrescritura completa, aunque el campo alterado no esté entre los comparados. El detalle de un Pokémon se restaura sobrescribiéndolo completo al abrirlo, sin registro campo por campo. Frecuencia: al iniciar y al reconectar (refresco completo), al abrir un detalle y cada **2 min** (una página de 200, rotando). Ver la sección siguiente y [docs/demo-restauracion.md](docs/demo-restauracion.md).  Cada página trae también los tipos de sus Pokémon, así que un tipo alterado se restaura con cualquier página que lo use y la diferencia se registra con el nombre remoto (`tipos <<alterado, poison>> -> <<grass, poison>>`, PFL-43). |

**Concurrencia.** Si se piden varias sincronizaciones a la vez (por ejemplo, al iniciar y al
reconectar), todas reciben el mismo `Future` y solo se ejecuta una.

### Verificación de datos del catálogo (PS-12, OF-19, OF-20)

La comprobación se reparte entre dos piezas, que escriben por el mismo camino
(`CatalogPageWriter`). `CatalogSyncCoordinator` hace el refresco completo (con reanudación,
reintentos e indicador). `CatalogVerifier`
(`lib/features/pokemon/data/sync/catalog_verifier.dart`) hace las comprobaciones puntuales.

| Cuándo (OF-20) | Quién | Qué descarga y sobrescribe | Llamadas |
|---|---|---|---|
| Al iniciar, con servicio | Coordinador (`refresh()`) | Datos de referencia y todas las páginas de 200, aunque estén vigentes | ~9 |
| Al recuperar el servicio | Coordinador (`refresh()`) | Lo mismo | ~9 |
| Al abrir un detalle | Verificador | El catálogo de ese Pokémon (`GetPokemonById`) y su detalle, forzado | 2 |
| Cada 2 min, con servicio | Verificador | Una página de 200. El avance se guarda en `sync_metadata` con la clave `catalog_verification`, en la misma transacción que la página | 1 |
| Al recuperar el servicio con un detalle abierto | Proveedor del detalle (`pokemonDetailStreamProvider`) | El detalle de ese Pokémon, forzado | 1 |

- **Sin servicio se pausa.** Si no hay servicio, no hay refresco, la comprobación periódica
  se salta y abrir un detalle solo lo descarga si falta o venció.
- **Sin trabajo duplicado.** Mientras el coordinador sincroniza, el turno periódico se salta
  (RNF-RES-03).
- **No toca la vigencia.** El verificador nunca escribe las claves `catalog` ni
  `reference`: la hora que muestra el indicador depende solo del coordinador, que la
  actualiza al terminar cada refresco.
- **Sin reintentos propios.** Una página que falla no mueve el avance y se repite en el
  siguiente turno. No se usa `RetryPolicy`, para no multiplicar las llamadas justo cuando
  la API falla, por el límite de PokeAPI de **100 llamadas por hora por IP**. Si falla
  teniendo servicio, pide un `recheck()` al monitor, como el coordinador.
- **Sin reconstrucciones innecesarias.** Drift avisa a las consultas observadas aunque los
  valores no cambien, así que `watchCatalog` usa `distinct` con `listEquals`: si la lista es
  igual, la pantalla no se entera.
- **Los tipos viajan con cada página (PFL-43).** La consulta del catálogo trae también el
  nombre de cada tipo, así que abrir un detalle o el turno periódico restauran un tipo
  alterado en `type`. El refresco completo lo restaura antes, al escribir la referencia, y
  en ese caso no queda línea en consola.

### Presupuesto de llamadas a PokeAPI

PokeAPI GraphQL permite **100 llamadas por hora por IP**. Con la app abierta:

| Origen | Cuándo | Llamadas |
|---|---|---|
| *Health check* del monitor | Cada 3 min en *Online* | ~20 por hora |
| Turno del verificador | Cada 2 min, una página de 200 | ~30 por hora |
| Refresco Online-Preferred | Cada inicio o reconexión con servicio | ~9 (referencia, total y 7 páginas) |
| Detalle | Al abrir un Pokémon con servicio | 2 (catálogo y detalle) |

El gasto fijo es de unas 50 llamadas por hora en *Online*, lo que deja margen para unos 5
inicios o reconexiones, o unos 25 detalles, en la misma hora. En *Servicio no disponible*
solo se gastan las comprobaciones de salud (cada 30 s). Si aun así PokeAPI responde 429,
la sincronización espera el `Retry-After` (RNF-RES-05).

## 10. Persistencia local

- **Motor:** SQLite a través de Drift, en el archivo `pokedex.sqlite` del almacenamiento
  privado de la app. Las fechas se guardan como enteros (segundos desde 1970), el formato por defecto de Drift.
- **Integridad:** claves foráneas activadas (`PRAGMA foreign_keys = ON`) cada vez que se abre
  la base.
- **22 tablas** en tres grupos: catálogo (16), usuario (5) y sincronización (1). Las del
  detalle (habilidades, movimientos, evoluciones, grupos huevo) se llenan bajo demanda, al
  abrir cada Pokémon. Ver [docs/modelo-datos.md](docs/modelo-datos.md).
- **Índices** en las columnas usadas para buscar, filtrar y ordenar (`RNF-REN-02`, `PFL-26`):
  - `idx_pokemon_name` (`pokemon.name`): búsqueda de texto con SQL `LIKE` y ordenación alfabética.
  - `idx_pokemon_species` (`pokemon.species_id`): *join* con `species` y ordenación por número de Pokédex.
  - `idx_pokemon_bst` (`pokemon.base_stat_total`): ordenación por total de estadísticas base (asc/desc).
  - `idx_species_generation` (`species.generation_id`): filtro por una o varias generaciones.
  - `idx_pokemon_type_type` (`pokemon_type.type_id`): subconsulta `EXISTS` para filtrar por tipo sin perder los tipos secundarios.
- `base_stat_total` es una **columna generada** por SQLite (suma de las 6 estadísticas), así
  que nunca se desincroniza.

Modelo principal (el diagrama completo, con columnas e índices, está en
[docs/modelo-datos.md](docs/modelo-datos.md)):

```mermaid
erDiagram
    generation ||--o{ species : "introduce"
    species ||--|{ pokemon : "tiene formas"
    pokemon ||--o{ pokemon_form : "apariencias"
    pokemon ||--|{ pokemon_type : "tiene"
    type ||--o{ pokemon_type : "clasifica"
    type ||--o{ type_efficacy : "ataca / defiende"
    pokemon ||--o| favorite : "puede ser"
    trivia_result ||--|{ trivia_answer : "contiene"

    species {
        int id PK "número de Pokédex"
        text name
        int generation_id FK
        int evolution_chain_id
    }
    pokemon {
        int id PK
        int species_id FK
        text name
        bool is_default
        int hp "y las otras 5 estadísticas"
        int base_stat_total "columna generada"
        text artwork_url
        datetime updated_at
    }
    pokemon_type {
        int pokemon_id PK
        int slot PK
        int type_id FK
    }
    type {
        int id PK
        text name
        text name_es
    }
    favorite {
        int pokemon_id PK
        datetime created_at
    }
    user_setting {
        text key PK
        text value
    }
    sync_metadata {
        text resource_key PK
        text status
        datetime last_success_at
        int next_offset
        int total_count
        text last_error
    }
```

**Relación con el modelo conceptual (Diagrama 6 del enunciado):**

- `POKEMON` se divide en `species`, que tiene el número de Pokédex y la cadena evolutiva, y
  `pokemon`, que tiene las estadísticas, la altura, el peso y las imágenes de cada Pokémon
  concreto (incluidas las formas regionales).
- Las estadísticas base son columnas de `pokemon`: siempre son exactamente seis, así que no
  justifican una tabla aparte.
- `EVOLUTION` relaciona especies, no Pokémon, como indica la nota del diagrama.
- `cursor_or_offset` se llama `next_offset`, porque la estrategia elegida es *offset*.
- Las debilidades no se guardan: se calculan a partir de `type_efficacy`.

### Migraciones del esquema (PS-10)

La versión del esquema está en `schemaVersion` de `lib/core/database/app_database.dart`. Cuando
la app abre una base con una versión menor, Drift ejecuta `onUpgrade` y la actualiza sin borrar
los datos.

| Versión | Cambio |
| --- | --- |
| 1 | Esquema del avance: 21 tablas de catálogo, usuario y sincronización |
| 2 | Tabla `user_setting` (preferencias del usuario: clave → valor) |

**Cómo se hace un cambio de esquema:**

1. Modificar las tablas y subir `schemaVersion`.
2. Ejecutar `dart run drift_dev make-migrations`. Guarda la foto de la nueva versión en
   `drift_schemas/` y regenera `app_database.steps.dart` y las pruebas de `test/drift/`.
3. Escribir el paso nuevo (`fromNToN+1`) dentro de `stepByStep`. Cada paso usa la foto de su
   versión, no las tablas actuales, así que los pasos viejos no se modifican nunca.
4. Ejecutar `flutter test test/drift`.

**Pruebas:** `test/drift/pokedex/migration_test.dart` crea una base de cada versión anterior, la
migra y comprueba que el resultado es igual al esquema nuevo. Otra prueba llena una base v1 con
un Pokémon y un favorito y verifica que siguen ahí después de migrar. Se ejecutan en CI con
`flutter test`.

**Datos del usuario (PS-11):** las tablas de `tables/user/` (favoritos, trivia, logros y
preferencias) solo las escriben sus repositorios. La sincronización del catálogo nunca las toca.

## 11. Gestión de conectividad

`ServiceAvailabilityMonitor` combina dos señales, porque **tener red no significa que la API
responda**:

1. `connectivity_plus` informa si hay una interfaz de red activa (Wi-Fi, datos).
2. Un *health check* GraphQL (`query { __typename }`, con 4 s de tiempo límite) comprueba que
   PokeAPI responde de verdad (IND-02).

```mermaid
stateDiagram-v2
    [*] --> verifying
    verifying --> online: health check OK (dispara el refresco si venía de offline/caída)
    verifying --> serviceUnavailable: health check falla
    verifying --> offline: no hay red
    online --> offline: se pierde la red (tras 1,5 s)
    online --> verifying: fallo de sync (recheck)
    online --> serviceUnavailable: comprobación periódica silenciosa falla (cada 3 min)
    serviceUnavailable --> offline: se pierde la red (tras 1,5 s)
    serviceUnavailable --> verifying: recheck manual o simulación (PA-08)
    serviceUnavailable --> online: comprobación periódica silenciosa OK (cada 30 s), dispara el refresco
    offline --> verifying: vuelve la red
```

- **Sin parpadeos (IND-06).** La pérdida de red espera 1,5 s antes de mostrarse. Si la red
  vuelve antes, el indicador no cambia.
- **Reconexión (OF-11, OF-12).** Al pasar de *Offline* o *Servicio no disponible* a *Online*,
  el monitor dispara el refresco Online-Preferred del catálogo (`refresh()`, conectado en
  `bootstrap.dart`).
- **Comprobación periódica según el estado (IND-03).** Con la red activa, el temporizador
  del monitor despierta cada **30 s** (`periodicCheckInterval`). En *Servicio no disponible*
  comprueba en cada turno, para notar rápido cuando vuelve la API. En *Online* solo comprueba
  si pasaron **3 min** desde la última comprobación (`onlineCheckInterval`), por el límite de
  llamadas de PokeAPI. Esta comprobación es **silenciosa**: no pasa por *Verificando*, así
  que el indicador solo cambia si el estado cambia (IND-06). Además,
  `CatalogSyncCoordinator` y `CatalogVerifier` piden un `recheck()` si una petición falla
  teniendo red (`onSyncFailed`, `onFailed`), así que una caída se detecta en ese momento.
- **Simulación de API caída en modo debug (PA-08).** Cuando `kDebugMode` es `true`, la pestaña
  **Ajustes** muestra el interruptor «Simular API caída» (`simulateApiOutageProvider`), que hace
  fallar tanto `PokeApiGraphQLHealthCheck` como `GraphQLService` (con `ServerFailure` 503) sin
  desconectar la red del dispositivo. En compilaciones *release* queda oculto automáticamente.
  Ver [docs/guia-demo.md](docs/guia-demo.md).
- **Indicador global** (`ConnectivityBanner`). Muestra un estado por vez, con icono, texto y
  etiqueta para lectores de pantalla (IND-05). Las prioridades: sin red → *Offline*; sync en
  curso → *Sincronizando* (con "X de Y"); API caída → *Servicio no disponible*; si no →
  *Online*. La segunda línea muestra la procedencia y la hora de la última sincronización
  (IND-04): en *Online*, «Datos remotos · actualizado HH:MM» si se confirmaron contra
  PokeAPI en esta sesión, o «Datos locales · última sincronización HH:MM» si no; sin
  servicio, siempre «Datos locales».

## 12. Funcionalidades implementadas

Esta sección describe cada funcionalidad de la Pokédex: lo que hace, cómo está construida
y los requisitos que cubre. Lo que tiene que ver con la sincronización y la conectividad
está en las secciones 9 y 11.

### Detalle de Pokémon (RF-DET-01 a 10)

Los datos del detalle (habilidades, movimientos, evoluciones, grupos huevo, formas y
juegos) se descargan **bajo demanda**: al abrir un Pokémon, con la consulta
`GetPokemonDetail`, y se guardan en la base local con una vigencia de 7 días (PS-02). Sin
conexión se muestra lo guardado. Lo que nunca se descargó aparece como «Pendiente de
descarga», y se descarga solo si el servicio vuelve con el detalle abierto.

| Requisito | Qué muestra |
|---|---|
| **RF-DET-01** Identidad | Nombre, número de Pokédex nacional, uno o dos tipos e ilustración oficial. Si falta la ilustración se usa el *sprite*, y si falta también, un icono de respaldo. |
| **RF-DET-02** Estadísticas | Una barra por estadística (PS, Ataque, Defensa, At. Esp., Def. Esp., Velocidad) con su valor y su porcentaje sobre 255, y el total. |
| **RF-DET-03** Habilidades | Nombre, la marca «Oculta» cuando corresponde y el efecto resumido a 160 caracteres como máximo. |
| **RF-DET-04** Evoluciones | Árbol con ramas (por ejemplo, Eevee) y el disparador de cada paso: nivel, amistad, objeto, intercambio u hora del día. «No evoluciona» si no tiene. Tocar una evolución abre su detalle. |
| **RF-DET-05** Movimientos | Por defecto, el juego preferido (que se recuerda entre sesiones) y el método «Nivel». Filtros por método (Nivel, MT, Tutor, Huevo), orden por nivel o por nombre, y lista virtualizada (`SliverList.builder`). |
| **RF-DET-06** Debilidades | Grupos ×4, ×2, ×½, ×¼ y ×0, calculados con la tabla de efectividades descargada (`CalculateTypeMatchups`). |
| **RF-DET-07** Metadatos | Altura, peso y grupos huevo. |
| **RF-DET-08** Formas | Selector cuando la especie tiene varias (formas regionales, Mega…), que cambia la imagen, los tipos y los movimientos. |
| **RF-DET-09** *Shiny* | Botón para alternar la apariencia variocolor cuando existen sus imágenes. |
| **RF-DET-10** Acciones | Favorito animado, compartir la Pokémon Card y los juegos en que aparece. |

En pantallas anchas (desde 760 dp) el detalle se muestra en dos columnas. El color de la
cabecera y de los elementos de la pantalla sale del tipo principal del Pokémon (ver
«Temas y diseño responsivo»).

### Búsqueda, filtros y orden (RF-CAT-03, RF-FIL-01, RF-FIL-03 a 05)

- **Búsqueda por nombre** con espera de **400 ms** mientras se escribe
  (`CatalogQueryController`), para no consultar la base en cada letra.
- **Filtros** por uno o varios tipos y por una o varias generaciones. Cada generación
  muestra el nombre de su región principal.
- **Orden** por número, nombre o total de estadísticas base, ascendente o descendente.
- **Todo es una consulta a la base local** (`PokemonDao.watchCatalog`), con los índices de
  la sección 10, así que funciona igual sin conexión (RF-FIL-05, PA-05).
- **Se conserva entre sesiones** (RF-FIL-04): la búsqueda, los filtros y el orden
  (`CatalogQuery`) se guardan como JSON en `user_setting` cada vez que cambian, y se leen
  al abrir la app.
- **Catálogo parcial:** si la descarga del catálogo no ha terminado, un aviso indica
  cuántos Pokémon hay de cuántos («Catálogo parcial: X de Y descargados»), para que
  un resultado vacío no parezca definitivo.

### Favoritos (RF-FAV-01 a 04, OF-07)

`FavoritesRepository` (contrato en `features/favorites/domain`, implementación en
`features/favorites/data`) trabaja solo sobre la base local, así que marcar, desmarcar y
ver la lista funcionan igual con o sin conexión (OF-07, PA-06).

- **Alta y baja:** `toggle(id)` en una transacción: intenta borrar y, si no había nada
  que borrar, inserta. Devuelve si quedó como favorito.
- **Reactividad (RF-FAV-04):** los corazones observan `watchFavoriteIds()` a través de un
  solo `StreamProvider`, y cada botón usa `select` para reconstruirse solo cuando cambia
  su propio Pokémon. La pantalla observa `watchFavorites()`, un *join* con el catálogo, de
  modo que también refleja cambios de la sincronización o de la verificación (PS-12).
- **Orden:** del más reciente al más antiguo. `created_at` se guarda en segundos, así que
  los marcados en el mismo segundo se ordenan por número.
- **Tiempo de escritura (RF-FAV-04):** medido con `Stopwatch` en el repositorio, en modo
  debug, en un Samsung Galaxy A32: **30 ms** típico y **50 ms** el máximo, por debajo de
  los 150 ms exigidos. La primera escritura de la sesión es la más lenta.
- **Datos asociados offline (RF-FAV-03):** al marcar un favorito con servicio, en segundo
  plano se descarga su detalle (si falta o venció) y se precargan su imagen normal y la
  *shiny* en la caché de imágenes. Si la descarga falla, el favorito queda guardado igual.
- **Separación (PS-11):** `PokemonDao` (la sincronización) no declara la tabla `favorite`,
  así que no puede escribirla. La clave foránea no tiene borrado en cascada.

### Trivia «¿Quién es este Pokémon?» (RF-TRV-01 a 06)

Reglas de partida y puntuación implementadas en `lib/features/trivia/domain/rules/trivia_scoring.dart`:

- **Duración de partida:** **10 preguntas** por partida sin repetir el Pokémon objetivo (`GenerateTriviaQuestion`), con **4 opciones** distintas (1 correcta + 3 distractores).
- **Tiempo límite:** **15 segundos** por pregunta; el temporizador vive en `TriviaController` (`NotifierProvider`) para no reiniciarse al rotar el dispositivo.
- **Puntuación:** **100 puntos base + 10 puntos por cada segundo restante** al acertar (`100` a `250 pts` por pregunta; máximo `2 500 pts`). Respuesta incorrecta o tiempo agotado suman `0` puntos.
- **Silueta y revelado:** `TriviaSilhouetteImage` aplica un `ColorFiltered` negro (`BlendMode.srcIn`) y revela la imagen original con `AnimatedCrossFade` (`450 ms`) al responder.
- **Modo offline y umbral mínimo (`OF-09`, `PA-11`, `PA-15`):** solo se eligen Pokémon cuya imagen ya esté en `PokemonImageCache`, exigiendo un mínimo de **20 Pokémon** con imagen disponible. Si hay red, se precargan las imágenes de las siguientes preguntas en segundo plano.  Los disponibles se recalculan cada vez que se entra a la pestaña Trivia, porque las pestañas se mantienen vivas (`StatefulShellRoute.indexedStack`) y desde la última vez pudieron verse más imágenes. Un disponible es la forma por defecto de una especie con su artwork o su sprite en caché: se cuentan Pokémon distintos, no imágenes.
- **Persistencia histórica:** al finalizar se guardan el resumen en `trivia_result` y las 10 respuestas en `trivia_answer` dentro de una transacción (`trivia_answer.pokemon_id` no tiene FK a `pokemon` para preservar el historial).
- **Ranking local Top 10 (`RF-TRV-03`, `PFL-28`):** muestra las 10 mejores partidas guardadas en `trivia_result` ordenadas por puntuación descendente (con fecha y aciertos), 100 % sin conexión.
- **Logros desbloqueables (`RF-TRV-04`, `PFL-28`):** definidos en código mediante `enum Achievement` y evaluados al terminar cada partida con `EvaluateAchievements`. La tabla `achievement_unlocked` solo guarda `achievement_key` y `unlocked_at`. Los logros bloqueados se muestran en gris con icono de candado y su requisito escrito. Ni el ranking ni los logros son tocados por la sincronización ni la restauración del catálogo (`PS-11`).

| Clave (`achievement_key`) | Título | Umbral / Requisito |
|---|---|---|
| `first_game` | Primera partida | Completa 1 partida de trivia |
| `perfect_score` | Maestro Pokédex | Consigue 10/10 aciertos en una partida |
| `five_games` | Entrenador constante | Juega 5 partidas completas |
| `streak_five` | Racha imparable | Acierta 5 preguntas seguidas en una partida |
| `score_1000` | Mil puntos | Acumula 1 000 puntos en total |
| `score_5000` | Leyenda de la trivia | Acumula 5 000 puntos en total |

### Pokémon Card compartible (RF-COM-01, RF-DET-10)

El botón **Compartir** del detalle abre una vista previa con la tarjeta y el botón
**Compartir imagen**.

- **Diseño fijo:** `PokemonCard` mide siempre 360 × 504 píxeles lógicos, con su propio
  estilo de texto y sin escalar la letra del sistema, así que se dibuja igual en cualquier
  pantalla. En pantallas estrechas la vista previa la reduce con un `FittedBox`, sin
  cambiar su tamaño lógico.
- **Imagen sin red:** antes de dibujarla se busca el *artwork* y el *sprite* en la caché de
  imágenes; solo si no están se intenta descargarlos (con un tope de 8 s). Si no hay
  ninguno, la tarjeta usa el icono de respaldo.
- **Captura:** `RepaintBoundary.toImage(pixelRatio: 3)` genera un PNG de **1080 × 1512**
  píxeles, el mismo en cualquier teléfono, porque la captura ignora la escala de la vista
  previa.
- **Compartir:** `share_plus` con los bytes en memoria, el nombre `pokemon-<id>.png` y un
  texto que describe la tarjeta (nombre, número, tipos y total de estadísticas). Ese mismo
  texto es la descripción de la tarjeta para TalkBack.

### Animaciones y transiciones (RF-COM-02, RF-COM-03)

- **Hero de la imagen (RF-COM-02).** La imagen viaja de la tarjeta (catálogo o favoritos)
  al detalle y de vuelta. El `tag` incluye la pestaña de origen
  (`pokemon-artwork-catalog-25`, `pokemon-artwork-favorites-25`) para que nunca haya dos
  iguales.
  - *Sin vacíos en el destino:* la tarjeta pasa el `Pokemon` en el `extra` de
    `go_router`, y mientras el detalle carga muestra su cabecera con esos datos, así el
    `Hero` de destino existe desde el primer cuadro. La URL sigue llevando el id: si no
    llega el `extra` (por ejemplo, desde una evolución), el detalle carga igual, sin vuelo.
  - *Sin recrearse a mitad del vuelo:* «cargando» y «cargado» usan el mismo widget de
    contenido, así que la cabecera se actualiza en su lugar cuando llegan los datos.
  - *Sin parpadeos:* durante el vuelo se muestra la imagen de la tarjeta, que ya está
    decodificada, y al tocarla se precarga en memoria la imagen del detalle a su tamaño.
- **Transiciones de página.** Un fundido hacia arriba para todas las rutas, definido una
  sola vez en el tema (`pageTransitionsTheme`).
- **Microinteracciones (RF-COM-03).** Corazón de favorito (escala y color), cambio de
  imagen al pasar a *shiny* o a otra forma, aparición escalonada de los chips de tipo en
  el detalle, revelado de la silueta y aviso de logro en la trivia, y cambio de estado
  del indicador de conectividad.
- **Reducir animaciones.** Con la opción del sistema «Quitar animaciones», todas las
  duraciones pasan a cero (`motionDuration`), las páginas aparecen sin transición y el
  `Hero` se apaga (`HeroMode`). La app funciona igual.
- **Fluidez durante la sincronización (PA-14).** Medido en modo *profile* en un
  Samsung Galaxy A32, con una sincronización completa en curso: desplazamiento,
  apertura de detalles y cambio de pestañas sin cuadros por encima de los 16 ms.
  La lista no tiene animaciones propias; el parseo corre en un *isolate* y las
  escrituras en lotes.

### Accesibilidad (RNF-ACC-01 a 05, RF-COM-04)

| Requisito | Cómo se cumple | Cómo se verifica |
|---|---|---|
| **RNF-ACC-01** Etiquetas `Semantics` | Las tarjetas del catálogo y de favoritos se leen como un solo elemento («Bulbasaur, número 1, tipo Planta y Veneno»). El favorito dice la acción («Agregar a favoritos» o «Quitar de favoritos»). El indicador lee el estado y la procedencia de los datos. La ilustración del detalle dice «Ilustración de Bulbasaur» (o «variocolor»). Cada estadística se lee con su valor y su porcentaje en el idioma activo. Las secciones del detalle son encabezados, para saltar entre ellas. | `labeledTapTargetGuideline` y pruebas de semántica en `test/accessibility/`; recorrido con TalkBack |
| **RNF-ACC-02** Contraste 4,5:1 y 3:1 | Los colores de los chips de tipo están pensados en parejas texto/fondo: como mínimo 6,16:1 en el tema claro y 7,54:1 en el oscuro, en los 18 tipos. El número de la cabecera del detalle usa el color de texto del tipo, porque el fondo de la cabecera cambia con el tipo. | `textContrastGuideline` en catálogo, detalle, favoritos y trivia, en los dos temas; `type_colors_contrast_test.dart` calcula la relación de WCAG para los 18 tipos |
| **RNF-ACC-03** Objetivos de 48 × 48 dp | Todos los elementos táctiles miden al menos 48 dp. Las pestañas de la trivia (antes de 36 dp) crecen en área táctil sin cambiar su aspecto (`ConstrainedBox(minHeight: 48)`). | `androidTapTargetGuideline` en las cuatro pantallas y en los dos temas |
| **RNF-ACC-04** Texto al 200 % | Los textos bajan de línea en vez de cortarse: la cabecera de la partida es un `Wrap` (el tiempo pasa a la segunda línea si no cabe), y los mensajes del resultado usan `Flexible`. Las vistas largas se desplazan. | Pruebas con `textScaleFactor = 2,0` en un teléfono de 360 dp: catálogo, detalle, favoritos y la trivia completa (inicio, ranking, logros, partida y resultado); revisión en el teléfono con el tamaño de fuente máximo del sistema |
| **RNF-ACC-05** No solo color | Indicador: icono y texto. Tipos: nombre escrito. Favorito: corazón relleno o vacío, y etiqueta. Pestañas de la trivia: icono relleno en la elegida y estado «seleccionado». Respuestas: ✓ / ✗ con texto para TalkBack, y una línea escrita con el resultado. Logros bloqueados: candado y requisito escrito. Estadísticas: valor y porcentaje escritos. Tiempo de la pregunta: segundos escritos. | Revisión de las pantallas; pruebas de semántica de la trivia |

**La trivia con TalkBack.** Es la pantalla que más cambia sin cambiar de ruta, así que
avisa por su cuenta lo importante:

- **La silueta** dice «Silueta de un Pokémon misterioso», **nunca el nombre**, para no dar
  la respuesta. Al revelarse, dice «Imagen de Pikachu».
- **Regiones en vivo** (`liveRegion`): TalkBack anuncia sin mover el foco «Pregunta 3 de
  10» al empezar cada pregunta, «¡Correcto! Es Pikachu», «Incorrecto. Era Pikachu» o «Se
  acabó el tiempo. Era Pikachu» al responder, y el título y los aciertos al terminar. El
  contador lleva una `key` distinta en cada pregunta, porque Flutter en Android anuncia
  de forma fiable una región en vivo cuando **aparece**, no siempre cuando solo cambia su
  texto.
- **Las opciones reveladas** se leen como «Pikachu, respuesta correcta» o «Charmander, tu
  respuesta, incorrecta».

**Pruebas automáticas** (`test/accessibility/accessibility_test.dart`):

- las tres *guidelines* de Flutter (`androidTapTargetGuideline`,
  `labeledTapTargetGuideline`, `textContrastGuideline`) en catálogo, detalle, favoritos y
  trivia (inicio, ranking, logros y partida), en el tema claro y en el oscuro;
- texto al 200 % sin desbordes en las mismas pantallas, más el resultado de la partida;
- semántica: la pestaña seleccionada, la silueta sin el nombre, el resultado y el contador
  como regiones en vivo, la ilustración del detalle y las estadísticas con un decimal en
  el idioma activo.

**Verificación manual con TalkBack** (Samsung Galaxy A32, SM-A325M):

| Recorrido | Resultado |
|---|---|
| Catálogo: indicador, buscador, filtros y tarjetas | Cada elemento se lee con su nombre y su función |
| Marcar y desmarcar un favorito desde el catálogo | «Agregar a favoritos» y, después del doble toque, «Quitar de favoritos»; aparece en la pestaña Favoritos |
| Detalle | Ilustración, número, nombre, tipos, estadísticas con su porcentaje y secciones como encabezados |
| Partida completa de trivia | Se completa dentro de los 15 s por pregunta: unos 2 deslizamientos hasta el número de la pregunta y unos 7 hasta la primera opción; el resultado de cada respuesta y el final se anuncian solos |
| Texto al tamaño máximo del sistema | Catálogo, detalle, favoritos, trivia y ajustes sin contenido cortado ni botones inalcanzables |

Al abrir una pantalla, TalkBack lee primero la barra superior (atrás, título, acciones e
indicador de conexión) y después el contenido, como en cualquier app de Android. Cuando el
contenido de la trivia cambia sin cambiar de pantalla, Android anuncia el nombre de la
ventana («Trivia») antes de los avisos de la app.

### Idiomas: español e inglés (RF-TRV-06, RF-COM-05)

- **Textos de la interfaz** en `lib/app/l10n/app_es.arb` (la plantilla) y `app_en.arb`,
  generados con `flutter gen-l10n` como la clase `AppLocalizations`.
- **Selector en Ajustes** (Sistema, Español, English). La elección se guarda en
  `user_setting` y se aplica al instante, sin reiniciar.
- **Datos de PokeAPI:** la misma consulta que descarga los datos trae también los nombres
  en español de tipos, habilidades, movimientos y grupos huevo. La app muestra el del
  idioma activo y, si falta la traducción, el nombre en inglés.
- **Fechas y números** con `intl`: la hora de la última sincronización, las fechas del
  ranking y de los logros, las puntuaciones y los porcentajes de las estadísticas.

### Temas y diseño responsivo (RF-CAT-06, RF-CAT-07, RF-COM-06, RF-CAT-08)

- **Material Design 3**, con tema claro y oscuro (`AppTheme.light` y `AppTheme.dark`). Los
  colores propios de la app (cabecera, tarjetas, texto secundario) están en una
  `ThemeExtension` (`PokedexPalette`), para que cada pantalla los pida al tema en vez de
  fijarlos.
- **Selector en Ajustes** (Sistema, Claro, Oscuro), guardado en `user_setting`.
- **Color dinámico (RF-CAT-07):** el detalle toma su paleta del tipo principal del Pokémon
  (`AppTheme.forTypeSeed`, con `ColorScheme.fromSeed`), en los dos temas.
- **Diseño responsivo (RF-CAT-06):** el catálogo es una lista en teléfonos y una cuadrícula
  de 2, 3 o 4 columnas a partir de 600, 840 y 1 200 dp de ancho (`breakpoints.dart`). El
  detalle pasa a dos columnas desde 760 dp. Al rotar el dispositivo se conserva la
  posición de la lista.

## 13. Limitaciones conocidas

- Cada refresco (al iniciar, al reconectar o manual) vuelve a descargar **todo** el
  catálogo, unas 7 páginas de 200. Tarda unos segundos con buena conexión, pero el catálogo
  sigue visible mientras tanto. Muchas reconexiones seguidas en una misma hora pueden
  acercarse al límite de PokeAPI (ver «Presupuesto de llamadas»).
- Al iniciar, la sincronización espera a que el monitor confirme si hay servicio
  (normalmente menos de un segundo, como máximo 10 s). La interfaz no se bloquea mientras
  tanto.
- Los datos del **detalle** (habilidades, movimientos, evoluciones) se verifican solo al
  abrir el detalle de cada Pokémon: verificarlos todos de forma periódica serían unas 1.300
  consultas. Como solo se ven en esa pantalla, abrirla basta para restaurarlos. Se
  restauran sobrescribiéndolos completos, sin registrar en consola qué campo cambió.
- La verificación restaura los datos que existen en PokeAPI (modificados o borrados), pero
  **no elimina** filas inventadas que PokeAPI no tiene: podrían tener favoritos del usuario
  (OF-21) y la clave foránea de `favorite` lo impide.
- Estando *Online*, si la API se cae y no se hace ninguna petición, la caída se detecta en
  la siguiente comprobación de salud, en hasta 3 min.
- La caché de imágenes está en el directorio de caché del sistema: si el usuario o Android
  la vacían, las imágenes se vuelven a descargar cuando hay conexión. Sin conexión, se
  muestra un icono de reemplazo.
- La trivia, la barra de navegación, los ajustes, el indicador global y los datos localizados de PokeAPI (tipos, habilidades, efectos y movimientos) ya soportan español e inglés con selector persistente en Ajustes (`PFL-29`); algunos textos secundarios heredados del catálogo aún pueden ampliarse a `.arb`.
- Un favorito marcado **sin conexión** no descarga su detalle ni sus imágenes después,
  cuando vuelve la red. Se descargan la próxima vez que se abre su detalle con conexión.
- Las imágenes precargadas de los favoritos comparten la caché general
  (`PokemonImageCache`: hasta 400 imágenes y 30 días sin uso). Si el usuario recorre
  muchas imágenes, la caché puede expulsar las de un favorito antiguo; sin conexión se
  mostraría el icono de reemplazo. Una mejora sería una caché aparte, sin límite, para
  los favoritos.
- La Pokémon Card usa siempre la apariencia normal, aunque en el detalle se esté viendo
  la *shiny*.
- La lógica que elige la imagen de la tarjeta (caché, red o respaldo) se comprobó a mano:
  probarla de forma automática exigiría imitar `BaseCacheManager`, cuyo tipo `File`
  pertenece a un paquete que no es dependencia directa del proyecto.
- Los PNG que `share_plus` escribe para compartir quedan en la caché temporal de la app;
  el sistema los limpia cuando necesita espacio.
- No hay `Hero` al abrir un detalle desde una evolución ni al restaurar la app: en esos
  casos no llega el `Pokemon` en el `extra` y el detalle se muestra al cargar.
- Elegir otra forma en el detalle no usa `Hero` (no hay cambio de pantalla): la imagen
  cambia con un fundido en su lugar.
- La opción de reducir animaciones apaga las transiciones de página solo en Android; en
  iOS se usaría la transición por defecto de la plataforma.
- **Trivia con TalkBack:** los 15 s por pregunta alcanzan, pero con poco margen, porque
  recorrer las cuatro opciones con el lector toma tiempo. Una mejora posible es dar más
  tiempo cuando TalkBack está activo (`MediaQuery.accessibleNavigationOf`); no se hizo
  porque cambiaría la puntuación.
- **Pokémon Card:** la tarjeta es una imagen de tamaño fijo para compartir (1080 × 1512) y
  no escala el texto del sistema. La vista previa sí es accesible: la tarjeta tiene una
  descripción para TalkBack y el botón de compartir mide al menos 48 dp.
- En la píldora compacta del indicador, en la barra superior, un texto largo puede
  abreviarse con «…». El texto completo está en su *tooltip* (mantener pulsado) y en la
  etiqueta que lee TalkBack.
- La altura y el peso del detalle se muestran con coma decimal también en inglés
  («0,7 m»).
- Al iniciar, la sincronización espera a que el monitor confirme si hay servicio
  (normalmente menos de un segundo, como máximo 10 s). La interfaz no se bloquea mientras
  tanto. Si el monitor no decide en ese tiempo, se sincroniza solo lo vencido y, cuando
  decida *Online*, se hace el refresco completo (PFL-42).
- Del resto de los datos de referencia (efectividades, generaciones, grupos de versiones y
  grupos huevo), una alteración solo se restaura con el refresco completo (al iniciar, al
  reconectar o al deslizar), sin registrar en consola qué cambió.

## 14. Decisiones de arquitectura (ADR)

| ADR | Decisión |
|---|---|
| [0001](docs/adr/0001-drift-como-persistencia-local.md) | Drift (SQLite) como persistencia local |
| [0002](docs/adr/0002-riverpod-para-estado-e-inyeccion.md) | Riverpod para estado e inyección de dependencias |
| [0003](docs/adr/0003-paginacion-por-offset-con-reanudacion.md) | Paginación por *offset* con reanudación y descarga completa inicial |
| [0004](docs/adr/0004-cache-de-imagenes.md) | Caché de imágenes con `cached_network_image` |
| [0005](docs/adr/0005-sin-casos-de-uso-de-paso.md) | Sin casos de uso que solo reenvían llamadas |
| [0006](docs/adr/0006-disponibilidad-real-del-servicio.md) | Disponibilidad real del servicio: red + *health check* |
| [0007](docs/adr/0007-online-preferred-refresco-al-iniciar-y-reconectar.md) | Online-Preferred: refresco al iniciar y al reconectar; la vigencia es informativa |

## 15. Uso de IA y código de terceros

Según el criterio 17.6 del enunciado:

- **Asistente de IA.** Se usó **Claude (Anthropic)** como asistente durante el desarrollo:
  para guiar en la redacción de los tickets, explicar Dart, Flutter, Drift y Riverpod, revisar
  código y proponer código, generar pruebas y redactar toda la documentación.
- **Diseño de la interfaz.** Las pantallas se basan en maquetas creadas con **Figma Make**.
- **Código de terceros.** No se copió código de terceros. Solo se usan los paquetes de
  pub.dev de la [sección 4](#4-tecnologías-y-justificación), bajo sus licencias.
- **Datos.** Los datos y las imágenes de los Pokémon provienen de
  [PokeAPI](https://pokeapi.co/). Pokémon es marca registrada de Nintendo, Game Freak y
  The Pokémon Company; este es un proyecto académico sin fines comerciales.