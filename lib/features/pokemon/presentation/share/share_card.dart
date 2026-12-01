import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/presentation/formatters.dart';
import 'package:share_plus/share_plus.dart';

typedef ShareCard = Future<void> Function({
  required Uint8List png,
  required String fileName,
  required String text,
});

//en provider porque cambia en pruebas
final shareCardProvider = Provider<ShareCard>(
  (ref) =>
      ({
        required Uint8List png,
        required String fileName,
        required String text,
      }) async {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile.fromData(png, mimeType: 'image/png')],
            fileNameOverrides: [fileName],
            text: text,
          ),
        );
      },
);

String cardShareText(Pokemon pokemon) {
  final number = pokemon.nationalDexNumber.toString().padLeft(4, '0');
  final types = pokemon.types
      .map((t) => displayName(t.nameEs ?? t.name))
      .join(' / ');
  return '${displayName(pokemon.name)} (#$number) · Tipo: $types · '
      'Total de estadísticas base: ${pokemon.baseStats.total}. '
      'Tarjeta generada con la Pokédex.';
}
