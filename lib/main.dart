import 'package:flutter/widgets.dart';

void main() {
  runApp(const RasidApp());
}

/// Placeholder root widget for ticket A1 until theme and shell arrive.
class RasidApp extends StatelessWidget {
  /// Creates the root application widget.
  const RasidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox.shrink(),
    );
  }
}
