import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/reminder_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/date/app_clock.dart';
// ignore_for_file: deprecated_member_use
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/features/safety/security_screen.dart';

class LockGate extends ConsumerStatefulWidget {
  const LockGate({
    required this.child,
    this.clock = const SystemAppClock(),
    super.key,
  });
  final Widget child;
  final AppClock clock;
  @override
  ConsumerState<LockGate> createState() => _Gate();
}

class _Gate extends ConsumerState<LockGate> with WidgetsBindingObserver {
  bool unlocked = false;
  DateTime? paused;
  int minutes = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      paused ??= widget.clock.nowUtc();
      if (minutes == 0 && unlocked) setState(() => unlocked = false);
    }
    if (state == AppLifecycleState.resumed && paused != null) {
      if (widget.clock.nowUtc().difference(paused!) >=
          Duration(minutes: minutes)) {
        setState(() => unlocked = false);
      }
      paused = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(safetySettingsProvider);
    ref.listen(safetySettingsProvider, (old, next) {
      if (old?.value?.lockEnabled == 0 && next.value?.lockEnabled == 1) {
        setState(() => unlocked = false);
      }
    });
    if (!settings.hasError && (settings.value?.lockEnabled == 0 || unlocked)) {
      ref.watch(reminderWatcher);
      return widget.child;
    }
    final prefs = ref.watch(appearanceProvider);
    final mode = ref.watch(themeControllerProvider).value ?? AppThemeMode.dark;
    final night = mode == AppThemeMode.system
        ? MediaQuery.platformBrightnessOf(context) == Brightness.dark
        : mode != AppThemeMode.light;
    return MaterialApp(
      title: 'Rasidy'.tr,
      debugShowCheckedModeBanner: false,
      locale: Locale(Language.arabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.resolve(
        prefs.brand ??
            (mode == AppThemeMode.midnightGold ? Brand.gold : Brand.navy),
        night,
      ),
      home: settings.hasError
          ? Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(safetySettingsProvider),
                  child: Text(SafetyStrings.retry.tr),
                ),
              ),
            )
          : settings.hasValue
          ? SecurityScreen(
              onUnlock: (timeout) {
                if (mounted) {
                  setState(() {
                    minutes = timeout;
                    unlocked = true;
                  });
                }
              },
            )
          : const Scaffold(body: Center(child: CircularProgressIndicator())),
    );
  }
}
