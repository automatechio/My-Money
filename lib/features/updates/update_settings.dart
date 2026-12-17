// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasid/core/strings/locale.dart';

abstract final class UpdateLabels {
  static const title = 'App updates',
      automatic = 'Hourly update checks',
      privacy =
          'Checks GitHub for new versions when online. No financial data is sent.',
      check = 'Check for updates',
      checking = 'Checking GitHub…',
      permission = 'Allow notifications to receive update alerts',
      failed =
          'Could not check for updates. Check your connection and try again.',
      actionFailed = 'Could not complete this action. Try again.',
      download = 'Download from GitHub',
      latest = 'You’re up to date.',
      available = 'Update available',
      installed = 'Installed version';
}

class UpdateSettings extends StatefulWidget {
  const UpdateSettings({super.key});
  @override
  State<UpdateSettings> createState() => _UpdateSettingsState();
}

class _UpdateSettingsState extends State<UpdateSettings>
    with WidgetsBindingObserver {
  static const channel = MethodChannel('rasid/updates');
  String? installed, latest, error;
  bool enabled = false, allowed = false, busy = false, checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_status());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_status());
    }
  }

  Future<void> _status() async {
    try {
      final data = await channel.invokeMapMethod<String, Object?>('status');
      if (!mounted || data == null) return;
      setState(() {
        installed = data['version'] as String?;
        enabled = data['enabled'] == true;
        allowed = data['allowed'] == true;
      });
    } on MissingPluginException {
      // This update channel is Android-only.
    } on PlatformException {
      if (mounted) setState(() => error = UpdateLabels.actionFailed.tr);
    }
  }

  Future<void> _action(String method, [bool? value]) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final result = await channel.invokeMethod<Object?>(method, value);
      if (!mounted) return;
      if (method == 'check') {
        latest = result as String?;
        checked = true;
      } else if (method == 'setAutomatic') {
        if (result != true) {
          error = UpdateLabels.actionFailed.tr;
        }
        await _status();
      }
    } on PlatformException {
      error = method == 'check'
          ? UpdateLabels.failed.tr
          : UpdateLabels.actionFailed.tr;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (installed == null && error == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: const Icon(Icons.system_update_outlined),
          title: Text(UpdateLabels.title.tr),
          subtitle: installed == null
              ? null
              : Text('${UpdateLabels.installed.tr} · $installed'),
        ),
        SwitchListTile(
          title: Text(UpdateLabels.automatic.tr),
          subtitle: Text(UpdateLabels.privacy.tr),
          value: enabled,
          onChanged: busy ? null : (value) => _action('setAutomatic', value),
        ),
        if (enabled && !allowed)
          ListTile(
            leading: const Icon(Icons.notifications_off_outlined),
            title: Text(UpdateLabels.permission.tr),
            onTap: () => _action('notifications'),
          ),
        OutlinedButton.icon(
          onPressed: busy ? null : () => _action('check'),
          icon: const Icon(Icons.refresh),
          label: Text(busy ? UpdateLabels.checking.tr : UpdateLabels.check.tr),
        ),
        if (error != null)
          Text(error!)
        else if (!busy && checked)
          if (latest == null)
            Text(UpdateLabels.latest.tr)
          else
            ListTile(
              title: Text('${UpdateLabels.available.tr} · $latest'),
              subtitle: Text(UpdateLabels.download.tr),
              trailing: const Icon(Icons.download),
              onTap: () => _action('download'),
            ),
      ],
    );
  }
}
