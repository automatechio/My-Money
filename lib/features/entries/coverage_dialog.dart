// ignore_for_file: deprecated_member_use
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasid/application/providers/app_database_provider.dart';
import 'package:rasid/core/formatting/money_formatter.dart';
import 'package:rasid/core/money/money.dart';
import 'package:rasid/core/privacy_scope.dart';
import 'package:rasid/core/result/result.dart';
import 'package:rasid/core/strings/locale.dart';
import 'package:rasid/data/repositories/plan_repository.dart';
import 'package:rasid/domain/engine/installment.dart';

typedef Allocation = ({
  String? revision,
  Money increase,
  String? branch,
  String? item,
  Map<String, Money> donors,
});
Future<Allocation?> chooseCoverage(
  BuildContext context,
  WidgetRef ref, {
  required Money amount,
  required DateTime date,
  String? branch,
  String? editing,
  bool fee = false,
  Future<void> Function(String?)? defer,
}) async {
  final db = ref.read(appDatabaseProvider);
  final repo = PlanRepository(db);
  try {
    final p = await repo.budgetAt(date);
    if (p == null || p.rulesVersion == 1) {
      return (
        revision: null,
        increase: Money.zero,
        branch: branch,
        item: null,
        donors: <String, Money>{},
      );
    }
    if (p.status == 'closed') throw const BudgetViolation();
    final old = editing == null
        ? null
        : await (db.select(db.entries)..where(
                (e) => fee
                    ? e.transferGroupId.equals(editing) & e.kind.equals('fee')
                    : e.id.equals(editing),
              ))
              .getSingleOrNull();
    if (fee) branch = old?.branchId;
    final advisory = p.rulesVersion == 3;
    if (advisory && branch == null && !fee) {
      return (
        revision: null,
        increase: Money.zero,
        branch: null,
        item: null,
        donors: <String, Money>{},
      );
    }
    final book = await repo.book(p, exclude: old?.id);
    final initial = book.slots[branch];
    if (initial != null &&
        initial.items.isEmpty &&
        amount.compareTo(initial.free) <= 0 &&
        !fee) {
      return (
        revision: book.revision,
        increase: Money.zero,
        branch: branch,
        item: null,
        donors: <String, Money>{},
      );
    }
    if (!context.mounted) return null;
    var target = initial;
    String? item =
        initial != null && initial.items.any((i) => i.id == old?.installment)
        ? old?.installment
        : null;
    final donors = <String, Money>{};
    final formatter = MoneyFormatter();
    final hidden = PrivacyScope.hidden(context);
    String fmt(Money m) => formatter.format(m, obscured: hidden);
    return await showDialog<Allocation>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) {
          final row = target;
          final part = row?.items.where((i) => i.id == item).firstOrNull;
          final available = row == null
              ? Money.zero
              : part == null
              ? row.free
              : row.outstanding(part);
          final excess = amount - available;
          final increase = part != null && excess.value > 0
              ? excess
              : Money.zero;
          final gap = part == null ? excess : increase - row!.free;
          final sources = {
            '': book.unassigned,
            for (final r in book.slots.values)
              if (r != row) r.id: r.free,
          };
          final valid =
              row != null &&
              (part == null || !available.isZero) &&
              (gap.value <= 0 ||
                  donors.entries.every(
                        (e) =>
                            e.value.value >= 0 &&
                            e.value.compareTo(sources[e.key]!) <= 0,
                      ) &&
                      sumMoney(donors.values) == gap);
          return AlertDialog(
            scrollable: true,
            title: Text((fee ? 'Allocate transfer fee' : 'Review purchase').tr),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(fmt(amount)),
                DropdownButton<String>(
                  isExpanded: true,
                  value: row?.id,
                  hint: Text('Choose branch'.tr),
                  items: [
                    for (final r in book.slots.values)
                      DropdownMenuItem(
                        value: r.id,
                        child: Text(r.name.branchLabel),
                      ),
                  ],
                  onChanged: (id) => refresh(() {
                    target = book.slots[id];
                    item = null;
                    donors.clear();
                  }),
                ),
                if (row != null) ...[
                  if (row.items.isNotEmpty)
                    DropdownButton<String>(
                      isExpanded: true,
                      value: item ?? '',
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text('Undivided balance'.tr),
                        ),
                        for (final i in row.items)
                          DropdownMenuItem(
                            value: i.id,
                            child: Text(
                              i.id.startsWith('due:')
                                  ? '${i.name} · ${dateKey(i.anchor).dateLabel}'
                                  : i.name,
                            ),
                          ),
                      ],
                      onChanged: (id) => refresh(() {
                        item = id == '' ? null : id;
                        donors.clear();
                      }),
                    ),
                  Text('${'Available now'.tr}  ${fmt(available)}'),
                  if (part != null && available.isZero) Text('Paid in full'.tr),
                  if (!increase.isZero && !available.isZero) ...[
                    Text('${'Fund item increase'.tr}  ${fmt(increase)}'),
                    Text('${'Undivided balance'.tr}  ${fmt(row.free)}'),
                  ],
                  if (gap.value > 0) ...[
                    if (advisory)
                      Text(
                        'Targets are guides. You can spend without moving money between branches.'
                            .tr,
                      ),
                    Text('${'Shortfall'.tr}  ${fmt(gap)}'),
                    ...[
                      Text('${'New branch limit'.tr}  ${fmt(row.limit + gap)}'),
                      for (final s in sources.entries)
                        if (s.value.value > 0)
                          TextFormField(
                            key: ValueKey((row.id, item, s.key)),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: InputDecoration(
                              labelText: s.key == ''
                                  ? 'Unallocated income'.tr
                                  : book.slots[s.key]!.name.branchLabel,
                              helperMaxLines: 3,
                              helperText:
                                  '${book.slots[s.key]?.saving == true ? 'Reserved savings'.tr : ''} ${fmt(s.value)} → ${fmt(s.value - (donors[s.key] ?? Money.zero))}',
                            ),
                            onChanged: (t) => refresh(() {
                              final n = Money.parse(Language.input(t.trim()));
                              donors[s.key] = t.trim().isEmpty
                                  ? Money.zero
                                  : n is Success<Money>
                                  ? n.value
                                  : const Money.piastres(-1);
                            }),
                          ),
                      if (!valid && !advisory)
                        Text(
                          'Cover the exact gap or go back to edit. Nothing deducted.'
                              .tr,
                        ),
                    ],
                  ],
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Cancel'.tr),
              ),
              if (advisory &&
                  (row == null ||
                      (gap.value > 0 && (part == null || !available.isZero))))
                TextButton(
                  onPressed: () => Navigator.pop<Allocation>(context, (
                    revision: row == null ? null : book.revision,
                    increase: increase,
                    branch: row?.id,
                    item: item,
                    donors: <String, Money>{},
                  )),
                  child: Text(
                    (row == null
                            ? 'Record without branch'
                            : 'Record without reallocating')
                        .tr,
                  ),
                ),
              if (!valid && gap.value > 0 && defer != null)
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await defer(row?.id);
                  },
                  child: Text('Save unpaid draft'.tr),
                ),
              FilledButton(
                onPressed: valid
                    ? () => Navigator.pop<Allocation>(context, (
                        revision: book.revision,
                        increase: increase,
                        branch: row.id,
                        item: item,
                        donors: {
                          for (final d in donors.entries)
                            if (d.value.value > 0) d.key: d.value,
                        },
                      ))
                    : null,
                child: Text('Confirm'.tr),
              ),
            ],
          );
        },
      ),
    );
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cannot verify this period.'.tr)));
    }
    return null;
  }
}
