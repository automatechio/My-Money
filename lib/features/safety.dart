// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/date/app_clock.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/app_tokens.dart';
import 'package:rasid/features/reminders.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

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
    return MaterialApp(
      theme: AppTheme.dark,
      home: settings.hasError
          ? Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () => ref.invalidate(safetySettingsProvider),
                  child: const Text(SafetyStrings.retry),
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

class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({this.onUnlock, super.key});
  final ValueChanged<int>? onUnlock;
  @override
  ConsumerState<SecurityScreen> createState() => _Security();
}

class _Security extends ConsumerState<SecurityScreen> {
  final pin = TextEditingController(), confirm = TextEditingController();
  bool busy = false, bio = false;
  int timeout = 0;
  String? error;
  @override
  void dispose() {
    pin.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<void> submit(bool enabled, {bool biometric = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    final service = ref.read(safetyProvider);
    try {
      if (widget.onUnlock != null) {
        final valid = biometric
            ? await service.biometric()
            : await service.verify(pin.text);
        if (!valid) throw const FormatException();
        final duration = await service.timeout();
        if (mounted) widget.onUnlock!(duration);
      } else {
        if (enabled) {
          await service.disable(pin.text);
        } else {
          if (pin.text != confirm.text) throw const FormatException();
          await service.enable(pin.text, bio, timeout);
        }
        if (mounted) Navigator.pop(context);
      }
    } on FormatException {
      pin.clear();
      await Future<void>.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => error = SafetyStrings.wrong);
    } on Object {
      if (mounted) setState(() => error = SafetyStrings.error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(safetySettingsProvider).value?.lockEnabled == 1;
    final unlocking = widget.onUnlock != null;
    return AppScaffold(
      title: unlocking ? SafetyStrings.locked : SafetyStrings.lock,
      children: [
        if (!enabled) const Text(SafetyStrings.warning),
        for (final field in [pin, if (!enabled) confirm])
          TextField(
            controller: field,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: field == pin
                  ? SafetyStrings.pin
                  : SafetyStrings.confirm,
            ),
          ),
        if (!enabled) ...[
          SwitchListTile(
            title: const Text(SafetyStrings.bio),
            value: bio,
            onChanged: (v) => setState(() => bio = v),
          ),
          DropdownButtonFormField<int>(
            initialValue: timeout,
            decoration: const InputDecoration(labelText: SafetyStrings.timeout),
            items: const [
              DropdownMenuItem(value: 0, child: Text(SafetyStrings.immediate)),
              DropdownMenuItem(value: 1, child: Text(SafetyStrings.minute)),
              DropdownMenuItem(value: 5, child: Text(SafetyStrings.five)),
            ],
            onChanged: (v) => setState(() => timeout = v ?? 0),
          ),
        ],
        if (error != null)
          Text(
            error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        FilledButton(
          onPressed: busy ? null : () => submit(enabled),
          child: Text(
            unlocking
                ? SafetyStrings.unlock
                : enabled
                ? SafetyStrings.disable
                : SafetyStrings.enable,
          ),
        ),
        if (unlocking)
          TextButton(
            onPressed: busy ? null : () => submit(enabled, biometric: true),
            child: const Text(SafetyStrings.bio),
          ),
      ],
    );
  }
}

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});
  @override
  ConsumerState<BackupScreen> createState() => _Backup();
}

class _Backup extends ConsumerState<BackupScreen> {
  bool busy = false;
  String? message;
  Future<void> run(bool restore) async {
    if (busy) return;
    setState(() {
      busy = true;
      message = null;
    });
    final service = ref.read(safetyProvider);
    try {
      if (!restore) {
        if (await service.export()) message = SafetyStrings.done;
        return;
      }
      final raw = await service.importFile();
      if (raw == null || !mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          content: const Text(SafetyStrings.replaceWarning),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text(SafetyStrings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text(SafetyStrings.replace),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
      await service.restore(raw);
      message = SafetyStrings.restored;
    } on Object {
      message = restore ? SafetyStrings.invalid : SafetyStrings.error;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppScaffold(
    title: SafetyStrings.backup,
    children: [
      const Text(SafetyStrings.sensitive),
      SizedBox(height: Theme.of(context).extension<AppTokens>()!.space.md),
      FilledButton(
        onPressed: busy ? null : () => run(false),
        child: const Text(SafetyStrings.export),
      ),
      OutlinedButton(
        onPressed: busy ? null : () => run(true),
        child: const Text(SafetyStrings.restore),
      ),
      if (busy) const LinearProgressIndicator(),
      if (message != null) Text(message!),
    ],
  );
}
