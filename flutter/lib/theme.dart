import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Agent-0 palette. Strictly monochrome — black canvas, white signal.
/// No hue is permitted anywhere in the app; emphasis is carried by
/// luminance, weight, spacing and motion instead of colour.
/// Yellow is reserved for warnings, red for genuine danger only.
abstract final class InkPalette {
  static const Color black = Color(0xFF000000);
  static const Color voidBlack = Color(0xFF050505);
  static const Color panel = Color(0xFF0A0A0A);
  static const Color panelHi = Color(0xFF101010);
  static const Color hairline = Color(0xFF1C1C1C);
  static const Color rule = Color(0xFF2A2A2A);
  static const Color dim = Color(0xFF6E6E6E);
  static const Color mid = Color(0xFF9A9A9A);
  static const Color soft = Color(0xFFC8C8C8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color warning = Color(0xFFFFC107);
  static const Color alert = Color(0xFFE53935);
  static const Color scan = Color(0x0DFFFFFF);
}

/// Motion tokens, ported from the native app so the whole app moves
/// like a single machine rather than a pile of screens.
abstract final class Motion {
  /// Decisive, mechanical settle — used for reveals.
  static const Curve decode = Cubic(0.16, 1, 0.3, 1);

  /// Snappy in-out for state flips (checkbox, toggle, press).
  static const Curve snap = Cubic(0.4, 0, 0.2, 1);

  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration slow = Duration(milliseconds: 460);
  static const Duration cinematic = Duration(milliseconds: 900);

  /// Stagger step between siblings in a list reveal.
  static const int staggerMs = 45;
  static const int staggerMaxIndex = 12;

  static Duration staggerDelay(int index) => Duration(
        milliseconds: (index > staggerMaxIndex ? staggerMaxIndex : index) *
            staggerMs,
      );
}

/// Terminal type scale, ported from the native Theme.kt. Platform
/// monospace everywhere: zero font assets, as native.
abstract final class TypeScale {
  static const String family = 'monospace';

  static const TextStyle display = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.bold,
    fontSize: 34,
    height: 40 / 34,
    letterSpacing: 2,
    color: InkPalette.white,
  );
  static const TextStyle headline = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.bold,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 1.5,
    color: InkPalette.white,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.bold,
    fontSize: 18,
    height: 24 / 18,
    letterSpacing: 1,
    color: InkPalette.white,
  );
  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.bold,
    fontSize: 15,
    height: 21 / 15,
    letterSpacing: 0.8,
    color: InkPalette.white,
  );
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: family,
    fontSize: 14,
    height: 23 / 14,
    letterSpacing: 0.2,
    color: InkPalette.white,
  );
  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontSize: 13,
    height: 21 / 13,
    letterSpacing: 0.2,
    color: InkPalette.white,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: family,
    fontSize: 11.5,
    height: 17 / 11.5,
    letterSpacing: 0.4,
    color: InkPalette.white,
  );
  static const TextStyle label = TextStyle(
    fontFamily: family,
    fontWeight: FontWeight.bold,
    fontSize: 10,
    height: 14 / 10,
    letterSpacing: 1.6,
    color: InkPalette.white,
  );
}

ThemeData buildAgent0Theme() {
  const scheme = ColorScheme.dark(
    primary: InkPalette.white,
    onPrimary: InkPalette.black,
    secondary: InkPalette.soft,
    onSecondary: InkPalette.black,
    surface: InkPalette.panel,
    onSurface: InkPalette.white,
    surfaceContainerHighest: InkPalette.panelHi,
    onSurfaceVariant: InkPalette.mid,
    outline: InkPalette.rule,
    outlineVariant: InkPalette.hairline,
    error: InkPalette.white,
    onError: InkPalette.black,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: InkPalette.black,
    canvasColor: InkPalette.black,
    fontFamily: TypeScale.family,
    // No blue overlay, ever: no splash, no highlight, no focus ring.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    focusColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: InkPalette.white,
      selectionColor: InkPalette.rule,
      selectionHandleColor: InkPalette.white,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: InkPalette.panel,
      hintStyle: TextStyle(
        fontFamily: TypeScale.family,
        fontSize: 13,
        color: InkPalette.dim,
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: InkPalette.rule),
        borderRadius: BorderRadius.zero,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: InkPalette.soft),
        borderRadius: BorderRadius.zero,
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: InkPalette.rule),
        borderRadius: BorderRadius.zero,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: InkPalette.panelHi,
      contentTextStyle: TextStyle(
        fontFamily: TypeScale.family,
        fontSize: 13,
        color: InkPalette.white,
      ),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: InkPalette.rule),
        borderRadius: BorderRadius.zero,
      ),
      behavior: SnackBarBehavior.floating,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: InkPalette.panel,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: InkPalette.rule),
        borderRadius: BorderRadius.zero,
      ),
    ),
  );
}

/// Black system bars with light icons, matching the native app.
const SystemUiOverlayStyle agent0SystemUi = SystemUiOverlayStyle(
  statusBarColor: InkPalette.black,
  statusBarIconBrightness: Brightness.light,
  systemNavigationBarColor: InkPalette.black,
  systemNavigationBarIconBrightness: Brightness.light,
);
