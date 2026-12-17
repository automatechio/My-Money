import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/core/theme/app_color_scheme.dart';

const _storage = FlutterSecureStorage();
typedef Appearance = ({Brand? brand, bool arabic, bool eastern});
Appearance _initial = (brand: null, arabic: false, eastern: true);
Future<void> loadAppearance() async {
  try {
    final raw = await _storage.read(key: 'appearance.v1');
    if (raw == null) return;
    final values = raw.split('|');
    if (values.length != 3) return;
    _initial = (
      brand: Brand.values.where((b) => b.name == values.first).firstOrNull,
      arabic: values[1] == 'ar',
      eastern: values[2] == 'east',
    );
    Language.arabic = _initial.arabic;
    Language.eastern = _initial.eastern;
  } on Exception {
    return;
  }
}

final appearanceProvider = NotifierProvider<AppearanceController, Appearance>(
  AppearanceController.new,
);

class AppearanceController extends Notifier<Appearance> {
  @override
  Appearance build() => _initial;
  Future<void> update({Brand? brand, bool? arabic, bool? eastern}) async {
    final next = (
      brand: brand ?? state.brand,
      arabic: arabic ?? state.arabic,
      eastern: eastern ?? state.eastern,
    );
    await _storage.write(
      key: 'appearance.v1',
      value:
          "${next.brand?.name ?? ''}|${next.arabic ? 'ar' : 'en'}|${next.eastern ? 'east' : 'west'}",
    );
    if (state.arabic != next.arabic) {
      try {
        await const MethodChannel('rasid/updates')
            .invokeMethod<void>('language', next.arabic);
      } on MissingPluginException {
        // Notification language is Android-only.
      } on PlatformException {
        // Keep the in-app selection even if the platform is unavailable.
      }
    }
    Language.arabic = next.arabic;
    Language.eastern = next.eastern;
    _initial = next;
    state = next;
  }
}
