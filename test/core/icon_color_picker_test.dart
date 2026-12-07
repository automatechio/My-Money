// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasid/core/icons/icon_palette.dart';
import 'package:rasid/core/icons/icon_registry.dart';
import 'package:rasid/core/theme/app_theme.dart';
import 'package:rasid/shared/presentation/widgets/icon_color_picker.dart';

void main() {
  test('registry covers seeded keys and safely resolves unknown keys', () {
    for (final key in [
      'food',
      'transport',
      'bills',
      'subscriptions',
      'shopping',
      'health',
      'entertainment',
      'fees',
      'salary',
      'freelance',
      'transfer',
      'adjustment',
      'other',
      'savings',
      'rent',
      'spending',
      'fun',
    ]) {
      expect(IconRegistry.icons, contains(key));
      expect(IconRegistry.label(key), isNotEmpty);
    }
    expect(
      IconRegistry.resolve('unknown'),
      IconRegistry.resolve(IconRegistry.fallbackKey),
    );
    expect(IconPalette.resolve('#6b3fe7', Colors.red), const Color(0xff6b3fe7));
    expect(IconPalette.resolve('bad', Colors.red), Colors.red);
    expect(
      IconPalette.options.map((e) => e.hex).toSet().length,
      IconPalette.options.length,
    );
  });

  testWidgets('picker changes values and maintains accessible touch targets', (
    tester,
  ) async {
    var icon = 'wallet';
    var color = IconPalette.options.first.hex;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: StatefulBuilder(
              builder: (context, setState) => IconColorPicker(
                iconKey: icon,
                colorHex: color,
                onIconChanged: (value) => setState(() => icon = value),
                onColorChanged: (value) => setState(() => color = value),
              ),
            ),
          ),
        ),
      ),
    );
    final bank = find.byKey(const ValueKey('icon-bank'));
    expect(tester.getSize(bank), const Size(48, 48));
    await tester.tap(bank);
    await tester.pump();
    expect(icon, 'bank');
    final nextColor = IconPalette.options[1].hex;
    final swatch = find.byKey(ValueKey('color-$nextColor'));
    await tester.ensureVisible(swatch);
    await tester.tap(swatch);
    await tester.pump();
    expect(color, nextColor);
    final preview = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('icon-color-preview')),
    );
    expect(
      (preview.decoration as BoxDecoration).color,
      IconPalette.options[1].color,
    );
  });

  testWidgets(
    'legacy values preview safely without changing data and disabled controls do nothing',
    (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: IconColorPicker(
                  iconKey: 'missing',
                  colorHex: '#112233',
                  enabled: false,
                  onIconChanged: (_) => calls++,
                  onColorChanged: (_) => calls++,
                ),
              ),
            ),
          ),
        ),
      );
      final preview = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('icon-color-preview')),
      );
      expect(
        (preview.decoration as BoxDecoration).color,
        const Color(0xff112233),
      );
      expect(find.byIcon(IconRegistry.resolve('missing')), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('icon-bank')));
      await tester.pump();
      expect(calls, 0);
    },
  );

  for (final entry in {
    'dark': AppTheme.dark,
    'light': AppTheme.light,
    'gold': AppTheme.midnightGold,
  }.entries) {
    testWidgets('picker golden ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: entry.value,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: IconColorPicker(
                  iconKey: 'wallet',
                  colorHex: IconPalette.options.first.hex,
                  onIconChanged: (_) {},
                  onColorChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/icon_picker_${entry.key}.png'),
      );
    });
  }
}
