import 'package:flutter/widgets.dart';

String displayName(String raw) => raw
    .split('-')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

bool isSpanishLocale(BuildContext context) {
  final locale = Localizations.maybeLocaleOf(context);
  return locale == null || locale.languageCode == 'es';
}

String localizedName(
  BuildContext context, {
  required String fallbackEn,
  String? spanish,
}) {
  if (isSpanishLocale(context) && spanish != null && spanish.isNotEmpty) {
    return '${spanish[0].toUpperCase()}${spanish.substring(1)}';
  }
  return displayName(fallbackEn);
}

String? localizedEffect(
  BuildContext context, {
  String? spanish,
  String? english,
}) {
  if (isSpanishLocale(context) && spanish != null && spanish.isNotEmpty) {
    return spanish;
  }
  return english ?? spanish;
}

String summarize(String text, {int max = 160}) {
  final limpio = text.trim();
  if (limpio.length <= max) return limpio;

  final corte = limpio.substring(0, max - 1);
  final ultimoEspacio = corte.lastIndexOf(' ');
  final hasta = ultimoEspacio > max * 0.8 ? ultimoEspacio : corte.length;
  return '${corte.substring(0, hasta).trimRight()}...';
}
