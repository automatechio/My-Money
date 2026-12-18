// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/features/updates/update_settings.dart';

void main() {
  testWidgets(
    'manual update, offline, permission, hourly toggle and download',
    (tester) async {
      const channel = MethodChannel('rasid/updates');
      final messenger = tester.binding.defaultBinaryMessenger;
      var enabled = true, download = false, offline = false;
      var reason = 'unavailable';
      String? version;
      messenger.setMockMethodCallHandler(channel, (call) async {
        switch (call.method) {
          case 'status':
            return {'version': '1.0.3', 'enabled': enabled, 'allowed': false};
          case 'check':
            if (offline) throw PlatformException(code: reason);
            return version == null
                ? null
                : {'version': version, 'notes': 'Improved plans'};
          case 'download':
            download = true;
            return null;
          case 'setAutomatic':
            enabled = call.arguments as bool;
            return true;
          default:
            throw UnsupportedError(call.method);
        }
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: SingleChildScrollView(child: UpdateSettings())),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(UpdateLabels.permission), findsOneWidget);
      await tester.tap(find.text(UpdateLabels.automatic));
      await tester.pumpAndSettle();
      expect(enabled, isFalse);
      expect(find.text(UpdateLabels.permission), findsNothing);
      Future<void> check() async {
        await tester.tap(find.text(UpdateLabels.check));
        await tester.pumpAndSettle();
      }

      await check();
      expect(find.text(UpdateLabels.latest), findsOneWidget);
      offline = true;
      await check();
      expect(find.text(UpdateLabels.failed), findsOneWidget);
      for (final entry in UpdateLabels.checkErrors.entries) {
        reason = entry.key;
        await check();
        expect(find.text(entry.value), findsOneWidget);
      }
      offline = false;
      version = '1.0.10';
      await check();
      expect(find.textContaining('1.0.10'), findsOneWidget);
      expect(find.text('Improved plans'), findsOneWidget);
      await tester.tap(find.text('Not now'));
      await tester.pumpAndSettle();
      expect(download, isFalse);
      await check();
      await tester.tap(find.text(UpdateLabels.download));
      await tester.pumpAndSettle();
      expect(download, isTrue);
    },
  );
}
