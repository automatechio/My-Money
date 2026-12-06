// ignore_for_file: deprecated_member_use
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/app_controls.dart';
import 'package:rasid/shared/presentation/widgets/press_feedback.dart';

void main() {
  for (final variant in AppButtonVariant.values) {
    testWidgets('${variant.name} responds to pointer hover and press', (
      tester,
    ) async {
      var count = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: Center(
              child: AppButton(
                label: variant.name,
                variant: variant,
                onPressed: () => count++,
              ),
            ),
          ),
        ),
      );
      final target = find.text(variant.name);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(target));
      await mouse.moveTo(tester.getCenter(target));
      await tester.pump();
      final style = tester.widget<TextButton>(find.byType(TextButton)).style!;
      expect(
        style.overlayColor!.resolve({WidgetState.hovered}),
        isNot(Colors.transparent),
      );
      expect(style.side!.resolve({WidgetState.focused})!.width, greaterThan(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus, isNotNull);
      expect(
        tester.widget<TextButton>(find.byType(TextButton)).onPressed,
        isNotNull,
      );
      await tester.tap(target);
      await tester.pump();
      expect(count, 1);
      final press = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<AnimatedScale>(
              find.descendant(
                of: find.byType(PressFeedback),
                matching: find.byType(AnimatedScale),
              ),
            )
            .scale,
        .97,
      );
      await press.cancel();
      await mouse.removePointer();
    });
  }
  testWidgets('text field can focus and display an error', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: AppTextField(label: 'Amount', error: 'Invalid'),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    expect(find.text('Invalid'), findsOneWidget);
  });
}
