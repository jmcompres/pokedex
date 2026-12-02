# Modelo de datos local

Esquema implementado en `lib/core/database/` (Drift, `schemaVersion = 2`). Son 22 tablas en
tres grupos:

| Grupo | Tablas | Quién escribe |
|---|---|---|
| **Catálogo** | `generation`, `species`, `pokemon`, `pokemon_form`, `type`, `pokemon_type`, `pokemon_form_type`, `type_efficacy`, `ability`, `pokemon_ability`, `version_group`, `move`, `pokemon_move`, `evolution`, `egg_group`, `species_egg_group` | Solo la sincronización. Se puede sobrescribir con los datos de PokeAPI. |
| **Usuario** | `favorite`, `trivia_result`, `trivia_answer`, `achievement_unlocked`, `user_setting` | Solo el usuario, a través de sus repositorios. La sincronización **nunca** las toca (PS-11, OF-21). |
| **Sincronización** | `sync_metadata` | El coordinador de sincronización. |

**Cuándo se llena cada tabla del catálogo:**

| Momento | Tablas |
|---|---|
| Datos de referencia (`GetReferenceData`), al iniciar o reconectar con servicio | `generation`, `type`, `type_efficacy`, `version_group`, `egg_group` |
| Páginas del catálogo (`GetPokemonPage`, `GetPokemonById`) | `species`, `pokemon`, `pokemon_type`, `pokemon_form`, `pokemon_form_type` |
| Detalle bajo demanda (`GetPokemonDetail`), al abrir un Pokémon | `ability`, `pokemon_ability`, `move`, `pokemon_move`, `evolution`, `species_egg_group` |

`sync_metadata` guarda el estado de cada recurso (`reference`, `catalog`,
`catalog_verification` y `detail:<id>`).

## Diagrama entidad-relación

```mermaid
erDiagram
    generation ||--o{ species : introduce
    generation ||--o{ version_group : agrupa
    species ||--|{ pokemon : "tiene variedades"
    species ||--o{ species_egg_group : pertenece
    egg_group ||--o{ species_egg_group : agrupa
    species ||--o{ evolution : "evoluciona a"
    species ||--o{ evolution : "evoluciona de"
    pokemon ||--|{ pokemon_type : tiene
    type ||--o{ pokemon_type : clasifica
    pokemon ||--|{ pokemon_form : "se ve como"
    pokemon_form ||--o{ pokemon_form_type : tiene
    type ||--o{ pokemon_form_type : clasifica
    type ||--o{ type_efficacy : "ataca / defiende"
    pokemon ||--o{ pokemon_ability : tiene
    ability ||--o{ pokemon_ability : describe
    pokemon ||--o{ pokemon_move : aprende
    move ||--o{ pokemon_move : "aparece en"
    version_group ||--o{ pokemon_move : "en el juego"
    type ||--o{ move : "es de tipo"
    pokemon ||--o| favorite : "puede ser"
    trivia_result ||--|{ trivia_answer : contiene

    generation {
        int id PK
        text name
        text main_region
    }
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
        int height
        int weight
        int hp
        int attack
        int defense
        int special_attack
        int special_defense
        int speed
        int base_stat_total "generada"
        text sprite_url
        text sprite_shiny_url
        text artwork_url
        text artwork_shiny_url
        text artwork_local_path "reservada"
        datetime updated_at
    }
    pokemon_form {
        int id PK
        int pokemon_id FK
        text name
        text form_name
        bool is_default
        bool is_mega
        bool is_battle_only
        int form_order
        text sprite_url
        text sprite_shiny_url
    }
    type {
        int id PK
        text name
        text name_es
    }
    pokemon_type {
        int pokemon_id PK
        int slot PK
        int type_id FK
    }
    pokemon_form_type {
        int form_id PK
        int slot PK
        int type_id FK
    }
    type_efficacy {
        int attacking_type_id PK
        int defending_type_id PK
        int damage_factor
    }
    ability {
        int id PK
        text name
        text name_es
        text effect_en
        text effect_es
    }
    pokemon_ability {
        int pokemon_id PK
        int slot PK
        int ability_id FK
        bool is_hidden
    }
    version_group {
        int id PK
        text name
        int generation_id FK
        int sort_order
    }
    move {
        int id PK
        text name
        text name_es
        int type_id FK
        int power
        int accuracy
        int pp
        text damage_class
    }
    pokemon_move {
        int pokemon_id PK
        int version_group_id PK
        text learn_method PK
        int move_id PK
        int level_learned PK
    }
    evolution {
        int id PK
        int from_species_id FK
        int to_species_id FK
        text trigger_name
        int min_level
        text item
        int min_happiness
        text time_of_day
    }
    egg_group {
        int id PK
        text name
        text name_es
    }
    species_egg_group {
        int species_id PK
        int egg_group_id PK
    }
    favorite {
        int pokemon_id PK
        datetime created_at
    }
    trivia_result {
        int id PK
        int score
        int correct_answers
        int total_questions
        datetime played_at
    }
    trivia_answer {
        int id PK
        int trivia_result_id FK
        int pokemon_id "sin FK"
        bool correct
    }
    achievement_unlocked {
        text achievement_key PK
        datetime unlocked_at
    }
    user_setting {
        text key PK
        text value
    }
    sync_metadata {
        text resource_key PK
        text status
        datetime last_success_at
        datetime last_attempt_at
        int next_offset
        int total_count
        text last_error
    }
```

