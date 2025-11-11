import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usercreation_app/presentation/cubit/settings/settings_cubit.dart';
import 'package:usercreation_app/presentation/cubit/settings/settings_state.dart';

void main() {
  group('SettingsCubit', () {
    late SettingsCubit settingsCubit;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      settingsCubit = SettingsCubit();
    });

    tearDown(() {
      settingsCubit.close();
    });

    test('initial state is SettingsState with defaults', () {
      expect(settingsCubit.state, const SettingsState());
    });

    blocTest<SettingsCubit, SettingsState>(
      'loads saved theme mode from SharedPreferences',
      setUp: () {
        SharedPreferences.setMockInitialValues({
          'theme_mode': ThemeMode.dark.index,
        });
      },
      build: () => SettingsCubit(),
      wait: const Duration(milliseconds: 200),
      verify: (cubit) {
        expect(cubit.state.themeMode, ThemeMode.dark);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'loads saved locale from SharedPreferences',
      setUp: () {
        SharedPreferences.setMockInitialValues({
          'locale': 'es',
        });
      },
      build: () => SettingsCubit(),
      wait: const Duration(milliseconds: 200),
      verify: (cubit) {
        expect(cubit.state.locale, const Locale('es'));
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'toggles theme mode from dark to light',
      setUp: () {
        SharedPreferences.setMockInitialValues({
          'theme_mode': ThemeMode.dark.index,
        });
      },
      build: () => SettingsCubit(),
      act: (cubit) async {
        await Future.delayed(const Duration(milliseconds: 200));
        await cubit.toggleThemeMode();
      },
      wait: const Duration(milliseconds: 300),
      verify: (cubit) {
        expect(cubit.state.themeMode, ThemeMode.light);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'changes locale to Spanish',
      build: () {
        SharedPreferences.setMockInitialValues({});
        return SettingsCubit();
      },
      act: (cubit) async {
        await Future.delayed(const Duration(milliseconds: 200));
        await cubit.changeLocale(const Locale('es'));
      },
      wait: const Duration(milliseconds: 300),
      verify: (cubit) {
        expect(cubit.state.locale, const Locale('es'));
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'persists theme mode to SharedPreferences',
      build: () => SettingsCubit(),
      act: (cubit) => cubit.toggleThemeMode(),
      wait: const Duration(milliseconds: 100),
      verify: (cubit) async {
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('theme_mode'), ThemeMode.dark.index);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'persists locale to SharedPreferences',
      build: () => SettingsCubit(),
      act: (cubit) => cubit.changeLocale(const Locale('es')),
      wait: const Duration(milliseconds: 100),
      verify: (cubit) async {
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('locale'), 'es');
      },
    );
  });
}

