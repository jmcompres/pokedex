# ADR-0005: Sin casos de uso que solo reenvían llamadas

## Contexto

En arquitectura limpia se suele poner un *use case* entre la presentación y el repositorio.
En el avance, esos casos de uso solo llamarían al método del repositorio con el mismo nombre:

```dart
class WatchCatalogUseCase {
  WatchCatalogUseCase(this._repository);
  final PokemonRepository _repository;
  Stream<List<Pokemon>> call() => _repository.watchCatalog();
}
```

## Decisión

No los creamos. Los controladores usan directamente el **contrato** `PokemonRepository` del
dominio, nunca la implementación.

Crearemos un caso de uso solo cuando haya lógica de negocio propia. Por ejemplo, en la final:
generar preguntas de trivia, calcular debilidades o decidir si se desbloquea un logro.

## Alternativas

- **Un caso de uso por método:** una clase más por método, sin agregar comportamiento.
- **Usar el DAO desde la presentación:** rompe OF-18 y ata la interfaz a Drift.

## Consecuencias

- Menos archivos, y un recorrido del dato más fácil de explicar. Las capas siguen separadas,
  y la prueba de arquitectura lo verifica.
- Cuando aparezca lógica de negocio, hay que acordarse de ponerla en `domain/usecases/` y no
  en el controlador.
