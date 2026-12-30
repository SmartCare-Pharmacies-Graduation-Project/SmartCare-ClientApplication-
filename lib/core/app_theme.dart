import 'package:smartcare/core/theme_colors.dart';
import 'package:smartcare/core/app_settings.dart';
import 'package:smartcare/core/app_strings.dart';
import 'package:flutter/material.dart';
import 'package:smartcare/core/app_color.dart';
import 'package:smartcare/main.dart';

/// Theme-aware colors for widgets that paint their own backgrounds.
class Palette {
  static bool get _dark => AppSettings.instance.isDark;
  static Color get bg => _dark ? DarkColors.background : LightColors.background;
  static Color get surface => _dark ? DarkColors.surface : LightColors.surface;
  static Color get muted => _dark ? DarkColors.muted : LightColors.muted;
  static Color get ink => _dark ? DarkColors.text : LightColors.text;
}

class AppThemes {
  static ThemeData get lightTheme => _build(Brightness.light, LightColors.background, LightColors.surface, LightColors.text, LightColors.mint, LightColors.blue, LightColors.shadow);
  static ThemeData get darkTheme => _build(Brightness.dark, DarkColors.background, DarkColors.surface, DarkColors.text, DarkColors.mint, DarkColors.blue, DarkColors.shadow);

  static ThemeData _build(Brightness mode, Color bg, Color surface, Color ink, Color mint, Color blue, Color shadow) {
    final scheme = ColorScheme.fromSeed(seedColor: mint, brightness: mode)
        .copyWith(primary: mint, secondary: blue, surface: surface, onSurface: ink);
    final round = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c));
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      cardTheme: CardThemeData(color: surface, elevation: 6, shadowColor: shadow, shape: round),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: border(scheme.outlineVariant),
        enabledBorder: border(scheme.outlineVariant),
        focusedBorder: border(scheme.primary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(64, 50),
          shape: round,
        ),
      ),
    );
  }

  static AppBar customAppBar({
    required String title,
    VoidCallback? onBack,
    bool showBackButton = false,
    bool isDarkMode = false,
  }) {
    const gradientColors = [LightColors.mint, LightColors.blue];

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.translate, color: Colors.white),
          onPressed: AppSettings.instance.toggleLanguage,
        ),
        IconButton(
          icon: const Icon(Icons.brightness_6, color: Colors.white),
          onPressed: () => AppSettings.instance.toggleTheme(
            Theme.of(navigatorKey.currentContext!).brightness,
          ),
        ),
      ],
      backgroundColor: Colors.transparent,
      title: FittedBox(child: TrText(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      )),
      leading: showBackButton
          ? IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: onBack ?? () => Navigator.of(navigatorKey.currentContext!).pop(),
            )
          : null,
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
    );
  }
}
