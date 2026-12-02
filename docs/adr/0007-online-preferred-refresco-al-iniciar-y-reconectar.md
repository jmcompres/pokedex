# ADR-0007: Online-Preferred: refresco al iniciar y al reconectar; la vigencia es informativa

## Contexto

- Con ADR-0003, si el catálogo se había sincronizado hace menos de 24 h, abrir la app o
  reconectar **no consultaba PokeAPI**, aunque hubiera servicio. P-02 y OF-01 piden lo
  contrario: con el servicio disponible, priorizar la información actualizada.
- Al iniciar y al reconectar había **dos recorridos completos** del catálogo: el del
  coordinador (solo si estaba vencido) y la verificación del `CatalogVerifier`. Para no
  repetirlos seguidos, la verificación se saltaba si el catálogo se había descargado hacía
  menos de 5 minutos.
- PokeAPI GraphQL permite **100 llamadas por hora por IP**. Solo el *health check* cada 30 s
  ya gastaba 120.

## Decisión

1. **Refresco Online-Preferred.** Con servicio, al iniciar y al reconectar,
   `CatalogSyncCoordinator.refresh()` vuelve a pedir la referencia y todo el catálogo,
   aunque estén vigentes. Sin servicio confirmado no se fuerza nada: `syncCatalog()` solo
   intenta lo vencido o incompleto, y el refresco llega cuando el monitor pasa a *Online*.
2. **Una sola llamada al iniciar.** `bootstrap()` espera a que el monitor salga de
   *Verificando* (como máximo 10 s). Si está *Online*, llama a `refresh()`; si no, a
   `syncCatalog()`, que solo descarga lo que la vigencia pida. En la primera ejecución,
   el refresco **es** la primera descarga, así que el catálogo no se descarga dos veces.
   Si el monitor no decide en esos 10 s, se llama a `syncCatalog()` y se espera su primera
   decisión sin límite: si es *Online*, se llama a `refresh()` (PFL-42). Hace falta porque
   el monitor solo cuenta como reconexión el paso a *Online* desde *Offline* o *Servicio no
   disponible*, no desde *Verificando*.
3. **La vigencia es informativa.** Los plazos de 24 h (catálogo) y 30 días (referencia) solo
   deciden la primera descarga y la reanudación cuando no hay servicio confirmado, y se
   muestran en el indicador.
4. **Tamaño de página según el caso.** 50 en la primera descarga, para que el catálogo
   aparezca poco a poco (PA-01); 200 en los refrescos, para gastar menos llamadas. El caso
   se distingue por `lastSuccessAt` del catálogo, que solo existe si alguna descarga terminó.
5. **Un solo camino de escritura.** El refresco y el verificador escriben cada página con
   `CatalogPageWriter`: lee las filas locales, registra en consola cada diferencia y
   sobrescribe con el *upsert* (PS-12). El verificador conserva la comprobación al abrir el
   detalle y el turno periódico; se elimina su pasada completa (`verifyCatalog`).
   Cada página incluye también los tipos que usan sus Pokémon, así que el *writer* restaura
   y compara los nombres de los tipos (PFL-43).
6. ***Health check* según el estado** (ver ADR-0006): cada 3 min en *Online*, en silencio;
   cada 30 s en *Servicio no disponible*.
7. **Procedencia en el indicador.** En *Online*, si los datos se confirmaron contra PokeAPI
   en esta sesión, se muestra «Datos remotos · actualizado HH:MM». Si no, «Datos locales ·
   última sincronización HH:MM» (IND-04).

### Presupuesto de llamadas a PokeAPI

| Origen | Cuándo | Llamadas |
|---|---|---|
| *Health check* | Cada 3 min en *Online* | ~20 por hora |
| Turno del verificador | Cada 2 min, una página de 200 | ~30 por hora |
| Refresco | Cada inicio o reconexión con servicio | ~9 (referencia, total y 7 páginas) |
| Detalle | Al abrir un Pokémon con servicio | 2 (catálogo y detalle) |

Con la app abierta y *Online*, el gasto fijo es de unas 50 llamadas por hora. El resto deja
margen para unos 5 inicios o reconexiones, o unos 25 detalles, en la misma hora. En
*Servicio no disponible* el verificador se pausa y solo se gastan las comprobaciones de
salud.

## Alternativas

- **Mantener la vigencia de 24 h como única regla:** incumple P-02. Con datos vigentes, la
  app nunca prioriza la versión remota.
- **Refrescar todo el catálogo cada pocos minutos:** agota el límite de llamadas.
- **Mantener la pasada completa del verificador aparte:** dos recorridos por evento y una
  ventana de 5 min solo para no repetirlos.
- **Sobrescribir solo cuando hay diferencias:** el comparador revisa los campos más visibles,
  no todas las columnas (URLs de imágenes, formas, generación). Un dato alterado en esas
  columnas no se restauraría nunca. La sobrescritura completa es correcta por construcción;
  el comparador solo informa.
- **Refrescar sin esperar al monitor:** en la primera ejecución se descargaría el catálogo y
  luego se volvería a pedir completo, o se intentaría con la API caída.
- **No llamar a nada al iniciar sin servicio confirmado:** el estado del monitor es una
  estimación y puede equivocarse (PFL-40). Con todo vigente, `syncCatalog()` no hace
  ninguna llamada; si algo está vencido o a medias, lo intenta, y sin red falla una sola
  petición sin tocar los datos locales.
- **Contar *Verificando → Online* como reconexión en el monitor (PFL-42):** cambiaría el
  comportamiento del monitor en todos los casos, también al iniciar con servicio, donde
  `syncOnStart` ya llama a `refresh()`. El hueco solo existe en el arranque, así que se
  cierra en `syncOnStart`.

## Consecuencias

- Con servicio, cada inicio y cada reconexión muestran *Sincronizando* y luego *Online*
  con la hora nueva (PA-01, PA-07). Los datos alterados se restauran y quedan registrados
  (PA-16).
- El catálogo completo se escribe por un solo camino, con el mismo registro de diferencias.
- El gasto de llamadas queda por debajo del límite de PokeAPI en el uso normal.
- Muchas reconexiones seguidas en una hora pueden acercarse al límite. Si PokeAPI responde
  429, la política de reintentos espera el `Retry-After` (RNF-RES-05).
- Al iniciar, la descarga espera al *health check*, normalmente menos de un segundo. La
  interfaz no se bloquea mientras tanto.
- Los datos del detalle (habilidades, movimientos, evoluciones) se restauran
  sobrescribiéndolos al abrir el detalle, sin registrar las diferencias campo por campo.
- Los tipos se restauran con cualquier página del catálogo; el resto de la referencia, solo
  con el refresco completo. Las respuestas del catálogo crecen un poco, sin llamadas extra.
