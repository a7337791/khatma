import 'package:flutter/material.dart';
import 'app_state.dart';

/// Design tokens. Emerald + gold on warm paper (light) / deep green-black (dark).
class Pal {
  static const emerald = Color(0xFF0F5D45);
  static const emeraldDeep = Color(0xFF0A4733);
  static const forest = Color(0xFF07241C);
  static const gold = Color(0xFFB8963E);
  static const goldLight = Color(0xFFD9BC6C);
  static const goldInk = Color(0xFF7D6220); // gold that passes AA on paper
  static const ivory = Color(0xFFFBF5E6);
  static const paper = Color(0xFFF6F1E4);
  static const sepia = Color(0xFFF1E4C8);
  static const charcoal = Color(0xFF0C1411);
  static const charcoalCard = Color(0xFF16211C);
  static const inkLight = Color(0xFF1B1B16);
  static const inkDark = Color(0xFFE9E5D6);
}

const String quranFont = 'UthmanicHafs';

/// Optional UI font. If you bundle Cairo (assets/fonts/Cairo-*.ttf, declared in
/// pubspec.yaml) it is picked up automatically; otherwise the system Arabic
/// font is used.
const String uiFont = 'Cairo';

/// Quranic text style. Keep line height generous so diacritics never clip.
TextStyle quranStyle(double size, Color color, {double height = 2.1}) =>
    TextStyle(fontFamily: quranFont, fontSize: size, height: height, color: color);

class ReaderColors {
  const ReaderColors({required this.bg, required this.ink, required this.accent});
  final Color bg, ink, accent;
  Color get muted => ink.withOpacity(0.6);
}

ReaderColors readerColors(BuildContext context, ReadBg bg) {
  if (Theme.of(context).brightness == Brightness.dark) {
    return const ReaderColors(
        bg: Color(0xFF0E1512), ink: Color(0xFFE6E1CF), accent: Color(0xFFD0B36A));
  }
  const ink = Color(0xFF1B1B16);
  const accent = Color(0xFF9A7B2C);
  switch (bg) {
    case ReadBg.ivory:
      return const ReaderColors(bg: Pal.ivory, ink: ink, accent: accent);
    case ReadBg.white:
      return const ReaderColors(bg: Color(0xFFFFFFFF), ink: ink, accent: accent);
    case ReadBg.sepia:
      return const ReaderColors(bg: Pal.sepia, ink: ink, accent: accent);
  }
}

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final scheme = ColorScheme.fromSeed(seedColor: Pal.emerald, brightness: b).copyWith(
    primary: dark ? const Color(0xFF52B791) : Pal.emerald,
    onPrimary: dark ? const Color(0xFF04150F) : Colors.white,
    primaryContainer: dark ? const Color(0xFF16402F) : const Color(0xFFD9EDE2),
    onPrimaryContainer: dark ? const Color(0xFFD3EEDF) : const Color(0xFF06382A),
    secondary: dark ? Pal.goldLight : Pal.goldInk,
    onSecondary: dark ? Colors.black : Colors.white,
    secondaryContainer: dark ? const Color(0xFF2E2A17) : const Color(0xFFF4E9C6),
    onSecondaryContainer: dark ? const Color(0xFFF0E2B0) : const Color(0xFF3F3008),
    error: dark ? const Color(0xFFFFB4AB) : const Color(0xFFB3261E),
    onError: dark ? const Color(0xFF410002) : Colors.white,
    surface: dark ? Pal.charcoalCard : const Color(0xFFFFFDF8),
    onSurface: dark ? Pal.inkDark : Pal.inkLight,
    outline: dark ? const Color(0xFF5B6E64) : const Color(0xFF8F8878),
    outlineVariant: dark ? const Color(0xFF2B3A33) : const Color(0xFFE6DFCB),
  );
  final radius16 = BorderRadius.circular(16);
  OutlineInputBorder inputBorder(Color c, [double w = 1]) =>
      OutlineInputBorder(borderRadius: radius16, borderSide: BorderSide(color: c, width: w));

  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    fontFamily: uiFont,
    scaffoldBackgroundColor: dark ? Pal.charcoal : Pal.paper,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontFamily: uiFont,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: scheme.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: inputBorder(scheme.outlineVariant),
      enabledBorder: inputBorder(scheme.outlineVariant),
      focusedBorder: inputBorder(scheme.primary, 1.6),
      hintStyle: TextStyle(color: scheme.onSurface.withOpacity(0.55)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 4,
      activeTrackColor: scheme.primary,
      inactiveTrackColor: scheme.outlineVariant,
      thumbColor: scheme.primary,
      overlayColor: scheme.primary.withOpacity(0.12),
      valueIndicatorColor: scheme.primary,
    ),
    chipTheme: ChipThemeData(
      showCheckmark: false,
      backgroundColor: scheme.surface,
      selectedColor: scheme.primaryContainer,
      side: BorderSide(color: scheme.outlineVariant),
      shape: const StadiumBorder(),
      labelStyle: TextStyle(fontFamily: uiFont, color: scheme.onSurface, fontWeight: FontWeight.w600),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1, thickness: 1),
  );
}
