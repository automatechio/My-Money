// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/app_states.dart';

void main() {
  testWidgets('toggle selects a new value and animates its indicator', (
    tester,
  ) async {
    var selected = 1;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SegmentedToggle<int>(
              options: const {1: 'First', 2: 'Second'},
              value: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Second'));
    await tester.pump();
    expect(selected, 2);
    expect(find.byType(AnimatedPositionedDirectional), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
  });
  testWidgets('error change shakes field and reduced motion leaves it still', (
    tester,
  ) async {
    Future<void> render(String? error, bool reduced) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Scaffold(
            body: AppTextField(label: 'Amount', error: error),
          ),
        ),
      ),
    );
    await render(null, false);
    await render('Invalid', false);
    await tester.pump(const Duration(milliseconds: 20));
    final animated = tester.widget<Transform>(
      find
          .descendant(
            of: find.byType(AppTextField),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(animated.transform.storage[12], isNot(0));
    await tester.pump(const Duration(seconds: 1));
    await render(null, true);
    await render('Invalid', true);
    await tester.pump(const Duration(milliseconds: 20));
    final still = tester.widget<Transform>(
      find
          .descendant(
            of: find.byType(AppTextField),
            matching: find.byType(Transform),
          )
          .first,
    );
    expect(still.transform.storage[12], 0);
  });
  testWidgets('shimmer moves and is static with reduced motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(body: LoadingSkeleton(shape: SkeletonShape.row)),
      ),
    );
    final before = tester
        .widget<Container>(
          find
              .descendant(
                of: find.byType(LoadingSkeleton),
                matching: find.byType(Container),
              )
              .first,
        )
        .decoration;
    await tester.pump(const Duration(milliseconds: 300));
    final after = tester
        .widget<Container>(
          find
              .descendant(
                of: find.byType(LoadingSkeleton),
                matching: find.byType(Container),
              )
              .first,
        )
        .decoration;
    expect(after, isNot(before));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: Scaffold(body: LoadingSkeleton(shape: SkeletonShape.row)),
        ),
      ),
    );
    final finder = find
        .descendant(
          of: find.byType(LoadingSkeleton),
          matching: find.byType(Container),
        )
        .first;
    final reducedBefore = tester.widget<Container>(finder).decoration;
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.widget<Container>(finder).decoration, reducedBefore);
  });
}
