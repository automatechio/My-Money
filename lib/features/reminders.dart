// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

const reminderLabels = {
  'branch_alert_threshold': 'A budget has reached its alert level.',
  'branch_overspent': 'A budget has reached its limit.',
  'container_rebalance_due': 'Check your wallet balances.',
  'plan_period_ending': 'Review your month before it ends.',
  'plan_unassigned_income': 'Some income still needs a budget.',
  'payday_reminder': 'Start your new budget period.',
  'backup': 'Save a fresh backup.',
};
final reminderProvider = Provider(
  (ref) => LocalNotificationService(ref.watch(appDatabaseProvider)),
);

class LocalNotificationService {
  LocalNotificationService(this.db);
  final AppDatabase db;
  final plugin = FlutterLocalNotificationsPlugin();
  Future<bool?> init() => plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ),
  );
  Future<bool> enabled(String key) async =>
      await AppLockService.storage.read(key: 'notify_$key') == 'true';
  Future<bool> toggle(String key, bool value) async {
    if (value) {
      await init();
      final granted = await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      if (granted != true) return false;
    }
    await AppLockService.storage.write(
      key: 'notify_$key',
      value: value.toString(),
    );
    return value;
  }

  Future<void> once(
    String id,
    String type,
    Future<void> Function() send, {
    String? plan,
    String? branch,
    String? wallet,
  }) async {
    final inserted = await db.transaction(() async {
      final existing = await (db.select(
        db.notificationEvents,
      )..where((e) => e.id.equals(id))).getSingleOrNull();
      if (existing != null) return false;
      await db
          .into(db.notificationEvents)
          .insert(
            NotificationEventRecord(
              id: id,
              eventType: type,
              planId: plan,
              branchId: branch,
              containerId: wallet,
              firedAt: db.clock.nowUtc(),
            ),
          );
      return true;
    });
    if (!inserted) return;
    try {
      await send();
    } on Object {
      await (db.delete(
        db.notificationEvents,
      )..where((e) => e.id.equals(id))).go();
      rethrow;
    }
  }

  Future<void> notify(
    String key,
    String scope, {
    String? plan,
    String? branch,
    String? wallet,
  }) async {
    if (!await enabled(key)) return;
    final id = '$key:$scope';
    await once(
      id,
      key,
      () async {
        await init();
        await plugin.show(
          id: id.hashCode & 0x7fffffff,
          title: 'Rasīd',
          body: reminderLabels[key],
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails('rasid_reminders', 'Rasīd'),
          ),
        );
      },
      plan: plan,
      branch: branch,
      wallet: wallet,
    );
  }

  Future<void> check() async {
    final prefs = await AppLockService.storage.readAll();
    if (!prefs.entries.any(
      (e) => e.key.startsWith('notify_') && e.value == 'true',
    )) {
      return;
    }
    final today = db.clock.nowLocal();
    final settings = await db.select(db.settings).getSingle();
    final day = planDate(today);
    if (today.day == settings.monthStartDay) {
      await notify('payday_reminder', day);
    }
    await notify('backup', day.substring(0, 7));
    for (final w in await db.select(db.containers).get()) {
      final since = w.lastReconciledAt ?? w.createdAt;
      if (w.isArchived == 0 &&
          settings.rebalanceReminderDays > 0 &&
          today.difference(since).inDays >= settings.rebalanceReminderDays) {
        await notify(
          'container_rebalance_due',
          '${w.id}:${since.millisecondsSinceEpoch}',
          wallet: w.id,
        );
      }
    }
    final repo = PlanRepository(db);
    for (final plan in await repo.watchPlans().first) {
      if (plan.status != 'active') continue;
      if (day.compareTo(
            planDate(
              DateTime.parse(plan.periodEnd).subtract(const Duration(days: 2)),
            ),
          ) >=
          0) {
        await notify('plan_period_ending', plan.id, plan: plan.id);
      }
      var left = BigInt.from(plan.totalIncome);
      for (final l in await repo.limits(plan.id).first) {
        left -= BigInt.from(l.computedLimit);
      }
      if (left > BigInt.zero) {
        await notify('plan_unassigned_income', plan.id, plan: plan.id);
      }
      for (final b in await repo.watchUsage(plan.id).first) {
        if (b.kind == 'save') continue;
        for (final (key, level) in [
          ('branch_alert_threshold', b.alertAtBp),
          ('branch_overspent', 10000),
        ]) {
          if (b.progress.progressBp >= level) {
            await notify(
              key,
              '${plan.id}:${b.id}',
              plan: plan.id,
              branch: b.id,
            );
          }
        }
      }
    }
  }
}

final reminderWatcher = Provider<void>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final service = ref.watch(reminderProvider);
  Timer? debounce;
  void schedule() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        await service.check();
      } on Object {
        /* Reminders never block the ledger. */
      }
    });
  }

  final subscription = db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          db.entries,
          db.monthlyPlans,
          db.planBranchLimits,
          db.settings,
          db.containers,
        },
      )
      .watch()
      .listen((_) => schedule(), onError: (Object _) {});
  final timer = Timer.periodic(const Duration(hours: 1), (_) => schedule());
  ref.onDispose(() {
    timer.cancel();
    debounce?.cancel();
    unawaited(subscription.cancel());
  });
});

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
      title: SafetyStrings.notifications,
      children: [
        for (final item in reminderLabels.entries)
          FutureBuilder<bool>(
            future: service.enabled(item.key),
            builder: (context, s) => SwitchListTile(
              title: Text(item.value),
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
                            const SnackBar(content: Text(SafetyStrings.error)),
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
