import 'package:flutter/widgets.dart';

class PrivacyScope extends InheritedWidget {
  const PrivacyScope({required this.obscured, required super.child, super.key});
  final bool obscured;
  static bool hidden(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PrivacyScope>()?.obscured ??
      false;
  @override
  bool updateShouldNotify(PrivacyScope oldWidget) =>
      obscured != oldWidget.obscured;
}
