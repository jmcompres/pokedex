String displayName(String raw) => raw
    .split('-')
    .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
    .join(' ');

String summarize(String text, {int max = 160}) {
  final limpio = text.trim();
  if (limpio.length <= max) return limpio;

  final corte = limpio.substring(0, max - 1);
  final ultimoEspacio = corte.lastIndexOf(' ');
  final hasta = ultimoEspacio > max * 0.8 ? ultimoEspacio : corte.length;
  return '${corte.substring(0, hasta).trimRight()}...';
}
