// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/application/services/local_notification_service.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/features/safety/capture_session.dart';
import 'package:rasid/features/safety/lock_gate.dart';
import 'package:rasid/navigation/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadAppearance();
  runApp(const ProviderScope(child: LockGate(child: RasidApp())));
}

@pragma('vm:entry-point')
Future<void> checkReminders() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  var success = false;
  try {
    await loadAppearance();
    await LocalNotificationService(container.read(appDatabaseProvider)).check();
    success = true;
  } on Object {
    success = false;
  } finally {
    container.dispose();
    await const MethodChannel('rasid/storage')
        .invokeMethod<void>('finished', success);
  }
}

/// Root application widget. Navigation is introduced in A6.
class RasidApp extends StatelessWidget {
  const RasidApp({super.key});

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, child) {
      final selection =
          ref.watch(themeControllerProvider).value ?? AppThemeMode.dark;
      final brightness = MediaQuery.platformBrightnessOf(context);
      final appearance = ref.watch(appearanceProvider);
      final night = selection == AppThemeMode.system
          ? brightness == Brightness.dark
          : selection != AppThemeMode.light;
      final brand =
          appearance.brand ??
          (selection == AppThemeMode.midnightGold ? Brand.gold : Brand.navy);
      final theme = AppTheme.resolve(
        brand,
        night,
        contrast: appearance.contrast,
      );
      final capture = ref.watch(captureProvider);
      final hidden =
          capture == true ||
          ref.watch(safetySettingsProvider).value?.hideBalances != 0;
      return MaterialApp.router(
        theme: theme,
        locale: Locale(appearance.arabic ? 'ar' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        // ignore: deprecated_member_use
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => PrivacyScope(
          obscured: hidden,
          easternDigits: appearance.eastern,
          child: capture == null
              ? child!
              : Column(
                  children: [
                    Material(
                      child: SafeArea(
                        bottom: false,
                        child: TextButton.icon(
                          icon: const Icon(Icons.screenshot),
                          label: Text('Stop screenshots'.tr),
                          onPressed: () async {
                            await ref.read(captureProvider.notifier).stop();
                          },
                        ),
                      ),
                    ),
                    Expanded(child: child!),
                  ],
                ),
        ),
        routerConfig: ref.watch(appRouterProvider),
        themeAnimationDuration: MotionConfig.of(context)
            .duration(const AppMotion().medium),
        themeAnimationCurve: const AppMotion().standard,
      );
    },
  );
}
