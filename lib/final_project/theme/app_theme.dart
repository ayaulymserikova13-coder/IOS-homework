import 'package:flutter/material.dart';

const headline = TextStyle(
  fontFamily: 'serif',
  fontSize: 28,
  fontWeight: FontWeight.w500,
);
ThemeData chicTheme(bool dark) {
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xff80649b),
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: dark ? const Color(0xffdccef1) : const Color(0xff704f8a),
        surface: dark ? const Color(0xff252229) : Colors.white,
        onSurface: dark ? const Color(0xfff7f4fa) : const Color(0xff252229),
        secondaryContainer: dark
            ? const Color(0xff503b60)
            : const Color(0xffdccef1),
        surfaceContainerLow: dark
            ? const Color(0xff302b35)
            : const Color(0xfff4eff6),
        tertiaryContainer: dark
            ? const Color(0xff443139)
            : const Color(0xfff4e3ea),
      );
  final bg = dark ? const Color(0xff19171d) : const Color(0xfffcfafc);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      centerTitle: false,
      titleTextStyle: headline.copyWith(color: colors.onSurface),
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: shape,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: shape.borderRadius.resolve(TextDirection.ltr),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
