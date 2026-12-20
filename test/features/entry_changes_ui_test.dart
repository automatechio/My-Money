// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';

import '../fixtures/test_container.dart';

void main() {
  testWidgets(
    'Arabic expense selection, details and optional reconciliation reason',
    (tester) async {
      FlutterSecureStorage.setMockInitialValues({});
      const channel = MethodChannel('rasid/updates');
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async => null);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final scope = testContainer();
      addTearDown(scope.dispose);
      addTearDown(() {
        Language.arabic = false;
        Language.eastern = false;
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 800);

      final db = scope.read(appDatabaseProvider);
      await tester.pumpWidget(
        UncontrolledProviderScope(container: scope, child: const RasidApp()),
      );
      await tester.pumpAndSettle();
      final date = db.clock.nowLocal();
      final wallet = (await DriftContainerRepository(db).create(
        const ContainerDetails(
          name: 'Cash',
          icon: 'wallet',
          color: '#123456',
          type: ContainerType.cash,
        ),
        Money.zero,
      ) as Success<MoneyContainer>).value;
      final repo = PlanRepository(db);
      final id = (await repo.fund(
        anchor: DateTime(date.year, date.month),
        containerId: wallet.id,
        amount: const Money.piastres(800000),
        label: 'Salary',
        date: date,
        rules: const [
          TemplateRule(
            'الاشتراكات',
            BranchKind.bills,
            LimitMode.fixed,
            60000,
            icon: 'bank',
          ),
          TemplateRule(
            'الكتب واللوازم الدراسية',
            BranchKind.spend,
            LimitMode.percent,
            2500,
          ),
          TemplateRule('Savings', BranchKind.save, LimitMode.remainder, null),
        ],
      ) as Success<String>).value;
      await repo.activate(id);

      final ledger = DriftEntryRepository(db);
      for (final label in ['Book', 'Bus']) {
        await ledger.recordPurchase(
          EntryDraft(
            containerId: wallet.id,
            amount: const Money.piastres(1000),
            title: label,
            occurredAt: date,
          ),
        );
      }
      await scope
          .read(appearanceProvider.notifier)
          .update(arabic: true, eastern: true);
      tester.view.physicalSize = const Size(320, 800);
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      final router = scope.read(appRouterProvider);
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      router.go('/activity');
      await tester.pumpAndSettle();
      await tap(find.text('Unclassified'.tr));
      await tap(find.byType(Checkbox).first);
      await tap(find.byType(Checkbox).last);
      await tap(find.byTooltip('Assign branch'.tr));
      await tap(find.text('الكتب واللوازم الدراسية'));
      final rows = (await db.select(db.entries).get()).where(
        (e) => e.kind == 'purchase',
      );
      expect(rows.where((e) => e.branchId != null), hasLength(2));
      router.go('/activity/entry/${rows.first.id}');
      await tester.pumpAndSettle();
      expect(find.text('Financial impact'.tr), findsOneWidget);
      router.go('/home/container/${wallet.id}/rebalance');
      await tester.pumpAndSettle();
      await tap(find.byKey(const ValueKey('keypad-5')));
      expect(find.text('Balance only. No plan expense.'.tr), findsOneWidget);
      await tap(find.text('Record balance check'.tr));
      expect(
        (await db.select(db.reconciliations).getSingle()).reason,
        'unknown',
      );
      expect(
        (await db.select(db.entries).get()).where(
          (e) => e.kind == 'adjustment',
        ),
        hasLength(1),
      );
    },
  );
}
