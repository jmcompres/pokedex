import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/features/pokemon/domain/entities/base_stats.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';
import 'package:pokedex/features/pokemon/presentation/theme/type_colors.dart';

class PokemonCard extends StatelessWidget {
  const PokemonCard({super.key, required this.pokemon, this.artwork});

  static const size = Size(360, 504);
  final Pokemon pokemon;
  final ImageProvider? artwork;

  @override
  Widget build(BuildContext context) {
    final types = pokemon.types;
    final main = typeColorsOf(types.isEmpty ? 'normal' : types.first.name);
    final second = types.length > 1 ? typeColorsOf(types[1].name) : main;
    final number = '#${pokemon.nationalDexNumber.toString().padLeft(4, '0')}';

    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(24)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [main.border, second.border],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DecoratedBox(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.all(Radius.circular(16)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
                child: DefaultTextStyle(
                  style: const TextStyle(
                    color: Color(0xFF222731),
                    fontSize: 12,
                    height: 1.2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName(pokemon.name),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: main.text,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            number,
                            style: const TextStyle(
                              color: Color(0xFF6D7688),
                              fontFamily: 'monospace',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: Container(
                          height: 180,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: main.background,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(14),
                            ),
                          ),
                          child: _Artwork(image: artwork, color: main.text),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [for (final t in types) _TypeBadge(type: t)],
                      ),
                      const SizedBox(height: 12),
                      _Stats(stats: pokemon.baseStats, color: main.text),
                      const SizedBox(height: 10),
                      const Text(
                        'Pokédex · tarjeta generada en la app',
                        style: TextStyle(
                          color: Color(0xFF9AA1AE),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.image, required this.color});

  final ImageProvider? image;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(
      Icons.catching_pokemon,
      size: 96,
      color: color.withValues(alpha: 0.35),
    );
    final image = this.image;
    if (image == null) return fallback;

    return Image(
      image: image,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.type});

  final PokemonType type;

  @override
  Widget build(BuildContext context) {
    final colors = typeColorsOf(type.name);
    final label = localizedName(
      context,
      fallbackEn: type.name,
      spanish: type.nameEs,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: colors.background,
        border: Border.all(color: colors.border),
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        '${label[0].toUpperCase()}${label.substring(1)}',
        style: TextStyle(
          color: colors.text,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.stats, required this.color});

  final BaseStats stats;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = [
      (l10n?.detailStatHp ?? 'PS', stats.hp),
      (l10n?.detailStatAttack ?? 'Ataque', stats.attack),
      (l10n?.detailStatDefense ?? 'Defensa', stats.defense),
      (l10n?.detailStatSpAtk ?? 'At. Esp.', stats.specialAttack),
      (l10n?.detailStatSpDef ?? 'Def. Esp.', stats.specialDefense),
      (l10n?.detailStatSpeed ?? 'Velocidad', stats.speed),
    ];

    return Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 66,
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF555E6D),
                      fontSize: 11,
                    ),
                  ),
                ),
                SizedBox(
                  width: 30,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                    child: LinearProgressIndicator(
                      value: value / 255,
                      minHeight: 6,
                      color: color,
                      backgroundColor: const Color(0xFFEDEFF3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            const Text(
              'Total',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            Text(
              '${stats.total}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ],
    );
  }
}
