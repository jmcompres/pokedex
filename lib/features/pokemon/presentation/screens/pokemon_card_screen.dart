import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokedex/app/l10n/l10n.dart';
import 'package:pokedex/app/theme/app_theme.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/share/card_artwork.dart';
import 'package:pokedex/features/pokemon/presentation/share/card_capture.dart';
import 'package:pokedex/features/pokemon/presentation/share/share_card.dart';
import 'package:pokedex/features/pokemon/presentation/widgets/pokemon_card.dart';

//vista previa
class PokemonCardScreen extends ConsumerStatefulWidget {
  const PokemonCardScreen({super.key, required this.pokemon});

  final Pokemon pokemon;

  @override
  ConsumerState<PokemonCardScreen> createState() => _PokemonCardScreenState();
}

class _PokemonCardScreenState extends ConsumerState<PokemonCardScreen> {
  final _cardKey = GlobalKey();
  late final Future<ImageProvider?> _artwork = _prepareArtwork();
  bool _sharing = false;

  Future<ImageProvider?> _prepareArtwork() async {
    final load = ref.read(cardArtworkLoaderProvider);
    final image = await load(widget.pokemon.images);
    if (image != null && mounted) {
      await precacheImage(image, context, onError: (error, stackTrace) {});
    }
    return image;
  }

  Future<void> _share() async {
    setState(() => _sharing = true);
    try {
      final png = await captureCardPng(_cardKey);
      await ref.read(shareCardProvider)(
        png: png,
        fileName: 'pokemon-${widget.pokemon.id}.png',
        text: cardShareText(widget.pokemon),
      );
    } catch (error) {
      debugPrint('[Compartir] no se pudo compartir la tarjeta: $error');
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n?.cardShareError ??
                  'No se pudo generar la imagen. Inténtalo de nuevo.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.pokedexPalette;
    final pokemon = widget.pokemon;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: palette.headerBackground,
        foregroundColor: palette.headerForeground,
        title: Text(l10n?.cardScreenTitle ?? 'Tarjeta para compartir'),
      ),
      body: FutureBuilder<ImageProvider?>(
        future: _artwork,
        builder: (context, snapshot) {
          final ready = snapshot.connectionState == ConnectionState.done;
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: ready
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Semantics(
                              image: true,
                              label: cardShareText(pokemon),
                              excludeSemantics: true,
                              child: RepaintBoundary(
                                key: _cardKey,
                                child: PokemonCard(
                                  pokemon: pokemon,
                                  artwork: snapshot.data,
                                ),
                              ),
                            ),
                          )
                        : CircularProgressIndicator(
                            semanticsLabel:
                                l10n?.cardPreparingSemantics ??
                                'Preparando la tarjeta',
                          ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: ready && !_sharing ? _share : null,
                      icon: const Icon(Icons.share),
                      label: Text(
                        _sharing
                            ? (l10n?.cardPreparingSemantics ?? 'Preparando…')
                            : (l10n?.cardShareButton ?? 'Compartir imagen'),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
