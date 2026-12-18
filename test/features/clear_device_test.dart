// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/features/safety/clear_device.dart';

void main() {
  testWidgets(
    'device reset only after warning, exact typed word and final action',
    (tester) async {
      const channel = MethodChannel('rasid/storage');
      var calls = 0;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'clearAppData');
        calls++;
        return true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: ClearDeviceTile())),
      );
      Future<void> tap(String s) async {
        await tester.tap(find.text(s));
        await tester.pumpAndSettle();
      }

      await tap('Erase app data');
      await tap('Cancel');
      await tap('Erase app data');
      await tap('Continue');
      await tester.enterText(find.byType(TextField), 'DEL');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tap('Cancel');
      await tap('Erase app data');
      await tap('Continue');
      await tester.enterText(find.byType(TextField), 'DELETE');
      await tester.pump();
      expect(calls, 0);
      await tap('Erase permanently');
      expect(calls, 1);
    },
  );
}
