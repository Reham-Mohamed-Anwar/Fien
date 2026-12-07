
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences has not been initialized');
});

class AppSettings {
  final Locale locale;
  final ThemeMode themeMode;

  const AppSettings({
    required this.locale,
    required this.themeMode,
  });

  AppSettings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  late SharedPreferences _preferences;

  @override
  AppSettings build() {
    _preferences = ref.read(sharedPreferencesProvider);

    final savedLanguage = _preferences.getString('app_language') ?? 'en';
    final savedTheme = _preferences.getString('app_theme') ?? 'system';

    return AppSettings(
      locale: Locale(savedLanguage),
      themeMode: _parseThemeMode(savedTheme),
    );
  }

  ThemeMode _parseThemeMode(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'ar') return;

    state = state.copyWith(locale: Locale(languageCode));
    await _preferences.setString('app_language', languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _preferences.setString('app_theme', mode.name);
  }
}
