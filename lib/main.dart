import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/shared/presentation/widgets/app_gallery.dart';

void main() => runApp(const ProviderScope(child: RasidApp()));

/// Root application widget. Navigation is introduced in A6.
class RasidApp extends StatelessWidget {
  const RasidApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final selection = ref.watch(themeControllerProvider);
      final brightness = MediaQuery.platformBrightnessOf(context);
      final theme = switch (selection) {
        AppThemeMode.dark => AppTheme.dark,
        AppThemeMode.light => AppTheme.light,
        AppThemeMode.midnightGold => AppTheme.midnightGold,
        AppThemeMode.system =>
          brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
      };
      return MaterialApp(
        theme: theme,
        routes: {if (kDebugMode) '/_gallery': (_) => const AppGallery()},
        themeAnimationDuration: MotionConfig.of(context)
            .duration(const AppMotion().medium),
        themeAnimationCurve: const AppMotion().standard,
        home: const SizedBox.shrink(),
      );
    },
  );
}
