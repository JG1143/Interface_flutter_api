import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

/// Paleta y estilos de texto con estética Apple (claro / oscuro).
class Pal {
  final bool dark;
  final Color bg;
  final Color surface;
  final Color fill;
  final Color text;
  final Color text2;
  final Color line;
  final Color accent;
  final Color danger;
  final Color success;
  final Color warning;

  const Pal._({
    required this.dark,
    required this.bg,
    required this.surface,
    required this.fill,
    required this.text,
    required this.text2,
    required this.line,
    required this.accent,
    required this.danger,
    required this.success,
    required this.warning,
  });

  static const light = Pal._(
    dark: false,
    bg: Color(0xFFF2F2F7),
    surface: Color(0xFFFFFFFF),
    fill: Color(0xFFF2F2F7),
    text: Color(0xFF1D1D1F),
    text2: Color(0xFF86868B),
    line: Color(0x1F3C3C43),
    accent: Color(0xFF0A84FF),
    danger: Color(0xFFFF3B30),
    success: Color(0xFF34C759),
    warning: Color(0xFFFF9F0A),
  );

  static const darkPal = Pal._(
    dark: true,
    bg: Color(0xFF000000),
    surface: Color(0xFF1C1C1E),
    fill: Color(0xFF2C2C2E),
    text: Color(0xFFF5F5F7),
    text2: Color(0xFF98989D),
    line: Color(0x33EBEBF5),
    accent: Color(0xFF0A84FF),
    danger: Color(0xFFFF453A),
    success: Color(0xFF30D158),
    warning: Color(0xFFFF9F0A),
  );

  static Pal of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPal : light;

  // ---- Estilos de texto ----
  TextStyle get largeTitle => TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.9,
    height: 1.1,
    color: text,
  );

  TextStyle get navTitle => TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: text,
  );

  TextStyle get title => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: text,
  );

  TextStyle get rowTitle => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: text,
  );

  TextStyle get body =>
      TextStyle(fontSize: 17, letterSpacing: -0.3, color: text);

  TextStyle get secondary =>
      TextStyle(fontSize: 14, letterSpacing: -0.1, color: text2);

  TextStyle get label => TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
    color: text2,
  );
}

class AppTheme {
  static ThemeData get light => _build(Pal.light, Brightness.light);
  static ThemeData get dark => _build(Pal.darkPal, Brightness.dark);

  static ThemeData _build(Pal p, Brightness b) {
    final scheme = ColorScheme.fromSeed(seedColor: p.accent, brightness: b)
        .copyWith(
          primary: p.accent,
          surface: p.surface,
          onSurface: p.text,
          error: p.danger,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.bg,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      fontFamilyFallback: const [
        '.SF Pro Text',
        'SF Pro Text',
        'SF Pro Display',
        'Helvetica Neue',
        'Roboto',
      ],
      // Transiciones y gestos estilo iOS en todas las plataformas.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          for (final t in TargetPlatform.values)
            t: const CupertinoPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: b == Brightness.dark
            ? const Color(0xFF2C2C2E)
            : const Color(0xFF1D1D1F),
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
      ),
    );
  }
}
