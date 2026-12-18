part of 'plan_repository.dart';

extension CarryForward on PlanRepository {
  Future<void> attachCarry(
    MonthlyPlanRecord plan,
    String target,
    Carry spec,
  ) async {
    final rows = await limits(plan.id).first;
    final row = rows.where((l) => l.branchId == target).firstOrNull;
    require(
      plan.status == 'draft' &&
          row != null &&
          row.carriedIn == 0 &&
          row.carrySpec == null,
      const ConflictFailure(),
    );
    require(plan.rulesVersion >= 2 || spec.dues.isEmpty);
    require(spec.dues.isEmpty || row!.kind != 'save');
    final cash = spec.mode == CarryMode.funded ? spec.remaining : Money.zero;
    await (db.update(
      db.planBranchLimits,
    )..where((l) => l.id.equals(row!.id))).write(
      PlanBranchLimitsCompanion(
        carrySpec: Value(spec.encode()),
        carriedIn: Value(cash.value),
        updatedAt: Value(now),
      ),
    );
  }

  Future<List<Carry>> pendingCarry(MonthlyPlanRecord plan) async {
    final d = DateTime.parse(plan.periodStart);
    final old =
        await (db.select(db.monthlyPlans)..where(
              (p) => p.periodEnd.equals(
                planDate(DateTime(d.year, d.month, d.day - 1)),
              ),
            ))
            .getSingleOrNull();
    if (old?.closingReport == null) return [];
    final report = jsonDecode(old!.closingReport!) as Map<String, Object?>;
    final decisions = report['decisions']! as Map<String, Object?>;
    final applied = (await limits(
      plan.id,
    ).first).map((l) => l.carrySpec).toSet();
    return [
      for (final d in decisions.values.cast<Map<String, Object?>>())
        if (!applied.contains(d['spec'])) Carry.decode(d['spec']! as String)!,
    ];
  }

  Future<Result<void>> applyPending(String id, Carry spec, String target) =>
      write(() async {
        final plan = await _editable(id);
        require(
          (await pendingCarry(plan)).any((c) => c.encode() == spec.encode()),
        );
        await attachCarry(plan, target, spec);
        await recalculateCarry(id, draft: plan.totalIncome == 0);
      });
}
