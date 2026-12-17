// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/features/safety/security_screen.dart';

final captureProvider = NotifierProvider<CaptureSession, bool?>(
  CaptureSession.new,
);

/// Null means protected. Otherwise the flag selects extra amount masking.
class CaptureSession extends Notifier<bool?> with WidgetsBindingObserver {
  static const channel = MethodChannel('rasid/storage');
  int generation = 0;
  @override
  bool? build() {
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    return null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && this.state != null) {
      unawaited(stop());
    }
  }

  Future<bool> start(bool mask) async {
    final token = ++generation;
    state = mask;
    await WidgetsBinding.instance.endOfFrame;
    if (token != generation) return false;
    try {
      if (await channel.invokeMethod<bool>('allowCapture', true) == true) {
        return token == generation;
      }
    } on Exception {
      // Restore protection below.
    }
    await stop();
    return false;
  }

  Future<bool> stop() async {
    generation++;
    if (state == null) return true;
    try {
      if (await channel.invokeMethod<bool>('allowCapture', false) != true) {
        return false;
      }
      state = null;
      return true;
    } on Exception {
      return false;
    }
  }
}

class CaptureTile extends ConsumerWidget {
  const CaptureTile({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SizedBox.shrink();
    }
    const storage = FlutterSecureStorage();
    if (ref.watch(captureProvider) != null) {
      return ListTile(
        leading: const Icon(Icons.no_photography_outlined),
        title: Text('Stop screenshots'.tr),
        onTap: () async {
          try {
            await storage.delete(key: 'capture.preference');
          } on Exception {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Could not change screenshot protection'.tr),
                ),
              );
            }
          }
          if (context.mounted) await ref.read(captureProvider.notifier).stop();
        },
      );
    }
    final prefs = ref.watch(safetySettingsProvider).value;
    return ListTile(
      leading: const Icon(Icons.screenshot),
      title: Text('Allow screenshots'.tr),
      onTap: prefs == null
          ? null
          : () async {
              var hide = true, remember = false;
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => StatefulBuilder(
                  builder: (ctx, update) => AlertDialog(
                    scrollable: true,
                    title: Text('Allow screenshots'.tr),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Recordings can expose private data. Only enable this on a trusted device.'
                              .tr,
                        ),
                        CheckboxListTile(
                          value: remember,
                          title: Text('Remember after reopening'.tr),
                          onChanged: (v) => update(() => remember = v ?? false),
                        ),
                        CheckboxListTile(
                          value: hide,
                          onChanged: (v) => update(() => hide = v ?? true),
                          title: Text('Hide amounts first'.tr),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text('Cancel'.tr),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text('Allow'.tr),
                      ),
                    ],
                  ),
                ),
              );
              if (ok != true || !context.mounted) return;
              if (prefs.lockEnabled != 0) {
                final route = MaterialPageRoute<bool>(
                  builder: (ctx) =>
                      SecurityScreen(onUnlock: (_) => Navigator.pop(ctx, true)),
                  allowSnapshotting: false,
                );
                final verified = await Navigator.of(context).push<bool>(route);
                await route.completed;
                if (verified != true || !context.mounted) return;
                await WidgetsBinding.instance.endOfFrame;
                if (!context.mounted) return;
              }
              final started = await ref
                  .read(captureProvider.notifier)
                  .start(hide);
              if (started && remember) {
                try {
                  await storage.write(
                    key: 'capture.preference',
                    value: hide ? 'hide' : 'show',
                  );
                } on Exception {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Could not change screenshot protection'.tr,
                        ),
                      ),
                    );
                  }
                }
              }
              if (!started && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Could not change screenshot protection'.tr),
                  ),
                );
              }
            },
    );
  }
}
