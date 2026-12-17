import 'package:rasid/domain/enums/database_enums.dart';

/// A rule can reference a branch identity, never entries, income or carry.
final class TemplateRule {
  const TemplateRule(
    this.name,
    this.kind,
    this.mode,
    this.value, {
    this.sourceId,
    this.schedule = '[]',
    this.sumItems = false,
    this.alertAtBp,
    this.monthEndRule,
    this.linkedContainerId,
    this.icon = 'wallet',
    this.color = '#6B3FE7',
  });
  final String icon, color, schedule;
  final bool sumItems;
  final String name;
  final String? sourceId, monthEndRule, linkedContainerId;
  final int? alertAtBp;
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
