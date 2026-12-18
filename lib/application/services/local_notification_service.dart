import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/strings/reminder_strings.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/data/repositories/plan_repository.dart';

class LocalNotificationService {
  LocalNotificationService(this.db);
  static const _storage = FlutterSecureStorage();
  final AppDatabase db;
  final plugin = FlutterLocalNotificationsPlugin();
  Future<bool?> init() => plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('rasid_notification'),
    ),
  );
  Future<void> syncSchedule() async {
    final prefs = await _storage.readAll();
    final any = prefs.entries.any(
      (e) => e.key.startsWith('notify_') && e.value == 'true',
    );
    final scheduled = await const MethodChannel('rasid/storage')
        .invokeMethod<bool>('scheduleReminders', any);
    if (scheduled != true) throw StateError('Scheduling failed');
  }

  Future<bool?> permission() async {
    try {
      return await plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.areNotificationsEnabled();
    } on Exception {
      return null;
    }
  }

  Future<bool> enabled(String key) async =>
      await _storage.read(key: 'notify_$key') == 'true';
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
    final original = await enabled(key);
    await _storage.write(key: 'notify_$key', value: value.toString());
    try {
      await syncSchedule();
    } on Object {
      await _storage.write(key: 'notify_$key', value: original.toString());
      rethrow;
    }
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
          title: 'Rasidy'.tr,
          body: reminderLabels[key]?.tr,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails('rasid_reminders', 'Rasidy'),
          ),
        );
      },
      plan: plan,
      branch: branch,
      wallet: wallet,
    );
  }

  Future<void> check() async {
    final prefs = await _storage.readAll();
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
      if (plan.rulesVersion >= 2) {
        left = BigInt.from((await repo.book(plan)).unassigned.value);
      }
      if (left > BigInt.zero) {
        await notify('plan_unassigned_income', plan.id, plan: plan.id);
      }
      for (final b in await repo.watchUsage(plan.id).first) {
        if (b.kind == 'save') continue;
        if (b.slot case final slot?) {
          for (final i in slot.items) {
            final due = i.due(
              DateTime.parse(plan.periodStart),
              DateTime.parse(plan.periodEnd),
            );
            if (i.remind &&
                due != null &&
                day.compareTo(planDate(due)) >= 0 &&
                !slot.outstanding(i).isZero) {
              await notify(
                'item_due',
                '${plan.id}:${b.id}:${i.id}:${planDate(due)}',
                plan: plan.id,
                branch: b.id,
              );
            }
          }
        }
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
