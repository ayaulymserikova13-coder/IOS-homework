import 'package:flutter/material.dart';

const cherry = Color(0xff920b25);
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
  final bg = dark ? const Color(0xff171416) : const Color(0xfffcf9f5);
  final ink = dark ? const Color(0xfffaf7f4) : const Color(0xff191716);
  final accent = dark ? const Color(0xffeaa0ae) : cherry;
  final line = dark ? const Color(0xff40373b) : const Color(0xffe5deda);
  final colors =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: accent,
        onPrimary: dark ? bg : Colors.white,
        surface: dark ? const Color(0xff241f22) : Colors.white,
        onSurface: ink,
        onSurfaceVariant: dark
            ? const Color(0xffd0c4c6)
            : const Color(0xff736c69),
        secondaryContainer: dark
            ? const Color(0xff542c36)
            : const Color(0xfff3e4e6),
        outlineVariant: line,
        surfaceContainerLow: dark
            ? const Color(0xff332c2d)
            : const Color(0xfff1ece7),
      );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: bg,
    dividerColor: line,
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surface,
      shape: shape,
      titleTextStyle: headline.copyWith(color: ink, fontSize: 24),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surface,
      showDragHandle: true,
      dragHandleColor: line,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
      contentTextStyle: TextStyle(color: bg, fontSize: 15),
      shape: shape,
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: cherry,
      textColor: Colors.white,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? cherry : line,
      ),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
    ),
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
      unselectedItemColor: colors.onSurfaceVariant,
      backgroundColor: colors.surface,
      elevation: 0,
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: cherry,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: shape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
