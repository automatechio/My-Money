// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rasid/core/strings/locale.dart';

abstract final class UpdateLabels {
  static const checkErrors = {
    'rate_limit': 'GitHub temporarily limited update checks. Try another network or wait up to an hour.',
    'timeout': 'The update check timed out. Try again shortly.',
    'network': 'Cannot reach GitHub. Check your internet connection.',
    'secure_connection':
        'Cannot verify the secure connection. Check device date and time.',
    'service': 'GitHub is unavailable right now. Try again later.',
    'missing_release': 'No public release was found. Try again later.',
    'missing_apk':
        'The release has no Android file compatible with this device.',
    'invalid_release':
        'The update information could not be verified. Try again later.',
  };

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
      download = 'Update',
      latest = 'You’re up to date.',
      available = 'Update available',
      installed = 'Installed version';
}

class UpdateSettings extends StatefulWidget {
  const UpdateSettings({this.check = false, super.key});
  final bool check;
  @override
  State<UpdateSettings> createState() => _UpdateSettingsState();
}

class _UpdateSettingsState extends State<UpdateSettings>
    with WidgetsBindingObserver {
  static const channel = MethodChannel('rasid/updates');
  String? installed, latest, error;
  String notes = '';
  bool downloading = false, permissionPending = false;
  bool enabled = false, allowed = false, busy = false, checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      _status().then((_) {
        if (mounted && widget.check) return _action('check');
      }),
    );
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
      if (permissionPending && !busy) {
        permissionPending = false;
        unawaited(_action('download', true));
      }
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
      downloading = method == 'download';
      if (method == 'check') {
        latest = null;
        checked = false;
      }
      busy = true;
      error = null;
    });
    try {
      final result = await channel.invokeMethod<Object?>(method, value);
      if (!mounted) return;
      if (method == 'check') {
        latest = result is Map
            ? result['version'] as String?
            : result as String?;
        notes = result is Map ? result['notes'] as String? ?? '' : '';
        checked = true;
        if (latest != null) {
          final update = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              scrollable: true,
              title: Text('${UpdateLabels.available.tr} · $latest'),
              content: Text(
                notes.isEmpty
                    ? '${UpdateLabels.installed.tr} · $installed'
                    : notes,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text('Not now'.tr),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(UpdateLabels.download.tr),
                ),
              ],
            ),
          );
          if (!mounted) return;
          if (update == true) {
            busy = false;
            await _action('download');
          }
        }
      } else if (method == 'download' && result == 'permission') {
        permissionPending = value != true;
        error = 'Allow installation for Rasidy and return here.'.tr;
      } else if (method == 'setAutomatic') {
        if (result != true) {
          error = UpdateLabels.actionFailed.tr;
        }
        await _status();
      }
    } on PlatformException catch (failure) {
      error = method == 'check'
          ? (UpdateLabels.checkErrors[failure.code] ?? UpdateLabels.failed).tr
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
          label: Text(
            busy
                ? downloading
                      ? 'Downloading and verifying…'.tr
                      : UpdateLabels.checking.tr
                : UpdateLabels.check.tr,
          ),
        ),
        if (error != null) Text(error!),
        if (!busy && checked && (error == null || latest != null))
          if (latest == null)
            Text(UpdateLabels.latest.tr)
          else
            ListTile(
              title: Text('${UpdateLabels.available.tr} · $latest'),
              subtitle: Text(
                [
                  notes,
                  UpdateLabels.download.tr,
                ].where((s) => s.isNotEmpty).join('\n'),
              ),
              trailing: const Icon(Icons.download),
              onTap: () => _action('download'),
            ),
      ],
    );
  }
}
