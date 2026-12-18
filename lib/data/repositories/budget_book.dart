part of 'plan_repository.dart';

extension PeriodBudget on PlanRepository {
  Future<Result<void>> saveSchedule(
    PlanBranchLimitRecord row,
    List<Installment> items,
    bool sum,
  ) => write(() async {
    final p = await _editable(row.planId);
    require(row.kind != 'save');
    if (p.rulesVersion == 1) {
      await (db.update(db.monthlyPlans)..where((m) => m.id.equals(p.id))).write(
        const MonthlyPlansCompanion(rulesVersion: Value(3)),
      );
    }
    final current = await (db.select(
      db.planBranchLimits,
    )..where((l) => l.id.equals(row.id))).getSingle();
    require(current == row, const ConflictFailure());
    final start = DateTime.parse(p.periodStart),
        end = DateTime.parse(p.periodEnd);
    final schedule = Installment.encode(items);
    Installment.decode(schedule);
    for (final i in items) {
      require(
        i.overrideDate == null ||
            (!i.overrideDate!.isBefore(start) && !i.overrideDate!.isAfter(end)),
      );
    }
    final total = dueTotal(items, start, end);
    await (db.update(
      db.planBranchLimits,
    )..where((l) => l.id.equals(row.id))).write(
      PlanBranchLimitsCompanion(
        schedule: Value(schedule),
        sumItems: Value(sum ? 1 : 0),
        limitMode: sum ? const Value('fixed') : const Value.absent(),
        limitValue: sum ? Value(total.value) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );
    await _calculate(p.id, allowDraftOverage: p.status == 'draft');
  });
  Future<MonthlyPlanRecord?> budgetAt(DateTime date) async {
    final day = planDate(date.toLocal());
    return (db.select(db.monthlyPlans)..where(
          (p) =>
              p.periodStart.isSmallerOrEqualValue(day) &
              p.periodEnd.isBiggerOrEqualValue(day) &
              p.status.equals('draft').not(),
        ))
        .getSingleOrNull();
  }

  Future<BudgetBook> book(MonthlyPlanRecord plan, {String? exclude}) async {
    final start = DateTime.parse(plan.periodStart),
        end = DateTime.parse(plan.periodEnd);
    final limits =
        await (db.select(db.planBranchLimits)
              ..where((l) => l.planId.equals(plan.id))
              ..orderBy([(l) => OrderingTerm.asc(l.id)]))
            .get();
    final slots = <String, BudgetSlot>{};
    final preview = plan.rulesVersion == 3
        ? previewPlan(
            limits,
            await (db.select(
              db.planIncomes,
            )..where((i) => i.planId.equals(plan.id))).get(),
            advisory: true,
          )
        : null;
    final pending =
        preview is Success<DistributionResult> && preview.value.pending;
    var free = Money.piastres(plan.totalIncome);
    for (final l in limits) {
      free -= Money.piastres(l.computedLimit);
      final items = Installment.decode(l.schedule)
          .where((i) => !i.skip && i.due(start, end) != null)
          .toList();
      if (l.sumItems == 1 &&
          (l.limitMode != 'fixed' ||
              l.limitValue != sumMoney(items.map((i) => i.amount)).value)) {
        throw const BudgetViolation();
      }
      slots[l.branchId] =
          BudgetSlot(l.branchId, l.name, Money.piastres(l.effectiveLimit), [
              ...?Carry.decode(l.carrySpec)
                  ?.arrears(Money.piastres(plan.totalIncome)),
              ...items,
            ])
            ..pending = pending && l.limitMode != 'fixed'
            ..saving = l.kind == 'save'
            ..carry = Money.piastres(l.carriedIn);
    }
    final result = BudgetBook(slots, free, advisory: plan.rulesVersion == 3);
    final expenses = await db
        .customSelect(
          '''SELECT e.* FROM entries e JOIN containers w ON e.container_id=w.id
 WHERE w.currency='EGP' AND e.deleted_at IS NULL AND e.kind IN ('purchase','fee')
 AND e.occurred_at>=? AND e.occurred_at<? AND e.id<>?''',
          variables: [
            ..._bounds(start, end),
            Variable.withString(exclude ?? ''),
          ],
        )
        .get();
    for (final e in expenses) {
      final id = e.readNullable<String>('branch_id');
      final amount = -Money.piastres(e.read<int>('amount'));
      if (id == null || !slots.containsKey(id)) {
        if (e.read<String>('coverage') != '{}' ||
            e.readNullable<String>('installment') != null) {
          throw const BudgetViolation();
        }
        result.unassigned -= amount;
        continue;
      }
      result.post(
        increase: Money.piastres(e.read<int>('item_extra')),
        target: id,
        amount: amount,
        donors: decodeCoverage(e.read<String>('coverage')),
        item: e.readNullable<String>('installment'),
      );
    }
    if (result.advisory) {
      // Savings cannot exceed the actual unspent monthly funds, even
      // when another category was overspent without explicit coverage.
      var left =
          result.unassigned + sumMoney(slots.values.map((s) => s.remaining));
      for (final slot in slots.values.where((s) => s.saving)) {
        final cap = left.compareTo(slot.remaining) < 0 ? left : slot.remaining;
        slot.savedCap = cap.isNegative ? Money.zero : cap;
        left -= slot.saved;
      }
    }
    return result;
  }

  Future<void> authorize({
    required String wallet,
    required DateTime date,
    required String? branch,
    required Money amount,
    required Map<String, Money> coverage,
    String? revision,
    Money increase = Money.zero,
    String? item,
    String? exclude,
  }) async {
    final plan = await budgetAt(date);
    final container = await ContainersDao(db).find(wallet);
    if (plan == null ||
        container?.currency != 'EGP' ||
        plan.rulesVersion == 1) {
      if (coverage.isNotEmpty ||
          item != null ||
          revision != null ||
          !increase.isZero) {
        throw const BudgetViolation();
      }
      return;
    }
    if (plan.rulesVersion == 3 &&
        plan.status == 'active' &&
        branch == null &&
        coverage.isEmpty &&
        item == null &&
        increase.isZero &&
        revision == null) {
      return;
    }
    if (plan.status == 'closed' || branch == null) {
      throw const BudgetViolation();
    }
    final b = await book(plan, exclude: exclude);
    if (revision != null && b.revision != revision) {
      throw const BudgetViolation();
    }
    b.approve(branch, amount, coverage, item, increase: increase);
  }

  Future<void> validatePeriod(MonthlyPlanRecord plan) async {
    if (plan.rulesVersion >= 2) {
      try {
        (await book(plan)).check();
      } on BudgetViolation {
        throw const PlanAbort(ValidationFailure());
      }
    }
  }
}
