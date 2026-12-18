// ignore_for_file: deprecated_member_use
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/reminder_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/application/services/local_notification_service.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/strings/safety_strings.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/data/database/app_database.dart';
import 'package:rasid/features/safety/lock_gate.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

class _LockedTheme extends ThemeController {
  @override
  Stream<AppThemeMode> build() => Stream.value(AppThemeMode.dark);
}

class _TestLock extends AppLockService {
  _TestLock(super.db);
  @override
  Future<bool> biometricEnabled() async => true;
  @override
  Future<bool> verify(String pin) async => pin == '123456';
  @override
  Future<int> timeout() async => 1;
}

void main() {
  testWidgets('locked launch never builds the ledger', (tester) async {
    var built = false;
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final settings = await tester.runAsync(
      () => db.select(db.settings).getSingle(),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reminderWatcher.overrideWith((ref) {}),
          safetyProvider.overrideWithValue(_TestLock(db)),
          themeControllerProvider.overrideWith(_LockedTheme.new),
          safetySettingsProvider.overrideWith(
            (ref) => Stream.value(settings!.copyWith(lockEnabled: 1)),
          ),
        ],
        child: LockGate(
          child: Builder(
            builder: (context) {
              built = true;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(built, isFalse);
    expect(find.text(SafetyStrings.unlock), findsOneWidget);
    expect(find.byIcon(Icons.fingerprint_rounded), findsOneWidget);
    await tester.enterText(find.byType(TextField), '١٢٣٤٥');
    await tester.pump();
    expect(built, isFalse);
    await tester.enterText(find.byType(TextField), '١٢٣٤٥٦');
    await tester.pumpAndSettle();
    expect(built, isTrue);
  });
  testWidgets('hidden balances do not expose the amount to screen readers', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const PrivacyScope(
          obscured: true,
          child: Column(
            children: [
              MoneyText(money: Money.piastres(12345)),
              AnimatedMoneyText(money: Money.piastres(12345)),
            ],
          ),
        ),
      ),
    );
    expect(find.textContaining('123'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('123')), findsNothing);
  });
  test('notifications deduplicate across service instances and retry failed delivery', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    var count = 0;
    Future<void> send() async {
      count++;
    }

    final service = LocalNotificationService(db);
    await expectLater(
      service.once('same', 'payday_reminder', () async => throw Exception()),
      throwsException,
    );
    await service.once('same', 'payday_reminder', send);
    await LocalNotificationService(db).once('same', 'payday_reminder', send);
    expect(count, 1);
  });
}
