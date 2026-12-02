# ADR-0002: Riverpod para estado e inyección de dependencias

## Contexto

Las capas tienen que conectarse sin que una cree las dependencias de otra:

- pantalla → repositorio → DAO y coordinador → cliente GraphQL;
- en las pruebas, esas piezas tienen que poder reemplazarse por versiones falsas;
- la interfaz reacciona a varios *streams* (lista, sincronización, conectividad);
- el coordinador y el monitor deben existir una sola vez y cerrarse bien.

## Decisión

Usamos **`flutter_riverpod`**:

- Cada dependencia es un `Provider`, una especie de fábrica con una sola instancia.
  Los repositorios se exponen por su **contrato** (`Provider<PokemonRepository>`), así que la
  presentación no conoce la implementación.
- Los *streams* van en `StreamProvider` (cargando / dato / error), y un `Provider` puede
  combinar otros, como `catalogStateProvider`.
- `ref.onDispose` cierra la base, el coordinador y el monitor.
- `bootstrap()` crea su propio `ProviderContainer` para arrancar la sync y el monitor, y
  conecta los dos con `overrideWith`, para que `core/` no dependa de `features/`.

## Alternativas

- **Provider (paquete):** depende de `BuildContext`, así que no se puede usar desde
  `bootstrap()` ni en pruebas sin widgets.
- **Bloc / Cubit:** agrega clases de eventos y estados por pantalla, y aun así necesita otra
  herramienta para la inyección.
- **get_it:** solo resuelve la inyección, no la reacción a *streams*.

## Consecuencias

- Una sola herramienta para inyección y estado. En las pruebas se reemplaza cualquier pieza
  con `overrides`, y `riverpod_lint` detecta errores comunes.
- Hay que tener claro `ref.watch` (suscribirse) frente a `ref.read` (leer una vez, para
  acciones).
- Los providers son globales: hay que mantenerlos ordenados en los `*_providers.dart` de
  cada capa.
