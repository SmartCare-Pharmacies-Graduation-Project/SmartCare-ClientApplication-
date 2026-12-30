import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persisted language and theme choice.
class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final instance = AppSettings._();
  late SharedPreferences _prefs;
  Locale locale = const Locale('en');
  ThemeMode themeMode = ThemeMode.system;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    locale = Locale(_prefs.getString('lang') ?? 'en');
    themeMode = ThemeMode.values[_prefs.getInt('theme') ?? 0];
  }

  bool get isDark => themeMode == ThemeMode.system
      ? WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark
      : themeMode == ThemeMode.dark;

  /// Repaints every widget, including const ones and those using [Palette].
  @override
  void notifyListeners() {
    super.notifyListeners();
    void mark(Element e) {
      e.markNeedsBuild();
      e.visitChildren(mark);
    }
    WidgetsBinding.instance.rootElement?.visitChildren(mark);
  }

  void toggleLanguage() {
    locale = Locale(locale.languageCode == 'en' ? 'ar' : 'en');
    _prefs.setString('lang', locale.languageCode);
    notifyListeners();
  }

  void toggleTheme(Brightness current) {
    themeMode = current == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    _prefs.setInt('theme', themeMode.index);
    notifyListeners();
  }
}
