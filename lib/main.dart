// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/application/services/local_notification_service.dart';
import 'package:rasid/core/privacy_scope.dart';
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
  runApp(
    const ProviderScope(
      child: LockGate(child: UnlockedEvents(child: RasidApp())),
    ),
  );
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
        title: appearance.arabic ? 'رصيدي' : 'Rasidy',
        theme: theme,
        locale: Locale(appearance.arabic ? 'ar' : 'en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        // ignore: deprecated_member_use
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        debugShowCheckedModeBanner: false,
        builder: (context, child) => PrivacyScope(
          obscured: hidden,
          easternDigits: appearance.eastern,
          child: child!,
        ),
        routerConfig: ref.watch(appRouterProvider),
        themeAnimationDuration: MotionConfig.of(context)
            .duration(const AppMotion().medium),
        themeAnimationCurve: const AppMotion().standard,
      );
    },
  );
}

class UnlockedEvents extends ConsumerStatefulWidget {
  const UnlockedEvents({required this.child, super.key});
  final Widget child;
  @override
  ConsumerState<UnlockedEvents> createState() => _UnlockedEvents();
}

class _UnlockedEvents extends ConsumerState<UnlockedEvents>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    schedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) schedule();
  }

  void schedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final router = ref.read(appRouterProvider);
      try {
        if (await const MethodChannel('rasid/updates')
                    .invokeMethod<bool>('opened') ==
                true &&
            mounted) {
          router.go('/settings/updates?check=1');
        }
      } on Exception {
        /* Android only */
      }
      try {
        final mask = await const FlutterSecureStorage().read(
          key: 'capture.preference',
        );
        if (!mounted ||
            mask == null ||
            WidgetsBinding.instance.lifecycleState !=
                AppLifecycleState.resumed) {
          return;
        }
        final path = router.routerDelegate.currentConfiguration.uri.path;
        if (path == '/settings/security' ||
            path == '/settings/backup' ||
            ref.read(captureProvider) != null) {
          return;
        }
        await ref.read(captureProvider.notifier).start(mask == 'hide');
      } on Exception {
        /* Default to protected. */
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
