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
    final unlocking = widget.onUnlock != null;
    return AppScaffold(
      title: unlocking ? SafetyStrings.locked.tr : SafetyStrings.lock.tr,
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
            unlocking
                ? SafetyStrings.unlock.tr
                : enabled
                ? SafetyStrings.disable.tr
                : SafetyStrings.enable.tr,
          ),
        ),
        if (unlocking)
          TextButton(
            onPressed: busy ? null : () => submit(enabled, biometric: true),
            child: Text(SafetyStrings.bio.tr),
          ),
      ],
    );
  }
}
