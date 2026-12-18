// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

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
  late final biometricEnabled = ref.read(safetyProvider).biometricEnabled();

  Widget unlockPanel(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 32,
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  Text(
                    'Rasidy'.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  FutureBuilder<bool>(
                    future: biometricEnabled,
                    builder: (context, snapshot) {
                      if (snapshot.data != true) return const SizedBox.shrink();
                      return FilledButton.tonalIcon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(60),
                        ),
                        onPressed: busy
                            ? null
                            : () => submit(true, biometric: true),
                        icon: const Icon(Icons.fingerprint_rounded, size: 34),
                        label: Text(SafetyStrings.bio.tr),
                      );
                    },
                  ),
                  TextField(
                    controller: pin,
                    readOnly: busy,
                    keyboardType: TextInputType.number,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      letterSpacing: 9,
                    ),
                    enableSuggestions: false,
                    autocorrect: false,
                    obscureText: true,
                    maxLength: 6,
                    decoration: InputDecoration(
                      labelText: SafetyStrings.pin.tr,
                      counterText: '',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                    ),
                    onChanged: (v) async {
                      if (v.length == 6) await submit(true);
                    },
                    onSubmitted: (_) => submit(true),
                  ),
                  if (error != null)
                    Text(
                      error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.error),
                    ),
                  FilledButton(
                    onPressed: busy ? null : () => submit(true),
                    child: Text(SafetyStrings.unlock.tr),
                  ),
                  if (busy) const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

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
            : await service.verify(Language.input(pin.text));
        if (!valid && biometric) {
          if (mounted) {
            setState(() => error = 'Use your PIN or try biometrics again.'.tr);
          }
          return;
        }
        if (!valid) throw const FormatException();
        final duration = await service.timeout();
        if (mounted) widget.onUnlock!(duration);
      } else {
        if (enabled) {
          await service.disable(Language.input(pin.text));
        } else {
          if (pin.text != confirm.text) throw const FormatException();
          await service.enable(Language.input(pin.text), bio, timeout);
        }
        if (mounted) Navigator.pop(context);
      }
    } on FormatException {
      if (!mounted) return;
      pin.clear();
      await Future<void>.delayed(const Duration(seconds: 1));
      if (mounted) setState(() => error = SafetyStrings.wrong.tr);
    } on Object {
      if (mounted) setState(() => error = SafetyStrings.error.tr);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = ref.watch(safetySettingsProvider).value?.lockEnabled == 1;
    if (widget.onUnlock != null) return unlockPanel(context);
    return AppScaffold(
      title: SafetyStrings.lock.tr,
      children: [
        if (!enabled) Text(SafetyStrings.warning.tr),
        for (final field in [pin, if (!enabled) confirm])
          TextField(
            controller: field,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: field == pin
                  ? SafetyStrings.pin.tr
                  : SafetyStrings.confirm.tr,
            ),
          ),
        if (!enabled) ...[
          SwitchListTile(
            title: Text(SafetyStrings.bio.tr),
            value: bio,
            onChanged: (v) => setState(() => bio = v),
          ),
          DropdownButtonFormField<int>(
            initialValue: timeout,
            decoration: InputDecoration(labelText: SafetyStrings.timeout.tr),
            items: [
              DropdownMenuItem(
                value: 0,
                child: Text(SafetyStrings.immediate.tr),
              ),
              DropdownMenuItem(value: 1, child: Text(SafetyStrings.minute.tr)),
              DropdownMenuItem(value: 5, child: Text(SafetyStrings.five.tr)),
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
            enabled ? SafetyStrings.disable.tr : SafetyStrings.enable.tr,
          ),
        ),
      ],
    );
  }
}
