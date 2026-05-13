import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hiddify/core/theme/app_theme_mode.dart';
import 'package:hiddify/core/theme/theme_extensions.dart';

class AppTheme {
  AppTheme(this.mode, this.fontFamily);
  final AppThemeMode mode;
  final String fontFamily;

  static const Color _navy = Color(0xFF1B3668);
  static const Color _orange = Color(0xFFF5820D);

  // ── Light theme ──────────────────────────────────────────────
  ThemeData lightTheme(ColorScheme? lightColorScheme) {
    final scheme = lightColorScheme ??
        ColorScheme.fromSeed(
          seedColor: _navy,
          brightness: Brightness.light,
        ).copyWith(
          primary: _navy,
          secondary: _orange,
          tertiary: _orange,
          surface: Colors.white,
          surfaceContainer: const Color(0xFFF0F2F5),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.black.withValues(alpha: .07)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: _navy),
        titleTextStyle: TextStyle(
          color: const Color(0xFF0D1117),
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontFamily: fontFamily,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>{
        ConnectionButtonTheme.rodina,
      },
    );
  }

  // ── Dark theme ───────────────────────────────────────────────
  ThemeData darkTheme(ColorScheme? darkColorScheme) {
    final bg = mode.trueBlack ? Colors.black : const Color(0xFF0D1117);
    final surface = mode.trueBlack ? const Color(0xFF0D1117) : const Color(0xFF161B22);

    final scheme = darkColorScheme ??
        ColorScheme.fromSeed(
          seedColor: _navy,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF4D7FD4),
          secondary: _orange,
          tertiary: _orange,
          surface: surface,
          surfaceContainer: const Color(0xFF1C2333),
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.white.withValues(alpha: .07)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontFamily: fontFamily,
        ),
      ),
      extensions: const <ThemeExtension<dynamic>>{
        ConnectionButtonTheme.rodina,
      },
    );
  }

  // ── Cupertino ────────────────────────────────────────────────
  CupertinoThemeData cupertinoThemeData(
    bool sysDark,
    ColorScheme? lightColorScheme,
    ColorScheme? darkColorScheme,
  ) {
    final isDark = switch (mode) {
      AppThemeMode.system => sysDark,
      AppThemeMode.light => false,
      AppThemeMode.dark => true,
      AppThemeMode.black => true,
    };
    final def =
        CupertinoThemeData(brightness: isDark ? Brightness.dark : Brightness.light);
    final defaultMaterialTheme =
        isDark ? darkTheme(darkColorScheme) : lightTheme(lightColorScheme);
    return MaterialBasedCupertinoThemeData(
      materialTheme: defaultMaterialTheme.copyWith(
        cupertinoOverrideTheme: def.copyWith(
          textTheme: CupertinoTextThemeData(
            textStyle:
                def.textTheme.textStyle.copyWith(fontFamily: fontFamily),
            actionTextStyle:
                def.textTheme.actionTextStyle.copyWith(fontFamily: fontFamily),
            navActionTextStyle: def.textTheme.navActionTextStyle
                .copyWith(fontFamily: fontFamily),
            navTitleTextStyle:
                def.textTheme.navTitleTextStyle.copyWith(fontFamily: fontFamily),
            navLargeTitleTextStyle: def.textTheme.navLargeTitleTextStyle
                .copyWith(fontFamily: fontFamily),
            pickerTextStyle:
                def.textTheme.pickerTextStyle.copyWith(fontFamily: fontFamily),
            dateTimePickerTextStyle: def.textTheme.dateTimePickerTextStyle
                .copyWith(fontFamily: fontFamily),
            tabLabelTextStyle:
                def.textTheme.tabLabelTextStyle.copyWith(fontFamily: fontFamily),
          ),
          barBackgroundColor: def.barBackgroundColor,
          scaffoldBackgroundColor: def.scaffoldBackgroundColor,
        ),
      ),
    );
  }
}