## Decisiones del modelo

- **`species` y `pokemon` son tablas distintas.** Una especie (por ejemplo, Raichu, n.º 26)
  puede tener varios Pokémon con estadísticas y tipos propios (Raichu y Raichu de Alola).
  El catálogo muestra solo los Pokémon con `is_default = true`.
- **`pokemon_form`** guarda las apariencias. El id de una forma no coincide con el del Pokémon
  (Raichu de Alola: Pokémon 10100, forma 10202). Si un Pokémon tiene una sola forma, esa forma
  se marca como la de por defecto, aunque PokeAPI no lo indique.
- **Estadísticas como columnas.** Siempre son seis, así que una tabla aparte solo agregaría
  joins. `base_stat_total` es una columna generada por SQLite (`STORED`), con índice, para
  ordenar y filtrar sin calcular.
- **Tipos con `slot`.** Conservan el orden (tipo primario y secundario). En cada sincronización
  se borran y se vuelven a insertar dentro de la transacción de la página, así que un tipo
  alterado o sobrante desaparece.
- **Debilidades no se guardan**: se calculan a partir de `pokemon_type` y `type_efficacy`.
- **Claves foráneas de usuario:**
  - `favorite.pokemon_id` tiene FK **sin cascada**: no se puede marcar un Pokémon inexistente,
    y la base impide borrar un Pokémon que está en favoritos.
  - `trivia_answer.pokemon_id` **no tiene FK**: es un registro histórico de lo que se preguntó,
    y no debe bloquear ni depender del catálogo.
  - Los logros se definen en el código. `achievement_unlocked` solo guarda cuáles se
    desbloquearon y cuándo.
- **Preferencias en `user_setting` (clave → valor).** Cada preferencia es una fila con su
  clave y su valor en texto: `theme`, `language`, `version_group_id` y `catalog_query`, la consulta del
  catálogo (búsqueda, filtros y orden, en JSON). Se agregó en la versión 2 del esquema
  (PFL-20). Una tabla clave-valor permite sumar preferencias sin otra migración; cada
  `Preference<T>` sabe convertir su valor a texto y de vuelta.
- **Tablas hijas del catálogo** (`pokemon_type`, `pokemon_form`, `pokemon_ability`,
  `pokemon_move`, `species_egg_group`) tienen borrado en cascada desde su padre.

## Índices

| Índice | Columna | Para qué |
|---|---|---|
| `idx_pokemon_name` | `pokemon.name` | Búsqueda por nombre |
| `idx_pokemon_species` | `pokemon.species_id` | Variedades de una especie |
| `idx_pokemon_bst` | `pokemon.base_stat_total` | Ordenar o filtrar por poder total |
| `idx_species_generation` | `species.generation_id` | Filtro por generación |
| `idx_species_chain` | `species.evolution_chain_id` | Cadena evolutiva |
| `idx_pokemon_type_type` | `pokemon_type.type_id` | Filtro por tipo |
| `idx_pokemon_form_pokemon` | `pokemon_form.pokemon_id` | Formas de un Pokémon |
| `idx_pokemon_ability_ability` | `pokemon_ability.ability_id` | Pokémon con una habilidad |
| `idx_evolution_from` / `idx_evolution_to` | `evolution.*_species_id` | Recorrer evoluciones |

Las claves primarias compuestas, como `(pokemon_id, slot)`, ya funcionan como índice para las
consultas por `pokemon_id`.

La prueba `test/features/pokemon/data/pokemon_dao_test.dart` («tiene las 22 tablas y los
índices documentados») falla si el esquema deja de coincidir con este documento.

## Versiones del esquema

| Versión | Cambio | Migración |
|---|---|---|
| 1 | Esquema inicial: 21 tablas de catálogo, usuario y sincronización | — |
| 2 | Tabla `user_setting` para las preferencias (PFL-20) | `from1To2`: crea la tabla, sin tocar los datos existentes |

Las migraciones están en `AppDatabase` (`onUpgrade` con `stepByStep`), y los esquemas de cada
versión se guardan en `drift_schemas/` para probarlas (ver §10 del README).
