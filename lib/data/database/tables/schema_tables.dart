import 'package:drift/drift.dart';
import 'package:rasid/data/database/converters/utc_milliseconds.dart';

@DataClassName('ContainerRecord')
class Containers extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();
  TextColumn get type => text()();
  TextColumn get description => text().nullable()();
  TextColumn get currency => text().withDefault(const Constant('EGP'))();
  IntColumn get allowNegative => integer().withDefault(const Constant(0))();
  IntColumn get includeInTotal => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get cachedBalance => integer().withDefault(const Constant(0))();
  IntColumn get isArchived => integer().withDefault(const Constant(0))();
  IntColumn get archivedAt =>
      integer().map(const UtcMilliseconds()).nullable()();
  IntColumn get lastReconciledAt =>
      integer().map(const UtcMilliseconds()).nullable()();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('EntryRecord')
class Entries extends Table {
  TextColumn get coverage => text().withDefault(const Constant('{}'))();
  IntColumn get itemExtra => integer().withDefault(const Constant(0))();
  TextColumn get installment => text().nullable()();
  TextColumn get id => text()();
  TextColumn get containerId => text().references(Containers, #id)();
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  TextColumn get title => text()();
  TextColumn get categoryId => text().references(Categories, #id).nullable()();
  TextColumn get branchId => text().references(Branches, #id).nullable()();
  TextColumn get planIncomeId =>
      text().references(PlanIncomes, #id).nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get occurredAt => integer().map(const UtcMilliseconds())();
  TextColumn get transferGroupId => text().nullable()();
  TextColumn get reconciliationId =>
      text().references(Reconciliations, #id).nullable()();
  TextColumn get attachmentPath => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  IntColumn get deletedAt =>
      integer().map(const UtcMilliseconds()).nullable()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('ReconciliationRecord')
class Reconciliations extends Table {
  TextColumn get id => text()();
  TextColumn get containerId => text().references(Containers, #id)();
  IntColumn get expectedBalance => integer()();
  IntColumn get actualBalance => integer()();
  IntColumn get difference => integer()();
  TextColumn get reason => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CategoryRecord')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();
  TextColumn get direction => text().withDefault(const Constant('both'))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get isArchived => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('BranchRecord')
class Branches extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();
  TextColumn get kind => text()();
  TextColumn get limitMode => text()();
  IntColumn get limitValue => integer().nullable()();
  TextColumn get linkedContainerId =>
      text().references(Containers, #id).nullable()();
  TextColumn get monthEndRule => text().withDefault(const Constant('reset'))();
  IntColumn get alertAtBp => integer().withDefault(const Constant(8000))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get isArchived => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('MonthlyPlanRecord')
class MonthlyPlans extends Table {
  TextColumn get closingReport => text().nullable()();
  IntColumn get rulesVersion => integer().withDefault(const Constant(1))();
  TextColumn get id => text()();
  TextColumn get periodStart => text()();
  TextColumn get periodEnd => text()();
  IntColumn get totalIncome => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('draft'))();
  IntColumn get closedAt => integer().map(const UtcMilliseconds()).nullable()();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlanBranchLimitRecord')
class PlanBranchLimits extends Table {
  TextColumn get schedule => text().withDefault(const Constant('[]'))();
  TextColumn get carrySpec => text().nullable()();
  IntColumn get sumItems => integer().withDefault(const Constant(0))();
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant('wallet'))();
  TextColumn get color => text().withDefault(const Constant('#6B3FE7'))();
  TextColumn get kind => text().withDefault(const Constant('spend'))();
  TextColumn get linkedContainerId =>
      text().references(Containers, #id).nullable()();
  TextColumn get monthEndRule => text().withDefault(const Constant('reset'))();
  IntColumn get alertAtBp => integer().withDefault(const Constant(8000))();
  TextColumn get id => text()();
  TextColumn get planId => text().references(MonthlyPlans, #id)();
  TextColumn get branchId => text().references(Branches, #id)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  TextColumn get limitMode => text()();
  IntColumn get limitValue => integer().nullable()();
  IntColumn get computedLimit => integer().withDefault(const Constant(0))();
  IntColumn get carriedIn => integer().withDefault(const Constant(0))();
  IntColumn get effectiveLimit => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('PlanIncomeRecord')
class PlanIncomes extends Table {
  TextColumn get id => text()();
  TextColumn get planId => text().references(MonthlyPlans, #id)();
  TextColumn get entryId => text().references(Entries, #id)();
  IntColumn get amount => integer()();
  TextColumn get distribution =>
      text().withDefault(const Constant('by_plan'))();
  TextColumn get targetBranchId =>
      text().references(Branches, #id).nullable()();
  IntColumn get createdAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('CategoryBranchMapRecord')
class CategoryBranchMap extends Table {
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get branchId => text().references(Branches, #id)();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {categoryId};
}

@DataClassName('SettingsRecord')
class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get defaultCurrency => text().withDefault(const Constant('EGP'))();
  IntColumn get monthStartDay => integer().withDefault(const Constant(1))();
  IntColumn get rebalanceReminderDays =>
      integer().withDefault(const Constant(14))();
  IntColumn get hideBalances => integer().withDefault(const Constant(0))();
  IntColumn get lockEnabled => integer().withDefault(const Constant(0))();
  TextColumn get themeMode => text().withDefault(const Constant('dark'))();
  IntColumn get updatedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('NotificationEventRecord')
class NotificationEvents extends Table {
  TextColumn get id => text()();
  TextColumn get eventType => text()();
  TextColumn get branchId => text().references(Branches, #id).nullable()();
  TextColumn get planId => text().references(MonthlyPlans, #id).nullable()();
  TextColumn get containerId => text().references(Containers, #id).nullable()();
  IntColumn get firedAt => integer().map(const UtcMilliseconds())();
  @override
  Set<Column<Object>> get primaryKey => {id};
}
