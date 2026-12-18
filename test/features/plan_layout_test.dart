// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/application/providers/safety_provider.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';
import 'package:rasid/core/theme/appearance.dart';
import 'package:rasid/core/theme/theme_controller.dart';
import 'package:rasid/data/repositories/drift_container_repository.dart';
import 'package:rasid/data/repositories/drift_entry_repository.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';
import 'package:rasid/domain/repositories/container_repository.dart';
import 'package:rasid/domain/repositories/entry_repository.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/main.dart';
import 'package:rasid/navigation/app_router.dart';
import 'package:rasid/shared/presentation/widgets/budget_charts.dart';

import '../fixtures/test_container.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, file) in [
      ('Inter', 'Inter'),
      ('Space Grotesk', 'SpaceGrotesk'),
      ('Tajawal', 'Tajawal-Regular'),
      ('ArabicSeparators', 'IBMPlexSansArabic-Regular'),
      ('MaterialIcons', 'MaterialIcons-Regular'),
      ('PhosphorDuotone', 'Phosphor-Duotone'),
    ]) {
      await (FontLoader(family)..addFont(
            rootBundle.load(
              family == 'MaterialIcons'
                  ? 'fonts/$file.otf'
                  : 'assets/fonts/$file.ttf',
            ),
          ))
          .load();
    }
  });
  testWidgets('Plan and scheduled branch adapt to language, width and scale', (
    tester,
  ) async {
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
    final boundary = GlobalKey();
    Future<void> snapshot(String name) async {
      const path = String.fromEnvironment('PLAN_CAPTURE');
      if (path.isEmpty) return;
      final layer =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await layer.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await File('$path-$name.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    final db = scope.read(appDatabaseProvider);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: UncontrolledProviderScope(
          container: scope,
          child: const RasidApp(),
        ),
      ),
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
    final bill = (await db.select(db.planBranchLimits).get()).firstWhere(
      (r) => r.kind == 'bills',
    );
    expect(
      await repo.saveSchedule(bill, [
        Installment(
          id: 'book',
          name: 'مكتبة الكتب الرقمية Reading Club',
          amount: const Money.piastres(15000),
          anchor: date,
          every: 1,
        ),
      ], false),
      isA<Success<void>>(),
    );
    final router = scope.read(appRouterProvider);
    Future<void> tap(String label) async {
      final target = find.text(label.tr).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    for (var i = 0; i < 8; i++) {
      final ar = [true, false, true, false, false, true, false, true][i];
      await scope
          .read(appearanceProvider.notifier)
          .update(arabic: ar, brand: Brand.values[i % 4], eastern: ar);
      await scope
          .read(themeControllerProvider.notifier)
          .select(i < 4 ? AppThemeMode.light : AppThemeMode.dark);
      tester.view.physicalSize = Size(
        [360.0, 412.0, 320.0, 320.0, 360.0, 412.0, 320.0, 320.0][i],
        800,
      );
      tester.platformDispatcher.textScaleFactorTestValue = [
        1.0,
        1.3,
        2.0,
        2.0,
      ][i % 4];
      router.go('/plan');
      await tester.pumpAndSettle();
      await snapshot('plan$i');
      expect(find.text('Monthly summary'.tr), findsOneWidget);
      if (i == 0) {
        expect(
          tester.getTopLeft(find.text('الاشتراكات').first).dy,
          lessThan(730),
        );
        await tap('Manage plan');
        expect(find.byType(BottomSheet), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tap('Account breakdown');
      await tap('Account breakdown');
      await tap('الاشتراكات');
      expect(
        tester
            .widget<BranchDetailScreen>(find.byType(BranchDetailScreen))
            .branchId,
        bill.branchId,
      );
      expect(find.byType(FloatingActionButton), findsNothing);
      await snapshot('branch$i');
      expect(find.text('الاشتراكات'), findsWidgets);
      if (i == 2 || i == 3 || i == 7) {
        final add = find.text('Add scheduled item'.tr);
        for (var j = 0; j < 8 && add.evaluate().isEmpty; j++) {
          await tester.drag(find.byType(ListView).last, const Offset(0, -350));
          await tester.pumpAndSettle();
        }
        await tap('Add scheduled item');
        expect(find.byType(TextField), findsNWidgets(3));
        tester.view.viewInsets = const FakeViewPadding(bottom: 300);
        await tester.pumpAndSettle();
        await snapshot('editor$i');
        await tester.enterText(
          find.byType(TextField).first,
          'برنامج تعليم اللغات',
        );
        await tester.enterText(find.byType(TextField).at(1), '١٢٠');
        await tester.pumpAndSettle();
        tester.view.resetViewInsets();
        await tester.pumpAndSettle();
        await tap('Confirm');
        expect(find.byType(Dialog), findsNothing);
        expect(
          Installment.decode(
            (await db.select(db.planBranchLimits).get())
                .firstWhere((r) => r.id == bill.id)
                .schedule,
          ).length,
          greaterThan(1),
        );
      }
      router.go('/plan');
      await tester.pumpAndSettle();
    }
    tester.view.physicalSize = const Size(360, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1;
    final ledger = DriftEntryRepository(db);
    final spend = (await db.select(db.planBranchLimits).get()).firstWhere(
      (r) => r.kind == 'spend',
    );
    for (var i = 0; i < 4; i++) {
      expect(
        await ledger.recordPurchase(
          EntryDraft(
            containerId: wallet.id,
            title: 'Reading $i',
            amount: const Money.piastres(60000),
            branchId: spend.branchId,
            occurredAt: DateTime(date.year, date.month, date.day, 0, i),
          ),
        ),
        isA<Success<LedgerEntry>>(),
      );
    }
    await tester.pumpAndSettle();
    await tap('الكتب واللوازم الدراسية');
    expect(find.text('Above target'.tr), findsWidgets);
    final more = find.text('View all transactions'.tr);
    await tester.scrollUntilVisible(
      more,
      200,
      scrollable: find
          .descendant(
            of: find.byType(BranchDetailScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Reading 3'), findsOneWidget);
    expect(find.text('Reading 0'), findsNothing);
    await tap('View all transactions');
    expect(find.text('Reading 0'), findsOneWidget);
    await tap('Show latest only');
    expect(find.text('Reading 0'), findsNothing);
    await scope.read(safetyProvider).hide(true);
    router.go('/plan');
    await tester.pumpAndSettle();
    expect(find.byType(ProgressBarWithPace), findsNothing);
    await tap('Account breakdown');
    expect(find.byType(BudgetDonut), findsNothing);
  });
}
