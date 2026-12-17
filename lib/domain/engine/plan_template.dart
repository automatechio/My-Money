import 'package:rasid/domain/enums/database_enums.dart';

/// A rule has no ledger identity, usage, income or carried balance.
final class TemplateRule {
  const TemplateRule(
    this.name,
    this.kind,
    this.mode,
    this.value, {
    this.icon = 'wallet',
    this.color = '#6B3FE7',
  });
  final String icon, color;
  final String name;
  final BranchKind kind;
  final LimitMode mode;
  final int? value;

  bool get valid =>
      name.trim().isNotEmpty &&
      name.trim().length <= 25 &&
      (mode == LimitMode.remainder
          ? value == null
          : value != null &&
                value! >= 0 &&
                (mode != LimitMode.percent || value! <= 10000));

  static bool validSet(List<TemplateRule> rules) {
    final names = <String>{};
    var rest = false;
    for (final r in rules) {
      if (!r.valid || !names.add(r.name.trim().toLowerCase())) return false;
      if (r.mode == LimitMode.remainder) {
        if (rest) return false;
        rest = true;
      }
    }
    return true;
  }
}
