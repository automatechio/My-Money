import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rasid/domain/engine/plan_template.dart';
import 'package:rasid/domain/enums/database_enums.dart';

typedef Templates = Map<String, List<TemplateRule>>;

/// Private device preferences, independent of the ledger and financial backup.
class TemplateLibrary {
  const TemplateLibrary([this.storage = const FlutterSecureStorage()]);
  final FlutterSecureStorage storage;
  static const _key = 'rasid.plan.templates.v1';

  Future<Templates> load() async {
    final raw = await storage.read(key: _key);
    if (raw == null) return {};
    final items = jsonDecode(raw) as Map<String, dynamic>;
    return items.map((name, data) {
      final rows = (data as List<Object?>)
          .cast<Map<String, Object?>>()
          .map(
            (item) => TemplateRule(
              item['name'] as String,
              BranchKind.values.byName(item['kind'] as String),
              LimitMode.values.byName(item['mode'] as String),
              item['value'] as int?,
              schedule: item['schedule'] as String? ?? '[]',
              sumItems: item['sumItems'] == true,
              sourceId: item['sourceId'] as String?,
              alertAtBp: item['alertAtBp'] as int?,
              linkedContainerId: item['linkedContainerId'] as String?,
              monthEndRule: item['monthEndRule'] as String?,
              icon: item['icon'] as String? ?? 'wallet',
              color: item['color'] as String? ?? '#6B3FE7',
            ),
          )
          .toList();
      if (rows.isEmpty || !TemplateRule.validSet(rows)) {
        throw const FormatException();
      }
      return MapEntry(name, rows);
    });
  }

  Future<void> save(
    String name,
    List<TemplateRule> rules, {
    required bool replace,
    String? originalName,
  }) async {
    final key = name.trim();
    if (key.isEmpty ||
        key.length > 50 ||
        rules.isEmpty ||
        !TemplateRule.validSet(rules)) {
      throw const FormatException();
    }
    final all = await load();
    if (all.containsKey(key) && !replace) throw const FormatException();
    if (originalName != null) {
      if (!all.containsKey(originalName) ||
          (originalName != key && all.containsKey(key))) {
        throw const FormatException();
      }
      all.remove(originalName);
    }
    all[key] = rules;
    await _write(all);
  }

  Future<void> delete(String name) async {
    final all = await load();
    if (all.remove(name) == null) throw const FormatException();
    await _write(all);
  }

  Future<void> _write(Map<String, List<TemplateRule>> all) async {
    final json = jsonEncode(
      all.map(
        (name, list) => MapEntry(name, [
          for (final r in list)
            {
              'name': r.name.trim(),
              'kind': r.kind.name,
              'mode': r.mode.name,
              'value': r.value,
              'schedule': r.schedule,
              'sumItems': r.sumItems,
              'sourceId': r.sourceId,
              'alertAtBp': r.alertAtBp,
              'linkedContainerId': r.linkedContainerId,
              'monthEndRule': r.monthEndRule,
              'icon': r.icon,
              'color': r.color,
            },
        ]),
      ),
    );
    await storage.write(key: _key, value: json);
  }
}
