import 'package:flutter/material.dart';

/// Tokens de diseño exactos del prototipo Candela (`:root` en candela-prototipo.html).
@immutable
class CdTokens extends ThemeExtension<CdTokens> {
  const CdTokens({
    this.bg = const Color(0xFF0A0909),
    this.splashBg = const Color(0xFF0A0908),
    this.card = const Color(0xFF231F20),
    this.arch = const Color(0xFF141112),
    this.ink = const Color(0xFFF6F3F1),
    this.ink2 = const Color(0xFF8D8784),
    this.ink3 = const Color(0xFF5E5956),
    this.line = const Color(0xFF332D2E),
    this.soft = const Color(0xFF2C2728),
    this.acc = const Color(0xFFF2532B),
    this.acc2 = const Color(0xFFFF6A3D),
    this.accSoft = const Color(0xFF2C1710),
    this.dark = const Color(0xFF070606),
    this.ember = const Color(0xFFFF7A1A),
    this.coal = const Color(0xFF2A1E18),
    this.ok = const Color(0xFF1E9E62),
    this.okRing = const Color(0xFF2FD07E),
    this.okSoft = const Color(0xFFE4F5EC),
    this.bad = const Color(0xFFC8382B),
    this.badSoft = const Color(0xFFFBE9E6),
  });

  final Color bg;
  final Color splashBg;
  final Color card;
  final Color arch;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color line;
  final Color soft;
  final Color acc;
  final Color acc2;
  final Color accSoft;
  final Color dark;
  final Color ember;
  final Color coal;
  final Color ok;
  final Color okRing;
  final Color okSoft;
  final Color bad;
  final Color badSoft;

  static const String fontFamily = 'Poppins';

  TextStyle style(
    double size,
    FontWeight weight, [
    Color? color,
    double letterSpacing = 0,
    double? height,
  ]) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      color: color ?? ink,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  // Tipografía base del prototipo
  TextStyle get h1 => style(30, FontWeight.w700, ink, -0.9, 1.12);
  TextStyle get h2 => style(22, FontWeight.w700, ink, -0.44, 1.15);
  TextStyle get lbl => style(11.5, FontWeight.w500, ink2, 0.12);
  TextStyle get body => style(14, FontWeight.w400, ink, 0, 1.45);
  TextStyle get muted => style(13.5, FontWeight.w400, ink2, 0, 1.45);

  /// Sombra sutil `inset 0 0 0 1px rgba(255,255,255,.06)` simulada con Border.
  Border get cardRing => Border.all(
        color: Colors.white.withValues(alpha: 0.06),
        width: 1,
      );

  Border get softRing => Border.all(
        color: Colors.white.withValues(alpha: 0.07),
        width: 1,
      );

  @override
  CdTokens copyWith() => const CdTokens();

  @override
  CdTokens lerp(ThemeExtension<CdTokens>? other, double t) => this;
}

extension CdThemeContext on BuildContext {
  CdTokens get cd => Theme.of(this).extension<CdTokens>()!;
}

ThemeData buildCandelaTheme() {
  const tokens = CdTokens();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: CdTokens.fontFamily,
    scaffoldBackgroundColor: tokens.bg,
    canvasColor: tokens.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: tokens.acc,
      primary: tokens.acc,
      surface: tokens.bg,
      brightness: Brightness.dark,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: tokens.acc,
      selectionColor: tokens.acc.withValues(alpha: 0.3),
      selectionHandleColor: tokens.acc,
    ),
    extensions: const [tokens],
  );
}
