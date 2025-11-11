import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';

  SettingsCubit() : super(const SettingsState()) {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load theme mode
      final themeModeIndex = prefs.getInt(_themeModeKey);
      ThemeMode themeMode = ThemeMode.light;
      if (themeModeIndex != null && themeModeIndex >= 0 && themeModeIndex < ThemeMode.values.length) {
        themeMode = ThemeMode.values[themeModeIndex];
      }

      // Load locale
      final localeString = prefs.getString(_localeKey);
      Locale locale = const Locale('en');
      if (localeString != null) {
        locale = Locale(localeString);
      }

      emit(SettingsState(themeMode: themeMode, locale: locale));
    } catch (e) {
      // If loading fails, use default values
      emit(const SettingsState());
    }
  }

  Future<void> _saveThemeMode(ThemeMode themeMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeModeKey, themeMode.index);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> _saveLocale(Locale locale) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localeKey, locale.languageCode);
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> toggleThemeMode() async {
    final newMode = state.themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    emit(state.copyWith(themeMode: newMode));
    await _saveThemeMode(newMode);
  }

  Future<void> changeLocale(Locale locale) async {
    emit(state.copyWith(locale: locale));
    await _saveLocale(locale);
  }
}
