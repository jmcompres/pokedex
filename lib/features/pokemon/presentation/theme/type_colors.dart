import 'package:material_ui/material_ui.dart';

typedef TypeColors = ({Color text, Color border, Color background});

const _palette = <String, TypeColors>{
  'grass': (
    text: Color(0xFF1F5C35),
    border: Color(0xFFABD8B7),
    background: Color(0xFFD9F2DF),
  ),
  'poison': (
    text: Color(0xFF6C356D),
    border: Color(0xFFD2ADD2),
    background: Color(0xFFF0DCEF),
  ),
  'fire': (
    text: Color(0xFF81341E),
    border: Color(0xFFEDB6A1),
    background: Color(0xFFFBE0D5),
  ),
  'flying': (
    text: Color(0xFF385575),
    border: Color(0xFFB2C8DF),
    background: Color(0xFFE0EAF5),
  ),
  'water': (
    text: Color(0xFF24568A),
    border: Color(0xFFA7CAEC),
    background: Color(0xFFD8EAFB),
  ),
  'bug': (
    text: Color(0xFF47591E),
    border: Color(0xFFC5D29C),
    background: Color(0xFFE5EDC7),
  ),
  'normal': (
    text: Color(0xFF4F5157),
    border: Color(0xFFCFD0D3),
    background: Color(0xFFECECEE),
  ),
  'electric': (
    text: Color(0xFF6B5310),
    border: Color(0xFFE6D18A),
    background: Color(0xFFFBF0C9),
  ),
  'fighting': (
    text: Color(0xFF7A2E2A),
    border: Color(0xFFE3AEA9),
    background: Color(0xFFF7DCD9),
  ),
  'ground': (
    text: Color(0xFF6B4A22),
    border: Color(0xFFDCC19A),
    background: Color(0xFFF3E6D2),
  ),
  'rock': (
    text: Color(0xFF5C5233),
    border: Color(0xFFCFC4A3),
    background: Color(0xFFECE6D3),
  ),
  'ghost': (
    text: Color(0xFF4A3D6E),
    border: Color(0xFFC2B6DD),
    background: Color(0xFFE6E0F3),
  ),
  'steel': (
    text: Color(0xFF3F5460),
    border: Color(0xFFB9C7CF),
    background: Color(0xFFE3EAEE),
  ),
  'psychic': (
    text: Color(0xFF84304F),
    border: Color(0xFFEDB0C6),
    background: Color(0xFFFADBE6),
  ),
  'ice': (
    text: Color(0xFF1F5F66),
    border: Color(0xFFA6D9DC),
    background: Color(0xFFD9F2F3),
  ),
  'dragon': (
    text: Color(0xFF3B3F8A),
    border: Color(0xFFB5B8E6),
    background: Color(0xFFE1E2F7),
  ),
  'dark': (
    text: Color(0xFF3D3A3A),
    border: Color(0xFFC4BFBC),
    background: Color(0xFFE6E2DF),
  ),
  'fairy': (
    text: Color(0xFF7D3768),
    border: Color(0xFFE9B3D6),
    background: Color(0xFFF8DEEE),
  ),
};

TypeColors typeColorsOf(
  String typeName, {
  Brightness brightness = Brightness.light,
}) {
  final light = _palette[typeName] ?? _palette['normal']!;
  if (brightness == Brightness.light) return light;

  final seed = typeSeedColorOf(typeName);
  return (
    text: Color.lerp(seed, Colors.white, 0.72)!,
    border: Color.lerp(seed, const Color(0xFF334155), 0.45)!,
    background: Color.alphaBlend(
      seed.withValues(alpha: 0.24),
      const Color(0xFF1E293B),
    ),
  );
}

const _seedPalette = <String, Color>{
  'grass': Color(0xFF2E8B57),
  'poison': Color(0xFF9B4DCA),
  'fire': Color(0xFFE05A2B),
  'flying': Color(0xFF5B8DEF),
  'water': Color(0xFF2B7CD3),
  'bug': Color(0xFF7CA628),
  'normal': Color(0xFF7C8394),
  'electric': Color(0xFFD4A017),
  'fighting': Color(0xFFC84B3E),
  'ground': Color(0xFFB57C3C),
  'rock': Color(0xFF9C8A52),
  'ghost': Color(0xFF735EB8),
  'steel': Color(0xFF648296),
  'psychic': Color(0xFFD94B7A),
  'ice': Color(0xFF3AA6B0),
  'dragon': Color(0xFF5860D6),
  'dark': Color(0xFF685D5A),
  'fairy': Color(0xFFD464AA),
};

Color typeSeedColorOf(String typeName) =>
    _seedPalette[typeName] ?? _seedPalette['normal']!;
