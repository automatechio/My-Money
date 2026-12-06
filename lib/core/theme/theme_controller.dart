import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppThemeMode { system, light, dark, midnightGold }

final themeControllerProvider = NotifierProvider<ThemeController, AppThemeMode>(
  ThemeController.new,
);

class ThemeController extends Notifier<AppThemeMode> {
  @override
  AppThemeMode build() => AppThemeMode.dark;
  void select(AppThemeMode mode) => state = mode;
}
