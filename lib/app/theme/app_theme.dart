import 'package:material_ui/material_ui.dart';

@immutable
class PokedexPalette extends ThemeExtension<PokedexPalette> {
  const PokedexPalette({
    required this.headerBackground,
    required this.headerForeground,
    required this.headerSubtitle,
    required this.cardBackground,
    required this.cardBorder,
    required this.mutedText,
    required this.skeleton,
    required this.badgeSurface,
    required this.badgeForeground,
    required this.accentButton,
  });

  static const light = PokedexPalette(
    headerBackground: Color(0xFF1F2B42),
    headerForeground: Colors.white,
    headerSubtitle: Color(0xFFBFCBED),
    cardBackground: Colors.white,
    cardBorder: Color(0xFFE3E6EC),
    mutedText: Color(0xFF64748B),
    skeleton: Color(0xFFEAECF0),
    badgeSurface: Color(0xFFECEFF4),
    badgeForeground: Color(0xFF4F5A70),
    accentButton: Color(0xFF344E7D),
  );

  static const dark = PokedexPalette(
    headerBackground: Color(0xFF172338),
    headerForeground: Color(0xFFF8FAFC),
    headerSubtitle: Color(0xFF93C5FD),
    cardBackground: Color(0xFF1E293B),
    cardBorder: Color(0xFF334155),
    mutedText: Color(0xFF94A3B8),
    skeleton: Color(0xFF283548),
    badgeSurface: Color(0xFF273449),
    badgeForeground: Color(0xFFCBD5E1),
    accentButton: Color(0xFF60A5FA),
  );

  final Color headerBackground;
  final Color headerForeground;
  final Color headerSubtitle;
  final Color cardBackground;
  final Color cardBorder;
  final Color mutedText;
  final Color skeleton;
  final Color badgeSurface;
  final Color badgeForeground;
  final Color accentButton;

  @override
  PokedexPalette copyWith({
    Color? headerBackground,
    Color? headerForeground,
    Color? headerSubtitle,
    Color? cardBackground,
    Color? cardBorder,
    Color? mutedText,
    Color? skeleton,
    Color? badgeSurface,
    Color? badgeForeground,
    Color? accentButton,
  }) {
    return PokedexPalette(
      headerBackground: headerBackground ?? this.headerBackground,
      headerForeground: headerForeground ?? this.headerForeground,
      headerSubtitle: headerSubtitle ?? this.headerSubtitle,
      cardBackground: cardBackground ?? this.cardBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      mutedText: mutedText ?? this.mutedText,
      skeleton: skeleton ?? this.skeleton,
      badgeSurface: badgeSurface ?? this.badgeSurface,
      badgeForeground: badgeForeground ?? this.badgeForeground,
      accentButton: accentButton ?? this.accentButton,
    );
  }

  @override
  PokedexPalette lerp(ThemeExtension<PokedexPalette>? other, double t) {
    if (other is! PokedexPalette) return this;
    return PokedexPalette(
      headerBackground: Color.lerp(
        headerBackground,
        other.headerBackground,
        t,
      )!,
      headerForeground: Color.lerp(
        headerForeground,
        other.headerForeground,
        t,
      )!,
      headerSubtitle: Color.lerp(headerSubtitle, other.headerSubtitle, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      skeleton: Color.lerp(skeleton, other.skeleton, t)!,
      badgeSurface: Color.lerp(badgeSurface, other.badgeSurface, t)!,
      badgeForeground: Color.lerp(badgeForeground, other.badgeForeground, t)!,
      accentButton: Color.lerp(accentButton, other.accentButton, t)!,
    );
  }
}

extension PokedexPaletteContext on BuildContext {
  PokedexPalette get pokedexPalette {
    final theme = Theme.of(this);
    return theme.extension<PokedexPalette>() ??
        (theme.brightness == Brightness.dark
            ? PokedexPalette.dark
            : PokedexPalette.light);
  }
}

abstract final class AppTheme {
  static const _brandSeed = Color(0xFF1F2B42);

  static final ThemeData light = _buildTheme(
    brightness: Brightness.light,
    seedColor: _brandSeed,
    palette: PokedexPalette.light,
    scaffoldBackground: const Color(0xFFF9F9FC),
  );

  static final ThemeData dark = _buildTheme(
    brightness: Brightness.dark,
    seedColor: const Color(0xFF60A5FA),
    palette: PokedexPalette.dark,
    scaffoldBackground: const Color(0xFF0F172A),
  );

  static ThemeData forTypeSeed(
    Color seedColor, {
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    final basePalette = isDark ? PokedexPalette.dark : PokedexPalette.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final headerBg = isDark
        ? Color.alphaBlend(
            seedColor.withValues(alpha: 0.28),
            const Color(0xFF172338),
          )
        : Color.alphaBlend(
            seedColor.withValues(alpha: 0.82),
            const Color(0xFF1F2B42),
          );

    return _buildTheme(
      brightness: brightness,
      seedColor: seedColor,
      palette: basePalette.copyWith(
        headerBackground: headerBg,
        accentButton: scheme.primary,
      ),
      scaffoldBackground: isDark
          ? const Color(0xFF0F172A)
          : Color.alphaBlend(
              seedColor.withValues(alpha: 0.04),
              const Color(0xFFF9F9FC),
            ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color seedColor,
    required PokedexPalette palette,
    required Color scaffoldBackground,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    final colorScheme = isDark
        ? baseScheme.copyWith(
            surface: const Color(0xFF0F172A),
            surfaceContainerLowest: const Color(0xFF0B1120),
            surfaceContainerLow: const Color(0xFF162033),
            surfaceContainer: const Color(0xFF1E293B),
            surfaceContainerHigh: const Color(0xFF273449),
            surfaceContainerHighest: const Color(0xFF334155),
            onSurface: const Color(0xFFF1F5F9),
            onSurfaceVariant: const Color(0xFF94A3B8),
            outline: const Color(0xFF475569),
            outlineVariant: const Color(0xFF334155),
          )
        : baseScheme.copyWith(
            surface: const Color(0xFFF9F9FC),
            surfaceContainerLowest: Colors.white,
            surfaceContainerLow: Colors.white,
            surfaceContainer: const Color(0xFFF1F5F9),
            surfaceContainerHigh: const Color(0xFFE9EEF5),
            surfaceContainerHighest: const Color(0xFFE2E8F0),
            onSurface: const Color(0xFF1E293B),
            onSurfaceVariant: const Color(0xFF475569),
            outline: const Color(0xFFCBD5E1),
            outlineVariant: const Color(0xFFE3E6EC),
          );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.headerBackground,
        foregroundColor: palette.headerForeground,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: palette.headerForeground),
        actionsIconTheme: IconThemeData(color: palette.headerForeground),
      ),
      cardTheme: CardThemeData(
        color: palette.cardBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF111827) : Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: isDark
            ? colorScheme.primary.withValues(alpha: 0.24)
            : colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF3F5F9),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: palette.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: palette.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.cardBackground,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.cardBackground,
        surfaceTintColor: Colors.transparent,
      ),
      extensions: <ThemeExtension<dynamic>>[palette],
    );
  }
}
