import 'package:flutter/material.dart';

const headline = TextStyle(
  fontFamily: 'Bodoni Moda',
  fontSize: 28,
  height: 1.18,
  fontVariations: [FontVariation('wght', 550), FontVariation('opsz', 36)],
);
const logo = TextStyle(
  fontFamily: 'Bodoni Moda',
  fontSize: 42,
  height: 1.1,
  letterSpacing: -1.4,
  fontVariations: [FontVariation('wght', 620), FontVariation('opsz', 64)],
);

ThemeData chicTheme(bool dark) {
  final bg = dark ? const Color(0xff171417) : const Color(0xfffcfaf8);
  final ink = dark ? const Color(0xfffaf6f8) : const Color(0xff201c1f);
  final accent = dark ? const Color(0xffe5c8da) : const Color(0xff471b35);
  final line = dark ? const Color(0xff3d333a) : const Color(0xffe7e0e3);
  final colors =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: accent,
        onPrimary: dark ? bg : Colors.white,
        surface: dark ? const Color(0xff231e22) : Colors.white,
        onSurface: ink,
        onSurfaceVariant: dark
            ? const Color(0xffcbbec6)
            : const Color(0xff756d72),
        secondaryContainer: dark
            ? const Color(0xff503745)
            : const Color(0xffe7dce6),
        outlineVariant: line,
        surfaceContainerLow: dark
            ? const Color(0xff30292e)
            : const Color(0xfff3eeea),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(7));
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: bg,
    dividerColor: line,
    dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: ink,
      centerTitle: false,
      titleTextStyle: headline.copyWith(color: ink, fontSize: 30),
      scrolledUnderElevation: 0,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: accent,
      unselectedItemColor: ink,
      backgroundColor: bg,
      elevation: 0,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        shape: shape,
        textStyle: headline.copyWith(fontSize: 18),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: line),
      ),
    ),
  );
}
