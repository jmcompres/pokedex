# ADR-0006: Disponibilidad real del servicio (red + *health check*)

## Contexto

El indicador debe mostrar si **la API responde**, no solo si hay Wi-Fi (IND-02). Hay tres casos:

- sin red → *Offline*;
- con red, pero PokeAPI no responde → *Servicio no disponible*;
- con red y la API responde → *Online*.

`connectivity_plus` solo distingue el primero. Además, los cortes de menos de un segundo
harían parpadear el indicador.

## Decisión

Creamos `ServiceAvailabilityMonitor` (`lib/core/network/`), que combina:

1. **`connectivity_plus`**, para enterarse al instante de los cambios de red;
2. **un *health check*** (`query { __typename }`, 4 s de límite) al iniciar, cada vez que
   vuelve la red, cuando falla una sincronización (`recheck()`) y de forma periódica.

Además:

- Una pérdida de red espera **1,5 s** antes de mostrar *Offline*, para evitar parpadeos.
- **Comprobación periódica según el estado** (PFL-19, ajustada en PFL-38): en *Servicio no
  disponible*, cada **30 s**, para notar rápido cuando vuelve la API; en *Online*, cada
  **3 min**. La comprobación periódica es **silenciosa**: no pasa por *Verificando* y solo
  cambia el indicador si el estado cambia (IND-06).
- Al pasar de *Offline* o *Servicio no disponible* a *Online* se dispara el refresco del
  catálogo (ADR-0007). Esto se conecta en `bootstrap()` para que `core/network` no dependa
  de `features/`.
- Las dos fuentes están detrás de interfaces, para poder simularlas en las pruebas.

El indicador sigue esta prioridad: *Offline* > *Sincronizando* > *Servicio no disponible* >
*Online*.

## Alternativas

- **Solo `connectivity_plus`:** muestra *Online* con un Wi-Fi sin Internet o con la API caída.
- **Ping a otro servidor (google.com):** confirma que hay Internet, no que PokeAPI responda.
- **Health check fijo cada 30 s en todos los estados:** son 120 llamadas por hora, más que el
  límite de 100 de PokeAPI, y cada comprobación hacía parpadear el indicador al pasar por
  *Verificando*.

## Consecuencias

- Distingue «sin red» de «la API no responde», no parpadea y la sync se reanuda sola al
  reconectar. Está probado con fuentes simuladas.
- En *Online*, el *health check* cuesta unas 20 llamadas por hora.
- Si la API se cae estando *Online* y no se hace ninguna petición, la caída se detecta en
  hasta 3 min. Si falla una petición antes, el `recheck()` la detecta en ese momento.
