// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/reminder_provider.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/reminder_strings.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

class ReminderScreen extends ConsumerStatefulWidget {
  const ReminderScreen({super.key});
  @override
  ConsumerState<ReminderScreen> createState() => _Reminders();
}

class _Reminders extends ConsumerState<ReminderScreen> {
  @override
  Widget build(BuildContext context) {
    final service = ref.watch(reminderProvider);
    return AppScaffold(
      title: SafetyStrings.notifications.tr,
      children: [
        FutureBuilder<bool?>(
          future: service.permission(),
          builder: (context, state) => ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text('Notification permission'.tr),
            subtitle: state.data == null
                ? null
                : Text(
                    (state.data!
                            ? 'Notifications enabled'
                            : 'Notifications disabled')
                        .tr,
                  ),
          ),
        ),
        for (final item in reminderLabels.entries)
          FutureBuilder<bool>(
            future: service.enabled(item.key),
            builder: (context, s) => SwitchListTile(
              title: Text(item.value.tr),
              value: s.data ?? false,
              onChanged: !s.hasData
                  ? null
                  : (v) async {
                      try {
                        final ok = await service.toggle(item.key, v);
                        if (!mounted) return;
                        if (v != ok) throw StateError('permission');
                        setState(() {});
                        ref.invalidate(reminderWatcher);
                      } on Object {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(SafetyStrings.error.tr)),
                          );
                        }
                      }
                    },
            ),
          ),
      ],
    );
  }
}
