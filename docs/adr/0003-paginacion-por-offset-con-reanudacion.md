# ADR-0003: Paginación por *offset*, con reanudación y descarga completa

## Contexto

PokeAPI tiene unos 1 350 Pokémon, demasiados para una sola petición. Además:

- el catálogo entero debe funcionar sin conexión, incluida la parte que el usuario no ha
  visto;
- si la descarga se corta, no debe empezar de cero ni dejar duplicados;
- la API GraphQL de PokeAPI (Hasura) pagina con `limit`/`offset` y no tiene cursores.

## Decisión

- **Offset con páginas de 50**, ordenadas por `id` para que el orden sea estable. Antes se pide
  el total (`pokemon_aggregate`). Desde ADR-0007, los refrescos de un catálogo ya completo
  usan páginas de 200.
- **Se descarga todo en segundo plano** en la primera ejecución. Cada página aparece en cuanto
  se guarda, con una barra «X de Y».
- **Reanudación:** cada página se guarda en la misma transacción que su `next_offset`. Si se
  corta, la siguiente sync sigue desde ahí.
- **Upsert por id**, así que repetir una página no duplica nada.
- **Vigencia:** el catálogo dura 24 h y los datos de referencia 30 días. Desde ADR-0007, la
  vigencia solo decide la primera descarga y la reanudación cuando no hay servicio
  confirmado, y se muestra en el indicador. Con servicio, al iniciar y al reconectar se
  refresca todo aunque esté vigente.

## Alternativas

- **Cursor (`id > último`):** en la práctica sería parecido, porque los ids casi no cambian y
  el upsert absorbe las repeticiones. Elegimos *offset* porque es lo que documenta la API.
- **Descargar al desplazar la lista:** sin conexión solo estarían las páginas que el usuario
  alcanzó a ver.
- **Todo en una petición:** muy pesada, con más riesgo de *timeout*, y si falla se pierde todo.
- **Páginas más grandes en la primera descarga:** cada fallo pierde más trabajo y la primera
  página tarda más en aparecer. En los refrescos sí se usan (ADR-0007), porque los datos ya
  están en pantalla.

## Consecuencias

- Tras la primera sync, todo el catálogo funciona offline. Un corte no pierde lo ya guardado
  ni duplica (probado en `catalog_sync_coordinator_test.dart`).
- La primera ejecución recorre unas 28 páginas de 50. Cada refresco, unas 7 de 200.
- Lo que se borre en la API no se borra localmente.
