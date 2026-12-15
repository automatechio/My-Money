import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/services/local_notification_service.dart';

final reminderProvider = Provider(
  (ref) => LocalNotificationService(ref.watch(appDatabaseProvider)),
);

final reminderWatcher = Provider<void>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final service = ref.watch(reminderProvider);
  unawaited(service.syncSchedule().catchError((Object _) {}));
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
