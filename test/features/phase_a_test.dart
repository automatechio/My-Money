// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/features/plans/plan_screens.dart';
import 'package:rasid/features/safety/capture_session.dart';
import 'package:rasid/shared/presentation/widgets/money_text.dart';

void main() {
  test('day of plan and truncated elapsed time', () {
    expect(
      periodCaption(
        DateTime(2026, 12),
        DateTime(2026, 12, 31),
        DateTime(2026, 12, 17),
      ),
      'Day 17 of 31 · Time elapsed 54.83%',
    );
  });
  testWidgets('Arabic animated amount stays in one bidi run', (tester) async {
    Language.arabic = true;
    addTearDown(() => Language.arabic = false);
    for (final eastern in [true, false]) {
      Language.eastern = eastern;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: PrivacyScope(
            obscured: false,
            easternDigits: eastern,
            child: const Directionality(
              textDirection: TextDirection.rtl,
              child: AnimatedMoneyText(money: Money.piastres(-1234567)),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.textContaining(eastern ? '١٢٬٣٤٥٫٦٧' : '12,345.67'),
        findsOneWidget,
      );
    }
  });
  testWidgets('capture defaults to secure and ends on background', (
    tester,
  ) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final calls = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      CaptureSession.channel,
      (call) async {
        calls.add(call.arguments);
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        CaptureSession.channel,
        null,
      ),
    );
    expect(c.read(captureProvider), isNull);
    final session = c.read(captureProvider.notifier);
    final ready = session.start(true);
    await tester.pump();
    expect(await ready, isTrue);
    session.didChangeAppLifecycleState(AppLifecycleState.paused);
    await tester.pump();
    expect(c.read(captureProvider), isNull);
    expect(calls, [true, false]);
  });
}
