import 'package:material_ui/material_ui.dart';

enum DetailOrigin {catalog, favorites}

Object pokemonArtworkHeroTag(DetailOrigin origin, int pokemonId) =>
    'pokemon-artwork-${origin.name}-$pokemonId';

class PokemonArtworkHero extends StatelessWidget {
  const PokemonArtworkHero({super.key, required this.tag, required this.child});

  final Object tag;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return HeroMode(
      enabled: !MediaQuery.disableAnimationsOf(context),
      child: Hero(
        tag: tag,
        flightShuttleBuilder: _tileImageShuttle,
        child: child,
      ),
    );
  }
}

Widget _tileImageShuttle(
  BuildContext flightContext,
    Animation<double> animation,
    HeroFlightDirection direction,
    BuildContext fromHeroContext,
    BuildContext toHeroContext
) {
  final tileSlide = direction == HeroFlightDirection.push
      ? fromHeroContext
      : toHeroContext;
  final hero = tileSlide.widget as Hero;
  return FittedBox(child: hero.child);
}