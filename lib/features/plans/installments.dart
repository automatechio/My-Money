part of 'plan_screens.dart';

class _Installments extends ConsumerWidget {
  const _Installments(this.plan, this.row, this.slot);
  final MonthlyPlanRecord plan;
  final PlanBranchLimitRecord row;
  final BudgetSlot? slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = Installment.decode(row.schedule);
    final overdue =
        slot?.items.where((i) => i.id.startsWith('due:')).toList() ??
        <Installment>[];
    final start = DateTime.parse(plan.periodStart),
        end = DateTime.parse(plan.periodEnd);
    final today = DateUtils.dateOnly(ref.watch(_today));
    final editable = plan.status != 'closed';
    final sum = row.sumItems == 1;
    Future<void> save(List<Installment> next, bool auto) async {
      if (plan.rulesVersion == 1 &&
          !await _confirm(
            context,
            'Enable scheduled items for this month? This switches the entire month to advisory targets and measures savings from unspent funds instead of transfers. Transactions stay unchanged.'
                .tr,
          )) {
        return;
      }
      if (!context.mounted) return;
      final result = await ref.read(_repo).saveSchedule(row, next, auto);
      if (context.mounted && result is FailureResult<void>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Check funding and recorded payments.'.tr)),
        );
      }
    }

    Future<void> edit(Installment? old) async {
      final id = old?.id ?? ref.read(appDatabaseProvider).ids.next();
      final result = await showDialog<Installment>(
        context: context,
        builder: (_) => _ItemDialog(old, id, start, end),
      );
      if (result != null) {
        await save([
          for (final i in items)
            if (i != old) i,
          result,
        ], sum);
      }
    }

    Widget tile(Installment i) {
      final due = i.due(start, end);
      final paid = slot?.paid[i.id] ?? Money.zero;
      final target = slot?.target(i) ?? i.amount;
      final left = target - paid;
      final status = i.skip
          ? 'Skipped this period'
          : due == null
          ? 'Outside this period'
          : left.isZero
          ? 'Paid in full'
          : !paid.isZero
          ? 'Partially paid'
          : due.isBefore(today)
          ? 'Overdue'
          : due == today
          ? 'Due today'
          : 'Upcoming';
      final canEdit = editable && !i.id.startsWith('due:');
      final colors = Theme.of(context).colorScheme;
      return Card.outlined(
        child: InkWell(
          onTap: canEdit ? () => edit(i) : null,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        i.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (canEdit)
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit scheduled item'.tr,
                        onPressed: () => edit(i),
                      ),
                    if (canEdit && paid.isZero)
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Remove item'.tr,
                        onPressed: () async {
                          if (await _confirm(context, 'Remove item'.tr)) {
                            await save([...items]..remove(i), sum);
                          }
                        },
                      ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      status.tr,
                      style: TextStyle(
                        color: status == 'Overdue'
                            ? colors.error
                            : colors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (due != null) Text(dateKey(due).dateLabel),
                  ],
                ),
                _line('Item target'.tr, target),
                if (!paid.isZero) _line(S.remaining.tr, left),
              ],
            ),
          ),
        ),
      );
    }

    return ExpansionTile(
      key: PageStorageKey(row.id),
      tilePadding: EdgeInsets.zero,
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      initiallyExpanded: row.kind == 'bills',
      title: Text('Scheduled items'.tr),
      subtitle: items.isEmpty
          ? null
          : _line(
              'Due this period'.tr,
              dueTotal(items, start, end) +
                  sumMoney(slot?.extra.values ?? <Money>[]),
            ),
      children: [
        if (items.isNotEmpty || sum)
          SwitchListTile(
            title: Text('Use sum as branch target'.tr),
            value: sum,
            onChanged: editable ? (v) => save(items, v) : null,
          ),
        for (final i in overdue) tile(i),
        for (final i in items) tile(i),
        if (editable)
          TextButton.icon(
            onPressed: () => edit(null),
            icon: const Icon(Icons.add),
            label: Text('Add scheduled item'.tr),
          ),
      ],
    );
  }
}

class _ItemDialog extends StatefulWidget {
  const _ItemDialog(this.old, this.id, this.start, this.end);
  final Installment? old;
  final String id;
  final DateTime start, end;
  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  late final name = TextEditingController(text: widget.old?.name);
  late final amount = TextEditingController(
    text: widget.old == null ? '' : fieldAmount(widget.old!.amount.value),
  );
  late final months = TextEditingController(
    text: (widget.old?.every ?? 1).toString(),
  );
  late DateTime anchor = widget.old?.anchor ?? widget.start;
  late DateTime? once = widget.old?.overrideDate;
  late bool reminder = widget.old?.remind ?? false,
      skip = widget.old?.skip ?? false;
  bool error = false;
  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    months.dispose();
    super.dispose();
  }

  Future<void> pick(bool single) async {
    final d = await showDatePicker(
      context: context,
      initialDate: single ? once ?? widget.start : anchor,
      firstDate: single ? widget.start : DateTime(1900),
      lastDate: single ? widget.end : DateTime(2200),
    );
    if (d != null && mounted) {
      setState(() {
        if (single) {
          once = d;
        } else {
          anchor = d;
        }
      });
    }
  }

  void save() {
    final n = parseField(amount.text);
    final interval = int.tryParse(Language.input(months.text));
    if (n == null ||
        n <= 0 ||
        name.text.trim().isEmpty ||
        interval == null ||
        interval < 0 ||
        interval > 120) {
      setState(() => error = true);
      return;
    }
    Navigator.pop(
      context,
      Installment(
        id: widget.id,
        name: name.text.trim(),
        amount: Money.piastres(n),
        anchor: anchor,
        every: interval,
        skip: skip,
        remind: reminder,
        overrideDate: once,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: Text('Scheduled items'.tr),
    content: Column(
      spacing: 14,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: name,
          maxLength: 50,
          decoration: InputDecoration(labelText: 'Item name'.tr),
        ),
        TextField(
          controller: amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Item target'.tr),
        ),
        TextField(
          controller: months,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: 'Repeat every N months'.tr,
            helperMaxLines: 3,
            helperText: '0 once · 1 monthly'.tr,
          ),
        ),
        ListTile(
          title: Text('First due date'.tr),
          subtitle: Text(dateKey(anchor).dateLabel),
          onTap: () => pick(false),
        ),
        ListTile(
          title: Text('Reschedule this period'.tr),
          subtitle: once == null ? null : Text(dateKey(once!).dateLabel),
          trailing: once == null
              ? null
              : IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => once = null),
                ),
          onTap: () => pick(true),
        ),
        SwitchListTile(
          title: Text('Skip this period'.tr),
          value: skip,
          onChanged: (v) => setState(() => skip = v),
        ),
        SwitchListTile(
          title: Text('Due reminder'.tr),
          subtitle: Text('Enable item reminders in settings.'.tr),
          value: reminder,
          onChanged: (v) => setState(() => reminder = v),
        ),
        if (error) Text('Check item details.'.tr),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(S.cancel.tr),
      ),
      FilledButton(onPressed: save, child: Text(S.confirm.tr)),
    ],
  );
}
