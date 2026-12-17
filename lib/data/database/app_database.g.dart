// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContainersTable extends Containers
    with TableInfo<$ContainersTable, ContainerRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContainersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EGP'),
  );
  static const VerificationMeta _allowNegativeMeta = const VerificationMeta(
    'allowNegative',
  );
  @override
  late final GeneratedColumn<int> allowNegative = GeneratedColumn<int>(
    'allow_negative',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _includeInTotalMeta = const VerificationMeta(
    'includeInTotal',
  );
  @override
  late final GeneratedColumn<int> includeInTotal = GeneratedColumn<int>(
    'include_in_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _cachedBalanceMeta = const VerificationMeta(
    'cachedBalance',
  );
  @override
  late final GeneratedColumn<int> cachedBalance = GeneratedColumn<int>(
    'cached_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<int> isArchived = GeneratedColumn<int>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> archivedAt =
      GeneratedColumn<int>(
        'archived_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ContainersTable.$converterarchivedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastReconciledAt =
      GeneratedColumn<int>(
        'last_reconciled_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($ContainersTable.$converterlastReconciledAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ContainersTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ContainersTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    icon,
    color,
    type,
    description,
    currency,
    allowNegative,
    includeInTotal,
    sortOrder,
    cachedBalance,
    isArchived,
    archivedAt,
    lastReconciledAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'containers';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContainerRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('allow_negative')) {
      context.handle(
        _allowNegativeMeta,
        allowNegative.isAcceptableOrUnknown(
          data['allow_negative']!,
          _allowNegativeMeta,
        ),
      );
    }
    if (data.containsKey('include_in_total')) {
      context.handle(
        _includeInTotalMeta,
        includeInTotal.isAcceptableOrUnknown(
          data['include_in_total']!,
          _includeInTotalMeta,
        ),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('cached_balance')) {
      context.handle(
        _cachedBalanceMeta,
        cachedBalance.isAcceptableOrUnknown(
          data['cached_balance']!,
          _cachedBalanceMeta,
        ),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContainerRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContainerRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      allowNegative: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allow_negative'],
      )!,
      includeInTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}include_in_total'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      cachedBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cached_balance'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_archived'],
      )!,
      archivedAt: $ContainersTable.$converterarchivedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}archived_at'],
        ),
      ),
      lastReconciledAt: $ContainersTable.$converterlastReconciledAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_reconciled_at'],
        ),
      ),
      createdAt: $ContainersTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $ContainersTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $ContainersTable createAlias(String alias) {
    return $ContainersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterarchivedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime?, int?> $converterarchivedAtn =
      NullAwareTypeConverter.wrap($converterarchivedAt);
  static TypeConverter<DateTime, int> $converterlastReconciledAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime?, int?> $converterlastReconciledAtn =
      NullAwareTypeConverter.wrap($converterlastReconciledAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class ContainerRecord extends DataClass implements Insertable<ContainerRecord> {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String type;
  final String? description;
  final String currency;
  final int allowNegative;
  final int includeInTotal;
  final int sortOrder;
  final int cachedBalance;
  final int isArchived;
  final DateTime? archivedAt;
  final DateTime? lastReconciledAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ContainerRecord({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    this.description,
    required this.currency,
    required this.allowNegative,
    required this.includeInTotal,
    required this.sortOrder,
    required this.cachedBalance,
    required this.isArchived,
    this.archivedAt,
    this.lastReconciledAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<String>(color);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['currency'] = Variable<String>(currency);
    map['allow_negative'] = Variable<int>(allowNegative);
    map['include_in_total'] = Variable<int>(includeInTotal);
    map['sort_order'] = Variable<int>(sortOrder);
    map['cached_balance'] = Variable<int>(cachedBalance);
    map['is_archived'] = Variable<int>(isArchived);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(
        $ContainersTable.$converterarchivedAtn.toSql(archivedAt),
      );
    }
    if (!nullToAbsent || lastReconciledAt != null) {
      map['last_reconciled_at'] = Variable<int>(
        $ContainersTable.$converterlastReconciledAtn.toSql(lastReconciledAt),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $ContainersTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $ContainersTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  ContainersCompanion toCompanion(bool nullToAbsent) {
    return ContainersCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      type: Value(type),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      currency: Value(currency),
      allowNegative: Value(allowNegative),
      includeInTotal: Value(includeInTotal),
      sortOrder: Value(sortOrder),
      cachedBalance: Value(cachedBalance),
      isArchived: Value(isArchived),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      lastReconciledAt: lastReconciledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReconciledAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ContainerRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContainerRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String>(json['color']),
      type: serializer.fromJson<String>(json['type']),
      description: serializer.fromJson<String?>(json['description']),
      currency: serializer.fromJson<String>(json['currency']),
      allowNegative: serializer.fromJson<int>(json['allowNegative']),
      includeInTotal: serializer.fromJson<int>(json['includeInTotal']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      cachedBalance: serializer.fromJson<int>(json['cachedBalance']),
      isArchived: serializer.fromJson<int>(json['isArchived']),
      archivedAt: serializer.fromJson<DateTime?>(json['archivedAt']),
      lastReconciledAt: serializer.fromJson<DateTime?>(
        json['lastReconciledAt'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String>(color),
      'type': serializer.toJson<String>(type),
      'description': serializer.toJson<String?>(description),
      'currency': serializer.toJson<String>(currency),
      'allowNegative': serializer.toJson<int>(allowNegative),
      'includeInTotal': serializer.toJson<int>(includeInTotal),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'cachedBalance': serializer.toJson<int>(cachedBalance),
      'isArchived': serializer.toJson<int>(isArchived),
      'archivedAt': serializer.toJson<DateTime?>(archivedAt),
      'lastReconciledAt': serializer.toJson<DateTime?>(lastReconciledAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ContainerRecord copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? type,
    Value<String?> description = const Value.absent(),
    String? currency,
    int? allowNegative,
    int? includeInTotal,
    int? sortOrder,
    int? cachedBalance,
    int? isArchived,
    Value<DateTime?> archivedAt = const Value.absent(),
    Value<DateTime?> lastReconciledAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ContainerRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    type: type ?? this.type,
    description: description.present ? description.value : this.description,
    currency: currency ?? this.currency,
    allowNegative: allowNegative ?? this.allowNegative,
    includeInTotal: includeInTotal ?? this.includeInTotal,
    sortOrder: sortOrder ?? this.sortOrder,
    cachedBalance: cachedBalance ?? this.cachedBalance,
    isArchived: isArchived ?? this.isArchived,
    archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
    lastReconciledAt: lastReconciledAt.present
        ? lastReconciledAt.value
        : this.lastReconciledAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ContainerRecord copyWithCompanion(ContainersCompanion data) {
    return ContainerRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      type: data.type.present ? data.type.value : this.type,
      description: data.description.present
          ? data.description.value
          : this.description,
      currency: data.currency.present ? data.currency.value : this.currency,
      allowNegative: data.allowNegative.present
          ? data.allowNegative.value
          : this.allowNegative,
      includeInTotal: data.includeInTotal.present
          ? data.includeInTotal.value
          : this.includeInTotal,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      cachedBalance: data.cachedBalance.present
          ? data.cachedBalance.value
          : this.cachedBalance,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      archivedAt: data.archivedAt.present
          ? data.archivedAt.value
          : this.archivedAt,
      lastReconciledAt: data.lastReconciledAt.present
          ? data.lastReconciledAt.value
          : this.lastReconciledAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContainerRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('currency: $currency, ')
          ..write('allowNegative: $allowNegative, ')
          ..write('includeInTotal: $includeInTotal, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cachedBalance: $cachedBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('lastReconciledAt: $lastReconciledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    icon,
    color,
    type,
    description,
    currency,
    allowNegative,
    includeInTotal,
    sortOrder,
    cachedBalance,
    isArchived,
    archivedAt,
    lastReconciledAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContainerRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.type == this.type &&
          other.description == this.description &&
          other.currency == this.currency &&
          other.allowNegative == this.allowNegative &&
          other.includeInTotal == this.includeInTotal &&
          other.sortOrder == this.sortOrder &&
          other.cachedBalance == this.cachedBalance &&
          other.isArchived == this.isArchived &&
          other.archivedAt == this.archivedAt &&
          other.lastReconciledAt == this.lastReconciledAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ContainersCompanion extends UpdateCompanion<ContainerRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> color;
  final Value<String> type;
  final Value<String?> description;
  final Value<String> currency;
  final Value<int> allowNegative;
  final Value<int> includeInTotal;
  final Value<int> sortOrder;
  final Value<int> cachedBalance;
  final Value<int> isArchived;
  final Value<DateTime?> archivedAt;
  final Value<DateTime?> lastReconciledAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ContainersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.type = const Value.absent(),
    this.description = const Value.absent(),
    this.currency = const Value.absent(),
    this.allowNegative = const Value.absent(),
    this.includeInTotal = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.cachedBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.lastReconciledAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContainersCompanion.insert({
    required String id,
    required String name,
    required String icon,
    required String color,
    required String type,
    this.description = const Value.absent(),
    this.currency = const Value.absent(),
    this.allowNegative = const Value.absent(),
    this.includeInTotal = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.cachedBalance = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.lastReconciledAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       icon = Value(icon),
       color = Value(color),
       type = Value(type),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ContainerRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<String>? type,
    Expression<String>? description,
    Expression<String>? currency,
    Expression<int>? allowNegative,
    Expression<int>? includeInTotal,
    Expression<int>? sortOrder,
    Expression<int>? cachedBalance,
    Expression<int>? isArchived,
    Expression<int>? archivedAt,
    Expression<int>? lastReconciledAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (type != null) 'type': type,
      if (description != null) 'description': description,
      if (currency != null) 'currency': currency,
      if (allowNegative != null) 'allow_negative': allowNegative,
      if (includeInTotal != null) 'include_in_total': includeInTotal,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (cachedBalance != null) 'cached_balance': cachedBalance,
      if (isArchived != null) 'is_archived': isArchived,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (lastReconciledAt != null) 'last_reconciled_at': lastReconciledAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContainersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? color,
    Value<String>? type,
    Value<String?>? description,
    Value<String>? currency,
    Value<int>? allowNegative,
    Value<int>? includeInTotal,
    Value<int>? sortOrder,
    Value<int>? cachedBalance,
    Value<int>? isArchived,
    Value<DateTime?>? archivedAt,
    Value<DateTime?>? lastReconciledAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ContainersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      type: type ?? this.type,
      description: description ?? this.description,
      currency: currency ?? this.currency,
      allowNegative: allowNegative ?? this.allowNegative,
      includeInTotal: includeInTotal ?? this.includeInTotal,
      sortOrder: sortOrder ?? this.sortOrder,
      cachedBalance: cachedBalance ?? this.cachedBalance,
      isArchived: isArchived ?? this.isArchived,
      archivedAt: archivedAt ?? this.archivedAt,
      lastReconciledAt: lastReconciledAt ?? this.lastReconciledAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (allowNegative.present) {
      map['allow_negative'] = Variable<int>(allowNegative.value);
    }
    if (includeInTotal.present) {
      map['include_in_total'] = Variable<int>(includeInTotal.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (cachedBalance.present) {
      map['cached_balance'] = Variable<int>(cachedBalance.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<int>(isArchived.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(
        $ContainersTable.$converterarchivedAtn.toSql(archivedAt.value),
      );
    }
    if (lastReconciledAt.present) {
      map['last_reconciled_at'] = Variable<int>(
        $ContainersTable.$converterlastReconciledAtn.toSql(
          lastReconciledAt.value,
        ),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ContainersTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $ContainersTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContainersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('type: $type, ')
          ..write('description: $description, ')
          ..write('currency: $currency, ')
          ..write('allowNegative: $allowNegative, ')
          ..write('includeInTotal: $includeInTotal, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('cachedBalance: $cachedBalance, ')
          ..write('isArchived: $isArchived, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('lastReconciledAt: $lastReconciledAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, CategoryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('both'),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<int> isArchived = GeneratedColumn<int>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoriesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    icon,
    color,
    direction,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: $CategoriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $CategoriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class CategoryRecord extends DataClass implements Insertable<CategoryRecord> {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String direction;
  final int sortOrder;
  final int isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CategoryRecord({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.direction,
    required this.sortOrder,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<String>(color);
    map['direction'] = Variable<String>(direction);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<int>(isArchived);
    {
      map['created_at'] = Variable<int>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $CategoriesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      direction: Value(direction),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CategoryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String>(json['color']),
      direction: serializer.fromJson<String>(json['direction']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<int>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String>(color),
      'direction': serializer.toJson<String>(direction),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<int>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CategoryRecord copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? direction,
    int? sortOrder,
    int? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CategoryRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    direction: direction ?? this.direction,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CategoryRecord copyWithCompanion(CategoriesCompanion data) {
    return CategoryRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      direction: data.direction.present ? data.direction.value : this.direction,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('direction: $direction, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    icon,
    color,
    direction,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.direction == this.direction &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CategoriesCompanion extends UpdateCompanion<CategoryRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> color;
  final Value<String> direction;
  final Value<int> sortOrder;
  final Value<int> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.direction = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoriesCompanion.insert({
    required String id,
    required String name,
    required String icon,
    required String color,
    this.direction = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       icon = Value(icon),
       color = Value(color),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CategoryRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<String>? direction,
    Expression<int>? sortOrder,
    Expression<int>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (direction != null) 'direction': direction,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? color,
    Value<String>? direction,
    Value<int>? sortOrder,
    Value<int>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      direction: direction ?? this.direction,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<int>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $CategoriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $CategoriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('direction: $direction, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BranchesTable extends Branches
    with TableInfo<$BranchesTable, BranchRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BranchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitModeMeta = const VerificationMeta(
    'limitMode',
  );
  @override
  late final GeneratedColumn<String> limitMode = GeneratedColumn<String>(
    'limit_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitValueMeta = const VerificationMeta(
    'limitValue',
  );
  @override
  late final GeneratedColumn<int> limitValue = GeneratedColumn<int>(
    'limit_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _linkedContainerIdMeta = const VerificationMeta(
    'linkedContainerId',
  );
  @override
  late final GeneratedColumn<String> linkedContainerId =
      GeneratedColumn<String>(
        'linked_container_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES containers (id)',
        ),
      );
  static const VerificationMeta _monthEndRuleMeta = const VerificationMeta(
    'monthEndRule',
  );
  @override
  late final GeneratedColumn<String> monthEndRule = GeneratedColumn<String>(
    'month_end_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reset'),
  );
  static const VerificationMeta _alertAtBpMeta = const VerificationMeta(
    'alertAtBp',
  );
  @override
  late final GeneratedColumn<int> alertAtBp = GeneratedColumn<int>(
    'alert_at_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8000),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<int> isArchived = GeneratedColumn<int>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BranchesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BranchesTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    icon,
    color,
    kind,
    limitMode,
    limitValue,
    linkedContainerId,
    monthEndRule,
    alertAtBp,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'branches';
  @override
  VerificationContext validateIntegrity(
    Insertable<BranchRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('limit_mode')) {
      context.handle(
        _limitModeMeta,
        limitMode.isAcceptableOrUnknown(data['limit_mode']!, _limitModeMeta),
      );
    } else if (isInserting) {
      context.missing(_limitModeMeta);
    }
    if (data.containsKey('limit_value')) {
      context.handle(
        _limitValueMeta,
        limitValue.isAcceptableOrUnknown(data['limit_value']!, _limitValueMeta),
      );
    }
    if (data.containsKey('linked_container_id')) {
      context.handle(
        _linkedContainerIdMeta,
        linkedContainerId.isAcceptableOrUnknown(
          data['linked_container_id']!,
          _linkedContainerIdMeta,
        ),
      );
    }
    if (data.containsKey('month_end_rule')) {
      context.handle(
        _monthEndRuleMeta,
        monthEndRule.isAcceptableOrUnknown(
          data['month_end_rule']!,
          _monthEndRuleMeta,
        ),
      );
    }
    if (data.containsKey('alert_at_bp')) {
      context.handle(
        _alertAtBpMeta,
        alertAtBp.isAcceptableOrUnknown(data['alert_at_bp']!, _alertAtBpMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BranchRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BranchRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      limitMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}limit_mode'],
      )!,
      limitValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_value'],
      ),
      linkedContainerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_container_id'],
      ),
      monthEndRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_end_rule'],
      )!,
      alertAtBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alert_at_bp'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: $BranchesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $BranchesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $BranchesTable createAlias(String alias) {
    return $BranchesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class BranchRecord extends DataClass implements Insertable<BranchRecord> {
  final String id;
  final String name;
  final String icon;
  final String color;
  final String kind;
  final String limitMode;
  final int? limitValue;
  final String? linkedContainerId;
  final String monthEndRule;
  final int alertAtBp;
  final int sortOrder;
  final int isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BranchRecord({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.kind,
    required this.limitMode,
    this.limitValue,
    this.linkedContainerId,
    required this.monthEndRule,
    required this.alertAtBp,
    required this.sortOrder,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<String>(color);
    map['kind'] = Variable<String>(kind);
    map['limit_mode'] = Variable<String>(limitMode);
    if (!nullToAbsent || limitValue != null) {
      map['limit_value'] = Variable<int>(limitValue);
    }
    if (!nullToAbsent || linkedContainerId != null) {
      map['linked_container_id'] = Variable<String>(linkedContainerId);
    }
    map['month_end_rule'] = Variable<String>(monthEndRule);
    map['alert_at_bp'] = Variable<int>(alertAtBp);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<int>(isArchived);
    {
      map['created_at'] = Variable<int>(
        $BranchesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $BranchesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  BranchesCompanion toCompanion(bool nullToAbsent) {
    return BranchesCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      kind: Value(kind),
      limitMode: Value(limitMode),
      limitValue: limitValue == null && nullToAbsent
          ? const Value.absent()
          : Value(limitValue),
      linkedContainerId: linkedContainerId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedContainerId),
      monthEndRule: Value(monthEndRule),
      alertAtBp: Value(alertAtBp),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BranchRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BranchRecord(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String>(json['color']),
      kind: serializer.fromJson<String>(json['kind']),
      limitMode: serializer.fromJson<String>(json['limitMode']),
      limitValue: serializer.fromJson<int?>(json['limitValue']),
      linkedContainerId: serializer.fromJson<String?>(
        json['linkedContainerId'],
      ),
      monthEndRule: serializer.fromJson<String>(json['monthEndRule']),
      alertAtBp: serializer.fromJson<int>(json['alertAtBp']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<int>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String>(color),
      'kind': serializer.toJson<String>(kind),
      'limitMode': serializer.toJson<String>(limitMode),
      'limitValue': serializer.toJson<int?>(limitValue),
      'linkedContainerId': serializer.toJson<String?>(linkedContainerId),
      'monthEndRule': serializer.toJson<String>(monthEndRule),
      'alertAtBp': serializer.toJson<int>(alertAtBp),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<int>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BranchRecord copyWith({
    String? id,
    String? name,
    String? icon,
    String? color,
    String? kind,
    String? limitMode,
    Value<int?> limitValue = const Value.absent(),
    Value<String?> linkedContainerId = const Value.absent(),
    String? monthEndRule,
    int? alertAtBp,
    int? sortOrder,
    int? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BranchRecord(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    kind: kind ?? this.kind,
    limitMode: limitMode ?? this.limitMode,
    limitValue: limitValue.present ? limitValue.value : this.limitValue,
    linkedContainerId: linkedContainerId.present
        ? linkedContainerId.value
        : this.linkedContainerId,
    monthEndRule: monthEndRule ?? this.monthEndRule,
    alertAtBp: alertAtBp ?? this.alertAtBp,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BranchRecord copyWithCompanion(BranchesCompanion data) {
    return BranchRecord(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      kind: data.kind.present ? data.kind.value : this.kind,
      limitMode: data.limitMode.present ? data.limitMode.value : this.limitMode,
      limitValue: data.limitValue.present
          ? data.limitValue.value
          : this.limitValue,
      linkedContainerId: data.linkedContainerId.present
          ? data.linkedContainerId.value
          : this.linkedContainerId,
      monthEndRule: data.monthEndRule.present
          ? data.monthEndRule.value
          : this.monthEndRule,
      alertAtBp: data.alertAtBp.present ? data.alertAtBp.value : this.alertAtBp,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BranchRecord(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('kind: $kind, ')
          ..write('limitMode: $limitMode, ')
          ..write('limitValue: $limitValue, ')
          ..write('linkedContainerId: $linkedContainerId, ')
          ..write('monthEndRule: $monthEndRule, ')
          ..write('alertAtBp: $alertAtBp, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    icon,
    color,
    kind,
    limitMode,
    limitValue,
    linkedContainerId,
    monthEndRule,
    alertAtBp,
    sortOrder,
    isArchived,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BranchRecord &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.kind == this.kind &&
          other.limitMode == this.limitMode &&
          other.limitValue == this.limitValue &&
          other.linkedContainerId == this.linkedContainerId &&
          other.monthEndRule == this.monthEndRule &&
          other.alertAtBp == this.alertAtBp &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BranchesCompanion extends UpdateCompanion<BranchRecord> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> color;
  final Value<String> kind;
  final Value<String> limitMode;
  final Value<int?> limitValue;
  final Value<String?> linkedContainerId;
  final Value<String> monthEndRule;
  final Value<int> alertAtBp;
  final Value<int> sortOrder;
  final Value<int> isArchived;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BranchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.kind = const Value.absent(),
    this.limitMode = const Value.absent(),
    this.limitValue = const Value.absent(),
    this.linkedContainerId = const Value.absent(),
    this.monthEndRule = const Value.absent(),
    this.alertAtBp = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BranchesCompanion.insert({
    required String id,
    required String name,
    required String icon,
    required String color,
    required String kind,
    required String limitMode,
    this.limitValue = const Value.absent(),
    this.linkedContainerId = const Value.absent(),
    this.monthEndRule = const Value.absent(),
    this.alertAtBp = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       icon = Value(icon),
       color = Value(color),
       kind = Value(kind),
       limitMode = Value(limitMode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BranchRecord> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<String>? kind,
    Expression<String>? limitMode,
    Expression<int>? limitValue,
    Expression<String>? linkedContainerId,
    Expression<String>? monthEndRule,
    Expression<int>? alertAtBp,
    Expression<int>? sortOrder,
    Expression<int>? isArchived,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (kind != null) 'kind': kind,
      if (limitMode != null) 'limit_mode': limitMode,
      if (limitValue != null) 'limit_value': limitValue,
      if (linkedContainerId != null) 'linked_container_id': linkedContainerId,
      if (monthEndRule != null) 'month_end_rule': monthEndRule,
      if (alertAtBp != null) 'alert_at_bp': alertAtBp,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BranchesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? color,
    Value<String>? kind,
    Value<String>? limitMode,
    Value<int?>? limitValue,
    Value<String?>? linkedContainerId,
    Value<String>? monthEndRule,
    Value<int>? alertAtBp,
    Value<int>? sortOrder,
    Value<int>? isArchived,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BranchesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      kind: kind ?? this.kind,
      limitMode: limitMode ?? this.limitMode,
      limitValue: limitValue ?? this.limitValue,
      linkedContainerId: linkedContainerId ?? this.linkedContainerId,
      monthEndRule: monthEndRule ?? this.monthEndRule,
      alertAtBp: alertAtBp ?? this.alertAtBp,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (limitMode.present) {
      map['limit_mode'] = Variable<String>(limitMode.value);
    }
    if (limitValue.present) {
      map['limit_value'] = Variable<int>(limitValue.value);
    }
    if (linkedContainerId.present) {
      map['linked_container_id'] = Variable<String>(linkedContainerId.value);
    }
    if (monthEndRule.present) {
      map['month_end_rule'] = Variable<String>(monthEndRule.value);
    }
    if (alertAtBp.present) {
      map['alert_at_bp'] = Variable<int>(alertAtBp.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<int>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $BranchesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $BranchesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BranchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('kind: $kind, ')
          ..write('limitMode: $limitMode, ')
          ..write('limitValue: $limitValue, ')
          ..write('linkedContainerId: $linkedContainerId, ')
          ..write('monthEndRule: $monthEndRule, ')
          ..write('alertAtBp: $alertAtBp, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyPlansTable extends MonthlyPlans
    with TableInfo<$MonthlyPlansTable, MonthlyPlanRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _closingReportMeta = const VerificationMeta(
    'closingReport',
  );
  @override
  late final GeneratedColumn<String> closingReport = GeneratedColumn<String>(
    'closing_report',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rulesVersionMeta = const VerificationMeta(
    'rulesVersion',
  );
  @override
  late final GeneratedColumn<int> rulesVersion = GeneratedColumn<int>(
    'rules_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodStartMeta = const VerificationMeta(
    'periodStart',
  );
  @override
  late final GeneratedColumn<String> periodStart = GeneratedColumn<String>(
    'period_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodEndMeta = const VerificationMeta(
    'periodEnd',
  );
  @override
  late final GeneratedColumn<String> periodEnd = GeneratedColumn<String>(
    'period_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalIncomeMeta = const VerificationMeta(
    'totalIncome',
  );
  @override
  late final GeneratedColumn<int> totalIncome = GeneratedColumn<int>(
    'total_income',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('draft'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> closedAt =
      GeneratedColumn<int>(
        'closed_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($MonthlyPlansTable.$converterclosedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MonthlyPlansTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MonthlyPlansTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    closingReport,
    rulesVersion,
    id,
    periodStart,
    periodEnd,
    totalIncome,
    status,
    closedAt,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyPlanRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('closing_report')) {
      context.handle(
        _closingReportMeta,
        closingReport.isAcceptableOrUnknown(
          data['closing_report']!,
          _closingReportMeta,
        ),
      );
    }
    if (data.containsKey('rules_version')) {
      context.handle(
        _rulesVersionMeta,
        rulesVersion.isAcceptableOrUnknown(
          data['rules_version']!,
          _rulesVersionMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_start')) {
      context.handle(
        _periodStartMeta,
        periodStart.isAcceptableOrUnknown(
          data['period_start']!,
          _periodStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_periodStartMeta);
    }
    if (data.containsKey('period_end')) {
      context.handle(
        _periodEndMeta,
        periodEnd.isAcceptableOrUnknown(data['period_end']!, _periodEndMeta),
      );
    } else if (isInserting) {
      context.missing(_periodEndMeta);
    }
    if (data.containsKey('total_income')) {
      context.handle(
        _totalIncomeMeta,
        totalIncome.isAcceptableOrUnknown(
          data['total_income']!,
          _totalIncomeMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MonthlyPlanRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyPlanRecord(
      closingReport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closing_report'],
      ),
      rulesVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rules_version'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_start'],
      )!,
      periodEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}period_end'],
      )!,
      totalIncome: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_income'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      closedAt: $MonthlyPlansTable.$converterclosedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}closed_at'],
        ),
      ),
      createdAt: $MonthlyPlansTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $MonthlyPlansTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $MonthlyPlansTable createAlias(String alias) {
    return $MonthlyPlansTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterclosedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime?, int?> $converterclosedAtn =
      NullAwareTypeConverter.wrap($converterclosedAt);
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class MonthlyPlanRecord extends DataClass
    implements Insertable<MonthlyPlanRecord> {
  final String? closingReport;
  final int rulesVersion;
  final String id;
  final String periodStart;
  final String periodEnd;
  final int totalIncome;
  final String status;
  final DateTime? closedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  const MonthlyPlanRecord({
    this.closingReport,
    required this.rulesVersion,
    required this.id,
    required this.periodStart,
    required this.periodEnd,
    required this.totalIncome,
    required this.status,
    this.closedAt,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || closingReport != null) {
      map['closing_report'] = Variable<String>(closingReport);
    }
    map['rules_version'] = Variable<int>(rulesVersion);
    map['id'] = Variable<String>(id);
    map['period_start'] = Variable<String>(periodStart);
    map['period_end'] = Variable<String>(periodEnd);
    map['total_income'] = Variable<int>(totalIncome);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || closedAt != null) {
      map['closed_at'] = Variable<int>(
        $MonthlyPlansTable.$converterclosedAtn.toSql(closedAt),
      );
    }
    {
      map['created_at'] = Variable<int>(
        $MonthlyPlansTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $MonthlyPlansTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  MonthlyPlansCompanion toCompanion(bool nullToAbsent) {
    return MonthlyPlansCompanion(
      closingReport: closingReport == null && nullToAbsent
          ? const Value.absent()
          : Value(closingReport),
      rulesVersion: Value(rulesVersion),
      id: Value(id),
      periodStart: Value(periodStart),
      periodEnd: Value(periodEnd),
      totalIncome: Value(totalIncome),
      status: Value(status),
      closedAt: closedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(closedAt),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MonthlyPlanRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyPlanRecord(
      closingReport: serializer.fromJson<String?>(json['closingReport']),
      rulesVersion: serializer.fromJson<int>(json['rulesVersion']),
      id: serializer.fromJson<String>(json['id']),
      periodStart: serializer.fromJson<String>(json['periodStart']),
      periodEnd: serializer.fromJson<String>(json['periodEnd']),
      totalIncome: serializer.fromJson<int>(json['totalIncome']),
      status: serializer.fromJson<String>(json['status']),
      closedAt: serializer.fromJson<DateTime?>(json['closedAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'closingReport': serializer.toJson<String?>(closingReport),
      'rulesVersion': serializer.toJson<int>(rulesVersion),
      'id': serializer.toJson<String>(id),
      'periodStart': serializer.toJson<String>(periodStart),
      'periodEnd': serializer.toJson<String>(periodEnd),
      'totalIncome': serializer.toJson<int>(totalIncome),
      'status': serializer.toJson<String>(status),
      'closedAt': serializer.toJson<DateTime?>(closedAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MonthlyPlanRecord copyWith({
    Value<String?> closingReport = const Value.absent(),
    int? rulesVersion,
    String? id,
    String? periodStart,
    String? periodEnd,
    int? totalIncome,
    String? status,
    Value<DateTime?> closedAt = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MonthlyPlanRecord(
    closingReport: closingReport.present
        ? closingReport.value
        : this.closingReport,
    rulesVersion: rulesVersion ?? this.rulesVersion,
    id: id ?? this.id,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    totalIncome: totalIncome ?? this.totalIncome,
    status: status ?? this.status,
    closedAt: closedAt.present ? closedAt.value : this.closedAt,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MonthlyPlanRecord copyWithCompanion(MonthlyPlansCompanion data) {
    return MonthlyPlanRecord(
      closingReport: data.closingReport.present
          ? data.closingReport.value
          : this.closingReport,
      rulesVersion: data.rulesVersion.present
          ? data.rulesVersion.value
          : this.rulesVersion,
      id: data.id.present ? data.id.value : this.id,
      periodStart: data.periodStart.present
          ? data.periodStart.value
          : this.periodStart,
      periodEnd: data.periodEnd.present ? data.periodEnd.value : this.periodEnd,
      totalIncome: data.totalIncome.present
          ? data.totalIncome.value
          : this.totalIncome,
      status: data.status.present ? data.status.value : this.status,
      closedAt: data.closedAt.present ? data.closedAt.value : this.closedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlanRecord(')
          ..write('closingReport: $closingReport, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('id: $id, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('status: $status, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    closingReport,
    rulesVersion,
    id,
    periodStart,
    periodEnd,
    totalIncome,
    status,
    closedAt,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyPlanRecord &&
          other.closingReport == this.closingReport &&
          other.rulesVersion == this.rulesVersion &&
          other.id == this.id &&
          other.periodStart == this.periodStart &&
          other.periodEnd == this.periodEnd &&
          other.totalIncome == this.totalIncome &&
          other.status == this.status &&
          other.closedAt == this.closedAt &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class MonthlyPlansCompanion extends UpdateCompanion<MonthlyPlanRecord> {
  final Value<String?> closingReport;
  final Value<int> rulesVersion;
  final Value<String> id;
  final Value<String> periodStart;
  final Value<String> periodEnd;
  final Value<int> totalIncome;
  final Value<String> status;
  final Value<DateTime?> closedAt;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MonthlyPlansCompanion({
    this.closingReport = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    this.id = const Value.absent(),
    this.periodStart = const Value.absent(),
    this.periodEnd = const Value.absent(),
    this.totalIncome = const Value.absent(),
    this.status = const Value.absent(),
    this.closedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyPlansCompanion.insert({
    this.closingReport = const Value.absent(),
    this.rulesVersion = const Value.absent(),
    required String id,
    required String periodStart,
    required String periodEnd,
    this.totalIncome = const Value.absent(),
    this.status = const Value.absent(),
    this.closedAt = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       periodStart = Value(periodStart),
       periodEnd = Value(periodEnd),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<MonthlyPlanRecord> custom({
    Expression<String>? closingReport,
    Expression<int>? rulesVersion,
    Expression<String>? id,
    Expression<String>? periodStart,
    Expression<String>? periodEnd,
    Expression<int>? totalIncome,
    Expression<String>? status,
    Expression<int>? closedAt,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (closingReport != null) 'closing_report': closingReport,
      if (rulesVersion != null) 'rules_version': rulesVersion,
      if (id != null) 'id': id,
      if (periodStart != null) 'period_start': periodStart,
      if (periodEnd != null) 'period_end': periodEnd,
      if (totalIncome != null) 'total_income': totalIncome,
      if (status != null) 'status': status,
      if (closedAt != null) 'closed_at': closedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyPlansCompanion copyWith({
    Value<String?>? closingReport,
    Value<int>? rulesVersion,
    Value<String>? id,
    Value<String>? periodStart,
    Value<String>? periodEnd,
    Value<int>? totalIncome,
    Value<String>? status,
    Value<DateTime?>? closedAt,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MonthlyPlansCompanion(
      closingReport: closingReport ?? this.closingReport,
      rulesVersion: rulesVersion ?? this.rulesVersion,
      id: id ?? this.id,
      periodStart: periodStart ?? this.periodStart,
      periodEnd: periodEnd ?? this.periodEnd,
      totalIncome: totalIncome ?? this.totalIncome,
      status: status ?? this.status,
      closedAt: closedAt ?? this.closedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (closingReport.present) {
      map['closing_report'] = Variable<String>(closingReport.value);
    }
    if (rulesVersion.present) {
      map['rules_version'] = Variable<int>(rulesVersion.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodStart.present) {
      map['period_start'] = Variable<String>(periodStart.value);
    }
    if (periodEnd.present) {
      map['period_end'] = Variable<String>(periodEnd.value);
    }
    if (totalIncome.present) {
      map['total_income'] = Variable<int>(totalIncome.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (closedAt.present) {
      map['closed_at'] = Variable<int>(
        $MonthlyPlansTable.$converterclosedAtn.toSql(closedAt.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $MonthlyPlansTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $MonthlyPlansTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyPlansCompanion(')
          ..write('closingReport: $closingReport, ')
          ..write('rulesVersion: $rulesVersion, ')
          ..write('id: $id, ')
          ..write('periodStart: $periodStart, ')
          ..write('periodEnd: $periodEnd, ')
          ..write('totalIncome: $totalIncome, ')
          ..write('status: $status, ')
          ..write('closedAt: $closedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReconciliationsTable extends Reconciliations
    with TableInfo<$ReconciliationsTable, ReconciliationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReconciliationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _containerIdMeta = const VerificationMeta(
    'containerId',
  );
  @override
  late final GeneratedColumn<String> containerId = GeneratedColumn<String>(
    'container_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES containers (id)',
    ),
  );
  static const VerificationMeta _expectedBalanceMeta = const VerificationMeta(
    'expectedBalance',
  );
  @override
  late final GeneratedColumn<int> expectedBalance = GeneratedColumn<int>(
    'expected_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualBalanceMeta = const VerificationMeta(
    'actualBalance',
  );
  @override
  late final GeneratedColumn<int> actualBalance = GeneratedColumn<int>(
    'actual_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _differenceMeta = const VerificationMeta(
    'difference',
  );
  @override
  late final GeneratedColumn<int> difference = GeneratedColumn<int>(
    'difference',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReconciliationsTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    containerId,
    expectedBalance,
    actualBalance,
    difference,
    reason,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reconciliations';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReconciliationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('container_id')) {
      context.handle(
        _containerIdMeta,
        containerId.isAcceptableOrUnknown(
          data['container_id']!,
          _containerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containerIdMeta);
    }
    if (data.containsKey('expected_balance')) {
      context.handle(
        _expectedBalanceMeta,
        expectedBalance.isAcceptableOrUnknown(
          data['expected_balance']!,
          _expectedBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_expectedBalanceMeta);
    }
    if (data.containsKey('actual_balance')) {
      context.handle(
        _actualBalanceMeta,
        actualBalance.isAcceptableOrUnknown(
          data['actual_balance']!,
          _actualBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualBalanceMeta);
    }
    if (data.containsKey('difference')) {
      context.handle(
        _differenceMeta,
        difference.isAcceptableOrUnknown(data['difference']!, _differenceMeta),
      );
    } else if (isInserting) {
      context.missing(_differenceMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReconciliationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReconciliationRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      containerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_id'],
      )!,
      expectedBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_balance'],
      )!,
      actualBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_balance'],
      )!,
      difference: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}difference'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: $ReconciliationsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $ReconciliationsTable createAlias(String alias) {
    return $ReconciliationsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
}

class ReconciliationRecord extends DataClass
    implements Insertable<ReconciliationRecord> {
  final String id;
  final String containerId;
  final int expectedBalance;
  final int actualBalance;
  final int difference;
  final String reason;
  final String? note;
  final DateTime createdAt;
  const ReconciliationRecord({
    required this.id,
    required this.containerId,
    required this.expectedBalance,
    required this.actualBalance,
    required this.difference,
    required this.reason,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['container_id'] = Variable<String>(containerId);
    map['expected_balance'] = Variable<int>(expectedBalance);
    map['actual_balance'] = Variable<int>(actualBalance);
    map['difference'] = Variable<int>(difference);
    map['reason'] = Variable<String>(reason);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['created_at'] = Variable<int>(
        $ReconciliationsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  ReconciliationsCompanion toCompanion(bool nullToAbsent) {
    return ReconciliationsCompanion(
      id: Value(id),
      containerId: Value(containerId),
      expectedBalance: Value(expectedBalance),
      actualBalance: Value(actualBalance),
      difference: Value(difference),
      reason: Value(reason),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory ReconciliationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReconciliationRecord(
      id: serializer.fromJson<String>(json['id']),
      containerId: serializer.fromJson<String>(json['containerId']),
      expectedBalance: serializer.fromJson<int>(json['expectedBalance']),
      actualBalance: serializer.fromJson<int>(json['actualBalance']),
      difference: serializer.fromJson<int>(json['difference']),
      reason: serializer.fromJson<String>(json['reason']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'containerId': serializer.toJson<String>(containerId),
      'expectedBalance': serializer.toJson<int>(expectedBalance),
      'actualBalance': serializer.toJson<int>(actualBalance),
      'difference': serializer.toJson<int>(difference),
      'reason': serializer.toJson<String>(reason),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ReconciliationRecord copyWith({
    String? id,
    String? containerId,
    int? expectedBalance,
    int? actualBalance,
    int? difference,
    String? reason,
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => ReconciliationRecord(
    id: id ?? this.id,
    containerId: containerId ?? this.containerId,
    expectedBalance: expectedBalance ?? this.expectedBalance,
    actualBalance: actualBalance ?? this.actualBalance,
    difference: difference ?? this.difference,
    reason: reason ?? this.reason,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  ReconciliationRecord copyWithCompanion(ReconciliationsCompanion data) {
    return ReconciliationRecord(
      id: data.id.present ? data.id.value : this.id,
      containerId: data.containerId.present
          ? data.containerId.value
          : this.containerId,
      expectedBalance: data.expectedBalance.present
          ? data.expectedBalance.value
          : this.expectedBalance,
      actualBalance: data.actualBalance.present
          ? data.actualBalance.value
          : this.actualBalance,
      difference: data.difference.present
          ? data.difference.value
          : this.difference,
      reason: data.reason.present ? data.reason.value : this.reason,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationRecord(')
          ..write('id: $id, ')
          ..write('containerId: $containerId, ')
          ..write('expectedBalance: $expectedBalance, ')
          ..write('actualBalance: $actualBalance, ')
          ..write('difference: $difference, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    containerId,
    expectedBalance,
    actualBalance,
    difference,
    reason,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReconciliationRecord &&
          other.id == this.id &&
          other.containerId == this.containerId &&
          other.expectedBalance == this.expectedBalance &&
          other.actualBalance == this.actualBalance &&
          other.difference == this.difference &&
          other.reason == this.reason &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class ReconciliationsCompanion extends UpdateCompanion<ReconciliationRecord> {
  final Value<String> id;
  final Value<String> containerId;
  final Value<int> expectedBalance;
  final Value<int> actualBalance;
  final Value<int> difference;
  final Value<String> reason;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ReconciliationsCompanion({
    this.id = const Value.absent(),
    this.containerId = const Value.absent(),
    this.expectedBalance = const Value.absent(),
    this.actualBalance = const Value.absent(),
    this.difference = const Value.absent(),
    this.reason = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReconciliationsCompanion.insert({
    required String id,
    required String containerId,
    required int expectedBalance,
    required int actualBalance,
    required int difference,
    required String reason,
    this.note = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       containerId = Value(containerId),
       expectedBalance = Value(expectedBalance),
       actualBalance = Value(actualBalance),
       difference = Value(difference),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<ReconciliationRecord> custom({
    Expression<String>? id,
    Expression<String>? containerId,
    Expression<int>? expectedBalance,
    Expression<int>? actualBalance,
    Expression<int>? difference,
    Expression<String>? reason,
    Expression<String>? note,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (containerId != null) 'container_id': containerId,
      if (expectedBalance != null) 'expected_balance': expectedBalance,
      if (actualBalance != null) 'actual_balance': actualBalance,
      if (difference != null) 'difference': difference,
      if (reason != null) 'reason': reason,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReconciliationsCompanion copyWith({
    Value<String>? id,
    Value<String>? containerId,
    Value<int>? expectedBalance,
    Value<int>? actualBalance,
    Value<int>? difference,
    Value<String>? reason,
    Value<String?>? note,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ReconciliationsCompanion(
      id: id ?? this.id,
      containerId: containerId ?? this.containerId,
      expectedBalance: expectedBalance ?? this.expectedBalance,
      actualBalance: actualBalance ?? this.actualBalance,
      difference: difference ?? this.difference,
      reason: reason ?? this.reason,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (containerId.present) {
      map['container_id'] = Variable<String>(containerId.value);
    }
    if (expectedBalance.present) {
      map['expected_balance'] = Variable<int>(expectedBalance.value);
    }
    if (actualBalance.present) {
      map['actual_balance'] = Variable<int>(actualBalance.value);
    }
    if (difference.present) {
      map['difference'] = Variable<int>(difference.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $ReconciliationsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReconciliationsCompanion(')
          ..write('id: $id, ')
          ..write('containerId: $containerId, ')
          ..write('expectedBalance: $expectedBalance, ')
          ..write('actualBalance: $actualBalance, ')
          ..write('difference: $difference, ')
          ..write('reason: $reason, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanIncomesTable extends PlanIncomes
    with TableInfo<$PlanIncomesTable, PlanIncomeRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanIncomesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id)',
    ),
  );
  static const VerificationMeta _entryIdMeta = const VerificationMeta(
    'entryId',
  );
  @override
  late final GeneratedColumn<String> entryId = GeneratedColumn<String>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES entries (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distributionMeta = const VerificationMeta(
    'distribution',
  );
  @override
  late final GeneratedColumn<String> distribution = GeneratedColumn<String>(
    'distribution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('by_plan'),
  );
  static const VerificationMeta _targetBranchIdMeta = const VerificationMeta(
    'targetBranchId',
  );
  @override
  late final GeneratedColumn<String> targetBranchId = GeneratedColumn<String>(
    'target_branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES branches (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanIncomesTable.$convertercreatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    entryId,
    amount,
    distribution,
    targetBranchId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_incomes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanIncomeRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('entry_id')) {
      context.handle(
        _entryIdMeta,
        entryId.isAcceptableOrUnknown(data['entry_id']!, _entryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entryIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('distribution')) {
      context.handle(
        _distributionMeta,
        distribution.isAcceptableOrUnknown(
          data['distribution']!,
          _distributionMeta,
        ),
      );
    }
    if (data.containsKey('target_branch_id')) {
      context.handle(
        _targetBranchIdMeta,
        targetBranchId.isAcceptableOrUnknown(
          data['target_branch_id']!,
          _targetBranchIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanIncomeRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanIncomeRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entry_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      distribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}distribution'],
      )!,
      targetBranchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_branch_id'],
      ),
      createdAt: $PlanIncomesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
    );
  }

  @override
  $PlanIncomesTable createAlias(String alias) {
    return $PlanIncomesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
}

class PlanIncomeRecord extends DataClass
    implements Insertable<PlanIncomeRecord> {
  final String id;
  final String planId;
  final String entryId;
  final int amount;
  final String distribution;
  final String? targetBranchId;
  final DateTime createdAt;
  const PlanIncomeRecord({
    required this.id,
    required this.planId,
    required this.entryId,
    required this.amount,
    required this.distribution,
    this.targetBranchId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['entry_id'] = Variable<String>(entryId);
    map['amount'] = Variable<int>(amount);
    map['distribution'] = Variable<String>(distribution);
    if (!nullToAbsent || targetBranchId != null) {
      map['target_branch_id'] = Variable<String>(targetBranchId);
    }
    {
      map['created_at'] = Variable<int>(
        $PlanIncomesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    return map;
  }

  PlanIncomesCompanion toCompanion(bool nullToAbsent) {
    return PlanIncomesCompanion(
      id: Value(id),
      planId: Value(planId),
      entryId: Value(entryId),
      amount: Value(amount),
      distribution: Value(distribution),
      targetBranchId: targetBranchId == null && nullToAbsent
          ? const Value.absent()
          : Value(targetBranchId),
      createdAt: Value(createdAt),
    );
  }

  factory PlanIncomeRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanIncomeRecord(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      entryId: serializer.fromJson<String>(json['entryId']),
      amount: serializer.fromJson<int>(json['amount']),
      distribution: serializer.fromJson<String>(json['distribution']),
      targetBranchId: serializer.fromJson<String?>(json['targetBranchId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'entryId': serializer.toJson<String>(entryId),
      'amount': serializer.toJson<int>(amount),
      'distribution': serializer.toJson<String>(distribution),
      'targetBranchId': serializer.toJson<String?>(targetBranchId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PlanIncomeRecord copyWith({
    String? id,
    String? planId,
    String? entryId,
    int? amount,
    String? distribution,
    Value<String?> targetBranchId = const Value.absent(),
    DateTime? createdAt,
  }) => PlanIncomeRecord(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    entryId: entryId ?? this.entryId,
    amount: amount ?? this.amount,
    distribution: distribution ?? this.distribution,
    targetBranchId: targetBranchId.present
        ? targetBranchId.value
        : this.targetBranchId,
    createdAt: createdAt ?? this.createdAt,
  );
  PlanIncomeRecord copyWithCompanion(PlanIncomesCompanion data) {
    return PlanIncomeRecord(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      amount: data.amount.present ? data.amount.value : this.amount,
      distribution: data.distribution.present
          ? data.distribution.value
          : this.distribution,
      targetBranchId: data.targetBranchId.present
          ? data.targetBranchId.value
          : this.targetBranchId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanIncomeRecord(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('entryId: $entryId, ')
          ..write('amount: $amount, ')
          ..write('distribution: $distribution, ')
          ..write('targetBranchId: $targetBranchId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    entryId,
    amount,
    distribution,
    targetBranchId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanIncomeRecord &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.entryId == this.entryId &&
          other.amount == this.amount &&
          other.distribution == this.distribution &&
          other.targetBranchId == this.targetBranchId &&
          other.createdAt == this.createdAt);
}

class PlanIncomesCompanion extends UpdateCompanion<PlanIncomeRecord> {
  final Value<String> id;
  final Value<String> planId;
  final Value<String> entryId;
  final Value<int> amount;
  final Value<String> distribution;
  final Value<String?> targetBranchId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PlanIncomesCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.entryId = const Value.absent(),
    this.amount = const Value.absent(),
    this.distribution = const Value.absent(),
    this.targetBranchId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanIncomesCompanion.insert({
    required String id,
    required String planId,
    required String entryId,
    required int amount,
    this.distribution = const Value.absent(),
    this.targetBranchId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       entryId = Value(entryId),
       amount = Value(amount),
       createdAt = Value(createdAt);
  static Insertable<PlanIncomeRecord> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? entryId,
    Expression<int>? amount,
    Expression<String>? distribution,
    Expression<String>? targetBranchId,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (entryId != null) 'entry_id': entryId,
      if (amount != null) 'amount': amount,
      if (distribution != null) 'distribution': distribution,
      if (targetBranchId != null) 'target_branch_id': targetBranchId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanIncomesCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<String>? entryId,
    Value<int>? amount,
    Value<String>? distribution,
    Value<String?>? targetBranchId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PlanIncomesCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      entryId: entryId ?? this.entryId,
      amount: amount ?? this.amount,
      distribution: distribution ?? this.distribution,
      targetBranchId: targetBranchId ?? this.targetBranchId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (entryId.present) {
      map['entry_id'] = Variable<String>(entryId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (distribution.present) {
      map['distribution'] = Variable<String>(distribution.value);
    }
    if (targetBranchId.present) {
      map['target_branch_id'] = Variable<String>(targetBranchId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PlanIncomesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanIncomesCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('entryId: $entryId, ')
          ..write('amount: $amount, ')
          ..write('distribution: $distribution, ')
          ..write('targetBranchId: $targetBranchId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _coverageMeta = const VerificationMeta(
    'coverage',
  );
  @override
  late final GeneratedColumn<String> coverage = GeneratedColumn<String>(
    'coverage',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _itemExtraMeta = const VerificationMeta(
    'itemExtra',
  );
  @override
  late final GeneratedColumn<int> itemExtra = GeneratedColumn<int>(
    'item_extra',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _installmentMeta = const VerificationMeta(
    'installment',
  );
  @override
  late final GeneratedColumn<String> installment = GeneratedColumn<String>(
    'installment',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _containerIdMeta = const VerificationMeta(
    'containerId',
  );
  @override
  late final GeneratedColumn<String> containerId = GeneratedColumn<String>(
    'container_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES containers (id)',
    ),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES branches (id)',
    ),
  );
  static const VerificationMeta _planIncomeIdMeta = const VerificationMeta(
    'planIncomeId',
  );
  @override
  late final GeneratedColumn<String> planIncomeId = GeneratedColumn<String>(
    'plan_income_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES plan_incomes (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> occurredAt =
      GeneratedColumn<int>(
        'occurred_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTable.$converteroccurredAt);
  static const VerificationMeta _transferGroupIdMeta = const VerificationMeta(
    'transferGroupId',
  );
  @override
  late final GeneratedColumn<String> transferGroupId = GeneratedColumn<String>(
    'transfer_group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reconciliationIdMeta = const VerificationMeta(
    'reconciliationId',
  );
  @override
  late final GeneratedColumn<String> reconciliationId = GeneratedColumn<String>(
    'reconciliation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES reconciliations (id)',
    ),
  );
  static const VerificationMeta _attachmentPathMeta = const VerificationMeta(
    'attachmentPath',
  );
  @override
  late final GeneratedColumn<String> attachmentPath = GeneratedColumn<String>(
    'attachment_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($EntriesTable.$converterupdatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> deletedAt =
      GeneratedColumn<int>(
        'deleted_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($EntriesTable.$converterdeletedAtn);
  @override
  List<GeneratedColumn> get $columns => [
    coverage,
    itemExtra,
    installment,
    id,
    containerId,
    kind,
    amount,
    title,
    categoryId,
    branchId,
    planIncomeId,
    note,
    occurredAt,
    transferGroupId,
    reconciliationId,
    attachmentPath,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('coverage')) {
      context.handle(
        _coverageMeta,
        coverage.isAcceptableOrUnknown(data['coverage']!, _coverageMeta),
      );
    }
    if (data.containsKey('item_extra')) {
      context.handle(
        _itemExtraMeta,
        itemExtra.isAcceptableOrUnknown(data['item_extra']!, _itemExtraMeta),
      );
    }
    if (data.containsKey('installment')) {
      context.handle(
        _installmentMeta,
        installment.isAcceptableOrUnknown(
          data['installment']!,
          _installmentMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('container_id')) {
      context.handle(
        _containerIdMeta,
        containerId.isAcceptableOrUnknown(
          data['container_id']!,
          _containerIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_containerIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('plan_income_id')) {
      context.handle(
        _planIncomeIdMeta,
        planIncomeId.isAcceptableOrUnknown(
          data['plan_income_id']!,
          _planIncomeIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('transfer_group_id')) {
      context.handle(
        _transferGroupIdMeta,
        transferGroupId.isAcceptableOrUnknown(
          data['transfer_group_id']!,
          _transferGroupIdMeta,
        ),
      );
    }
    if (data.containsKey('reconciliation_id')) {
      context.handle(
        _reconciliationIdMeta,
        reconciliationId.isAcceptableOrUnknown(
          data['reconciliation_id']!,
          _reconciliationIdMeta,
        ),
      );
    }
    if (data.containsKey('attachment_path')) {
      context.handle(
        _attachmentPathMeta,
        attachmentPath.isAcceptableOrUnknown(
          data['attachment_path']!,
          _attachmentPathMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRecord(
      coverage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}coverage'],
      )!,
      itemExtra: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_extra'],
      )!,
      installment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installment'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      containerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      ),
      planIncomeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_income_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: $EntriesTable.$converteroccurredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}occurred_at'],
        )!,
      ),
      transferGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transfer_group_id'],
      ),
      reconciliationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reconciliation_id'],
      ),
      attachmentPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attachment_path'],
      ),
      createdAt: $EntriesTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $EntriesTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
      deletedAt: $EntriesTable.$converterdeletedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}deleted_at'],
        ),
      ),
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converteroccurredAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterdeletedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime?, int?> $converterdeletedAtn =
      NullAwareTypeConverter.wrap($converterdeletedAt);
}

class EntryRecord extends DataClass implements Insertable<EntryRecord> {
  final String coverage;
  final int itemExtra;
  final String? installment;
  final String id;
  final String containerId;
  final String kind;
  final int amount;
  final String title;
  final String? categoryId;
  final String? branchId;
  final String? planIncomeId;
  final String? note;
  final DateTime occurredAt;
  final String? transferGroupId;
  final String? reconciliationId;
  final String? attachmentPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const EntryRecord({
    required this.coverage,
    required this.itemExtra,
    this.installment,
    required this.id,
    required this.containerId,
    required this.kind,
    required this.amount,
    required this.title,
    this.categoryId,
    this.branchId,
    this.planIncomeId,
    this.note,
    required this.occurredAt,
    this.transferGroupId,
    this.reconciliationId,
    this.attachmentPath,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['coverage'] = Variable<String>(coverage);
    map['item_extra'] = Variable<int>(itemExtra);
    if (!nullToAbsent || installment != null) {
      map['installment'] = Variable<String>(installment);
    }
    map['id'] = Variable<String>(id);
    map['container_id'] = Variable<String>(containerId);
    map['kind'] = Variable<String>(kind);
    map['amount'] = Variable<int>(amount);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || branchId != null) {
      map['branch_id'] = Variable<String>(branchId);
    }
    if (!nullToAbsent || planIncomeId != null) {
      map['plan_income_id'] = Variable<String>(planIncomeId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['occurred_at'] = Variable<int>(
        $EntriesTable.$converteroccurredAt.toSql(occurredAt),
      );
    }
    if (!nullToAbsent || transferGroupId != null) {
      map['transfer_group_id'] = Variable<String>(transferGroupId);
    }
    if (!nullToAbsent || reconciliationId != null) {
      map['reconciliation_id'] = Variable<String>(reconciliationId);
    }
    if (!nullToAbsent || attachmentPath != null) {
      map['attachment_path'] = Variable<String>(attachmentPath);
    }
    {
      map['created_at'] = Variable<int>(
        $EntriesTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $EntriesTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(
        $EntriesTable.$converterdeletedAtn.toSql(deletedAt),
      );
    }
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      coverage: Value(coverage),
      itemExtra: Value(itemExtra),
      installment: installment == null && nullToAbsent
          ? const Value.absent()
          : Value(installment),
      id: Value(id),
      containerId: Value(containerId),
      kind: Value(kind),
      amount: Value(amount),
      title: Value(title),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      branchId: branchId == null && nullToAbsent
          ? const Value.absent()
          : Value(branchId),
      planIncomeId: planIncomeId == null && nullToAbsent
          ? const Value.absent()
          : Value(planIncomeId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      transferGroupId: transferGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(transferGroupId),
      reconciliationId: reconciliationId == null && nullToAbsent
          ? const Value.absent()
          : Value(reconciliationId),
      attachmentPath: attachmentPath == null && nullToAbsent
          ? const Value.absent()
          : Value(attachmentPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory EntryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRecord(
      coverage: serializer.fromJson<String>(json['coverage']),
      itemExtra: serializer.fromJson<int>(json['itemExtra']),
      installment: serializer.fromJson<String?>(json['installment']),
      id: serializer.fromJson<String>(json['id']),
      containerId: serializer.fromJson<String>(json['containerId']),
      kind: serializer.fromJson<String>(json['kind']),
      amount: serializer.fromJson<int>(json['amount']),
      title: serializer.fromJson<String>(json['title']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      branchId: serializer.fromJson<String?>(json['branchId']),
      planIncomeId: serializer.fromJson<String?>(json['planIncomeId']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      transferGroupId: serializer.fromJson<String?>(json['transferGroupId']),
      reconciliationId: serializer.fromJson<String?>(json['reconciliationId']),
      attachmentPath: serializer.fromJson<String?>(json['attachmentPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'coverage': serializer.toJson<String>(coverage),
      'itemExtra': serializer.toJson<int>(itemExtra),
      'installment': serializer.toJson<String?>(installment),
      'id': serializer.toJson<String>(id),
      'containerId': serializer.toJson<String>(containerId),
      'kind': serializer.toJson<String>(kind),
      'amount': serializer.toJson<int>(amount),
      'title': serializer.toJson<String>(title),
      'categoryId': serializer.toJson<String?>(categoryId),
      'branchId': serializer.toJson<String?>(branchId),
      'planIncomeId': serializer.toJson<String?>(planIncomeId),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'transferGroupId': serializer.toJson<String?>(transferGroupId),
      'reconciliationId': serializer.toJson<String?>(reconciliationId),
      'attachmentPath': serializer.toJson<String?>(attachmentPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  EntryRecord copyWith({
    String? coverage,
    int? itemExtra,
    Value<String?> installment = const Value.absent(),
    String? id,
    String? containerId,
    String? kind,
    int? amount,
    String? title,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> branchId = const Value.absent(),
    Value<String?> planIncomeId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    Value<String?> transferGroupId = const Value.absent(),
    Value<String?> reconciliationId = const Value.absent(),
    Value<String?> attachmentPath = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => EntryRecord(
    coverage: coverage ?? this.coverage,
    itemExtra: itemExtra ?? this.itemExtra,
    installment: installment.present ? installment.value : this.installment,
    id: id ?? this.id,
    containerId: containerId ?? this.containerId,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    title: title ?? this.title,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    branchId: branchId.present ? branchId.value : this.branchId,
    planIncomeId: planIncomeId.present ? planIncomeId.value : this.planIncomeId,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    transferGroupId: transferGroupId.present
        ? transferGroupId.value
        : this.transferGroupId,
    reconciliationId: reconciliationId.present
        ? reconciliationId.value
        : this.reconciliationId,
    attachmentPath: attachmentPath.present
        ? attachmentPath.value
        : this.attachmentPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  EntryRecord copyWithCompanion(EntriesCompanion data) {
    return EntryRecord(
      coverage: data.coverage.present ? data.coverage.value : this.coverage,
      itemExtra: data.itemExtra.present ? data.itemExtra.value : this.itemExtra,
      installment: data.installment.present
          ? data.installment.value
          : this.installment,
      id: data.id.present ? data.id.value : this.id,
      containerId: data.containerId.present
          ? data.containerId.value
          : this.containerId,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      title: data.title.present ? data.title.value : this.title,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      planIncomeId: data.planIncomeId.present
          ? data.planIncomeId.value
          : this.planIncomeId,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      transferGroupId: data.transferGroupId.present
          ? data.transferGroupId.value
          : this.transferGroupId,
      reconciliationId: data.reconciliationId.present
          ? data.reconciliationId.value
          : this.reconciliationId,
      attachmentPath: data.attachmentPath.present
          ? data.attachmentPath.value
          : this.attachmentPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRecord(')
          ..write('coverage: $coverage, ')
          ..write('itemExtra: $itemExtra, ')
          ..write('installment: $installment, ')
          ..write('id: $id, ')
          ..write('containerId: $containerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('title: $title, ')
          ..write('categoryId: $categoryId, ')
          ..write('branchId: $branchId, ')
          ..write('planIncomeId: $planIncomeId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('transferGroupId: $transferGroupId, ')
          ..write('reconciliationId: $reconciliationId, ')
          ..write('attachmentPath: $attachmentPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    coverage,
    itemExtra,
    installment,
    id,
    containerId,
    kind,
    amount,
    title,
    categoryId,
    branchId,
    planIncomeId,
    note,
    occurredAt,
    transferGroupId,
    reconciliationId,
    attachmentPath,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRecord &&
          other.coverage == this.coverage &&
          other.itemExtra == this.itemExtra &&
          other.installment == this.installment &&
          other.id == this.id &&
          other.containerId == this.containerId &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.title == this.title &&
          other.categoryId == this.categoryId &&
          other.branchId == this.branchId &&
          other.planIncomeId == this.planIncomeId &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.transferGroupId == this.transferGroupId &&
          other.reconciliationId == this.reconciliationId &&
          other.attachmentPath == this.attachmentPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class EntriesCompanion extends UpdateCompanion<EntryRecord> {
  final Value<String> coverage;
  final Value<int> itemExtra;
  final Value<String?> installment;
  final Value<String> id;
  final Value<String> containerId;
  final Value<String> kind;
  final Value<int> amount;
  final Value<String> title;
  final Value<String?> categoryId;
  final Value<String?> branchId;
  final Value<String?> planIncomeId;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<String?> transferGroupId;
  final Value<String?> reconciliationId;
  final Value<String?> attachmentPath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const EntriesCompanion({
    this.coverage = const Value.absent(),
    this.itemExtra = const Value.absent(),
    this.installment = const Value.absent(),
    this.id = const Value.absent(),
    this.containerId = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.title = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.planIncomeId = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.transferGroupId = const Value.absent(),
    this.reconciliationId = const Value.absent(),
    this.attachmentPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.coverage = const Value.absent(),
    this.itemExtra = const Value.absent(),
    this.installment = const Value.absent(),
    required String id,
    required String containerId,
    required String kind,
    required int amount,
    required String title,
    this.categoryId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.planIncomeId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime occurredAt,
    this.transferGroupId = const Value.absent(),
    this.reconciliationId = const Value.absent(),
    this.attachmentPath = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       containerId = Value(containerId),
       kind = Value(kind),
       amount = Value(amount),
       title = Value(title),
       occurredAt = Value(occurredAt),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EntryRecord> custom({
    Expression<String>? coverage,
    Expression<int>? itemExtra,
    Expression<String>? installment,
    Expression<String>? id,
    Expression<String>? containerId,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? title,
    Expression<String>? categoryId,
    Expression<String>? branchId,
    Expression<String>? planIncomeId,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<String>? transferGroupId,
    Expression<String>? reconciliationId,
    Expression<String>? attachmentPath,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (coverage != null) 'coverage': coverage,
      if (itemExtra != null) 'item_extra': itemExtra,
      if (installment != null) 'installment': installment,
      if (id != null) 'id': id,
      if (containerId != null) 'container_id': containerId,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (title != null) 'title': title,
      if (categoryId != null) 'category_id': categoryId,
      if (branchId != null) 'branch_id': branchId,
      if (planIncomeId != null) 'plan_income_id': planIncomeId,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (transferGroupId != null) 'transfer_group_id': transferGroupId,
      if (reconciliationId != null) 'reconciliation_id': reconciliationId,
      if (attachmentPath != null) 'attachment_path': attachmentPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntriesCompanion copyWith({
    Value<String>? coverage,
    Value<int>? itemExtra,
    Value<String?>? installment,
    Value<String>? id,
    Value<String>? containerId,
    Value<String>? kind,
    Value<int>? amount,
    Value<String>? title,
    Value<String?>? categoryId,
    Value<String?>? branchId,
    Value<String?>? planIncomeId,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<String?>? transferGroupId,
    Value<String?>? reconciliationId,
    Value<String?>? attachmentPath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return EntriesCompanion(
      coverage: coverage ?? this.coverage,
      itemExtra: itemExtra ?? this.itemExtra,
      installment: installment ?? this.installment,
      id: id ?? this.id,
      containerId: containerId ?? this.containerId,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      branchId: branchId ?? this.branchId,
      planIncomeId: planIncomeId ?? this.planIncomeId,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      transferGroupId: transferGroupId ?? this.transferGroupId,
      reconciliationId: reconciliationId ?? this.reconciliationId,
      attachmentPath: attachmentPath ?? this.attachmentPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (coverage.present) {
      map['coverage'] = Variable<String>(coverage.value);
    }
    if (itemExtra.present) {
      map['item_extra'] = Variable<int>(itemExtra.value);
    }
    if (installment.present) {
      map['installment'] = Variable<String>(installment.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (containerId.present) {
      map['container_id'] = Variable<String>(containerId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (planIncomeId.present) {
      map['plan_income_id'] = Variable<String>(planIncomeId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(
        $EntriesTable.$converteroccurredAt.toSql(occurredAt.value),
      );
    }
    if (transferGroupId.present) {
      map['transfer_group_id'] = Variable<String>(transferGroupId.value);
    }
    if (reconciliationId.present) {
      map['reconciliation_id'] = Variable<String>(reconciliationId.value);
    }
    if (attachmentPath.present) {
      map['attachment_path'] = Variable<String>(attachmentPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $EntriesTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $EntriesTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(
        $EntriesTable.$converterdeletedAtn.toSql(deletedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('coverage: $coverage, ')
          ..write('itemExtra: $itemExtra, ')
          ..write('installment: $installment, ')
          ..write('id: $id, ')
          ..write('containerId: $containerId, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('title: $title, ')
          ..write('categoryId: $categoryId, ')
          ..write('branchId: $branchId, ')
          ..write('planIncomeId: $planIncomeId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('transferGroupId: $transferGroupId, ')
          ..write('reconciliationId: $reconciliationId, ')
          ..write('attachmentPath: $attachmentPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlanBranchLimitsTable extends PlanBranchLimits
    with TableInfo<$PlanBranchLimitsTable, PlanBranchLimitRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlanBranchLimitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scheduleMeta = const VerificationMeta(
    'schedule',
  );
  @override
  late final GeneratedColumn<String> schedule = GeneratedColumn<String>(
    'schedule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _carrySpecMeta = const VerificationMeta(
    'carrySpec',
  );
  @override
  late final GeneratedColumn<String> carrySpec = GeneratedColumn<String>(
    'carry_spec',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sumItemsMeta = const VerificationMeta(
    'sumItems',
  );
  @override
  late final GeneratedColumn<int> sumItems = GeneratedColumn<int>(
    'sum_items',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('wallet'),
  );
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<String> color = GeneratedColumn<String>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#6B3FE7'),
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('spend'),
  );
  static const VerificationMeta _linkedContainerIdMeta = const VerificationMeta(
    'linkedContainerId',
  );
  @override
  late final GeneratedColumn<String> linkedContainerId =
      GeneratedColumn<String>(
        'linked_container_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES containers (id)',
        ),
      );
  static const VerificationMeta _monthEndRuleMeta = const VerificationMeta(
    'monthEndRule',
  );
  @override
  late final GeneratedColumn<String> monthEndRule = GeneratedColumn<String>(
    'month_end_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reset'),
  );
  static const VerificationMeta _alertAtBpMeta = const VerificationMeta(
    'alertAtBp',
  );
  @override
  late final GeneratedColumn<int> alertAtBp = GeneratedColumn<int>(
    'alert_at_bp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8000),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id)',
    ),
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES branches (id)',
    ),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _limitModeMeta = const VerificationMeta(
    'limitMode',
  );
  @override
  late final GeneratedColumn<String> limitMode = GeneratedColumn<String>(
    'limit_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitValueMeta = const VerificationMeta(
    'limitValue',
  );
  @override
  late final GeneratedColumn<int> limitValue = GeneratedColumn<int>(
    'limit_value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _computedLimitMeta = const VerificationMeta(
    'computedLimit',
  );
  @override
  late final GeneratedColumn<int> computedLimit = GeneratedColumn<int>(
    'computed_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _carriedInMeta = const VerificationMeta(
    'carriedIn',
  );
  @override
  late final GeneratedColumn<int> carriedIn = GeneratedColumn<int>(
    'carried_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _effectiveLimitMeta = const VerificationMeta(
    'effectiveLimit',
  );
  @override
  late final GeneratedColumn<int> effectiveLimit = GeneratedColumn<int>(
    'effective_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> createdAt =
      GeneratedColumn<int>(
        'created_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanBranchLimitsTable.$convertercreatedAt);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PlanBranchLimitsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    schedule,
    carrySpec,
    sumItems,
    name,
    icon,
    color,
    kind,
    linkedContainerId,
    monthEndRule,
    alertAtBp,
    id,
    planId,
    branchId,
    sortOrder,
    limitMode,
    limitValue,
    computedLimit,
    carriedIn,
    effectiveLimit,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plan_branch_limits';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlanBranchLimitRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('schedule')) {
      context.handle(
        _scheduleMeta,
        schedule.isAcceptableOrUnknown(data['schedule']!, _scheduleMeta),
      );
    }
    if (data.containsKey('carry_spec')) {
      context.handle(
        _carrySpecMeta,
        carrySpec.isAcceptableOrUnknown(data['carry_spec']!, _carrySpecMeta),
      );
    }
    if (data.containsKey('sum_items')) {
      context.handle(
        _sumItemsMeta,
        sumItems.isAcceptableOrUnknown(data['sum_items']!, _sumItemsMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    }
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('linked_container_id')) {
      context.handle(
        _linkedContainerIdMeta,
        linkedContainerId.isAcceptableOrUnknown(
          data['linked_container_id']!,
          _linkedContainerIdMeta,
        ),
      );
    }
    if (data.containsKey('month_end_rule')) {
      context.handle(
        _monthEndRuleMeta,
        monthEndRule.isAcceptableOrUnknown(
          data['month_end_rule']!,
          _monthEndRuleMeta,
        ),
      );
    }
    if (data.containsKey('alert_at_bp')) {
      context.handle(
        _alertAtBpMeta,
        alertAtBp.isAcceptableOrUnknown(data['alert_at_bp']!, _alertAtBpMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('limit_mode')) {
      context.handle(
        _limitModeMeta,
        limitMode.isAcceptableOrUnknown(data['limit_mode']!, _limitModeMeta),
      );
    } else if (isInserting) {
      context.missing(_limitModeMeta);
    }
    if (data.containsKey('limit_value')) {
      context.handle(
        _limitValueMeta,
        limitValue.isAcceptableOrUnknown(data['limit_value']!, _limitValueMeta),
      );
    }
    if (data.containsKey('computed_limit')) {
      context.handle(
        _computedLimitMeta,
        computedLimit.isAcceptableOrUnknown(
          data['computed_limit']!,
          _computedLimitMeta,
        ),
      );
    }
    if (data.containsKey('carried_in')) {
      context.handle(
        _carriedInMeta,
        carriedIn.isAcceptableOrUnknown(data['carried_in']!, _carriedInMeta),
      );
    }
    if (data.containsKey('effective_limit')) {
      context.handle(
        _effectiveLimitMeta,
        effectiveLimit.isAcceptableOrUnknown(
          data['effective_limit']!,
          _effectiveLimitMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlanBranchLimitRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlanBranchLimitRecord(
      schedule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule'],
      )!,
      carrySpec: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}carry_spec'],
      ),
      sumItems: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sum_items'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      linkedContainerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_container_id'],
      ),
      monthEndRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}month_end_rule'],
      )!,
      alertAtBp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}alert_at_bp'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      limitMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}limit_mode'],
      )!,
      limitValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_value'],
      ),
      computedLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}computed_limit'],
      )!,
      carriedIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carried_in'],
      )!,
      effectiveLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}effective_limit'],
      )!,
      createdAt: $PlanBranchLimitsTable.$convertercreatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}created_at'],
        )!,
      ),
      updatedAt: $PlanBranchLimitsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $PlanBranchLimitsTable createAlias(String alias) {
    return $PlanBranchLimitsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercreatedAt =
      const UtcMilliseconds();
  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class PlanBranchLimitRecord extends DataClass
    implements Insertable<PlanBranchLimitRecord> {
  final String schedule;
  final String? carrySpec;
  final int sumItems;
  final String name;
  final String icon;
  final String color;
  final String kind;
  final String? linkedContainerId;
  final String monthEndRule;
  final int alertAtBp;
  final String id;
  final String planId;
  final String branchId;
  final int sortOrder;
  final String limitMode;
  final int? limitValue;
  final int computedLimit;
  final int carriedIn;
  final int effectiveLimit;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PlanBranchLimitRecord({
    required this.schedule,
    this.carrySpec,
    required this.sumItems,
    required this.name,
    required this.icon,
    required this.color,
    required this.kind,
    this.linkedContainerId,
    required this.monthEndRule,
    required this.alertAtBp,
    required this.id,
    required this.planId,
    required this.branchId,
    required this.sortOrder,
    required this.limitMode,
    this.limitValue,
    required this.computedLimit,
    required this.carriedIn,
    required this.effectiveLimit,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['schedule'] = Variable<String>(schedule);
    if (!nullToAbsent || carrySpec != null) {
      map['carry_spec'] = Variable<String>(carrySpec);
    }
    map['sum_items'] = Variable<int>(sumItems);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    map['color'] = Variable<String>(color);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || linkedContainerId != null) {
      map['linked_container_id'] = Variable<String>(linkedContainerId);
    }
    map['month_end_rule'] = Variable<String>(monthEndRule);
    map['alert_at_bp'] = Variable<int>(alertAtBp);
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['branch_id'] = Variable<String>(branchId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['limit_mode'] = Variable<String>(limitMode);
    if (!nullToAbsent || limitValue != null) {
      map['limit_value'] = Variable<int>(limitValue);
    }
    map['computed_limit'] = Variable<int>(computedLimit);
    map['carried_in'] = Variable<int>(carriedIn);
    map['effective_limit'] = Variable<int>(effectiveLimit);
    {
      map['created_at'] = Variable<int>(
        $PlanBranchLimitsTable.$convertercreatedAt.toSql(createdAt),
      );
    }
    {
      map['updated_at'] = Variable<int>(
        $PlanBranchLimitsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  PlanBranchLimitsCompanion toCompanion(bool nullToAbsent) {
    return PlanBranchLimitsCompanion(
      schedule: Value(schedule),
      carrySpec: carrySpec == null && nullToAbsent
          ? const Value.absent()
          : Value(carrySpec),
      sumItems: Value(sumItems),
      name: Value(name),
      icon: Value(icon),
      color: Value(color),
      kind: Value(kind),
      linkedContainerId: linkedContainerId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedContainerId),
      monthEndRule: Value(monthEndRule),
      alertAtBp: Value(alertAtBp),
      id: Value(id),
      planId: Value(planId),
      branchId: Value(branchId),
      sortOrder: Value(sortOrder),
      limitMode: Value(limitMode),
      limitValue: limitValue == null && nullToAbsent
          ? const Value.absent()
          : Value(limitValue),
      computedLimit: Value(computedLimit),
      carriedIn: Value(carriedIn),
      effectiveLimit: Value(effectiveLimit),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlanBranchLimitRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlanBranchLimitRecord(
      schedule: serializer.fromJson<String>(json['schedule']),
      carrySpec: serializer.fromJson<String?>(json['carrySpec']),
      sumItems: serializer.fromJson<int>(json['sumItems']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      color: serializer.fromJson<String>(json['color']),
      kind: serializer.fromJson<String>(json['kind']),
      linkedContainerId: serializer.fromJson<String?>(
        json['linkedContainerId'],
      ),
      monthEndRule: serializer.fromJson<String>(json['monthEndRule']),
      alertAtBp: serializer.fromJson<int>(json['alertAtBp']),
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      limitMode: serializer.fromJson<String>(json['limitMode']),
      limitValue: serializer.fromJson<int?>(json['limitValue']),
      computedLimit: serializer.fromJson<int>(json['computedLimit']),
      carriedIn: serializer.fromJson<int>(json['carriedIn']),
      effectiveLimit: serializer.fromJson<int>(json['effectiveLimit']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'schedule': serializer.toJson<String>(schedule),
      'carrySpec': serializer.toJson<String?>(carrySpec),
      'sumItems': serializer.toJson<int>(sumItems),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'color': serializer.toJson<String>(color),
      'kind': serializer.toJson<String>(kind),
      'linkedContainerId': serializer.toJson<String?>(linkedContainerId),
      'monthEndRule': serializer.toJson<String>(monthEndRule),
      'alertAtBp': serializer.toJson<int>(alertAtBp),
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'branchId': serializer.toJson<String>(branchId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'limitMode': serializer.toJson<String>(limitMode),
      'limitValue': serializer.toJson<int?>(limitValue),
      'computedLimit': serializer.toJson<int>(computedLimit),
      'carriedIn': serializer.toJson<int>(carriedIn),
      'effectiveLimit': serializer.toJson<int>(effectiveLimit),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlanBranchLimitRecord copyWith({
    String? schedule,
    Value<String?> carrySpec = const Value.absent(),
    int? sumItems,
    String? name,
    String? icon,
    String? color,
    String? kind,
    Value<String?> linkedContainerId = const Value.absent(),
    String? monthEndRule,
    int? alertAtBp,
    String? id,
    String? planId,
    String? branchId,
    int? sortOrder,
    String? limitMode,
    Value<int?> limitValue = const Value.absent(),
    int? computedLimit,
    int? carriedIn,
    int? effectiveLimit,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PlanBranchLimitRecord(
    schedule: schedule ?? this.schedule,
    carrySpec: carrySpec.present ? carrySpec.value : this.carrySpec,
    sumItems: sumItems ?? this.sumItems,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    kind: kind ?? this.kind,
    linkedContainerId: linkedContainerId.present
        ? linkedContainerId.value
        : this.linkedContainerId,
    monthEndRule: monthEndRule ?? this.monthEndRule,
    alertAtBp: alertAtBp ?? this.alertAtBp,
    id: id ?? this.id,
    planId: planId ?? this.planId,
    branchId: branchId ?? this.branchId,
    sortOrder: sortOrder ?? this.sortOrder,
    limitMode: limitMode ?? this.limitMode,
    limitValue: limitValue.present ? limitValue.value : this.limitValue,
    computedLimit: computedLimit ?? this.computedLimit,
    carriedIn: carriedIn ?? this.carriedIn,
    effectiveLimit: effectiveLimit ?? this.effectiveLimit,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlanBranchLimitRecord copyWithCompanion(PlanBranchLimitsCompanion data) {
    return PlanBranchLimitRecord(
      schedule: data.schedule.present ? data.schedule.value : this.schedule,
      carrySpec: data.carrySpec.present ? data.carrySpec.value : this.carrySpec,
      sumItems: data.sumItems.present ? data.sumItems.value : this.sumItems,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      color: data.color.present ? data.color.value : this.color,
      kind: data.kind.present ? data.kind.value : this.kind,
      linkedContainerId: data.linkedContainerId.present
          ? data.linkedContainerId.value
          : this.linkedContainerId,
      monthEndRule: data.monthEndRule.present
          ? data.monthEndRule.value
          : this.monthEndRule,
      alertAtBp: data.alertAtBp.present ? data.alertAtBp.value : this.alertAtBp,
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      limitMode: data.limitMode.present ? data.limitMode.value : this.limitMode,
      limitValue: data.limitValue.present
          ? data.limitValue.value
          : this.limitValue,
      computedLimit: data.computedLimit.present
          ? data.computedLimit.value
          : this.computedLimit,
      carriedIn: data.carriedIn.present ? data.carriedIn.value : this.carriedIn,
      effectiveLimit: data.effectiveLimit.present
          ? data.effectiveLimit.value
          : this.effectiveLimit,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlanBranchLimitRecord(')
          ..write('schedule: $schedule, ')
          ..write('carrySpec: $carrySpec, ')
          ..write('sumItems: $sumItems, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('kind: $kind, ')
          ..write('linkedContainerId: $linkedContainerId, ')
          ..write('monthEndRule: $monthEndRule, ')
          ..write('alertAtBp: $alertAtBp, ')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('branchId: $branchId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('limitMode: $limitMode, ')
          ..write('limitValue: $limitValue, ')
          ..write('computedLimit: $computedLimit, ')
          ..write('carriedIn: $carriedIn, ')
          ..write('effectiveLimit: $effectiveLimit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    schedule,
    carrySpec,
    sumItems,
    name,
    icon,
    color,
    kind,
    linkedContainerId,
    monthEndRule,
    alertAtBp,
    id,
    planId,
    branchId,
    sortOrder,
    limitMode,
    limitValue,
    computedLimit,
    carriedIn,
    effectiveLimit,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlanBranchLimitRecord &&
          other.schedule == this.schedule &&
          other.carrySpec == this.carrySpec &&
          other.sumItems == this.sumItems &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.color == this.color &&
          other.kind == this.kind &&
          other.linkedContainerId == this.linkedContainerId &&
          other.monthEndRule == this.monthEndRule &&
          other.alertAtBp == this.alertAtBp &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.branchId == this.branchId &&
          other.sortOrder == this.sortOrder &&
          other.limitMode == this.limitMode &&
          other.limitValue == this.limitValue &&
          other.computedLimit == this.computedLimit &&
          other.carriedIn == this.carriedIn &&
          other.effectiveLimit == this.effectiveLimit &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PlanBranchLimitsCompanion extends UpdateCompanion<PlanBranchLimitRecord> {
  final Value<String> schedule;
  final Value<String?> carrySpec;
  final Value<int> sumItems;
  final Value<String> name;
  final Value<String> icon;
  final Value<String> color;
  final Value<String> kind;
  final Value<String?> linkedContainerId;
  final Value<String> monthEndRule;
  final Value<int> alertAtBp;
  final Value<String> id;
  final Value<String> planId;
  final Value<String> branchId;
  final Value<int> sortOrder;
  final Value<String> limitMode;
  final Value<int?> limitValue;
  final Value<int> computedLimit;
  final Value<int> carriedIn;
  final Value<int> effectiveLimit;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlanBranchLimitsCompanion({
    this.schedule = const Value.absent(),
    this.carrySpec = const Value.absent(),
    this.sumItems = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.kind = const Value.absent(),
    this.linkedContainerId = const Value.absent(),
    this.monthEndRule = const Value.absent(),
    this.alertAtBp = const Value.absent(),
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.limitMode = const Value.absent(),
    this.limitValue = const Value.absent(),
    this.computedLimit = const Value.absent(),
    this.carriedIn = const Value.absent(),
    this.effectiveLimit = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlanBranchLimitsCompanion.insert({
    this.schedule = const Value.absent(),
    this.carrySpec = const Value.absent(),
    this.sumItems = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.color = const Value.absent(),
    this.kind = const Value.absent(),
    this.linkedContainerId = const Value.absent(),
    this.monthEndRule = const Value.absent(),
    this.alertAtBp = const Value.absent(),
    required String id,
    required String planId,
    required String branchId,
    this.sortOrder = const Value.absent(),
    required String limitMode,
    this.limitValue = const Value.absent(),
    this.computedLimit = const Value.absent(),
    this.carriedIn = const Value.absent(),
    this.effectiveLimit = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       branchId = Value(branchId),
       limitMode = Value(limitMode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PlanBranchLimitRecord> custom({
    Expression<String>? schedule,
    Expression<String>? carrySpec,
    Expression<int>? sumItems,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<String>? color,
    Expression<String>? kind,
    Expression<String>? linkedContainerId,
    Expression<String>? monthEndRule,
    Expression<int>? alertAtBp,
    Expression<String>? id,
    Expression<String>? planId,
    Expression<String>? branchId,
    Expression<int>? sortOrder,
    Expression<String>? limitMode,
    Expression<int>? limitValue,
    Expression<int>? computedLimit,
    Expression<int>? carriedIn,
    Expression<int>? effectiveLimit,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (schedule != null) 'schedule': schedule,
      if (carrySpec != null) 'carry_spec': carrySpec,
      if (sumItems != null) 'sum_items': sumItems,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (color != null) 'color': color,
      if (kind != null) 'kind': kind,
      if (linkedContainerId != null) 'linked_container_id': linkedContainerId,
      if (monthEndRule != null) 'month_end_rule': monthEndRule,
      if (alertAtBp != null) 'alert_at_bp': alertAtBp,
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (branchId != null) 'branch_id': branchId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (limitMode != null) 'limit_mode': limitMode,
      if (limitValue != null) 'limit_value': limitValue,
      if (computedLimit != null) 'computed_limit': computedLimit,
      if (carriedIn != null) 'carried_in': carriedIn,
      if (effectiveLimit != null) 'effective_limit': effectiveLimit,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlanBranchLimitsCompanion copyWith({
    Value<String>? schedule,
    Value<String?>? carrySpec,
    Value<int>? sumItems,
    Value<String>? name,
    Value<String>? icon,
    Value<String>? color,
    Value<String>? kind,
    Value<String?>? linkedContainerId,
    Value<String>? monthEndRule,
    Value<int>? alertAtBp,
    Value<String>? id,
    Value<String>? planId,
    Value<String>? branchId,
    Value<int>? sortOrder,
    Value<String>? limitMode,
    Value<int?>? limitValue,
    Value<int>? computedLimit,
    Value<int>? carriedIn,
    Value<int>? effectiveLimit,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlanBranchLimitsCompanion(
      schedule: schedule ?? this.schedule,
      carrySpec: carrySpec ?? this.carrySpec,
      sumItems: sumItems ?? this.sumItems,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      kind: kind ?? this.kind,
      linkedContainerId: linkedContainerId ?? this.linkedContainerId,
      monthEndRule: monthEndRule ?? this.monthEndRule,
      alertAtBp: alertAtBp ?? this.alertAtBp,
      id: id ?? this.id,
      planId: planId ?? this.planId,
      branchId: branchId ?? this.branchId,
      sortOrder: sortOrder ?? this.sortOrder,
      limitMode: limitMode ?? this.limitMode,
      limitValue: limitValue ?? this.limitValue,
      computedLimit: computedLimit ?? this.computedLimit,
      carriedIn: carriedIn ?? this.carriedIn,
      effectiveLimit: effectiveLimit ?? this.effectiveLimit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (schedule.present) {
      map['schedule'] = Variable<String>(schedule.value);
    }
    if (carrySpec.present) {
      map['carry_spec'] = Variable<String>(carrySpec.value);
    }
    if (sumItems.present) {
      map['sum_items'] = Variable<int>(sumItems.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(color.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (linkedContainerId.present) {
      map['linked_container_id'] = Variable<String>(linkedContainerId.value);
    }
    if (monthEndRule.present) {
      map['month_end_rule'] = Variable<String>(monthEndRule.value);
    }
    if (alertAtBp.present) {
      map['alert_at_bp'] = Variable<int>(alertAtBp.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (limitMode.present) {
      map['limit_mode'] = Variable<String>(limitMode.value);
    }
    if (limitValue.present) {
      map['limit_value'] = Variable<int>(limitValue.value);
    }
    if (computedLimit.present) {
      map['computed_limit'] = Variable<int>(computedLimit.value);
    }
    if (carriedIn.present) {
      map['carried_in'] = Variable<int>(carriedIn.value);
    }
    if (effectiveLimit.present) {
      map['effective_limit'] = Variable<int>(effectiveLimit.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(
        $PlanBranchLimitsTable.$convertercreatedAt.toSql(createdAt.value),
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $PlanBranchLimitsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlanBranchLimitsCompanion(')
          ..write('schedule: $schedule, ')
          ..write('carrySpec: $carrySpec, ')
          ..write('sumItems: $sumItems, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('color: $color, ')
          ..write('kind: $kind, ')
          ..write('linkedContainerId: $linkedContainerId, ')
          ..write('monthEndRule: $monthEndRule, ')
          ..write('alertAtBp: $alertAtBp, ')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('branchId: $branchId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('limitMode: $limitMode, ')
          ..write('limitValue: $limitValue, ')
          ..write('computedLimit: $computedLimit, ')
          ..write('carriedIn: $carriedIn, ')
          ..write('effectiveLimit: $effectiveLimit, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryBranchMapTable extends CategoryBranchMap
    with TableInfo<$CategoryBranchMapTable, CategoryBranchMapRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryBranchMapTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES branches (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($CategoryBranchMapTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [categoryId, branchId, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_branch_map';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryBranchMapRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    } else if (isInserting) {
      context.missing(_branchIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryId};
  @override
  CategoryBranchMapRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryBranchMapRecord(
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      )!,
      updatedAt: $CategoryBranchMapTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $CategoryBranchMapTable createAlias(String alias) {
    return $CategoryBranchMapTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class CategoryBranchMapRecord extends DataClass
    implements Insertable<CategoryBranchMapRecord> {
  final String categoryId;
  final String branchId;
  final DateTime updatedAt;
  const CategoryBranchMapRecord({
    required this.categoryId,
    required this.branchId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_id'] = Variable<String>(categoryId);
    map['branch_id'] = Variable<String>(branchId);
    {
      map['updated_at'] = Variable<int>(
        $CategoryBranchMapTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  CategoryBranchMapCompanion toCompanion(bool nullToAbsent) {
    return CategoryBranchMapCompanion(
      categoryId: Value(categoryId),
      branchId: Value(branchId),
      updatedAt: Value(updatedAt),
    );
  }

  factory CategoryBranchMapRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryBranchMapRecord(
      categoryId: serializer.fromJson<String>(json['categoryId']),
      branchId: serializer.fromJson<String>(json['branchId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryId': serializer.toJson<String>(categoryId),
      'branchId': serializer.toJson<String>(branchId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CategoryBranchMapRecord copyWith({
    String? categoryId,
    String? branchId,
    DateTime? updatedAt,
  }) => CategoryBranchMapRecord(
    categoryId: categoryId ?? this.categoryId,
    branchId: branchId ?? this.branchId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CategoryBranchMapRecord copyWithCompanion(CategoryBranchMapCompanion data) {
    return CategoryBranchMapRecord(
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBranchMapRecord(')
          ..write('categoryId: $categoryId, ')
          ..write('branchId: $branchId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoryId, branchId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryBranchMapRecord &&
          other.categoryId == this.categoryId &&
          other.branchId == this.branchId &&
          other.updatedAt == this.updatedAt);
}

class CategoryBranchMapCompanion
    extends UpdateCompanion<CategoryBranchMapRecord> {
  final Value<String> categoryId;
  final Value<String> branchId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CategoryBranchMapCompanion({
    this.categoryId = const Value.absent(),
    this.branchId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryBranchMapCompanion.insert({
    required String categoryId,
    required String branchId,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : categoryId = Value(categoryId),
       branchId = Value(branchId),
       updatedAt = Value(updatedAt);
  static Insertable<CategoryBranchMapRecord> custom({
    Expression<String>? categoryId,
    Expression<String>? branchId,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (categoryId != null) 'category_id': categoryId,
      if (branchId != null) 'branch_id': branchId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryBranchMapCompanion copyWith({
    Value<String>? categoryId,
    Value<String>? branchId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CategoryBranchMapCompanion(
      categoryId: categoryId ?? this.categoryId,
      branchId: branchId ?? this.branchId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $CategoryBranchMapTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryBranchMapCompanion(')
          ..write('categoryId: $categoryId, ')
          ..write('branchId: $branchId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, SettingsRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _defaultCurrencyMeta = const VerificationMeta(
    'defaultCurrency',
  );
  @override
  late final GeneratedColumn<String> defaultCurrency = GeneratedColumn<String>(
    'default_currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('EGP'),
  );
  static const VerificationMeta _monthStartDayMeta = const VerificationMeta(
    'monthStartDay',
  );
  @override
  late final GeneratedColumn<int> monthStartDay = GeneratedColumn<int>(
    'month_start_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _rebalanceReminderDaysMeta =
      const VerificationMeta('rebalanceReminderDays');
  @override
  late final GeneratedColumn<int> rebalanceReminderDays = GeneratedColumn<int>(
    'rebalance_reminder_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(14),
  );
  static const VerificationMeta _hideBalancesMeta = const VerificationMeta(
    'hideBalances',
  );
  @override
  late final GeneratedColumn<int> hideBalances = GeneratedColumn<int>(
    'hide_balances',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockEnabledMeta = const VerificationMeta(
    'lockEnabled',
  );
  @override
  late final GeneratedColumn<int> lockEnabled = GeneratedColumn<int>(
    'lock_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dark'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> updatedAt =
      GeneratedColumn<int>(
        'updated_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($SettingsTable.$converterupdatedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    defaultCurrency,
    monthStartDay,
    rebalanceReminderDays,
    hideBalances,
    lockEnabled,
    themeMode,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingsRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('default_currency')) {
      context.handle(
        _defaultCurrencyMeta,
        defaultCurrency.isAcceptableOrUnknown(
          data['default_currency']!,
          _defaultCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('month_start_day')) {
      context.handle(
        _monthStartDayMeta,
        monthStartDay.isAcceptableOrUnknown(
          data['month_start_day']!,
          _monthStartDayMeta,
        ),
      );
    }
    if (data.containsKey('rebalance_reminder_days')) {
      context.handle(
        _rebalanceReminderDaysMeta,
        rebalanceReminderDays.isAcceptableOrUnknown(
          data['rebalance_reminder_days']!,
          _rebalanceReminderDaysMeta,
        ),
      );
    }
    if (data.containsKey('hide_balances')) {
      context.handle(
        _hideBalancesMeta,
        hideBalances.isAcceptableOrUnknown(
          data['hide_balances']!,
          _hideBalancesMeta,
        ),
      );
    }
    if (data.containsKey('lock_enabled')) {
      context.handle(
        _lockEnabledMeta,
        lockEnabled.isAcceptableOrUnknown(
          data['lock_enabled']!,
          _lockEnabledMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SettingsRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingsRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      defaultCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_currency'],
      )!,
      monthStartDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month_start_day'],
      )!,
      rebalanceReminderDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rebalance_reminder_days'],
      )!,
      hideBalances: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hide_balances'],
      )!,
      lockEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lock_enabled'],
      )!,
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      updatedAt: $SettingsTable.$converterupdatedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}updated_at'],
        )!,
      ),
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterupdatedAt =
      const UtcMilliseconds();
}

class SettingsRecord extends DataClass implements Insertable<SettingsRecord> {
  final int id;
  final String defaultCurrency;
  final int monthStartDay;
  final int rebalanceReminderDays;
  final int hideBalances;
  final int lockEnabled;
  final String themeMode;
  final DateTime updatedAt;
  const SettingsRecord({
    required this.id,
    required this.defaultCurrency,
    required this.monthStartDay,
    required this.rebalanceReminderDays,
    required this.hideBalances,
    required this.lockEnabled,
    required this.themeMode,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['default_currency'] = Variable<String>(defaultCurrency);
    map['month_start_day'] = Variable<int>(monthStartDay);
    map['rebalance_reminder_days'] = Variable<int>(rebalanceReminderDays);
    map['hide_balances'] = Variable<int>(hideBalances);
    map['lock_enabled'] = Variable<int>(lockEnabled);
    map['theme_mode'] = Variable<String>(themeMode);
    {
      map['updated_at'] = Variable<int>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt),
      );
    }
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      defaultCurrency: Value(defaultCurrency),
      monthStartDay: Value(monthStartDay),
      rebalanceReminderDays: Value(rebalanceReminderDays),
      hideBalances: Value(hideBalances),
      lockEnabled: Value(lockEnabled),
      themeMode: Value(themeMode),
      updatedAt: Value(updatedAt),
    );
  }

  factory SettingsRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingsRecord(
      id: serializer.fromJson<int>(json['id']),
      defaultCurrency: serializer.fromJson<String>(json['defaultCurrency']),
      monthStartDay: serializer.fromJson<int>(json['monthStartDay']),
      rebalanceReminderDays: serializer.fromJson<int>(
        json['rebalanceReminderDays'],
      ),
      hideBalances: serializer.fromJson<int>(json['hideBalances']),
      lockEnabled: serializer.fromJson<int>(json['lockEnabled']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'defaultCurrency': serializer.toJson<String>(defaultCurrency),
      'monthStartDay': serializer.toJson<int>(monthStartDay),
      'rebalanceReminderDays': serializer.toJson<int>(rebalanceReminderDays),
      'hideBalances': serializer.toJson<int>(hideBalances),
      'lockEnabled': serializer.toJson<int>(lockEnabled),
      'themeMode': serializer.toJson<String>(themeMode),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SettingsRecord copyWith({
    int? id,
    String? defaultCurrency,
    int? monthStartDay,
    int? rebalanceReminderDays,
    int? hideBalances,
    int? lockEnabled,
    String? themeMode,
    DateTime? updatedAt,
  }) => SettingsRecord(
    id: id ?? this.id,
    defaultCurrency: defaultCurrency ?? this.defaultCurrency,
    monthStartDay: monthStartDay ?? this.monthStartDay,
    rebalanceReminderDays: rebalanceReminderDays ?? this.rebalanceReminderDays,
    hideBalances: hideBalances ?? this.hideBalances,
    lockEnabled: lockEnabled ?? this.lockEnabled,
    themeMode: themeMode ?? this.themeMode,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SettingsRecord copyWithCompanion(SettingsCompanion data) {
    return SettingsRecord(
      id: data.id.present ? data.id.value : this.id,
      defaultCurrency: data.defaultCurrency.present
          ? data.defaultCurrency.value
          : this.defaultCurrency,
      monthStartDay: data.monthStartDay.present
          ? data.monthStartDay.value
          : this.monthStartDay,
      rebalanceReminderDays: data.rebalanceReminderDays.present
          ? data.rebalanceReminderDays.value
          : this.rebalanceReminderDays,
      hideBalances: data.hideBalances.present
          ? data.hideBalances.value
          : this.hideBalances,
      lockEnabled: data.lockEnabled.present
          ? data.lockEnabled.value
          : this.lockEnabled,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingsRecord(')
          ..write('id: $id, ')
          ..write('defaultCurrency: $defaultCurrency, ')
          ..write('monthStartDay: $monthStartDay, ')
          ..write('rebalanceReminderDays: $rebalanceReminderDays, ')
          ..write('hideBalances: $hideBalances, ')
          ..write('lockEnabled: $lockEnabled, ')
          ..write('themeMode: $themeMode, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    defaultCurrency,
    monthStartDay,
    rebalanceReminderDays,
    hideBalances,
    lockEnabled,
    themeMode,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SettingsRecord &&
          other.id == this.id &&
          other.defaultCurrency == this.defaultCurrency &&
          other.monthStartDay == this.monthStartDay &&
          other.rebalanceReminderDays == this.rebalanceReminderDays &&
          other.hideBalances == this.hideBalances &&
          other.lockEnabled == this.lockEnabled &&
          other.themeMode == this.themeMode &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<SettingsRecord> {
  final Value<int> id;
  final Value<String> defaultCurrency;
  final Value<int> monthStartDay;
  final Value<int> rebalanceReminderDays;
  final Value<int> hideBalances;
  final Value<int> lockEnabled;
  final Value<String> themeMode;
  final Value<DateTime> updatedAt;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.defaultCurrency = const Value.absent(),
    this.monthStartDay = const Value.absent(),
    this.rebalanceReminderDays = const Value.absent(),
    this.hideBalances = const Value.absent(),
    this.lockEnabled = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.defaultCurrency = const Value.absent(),
    this.monthStartDay = const Value.absent(),
    this.rebalanceReminderDays = const Value.absent(),
    this.hideBalances = const Value.absent(),
    this.lockEnabled = const Value.absent(),
    this.themeMode = const Value.absent(),
    required DateTime updatedAt,
  }) : updatedAt = Value(updatedAt);
  static Insertable<SettingsRecord> custom({
    Expression<int>? id,
    Expression<String>? defaultCurrency,
    Expression<int>? monthStartDay,
    Expression<int>? rebalanceReminderDays,
    Expression<int>? hideBalances,
    Expression<int>? lockEnabled,
    Expression<String>? themeMode,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (defaultCurrency != null) 'default_currency': defaultCurrency,
      if (monthStartDay != null) 'month_start_day': monthStartDay,
      if (rebalanceReminderDays != null)
        'rebalance_reminder_days': rebalanceReminderDays,
      if (hideBalances != null) 'hide_balances': hideBalances,
      if (lockEnabled != null) 'lock_enabled': lockEnabled,
      if (themeMode != null) 'theme_mode': themeMode,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? defaultCurrency,
    Value<int>? monthStartDay,
    Value<int>? rebalanceReminderDays,
    Value<int>? hideBalances,
    Value<int>? lockEnabled,
    Value<String>? themeMode,
    Value<DateTime>? updatedAt,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      defaultCurrency: defaultCurrency ?? this.defaultCurrency,
      monthStartDay: monthStartDay ?? this.monthStartDay,
      rebalanceReminderDays:
          rebalanceReminderDays ?? this.rebalanceReminderDays,
      hideBalances: hideBalances ?? this.hideBalances,
      lockEnabled: lockEnabled ?? this.lockEnabled,
      themeMode: themeMode ?? this.themeMode,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (defaultCurrency.present) {
      map['default_currency'] = Variable<String>(defaultCurrency.value);
    }
    if (monthStartDay.present) {
      map['month_start_day'] = Variable<int>(monthStartDay.value);
    }
    if (rebalanceReminderDays.present) {
      map['rebalance_reminder_days'] = Variable<int>(
        rebalanceReminderDays.value,
      );
    }
    if (hideBalances.present) {
      map['hide_balances'] = Variable<int>(hideBalances.value);
    }
    if (lockEnabled.present) {
      map['lock_enabled'] = Variable<int>(lockEnabled.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(
        $SettingsTable.$converterupdatedAt.toSql(updatedAt.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('defaultCurrency: $defaultCurrency, ')
          ..write('monthStartDay: $monthStartDay, ')
          ..write('rebalanceReminderDays: $rebalanceReminderDays, ')
          ..write('hideBalances: $hideBalances, ')
          ..write('lockEnabled: $lockEnabled, ')
          ..write('themeMode: $themeMode, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $NotificationEventsTable extends NotificationEvents
    with TableInfo<$NotificationEventsTable, NotificationEventRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchIdMeta = const VerificationMeta(
    'branchId',
  );
  @override
  late final GeneratedColumn<String> branchId = GeneratedColumn<String>(
    'branch_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES branches (id)',
    ),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES monthly_plans (id)',
    ),
  );
  static const VerificationMeta _containerIdMeta = const VerificationMeta(
    'containerId',
  );
  @override
  late final GeneratedColumn<String> containerId = GeneratedColumn<String>(
    'container_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES containers (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> firedAt =
      GeneratedColumn<int>(
        'fired_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($NotificationEventsTable.$converterfiredAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    branchId,
    planId,
    containerId,
    firedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationEventRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('branch_id')) {
      context.handle(
        _branchIdMeta,
        branchId.isAcceptableOrUnknown(data['branch_id']!, _branchIdMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    }
    if (data.containsKey('container_id')) {
      context.handle(
        _containerIdMeta,
        containerId.isAcceptableOrUnknown(
          data['container_id']!,
          _containerIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationEventRecord map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationEventRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      branchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch_id'],
      ),
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      ),
      containerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}container_id'],
      ),
      firedAt: $NotificationEventsTable.$converterfiredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}fired_at'],
        )!,
      ),
    );
  }

  @override
  $NotificationEventsTable createAlias(String alias) {
    return $NotificationEventsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterfiredAt =
      const UtcMilliseconds();
}

class NotificationEventRecord extends DataClass
    implements Insertable<NotificationEventRecord> {
  final String id;
  final String eventType;
  final String? branchId;
  final String? planId;
  final String? containerId;
  final DateTime firedAt;
  const NotificationEventRecord({
    required this.id,
    required this.eventType,
    this.branchId,
    this.planId,
    this.containerId,
    required this.firedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || branchId != null) {
      map['branch_id'] = Variable<String>(branchId);
    }
    if (!nullToAbsent || planId != null) {
      map['plan_id'] = Variable<String>(planId);
    }
    if (!nullToAbsent || containerId != null) {
      map['container_id'] = Variable<String>(containerId);
    }
    {
      map['fired_at'] = Variable<int>(
        $NotificationEventsTable.$converterfiredAt.toSql(firedAt),
      );
    }
    return map;
  }

  NotificationEventsCompanion toCompanion(bool nullToAbsent) {
    return NotificationEventsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      branchId: branchId == null && nullToAbsent
          ? const Value.absent()
          : Value(branchId),
      planId: planId == null && nullToAbsent
          ? const Value.absent()
          : Value(planId),
      containerId: containerId == null && nullToAbsent
          ? const Value.absent()
          : Value(containerId),
      firedAt: Value(firedAt),
    );
  }

  factory NotificationEventRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationEventRecord(
      id: serializer.fromJson<String>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      branchId: serializer.fromJson<String?>(json['branchId']),
      planId: serializer.fromJson<String?>(json['planId']),
      containerId: serializer.fromJson<String?>(json['containerId']),
      firedAt: serializer.fromJson<DateTime>(json['firedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventType': serializer.toJson<String>(eventType),
      'branchId': serializer.toJson<String?>(branchId),
      'planId': serializer.toJson<String?>(planId),
      'containerId': serializer.toJson<String?>(containerId),
      'firedAt': serializer.toJson<DateTime>(firedAt),
    };
  }

  NotificationEventRecord copyWith({
    String? id,
    String? eventType,
    Value<String?> branchId = const Value.absent(),
    Value<String?> planId = const Value.absent(),
    Value<String?> containerId = const Value.absent(),
    DateTime? firedAt,
  }) => NotificationEventRecord(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    branchId: branchId.present ? branchId.value : this.branchId,
    planId: planId.present ? planId.value : this.planId,
    containerId: containerId.present ? containerId.value : this.containerId,
    firedAt: firedAt ?? this.firedAt,
  );
  NotificationEventRecord copyWithCompanion(NotificationEventsCompanion data) {
    return NotificationEventRecord(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      branchId: data.branchId.present ? data.branchId.value : this.branchId,
      planId: data.planId.present ? data.planId.value : this.planId,
      containerId: data.containerId.present
          ? data.containerId.value
          : this.containerId,
      firedAt: data.firedAt.present ? data.firedAt.value : this.firedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationEventRecord(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('branchId: $branchId, ')
          ..write('planId: $planId, ')
          ..write('containerId: $containerId, ')
          ..write('firedAt: $firedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventType, branchId, planId, containerId, firedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationEventRecord &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.branchId == this.branchId &&
          other.planId == this.planId &&
          other.containerId == this.containerId &&
          other.firedAt == this.firedAt);
}

class NotificationEventsCompanion
    extends UpdateCompanion<NotificationEventRecord> {
  final Value<String> id;
  final Value<String> eventType;
  final Value<String?> branchId;
  final Value<String?> planId;
  final Value<String?> containerId;
  final Value<DateTime> firedAt;
  final Value<int> rowid;
  const NotificationEventsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.branchId = const Value.absent(),
    this.planId = const Value.absent(),
    this.containerId = const Value.absent(),
    this.firedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationEventsCompanion.insert({
    required String id,
    required String eventType,
    this.branchId = const Value.absent(),
    this.planId = const Value.absent(),
    this.containerId = const Value.absent(),
    required DateTime firedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventType = Value(eventType),
       firedAt = Value(firedAt);
  static Insertable<NotificationEventRecord> custom({
    Expression<String>? id,
    Expression<String>? eventType,
    Expression<String>? branchId,
    Expression<String>? planId,
    Expression<String>? containerId,
    Expression<int>? firedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (branchId != null) 'branch_id': branchId,
      if (planId != null) 'plan_id': planId,
      if (containerId != null) 'container_id': containerId,
      if (firedAt != null) 'fired_at': firedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventType,
    Value<String?>? branchId,
    Value<String?>? planId,
    Value<String?>? containerId,
    Value<DateTime>? firedAt,
    Value<int>? rowid,
  }) {
    return NotificationEventsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      branchId: branchId ?? this.branchId,
      planId: planId ?? this.planId,
      containerId: containerId ?? this.containerId,
      firedAt: firedAt ?? this.firedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (branchId.present) {
      map['branch_id'] = Variable<String>(branchId.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (containerId.present) {
      map['container_id'] = Variable<String>(containerId.value);
    }
    if (firedAt.present) {
      map['fired_at'] = Variable<int>(
        $NotificationEventsTable.$converterfiredAt.toSql(firedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationEventsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('branchId: $branchId, ')
          ..write('planId: $planId, ')
          ..write('containerId: $containerId, ')
          ..write('firedAt: $firedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContainersTable containers = $ContainersTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $BranchesTable branches = $BranchesTable(this);
  late final $MonthlyPlansTable monthlyPlans = $MonthlyPlansTable(this);
  late final $ReconciliationsTable reconciliations = $ReconciliationsTable(
    this,
  );
  late final $PlanIncomesTable planIncomes = $PlanIncomesTable(this);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $PlanBranchLimitsTable planBranchLimits = $PlanBranchLimitsTable(
    this,
  );
  late final $CategoryBranchMapTable categoryBranchMap =
      $CategoryBranchMapTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $NotificationEventsTable notificationEvents =
      $NotificationEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    containers,
    categories,
    branches,
    monthlyPlans,
    reconciliations,
    planIncomes,
    entries,
    planBranchLimits,
    categoryBranchMap,
    settings,
    notificationEvents,
  ];
}

typedef $$ContainersTableCreateCompanionBuilder = ContainersCompanion Function({
  required String id,
  required String name,
  required String icon,
  required String color,
  required String type,
  Value<String?> description,
  Value<String> currency,
  Value<int> allowNegative,
  Value<int> includeInTotal,
  Value<int> sortOrder,
  Value<int> cachedBalance,
  Value<int> isArchived,
  Value<DateTime?> archivedAt,
  Value<DateTime?> lastReconciledAt,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ContainersTableUpdateCompanionBuilder = ContainersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> icon,
  Value<String> color,
  Value<String> type,
  Value<String?> description,
  Value<String> currency,
  Value<int> allowNegative,
  Value<int> includeInTotal,
  Value<int> sortOrder,
  Value<int> cachedBalance,
  Value<int> isArchived,
  Value<DateTime?> archivedAt,
  Value<DateTime?> lastReconciledAt,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$ContainersTableReferences
    extends BaseReferences<_$AppDatabase, $ContainersTable, ContainerRecord> {
  $$ContainersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BranchesTable, List<BranchRecord>>
  _branchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.branches,
    aliasName: 'containers__id__branches__linked_container_id',
  );

  $$BranchesTableProcessedTableManager get branchesRefs {
    final manager = $$BranchesTableTableManager($_db, $_db.branches).filter(
      (f) => f.linkedContainerId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_branchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReconciliationsTable, List<ReconciliationRecord>>
  _reconciliationsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reconciliations,
    aliasName: 'containers__id__reconciliations__container_id',
  );

  $$ReconciliationsTableProcessedTableManager get reconciliationsRefs {
    final manager = $$ReconciliationsTableTableManager(
      $_db,
      $_db.reconciliations,
    ).filter((f) => f.containerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reconciliationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRecord>>
  _entriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'containers__id__entries__container_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.containerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanBranchLimitsTable,
    List<PlanBranchLimitRecord>
  >
  _planBranchLimitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planBranchLimits,
    aliasName: 'containers__id__plan_branch_limits__linked_container_id',
  );

  $$PlanBranchLimitsTableProcessedTableManager get planBranchLimitsRefs {
    final manager =
        $$PlanBranchLimitsTableTableManager($_db, $_db.planBranchLimits).filter(
          (f) => f.linkedContainerId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _planBranchLimitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $NotificationEventsTable,
    List<NotificationEventRecord>
  >
  _notificationEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationEvents,
        aliasName: 'containers__id__notification_events__container_id',
      );

  $$NotificationEventsTableProcessedTableManager get notificationEventsRefs {
    final manager = $$NotificationEventsTableTableManager(
      $_db,
      $_db.notificationEvents,
    ).filter((f) => f.containerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ContainersTableFilterComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allowNegative => $composableBuilder(
    column: $table.allowNegative,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get includeInTotal => $composableBuilder(
    column: $table.includeInTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cachedBalance => $composableBuilder(
    column: $table.cachedBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get archivedAt =>
      $composableBuilder(
        column: $table.archivedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int>
  get lastReconciledAt => $composableBuilder(
    column: $table.lastReconciledAt,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> branchesRefs(
    Expression<bool> Function($$BranchesTableFilterComposer f) f,
  ) {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.linkedContainerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reconciliationsRefs(
    Expression<bool> Function($$ReconciliationsTableFilterComposer f) f,
  ) {
    final $$ReconciliationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reconciliations,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReconciliationsTableFilterComposer(
            $db: $db,
            $table: $db.reconciliations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planBranchLimitsRefs(
    Expression<bool> Function($$PlanBranchLimitsTableFilterComposer f) f,
  ) {
    final $$PlanBranchLimitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.linkedContainerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableFilterComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationEventsRefs(
    Expression<bool> Function($$NotificationEventsTableFilterComposer f) f,
  ) {
    final $$NotificationEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationEvents,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationEventsTableFilterComposer(
            $db: $db,
            $table: $db.notificationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ContainersTableOrderingComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allowNegative => $composableBuilder(
    column: $table.allowNegative,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get includeInTotal => $composableBuilder(
    column: $table.includeInTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cachedBalance => $composableBuilder(
    column: $table.cachedBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get archivedAt => $composableBuilder(
    column: $table.archivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReconciledAt => $composableBuilder(
    column: $table.lastReconciledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContainersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContainersTable> {
  $$ContainersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get allowNegative => $composableBuilder(
    column: $table.allowNegative,
    builder: (column) => column,
  );

  GeneratedColumn<int> get includeInTotal => $composableBuilder(
    column: $table.includeInTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get cachedBalance => $composableBuilder(
    column: $table.cachedBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get archivedAt =>
      $composableBuilder(
        column: $table.archivedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastReconciledAt =>
      $composableBuilder(
        column: $table.lastReconciledAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> branchesRefs<T extends Object>(
    Expression<T> Function($$BranchesTableAnnotationComposer a) f,
  ) {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.linkedContainerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reconciliationsRefs<T extends Object>(
    Expression<T> Function($$ReconciliationsTableAnnotationComposer a) f,
  ) {
    final $$ReconciliationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reconciliations,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReconciliationsTableAnnotationComposer(
            $db: $db,
            $table: $db.reconciliations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.containerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planBranchLimitsRefs<T extends Object>(
    Expression<T> Function($$PlanBranchLimitsTableAnnotationComposer a) f,
  ) {
    final $$PlanBranchLimitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.linkedContainerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableAnnotationComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationEventsRefs<T extends Object>(
    Expression<T> Function($$NotificationEventsTableAnnotationComposer a) f,
  ) {
    final $$NotificationEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationEvents,
          getReferencedColumn: (t) => t.containerId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ContainersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContainersTable,
          ContainerRecord,
          $$ContainersTableFilterComposer,
          $$ContainersTableOrderingComposer,
          $$ContainersTableAnnotationComposer,
          $$ContainersTableCreateCompanionBuilder,
          $$ContainersTableUpdateCompanionBuilder,
          (ContainerRecord, $$ContainersTableReferences),
          ContainerRecord,
          PrefetchHooks Function({
            bool branchesRefs,
            bool reconciliationsRefs,
            bool entriesRefs,
            bool planBranchLimitsRefs,
            bool notificationEventsRefs,
          })
        > {
  $$ContainersTableTableManager(_$AppDatabase db, $ContainersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContainersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContainersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContainersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> allowNegative = const Value.absent(),
                Value<int> includeInTotal = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> cachedBalance = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime?> lastReconciledAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContainersCompanion(
                id: id,
                name: name,
                icon: icon,
                color: color,
                type: type,
                description: description,
                currency: currency,
                allowNegative: allowNegative,
                includeInTotal: includeInTotal,
                sortOrder: sortOrder,
                cachedBalance: cachedBalance,
                isArchived: isArchived,
                archivedAt: archivedAt,
                lastReconciledAt: lastReconciledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String icon,
                required String color,
                required String type,
                Value<String?> description = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> allowNegative = const Value.absent(),
                Value<int> includeInTotal = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> cachedBalance = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<DateTime?> archivedAt = const Value.absent(),
                Value<DateTime?> lastReconciledAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ContainersCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                color: color,
                type: type,
                description: description,
                currency: currency,
                allowNegative: allowNegative,
                includeInTotal: includeInTotal,
                sortOrder: sortOrder,
                cachedBalance: cachedBalance,
                isArchived: isArchived,
                archivedAt: archivedAt,
                lastReconciledAt: lastReconciledAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContainersTable, ContainerRecord>(table),
                  $$ContainersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                branchesRefs = false,
                reconciliationsRefs = false,
                entriesRefs = false,
                planBranchLimitsRefs = false,
                notificationEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (branchesRefs) db.branches,
                    if (reconciliationsRefs) db.reconciliations,
                    if (entriesRefs) db.entries,
                    if (planBranchLimitsRefs) db.planBranchLimits,
                    if (notificationEventsRefs) db.notificationEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (branchesRefs)
                        await $_getPrefetchedDataByColumns<
                          ContainerRecord,
                          $ContainersTable,
                          BranchRecord,
                          $BranchesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContainersTableReferences
                              ._branchesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContainersTableReferences(
                                db,
                                table,
                                p0,
                              ).branchesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_container_id',
                          typedResults: items,
                        ),
                      if (reconciliationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContainerRecord,
                          $ContainersTable,
                          ReconciliationRecord,
                          $ReconciliationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContainersTableReferences
                              ._reconciliationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContainersTableReferences(
                                db,
                                table,
                                p0,
                              ).reconciliationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'container_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          ContainerRecord,
                          $ContainersTable,
                          EntryRecord,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContainersTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContainersTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'container_id',
                          typedResults: items,
                        ),
                      if (planBranchLimitsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContainerRecord,
                          $ContainersTable,
                          PlanBranchLimitRecord,
                          $PlanBranchLimitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContainersTableReferences
                              ._planBranchLimitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContainersTableReferences(
                                db,
                                table,
                                p0,
                              ).planBranchLimitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'linked_container_id',
                          typedResults: items,
                        ),
                      if (notificationEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          ContainerRecord,
                          $ContainersTable,
                          NotificationEventRecord,
                          $NotificationEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ContainersTableReferences
                              ._notificationEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ContainersTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'container_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ContainersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContainersTable,
      ContainerRecord,
      $$ContainersTableFilterComposer,
      $$ContainersTableOrderingComposer,
      $$ContainersTableAnnotationComposer,
      $$ContainersTableCreateCompanionBuilder,
      $$ContainersTableUpdateCompanionBuilder,
      (ContainerRecord, $$ContainersTableReferences),
      ContainerRecord,
      PrefetchHooks Function({
        bool branchesRefs,
        bool reconciliationsRefs,
        bool entriesRefs,
        bool planBranchLimitsRefs,
        bool notificationEventsRefs,
      })
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  required String id,
  required String name,
  required String icon,
  required String color,
  Value<String> direction,
  Value<int> sortOrder,
  Value<int> isArchived,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> icon,
  Value<String> color,
  Value<String> direction,
  Value<int> sortOrder,
  Value<int> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, CategoryRecord> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$EntriesTable, List<EntryRecord>>
  _entriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'categories__id__entries__category_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CategoryBranchMapTable,
    List<CategoryBranchMapRecord>
  >
  _categoryBranchMapRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryBranchMap,
        aliasName: 'categories__id__category_branch_map__category_id',
      );

  $$CategoryBranchMapTableProcessedTableManager get categoryBranchMapRefs {
    final manager = $$CategoryBranchMapTableTableManager(
      $_db,
      $_db.categoryBranchMap,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoryBranchMapRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoryBranchMapRefs(
    Expression<bool> Function($$CategoryBranchMapTableFilterComposer f) f,
  ) {
    final $$CategoryBranchMapTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryBranchMap,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryBranchMapTableFilterComposer(
            $db: $db,
            $table: $db.categoryBranchMap,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoryBranchMapRefs<T extends Object>(
    Expression<T> Function($$CategoryBranchMapTableAnnotationComposer a) f,
  ) {
    final $$CategoryBranchMapTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.categoryBranchMap,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryBranchMapTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryBranchMap,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          CategoryRecord,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (CategoryRecord, $$CategoriesTableReferences),
          CategoryRecord,
          PrefetchHooks Function({bool entriesRefs, bool categoryBranchMapRefs})
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                icon: icon,
                color: color,
                direction: direction,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String icon,
                required String color,
                Value<String> direction = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                color: color,
                direction: direction,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, CategoryRecord>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({entriesRefs = false, categoryBranchMapRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (entriesRefs) db.entries,
                    if (categoryBranchMapRefs) db.categoryBranchMap,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRecord,
                          $CategoriesTable,
                          EntryRecord,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (categoryBranchMapRefs)
                        await $_getPrefetchedDataByColumns<
                          CategoryRecord,
                          $CategoriesTable,
                          CategoryBranchMapRecord,
                          $CategoryBranchMapTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._categoryBranchMapRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryBranchMapRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      CategoryRecord,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (CategoryRecord, $$CategoriesTableReferences),
      CategoryRecord,
      PrefetchHooks Function({bool entriesRefs, bool categoryBranchMapRefs})
    >;
typedef $$BranchesTableCreateCompanionBuilder = BranchesCompanion Function({
  required String id,
  required String name,
  required String icon,
  required String color,
  required String kind,
  required String limitMode,
  Value<int?> limitValue,
  Value<String?> linkedContainerId,
  Value<String> monthEndRule,
  Value<int> alertAtBp,
  Value<int> sortOrder,
  Value<int> isArchived,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$BranchesTableUpdateCompanionBuilder = BranchesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> icon,
  Value<String> color,
  Value<String> kind,
  Value<String> limitMode,
  Value<int?> limitValue,
  Value<String?> linkedContainerId,
  Value<String> monthEndRule,
  Value<int> alertAtBp,
  Value<int> sortOrder,
  Value<int> isArchived,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$BranchesTableReferences
    extends BaseReferences<_$AppDatabase, $BranchesTable, BranchRecord> {
  $$BranchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContainersTable _linkedContainerIdTable(_$AppDatabase db) => db
      .containers
      .createAlias('branches__linked_container_id__containers__id');

  $$ContainersTableProcessedTableManager? get linkedContainerId {
    final $_column = $_itemColumn<String>('linked_container_id');
    if ($_column == null) return null;
    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedContainerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlanIncomesTable, List<PlanIncomeRecord>>
  _planIncomesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planIncomes,
    aliasName: 'branches__id__plan_incomes__target_branch_id',
  );

  $$PlanIncomesTableProcessedTableManager get planIncomesRefs {
    final manager = $$PlanIncomesTableTableManager(
      $_db,
      $_db.planIncomes,
    ).filter((f) => f.targetBranchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planIncomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRecord>>
  _entriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'branches__id__entries__branch_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.branchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanBranchLimitsTable,
    List<PlanBranchLimitRecord>
  >
  _planBranchLimitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planBranchLimits,
    aliasName: 'branches__id__plan_branch_limits__branch_id',
  );

  $$PlanBranchLimitsTableProcessedTableManager get planBranchLimitsRefs {
    final manager = $$PlanBranchLimitsTableTableManager(
      $_db,
      $_db.planBranchLimits,
    ).filter((f) => f.branchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planBranchLimitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $CategoryBranchMapTable,
    List<CategoryBranchMapRecord>
  >
  _categoryBranchMapRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryBranchMap,
        aliasName: 'branches__id__category_branch_map__branch_id',
      );

  $$CategoryBranchMapTableProcessedTableManager get categoryBranchMapRefs {
    final manager = $$CategoryBranchMapTableTableManager(
      $_db,
      $_db.categoryBranchMap,
    ).filter((f) => f.branchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoryBranchMapRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $NotificationEventsTable,
    List<NotificationEventRecord>
  >
  _notificationEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationEvents,
        aliasName: 'branches__id__notification_events__branch_id',
      );

  $$NotificationEventsTableProcessedTableManager get notificationEventsRefs {
    final manager = $$NotificationEventsTableTableManager(
      $_db,
      $_db.notificationEvents,
    ).filter((f) => f.branchId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BranchesTableFilterComposer
    extends Composer<_$AppDatabase, $BranchesTable> {
  $$BranchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get limitMode => $composableBuilder(
    column: $table.limitMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alertAtBp => $composableBuilder(
    column: $table.alertAtBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ContainersTableFilterComposer get linkedContainerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> planIncomesRefs(
    Expression<bool> Function($$PlanIncomesTableFilterComposer f) f,
  ) {
    final $$PlanIncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.targetBranchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableFilterComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planBranchLimitsRefs(
    Expression<bool> Function($$PlanBranchLimitsTableFilterComposer f) f,
  ) {
    final $$PlanBranchLimitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableFilterComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> categoryBranchMapRefs(
    Expression<bool> Function($$CategoryBranchMapTableFilterComposer f) f,
  ) {
    final $$CategoryBranchMapTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryBranchMap,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryBranchMapTableFilterComposer(
            $db: $db,
            $table: $db.categoryBranchMap,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationEventsRefs(
    Expression<bool> Function($$NotificationEventsTableFilterComposer f) f,
  ) {
    final $$NotificationEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationEvents,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationEventsTableFilterComposer(
            $db: $db,
            $table: $db.notificationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BranchesTableOrderingComposer
    extends Composer<_$AppDatabase, $BranchesTable> {
  $$BranchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get limitMode => $composableBuilder(
    column: $table.limitMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alertAtBp => $composableBuilder(
    column: $table.alertAtBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContainersTableOrderingComposer get linkedContainerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BranchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BranchesTable> {
  $$BranchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get limitMode =>
      $composableBuilder(column: $table.limitMode, builder: (column) => column);

  GeneratedColumn<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => column,
  );

  GeneratedColumn<int> get alertAtBp =>
      $composableBuilder(column: $table.alertAtBp, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ContainersTableAnnotationComposer get linkedContainerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> planIncomesRefs<T extends Object>(
    Expression<T> Function($$PlanIncomesTableAnnotationComposer a) f,
  ) {
    final $$PlanIncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.targetBranchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planBranchLimitsRefs<T extends Object>(
    Expression<T> Function($$PlanBranchLimitsTableAnnotationComposer a) f,
  ) {
    final $$PlanBranchLimitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.branchId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableAnnotationComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> categoryBranchMapRefs<T extends Object>(
    Expression<T> Function($$CategoryBranchMapTableAnnotationComposer a) f,
  ) {
    final $$CategoryBranchMapTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.categoryBranchMap,
          getReferencedColumn: (t) => t.branchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryBranchMapTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryBranchMap,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> notificationEventsRefs<T extends Object>(
    Expression<T> Function($$NotificationEventsTableAnnotationComposer a) f,
  ) {
    final $$NotificationEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationEvents,
          getReferencedColumn: (t) => t.branchId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$BranchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BranchesTable,
          BranchRecord,
          $$BranchesTableFilterComposer,
          $$BranchesTableOrderingComposer,
          $$BranchesTableAnnotationComposer,
          $$BranchesTableCreateCompanionBuilder,
          $$BranchesTableUpdateCompanionBuilder,
          (BranchRecord, $$BranchesTableReferences),
          BranchRecord,
          PrefetchHooks Function({
            bool linkedContainerId,
            bool planIncomesRefs,
            bool entriesRefs,
            bool planBranchLimitsRefs,
            bool categoryBranchMapRefs,
            bool notificationEventsRefs,
          })
        > {
  $$BranchesTableTableManager(_$AppDatabase db, $BranchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BranchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BranchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BranchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> limitMode = const Value.absent(),
                Value<int?> limitValue = const Value.absent(),
                Value<String?> linkedContainerId = const Value.absent(),
                Value<String> monthEndRule = const Value.absent(),
                Value<int> alertAtBp = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BranchesCompanion(
                id: id,
                name: name,
                icon: icon,
                color: color,
                kind: kind,
                limitMode: limitMode,
                limitValue: limitValue,
                linkedContainerId: linkedContainerId,
                monthEndRule: monthEndRule,
                alertAtBp: alertAtBp,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String icon,
                required String color,
                required String kind,
                required String limitMode,
                Value<int?> limitValue = const Value.absent(),
                Value<String?> linkedContainerId = const Value.absent(),
                Value<String> monthEndRule = const Value.absent(),
                Value<int> alertAtBp = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> isArchived = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BranchesCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                color: color,
                kind: kind,
                limitMode: limitMode,
                limitValue: limitValue,
                linkedContainerId: linkedContainerId,
                monthEndRule: monthEndRule,
                alertAtBp: alertAtBp,
                sortOrder: sortOrder,
                isArchived: isArchived,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BranchesTable, BranchRecord>(table),
                  $$BranchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                linkedContainerId = false,
                planIncomesRefs = false,
                entriesRefs = false,
                planBranchLimitsRefs = false,
                categoryBranchMapRefs = false,
                notificationEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planIncomesRefs) db.planIncomes,
                    if (entriesRefs) db.entries,
                    if (planBranchLimitsRefs) db.planBranchLimits,
                    if (categoryBranchMapRefs) db.categoryBranchMap,
                    if (notificationEventsRefs) db.notificationEvents,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (linkedContainerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.linkedContainerId,
                            referencedTable: $$BranchesTableReferences
                                ._linkedContainerIdTable(db),
                            referencedColumn: $$BranchesTableReferences
                                ._linkedContainerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planIncomesRefs)
                        await $_getPrefetchedDataByColumns<
                          BranchRecord,
                          $BranchesTable,
                          PlanIncomeRecord,
                          $PlanIncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BranchesTableReferences
                              ._planIncomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BranchesTableReferences(
                                db,
                                table,
                                p0,
                              ).planIncomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'target_branch_id',
                          typedResults: items,
                        ),
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          BranchRecord,
                          $BranchesTable,
                          EntryRecord,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BranchesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BranchesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'branch_id',
                          typedResults: items,
                        ),
                      if (planBranchLimitsRefs)
                        await $_getPrefetchedDataByColumns<
                          BranchRecord,
                          $BranchesTable,
                          PlanBranchLimitRecord,
                          $PlanBranchLimitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BranchesTableReferences
                              ._planBranchLimitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BranchesTableReferences(
                                db,
                                table,
                                p0,
                              ).planBranchLimitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'branch_id',
                          typedResults: items,
                        ),
                      if (categoryBranchMapRefs)
                        await $_getPrefetchedDataByColumns<
                          BranchRecord,
                          $BranchesTable,
                          CategoryBranchMapRecord,
                          $CategoryBranchMapTable
                        >(
                          currentTable: table,
                          referencedTable: $$BranchesTableReferences
                              ._categoryBranchMapRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BranchesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryBranchMapRefs,
                          currentColumn: 'id',
                          referencedColumn: 'branch_id',
                          typedResults: items,
                        ),
                      if (notificationEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          BranchRecord,
                          $BranchesTable,
                          NotificationEventRecord,
                          $NotificationEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BranchesTableReferences
                              ._notificationEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BranchesTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'branch_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BranchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BranchesTable,
      BranchRecord,
      $$BranchesTableFilterComposer,
      $$BranchesTableOrderingComposer,
      $$BranchesTableAnnotationComposer,
      $$BranchesTableCreateCompanionBuilder,
      $$BranchesTableUpdateCompanionBuilder,
      (BranchRecord, $$BranchesTableReferences),
      BranchRecord,
      PrefetchHooks Function({
        bool linkedContainerId,
        bool planIncomesRefs,
        bool entriesRefs,
        bool planBranchLimitsRefs,
        bool categoryBranchMapRefs,
        bool notificationEventsRefs,
      })
    >;
typedef $$MonthlyPlansTableCreateCompanionBuilder =
    MonthlyPlansCompanion Function({
      Value<String?> closingReport,
      Value<int> rulesVersion,
      required String id,
      required String periodStart,
      required String periodEnd,
      Value<int> totalIncome,
      Value<String> status,
      Value<DateTime?> closedAt,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MonthlyPlansTableUpdateCompanionBuilder =
    MonthlyPlansCompanion Function({
      Value<String?> closingReport,
      Value<int> rulesVersion,
      Value<String> id,
      Value<String> periodStart,
      Value<String> periodEnd,
      Value<int> totalIncome,
      Value<String> status,
      Value<DateTime?> closedAt,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$MonthlyPlansTableReferences
    extends
        BaseReferences<_$AppDatabase, $MonthlyPlansTable, MonthlyPlanRecord> {
  $$MonthlyPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PlanIncomesTable, List<PlanIncomeRecord>>
  _planIncomesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planIncomes,
    aliasName: 'monthly_plans__id__plan_incomes__plan_id',
  );

  $$PlanIncomesTableProcessedTableManager get planIncomesRefs {
    final manager = $$PlanIncomesTableTableManager(
      $_db,
      $_db.planIncomes,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planIncomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PlanBranchLimitsTable,
    List<PlanBranchLimitRecord>
  >
  _planBranchLimitsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planBranchLimits,
    aliasName: 'monthly_plans__id__plan_branch_limits__plan_id',
  );

  $$PlanBranchLimitsTableProcessedTableManager get planBranchLimitsRefs {
    final manager = $$PlanBranchLimitsTableTableManager(
      $_db,
      $_db.planBranchLimits,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _planBranchLimitsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $NotificationEventsTable,
    List<NotificationEventRecord>
  >
  _notificationEventsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.notificationEvents,
        aliasName: 'monthly_plans__id__notification_events__plan_id',
      );

  $$NotificationEventsTableProcessedTableManager get notificationEventsRefs {
    final manager = $$NotificationEventsTableTableManager(
      $_db,
      $_db.notificationEvents,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _notificationEventsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MonthlyPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get closingReport => $composableBuilder(
    column: $table.closingReport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get closedAt =>
      $composableBuilder(
        column: $table.closedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> planIncomesRefs(
    Expression<bool> Function($$PlanIncomesTableFilterComposer f) f,
  ) {
    final $$PlanIncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableFilterComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> planBranchLimitsRefs(
    Expression<bool> Function($$PlanBranchLimitsTableFilterComposer f) f,
  ) {
    final $$PlanBranchLimitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableFilterComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> notificationEventsRefs(
    Expression<bool> Function($$NotificationEventsTableFilterComposer f) f,
  ) {
    final $$NotificationEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.notificationEvents,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$NotificationEventsTableFilterComposer(
            $db: $db,
            $table: $db.notificationEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MonthlyPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get closingReport => $composableBuilder(
    column: $table.closingReport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get periodEnd => $composableBuilder(
    column: $table.periodEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get closedAt => $composableBuilder(
    column: $table.closedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyPlansTable> {
  $$MonthlyPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get closingReport => $composableBuilder(
    column: $table.closingReport,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rulesVersion => $composableBuilder(
    column: $table.rulesVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get periodStart => $composableBuilder(
    column: $table.periodStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get periodEnd =>
      $composableBuilder(column: $table.periodEnd, builder: (column) => column);

  GeneratedColumn<int> get totalIncome => $composableBuilder(
    column: $table.totalIncome,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get closedAt =>
      $composableBuilder(column: $table.closedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> planIncomesRefs<T extends Object>(
    Expression<T> Function($$PlanIncomesTableAnnotationComposer a) f,
  ) {
    final $$PlanIncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> planBranchLimitsRefs<T extends Object>(
    Expression<T> Function($$PlanBranchLimitsTableAnnotationComposer a) f,
  ) {
    final $$PlanBranchLimitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planBranchLimits,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanBranchLimitsTableAnnotationComposer(
            $db: $db,
            $table: $db.planBranchLimits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> notificationEventsRefs<T extends Object>(
    Expression<T> Function($$NotificationEventsTableAnnotationComposer a) f,
  ) {
    final $$NotificationEventsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.notificationEvents,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$NotificationEventsTableAnnotationComposer(
                $db: $db,
                $table: $db.notificationEvents,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$MonthlyPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyPlansTable,
          MonthlyPlanRecord,
          $$MonthlyPlansTableFilterComposer,
          $$MonthlyPlansTableOrderingComposer,
          $$MonthlyPlansTableAnnotationComposer,
          $$MonthlyPlansTableCreateCompanionBuilder,
          $$MonthlyPlansTableUpdateCompanionBuilder,
          (MonthlyPlanRecord, $$MonthlyPlansTableReferences),
          MonthlyPlanRecord,
          PrefetchHooks Function({
            bool planIncomesRefs,
            bool planBranchLimitsRefs,
            bool notificationEventsRefs,
          })
        > {
  $$MonthlyPlansTableTableManager(_$AppDatabase db, $MonthlyPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> closingReport = const Value.absent(),
                Value<int> rulesVersion = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> periodStart = const Value.absent(),
                Value<String> periodEnd = const Value.absent(),
                Value<int> totalIncome = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyPlansCompanion(
                closingReport: closingReport,
                rulesVersion: rulesVersion,
                id: id,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                status: status,
                closedAt: closedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> closingReport = const Value.absent(),
                Value<int> rulesVersion = const Value.absent(),
                required String id,
                required String periodStart,
                required String periodEnd,
                Value<int> totalIncome = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> closedAt = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MonthlyPlansCompanion.insert(
                closingReport: closingReport,
                rulesVersion: rulesVersion,
                id: id,
                periodStart: periodStart,
                periodEnd: periodEnd,
                totalIncome: totalIncome,
                status: status,
                closedAt: closedAt,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthlyPlansTable, MonthlyPlanRecord>(table),
                  $$MonthlyPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planIncomesRefs = false,
                planBranchLimitsRefs = false,
                notificationEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planIncomesRefs) db.planIncomes,
                    if (planBranchLimitsRefs) db.planBranchLimits,
                    if (notificationEventsRefs) db.notificationEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planIncomesRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRecord,
                          $MonthlyPlansTable,
                          PlanIncomeRecord,
                          $PlanIncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._planIncomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planIncomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (planBranchLimitsRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRecord,
                          $MonthlyPlansTable,
                          PlanBranchLimitRecord,
                          $PlanBranchLimitsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._planBranchLimitsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).planBranchLimitsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                      if (notificationEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          MonthlyPlanRecord,
                          $MonthlyPlansTable,
                          NotificationEventRecord,
                          $NotificationEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MonthlyPlansTableReferences
                              ._notificationEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MonthlyPlansTableReferences(
                                db,
                                table,
                                p0,
                              ).notificationEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MonthlyPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyPlansTable,
      MonthlyPlanRecord,
      $$MonthlyPlansTableFilterComposer,
      $$MonthlyPlansTableOrderingComposer,
      $$MonthlyPlansTableAnnotationComposer,
      $$MonthlyPlansTableCreateCompanionBuilder,
      $$MonthlyPlansTableUpdateCompanionBuilder,
      (MonthlyPlanRecord, $$MonthlyPlansTableReferences),
      MonthlyPlanRecord,
      PrefetchHooks Function({
        bool planIncomesRefs,
        bool planBranchLimitsRefs,
        bool notificationEventsRefs,
      })
    >;
typedef $$ReconciliationsTableCreateCompanionBuilder =
    ReconciliationsCompanion Function({
      required String id,
      required String containerId,
      required int expectedBalance,
      required int actualBalance,
      required int difference,
      required String reason,
      Value<String?> note,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ReconciliationsTableUpdateCompanionBuilder =
    ReconciliationsCompanion Function({
      Value<String> id,
      Value<String> containerId,
      Value<int> expectedBalance,
      Value<int> actualBalance,
      Value<int> difference,
      Value<String> reason,
      Value<String?> note,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ReconciliationsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ReconciliationsTable,
          ReconciliationRecord
        > {
  $$ReconciliationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContainersTable _containerIdTable(_$AppDatabase db) => db.containers
      .createAlias('reconciliations__container_id__containers__id');

  $$ContainersTableProcessedTableManager get containerId {
    final $_column = $_itemColumn<String>('container_id')!;

    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_containerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRecord>>
  _entriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'reconciliations__id__entries__reconciliation_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager($_db, $_db.entries).filter(
      (f) => f.reconciliationId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReconciliationsTableFilterComposer
    extends Composer<_$AppDatabase, $ReconciliationsTable> {
  $$ReconciliationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedBalance => $composableBuilder(
    column: $table.expectedBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualBalance => $composableBuilder(
    column: $table.actualBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ContainersTableFilterComposer get containerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.reconciliationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReconciliationsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReconciliationsTable> {
  $$ReconciliationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedBalance => $composableBuilder(
    column: $table.expectedBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualBalance => $composableBuilder(
    column: $table.actualBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContainersTableOrderingComposer get containerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReconciliationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReconciliationsTable> {
  $$ReconciliationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get expectedBalance => $composableBuilder(
    column: $table.expectedBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualBalance => $composableBuilder(
    column: $table.actualBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get difference => $composableBuilder(
    column: $table.difference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ContainersTableAnnotationComposer get containerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.reconciliationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReconciliationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReconciliationsTable,
          ReconciliationRecord,
          $$ReconciliationsTableFilterComposer,
          $$ReconciliationsTableOrderingComposer,
          $$ReconciliationsTableAnnotationComposer,
          $$ReconciliationsTableCreateCompanionBuilder,
          $$ReconciliationsTableUpdateCompanionBuilder,
          (ReconciliationRecord, $$ReconciliationsTableReferences),
          ReconciliationRecord,
          PrefetchHooks Function({bool containerId, bool entriesRefs})
        > {
  $$ReconciliationsTableTableManager(
    _$AppDatabase db,
    $ReconciliationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReconciliationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReconciliationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReconciliationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> containerId = const Value.absent(),
                Value<int> expectedBalance = const Value.absent(),
                Value<int> actualBalance = const Value.absent(),
                Value<int> difference = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationsCompanion(
                id: id,
                containerId: containerId,
                expectedBalance: expectedBalance,
                actualBalance: actualBalance,
                difference: difference,
                reason: reason,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String containerId,
                required int expectedBalance,
                required int actualBalance,
                required int difference,
                required String reason,
                Value<String?> note = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ReconciliationsCompanion.insert(
                id: id,
                containerId: containerId,
                expectedBalance: expectedBalance,
                actualBalance: actualBalance,
                difference: difference,
                reason: reason,
                note: note,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReconciliationsTable, ReconciliationRecord>(
                    table,
                  ),
                  $$ReconciliationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({containerId = false, entriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (entriesRefs) db.entries],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (containerId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.containerId,
                        referencedTable: $$ReconciliationsTableReferences
                            ._containerIdTable(db),
                        referencedColumn: $$ReconciliationsTableReferences
                            ._containerIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (entriesRefs)
                    await $_getPrefetchedDataByColumns<
                      ReconciliationRecord,
                      $ReconciliationsTable,
                      EntryRecord,
                      $EntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReconciliationsTableReferences
                          ._entriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ReconciliationsTableReferences(
                            db,
                            table,
                            p0,
                          ).entriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reconciliation_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReconciliationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReconciliationsTable,
      ReconciliationRecord,
      $$ReconciliationsTableFilterComposer,
      $$ReconciliationsTableOrderingComposer,
      $$ReconciliationsTableAnnotationComposer,
      $$ReconciliationsTableCreateCompanionBuilder,
      $$ReconciliationsTableUpdateCompanionBuilder,
      (ReconciliationRecord, $$ReconciliationsTableReferences),
      ReconciliationRecord,
      PrefetchHooks Function({bool containerId, bool entriesRefs})
    >;
typedef $$PlanIncomesTableCreateCompanionBuilder =
    PlanIncomesCompanion Function({
      required String id,
      required String planId,
      required String entryId,
      required int amount,
      Value<String> distribution,
      Value<String?> targetBranchId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$PlanIncomesTableUpdateCompanionBuilder =
    PlanIncomesCompanion Function({
      Value<String> id,
      Value<String> planId,
      Value<String> entryId,
      Value<int> amount,
      Value<String> distribution,
      Value<String?> targetBranchId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$PlanIncomesTableReferences
    extends BaseReferences<_$AppDatabase, $PlanIncomesTable, PlanIncomeRecord> {
  $$PlanIncomesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MonthlyPlansTable _planIdTable(_$AppDatabase db) =>
      db.monthlyPlans.createAlias('plan_incomes__plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $EntriesTable _entryIdTable(_$AppDatabase db) =>
      db.entries.createAlias('plan_incomes__entry_id__entries__id');

  $$EntriesTableProcessedTableManager get entryId {
    final $_column = $_itemColumn<String>('entry_id')!;

    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_entryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BranchesTable _targetBranchIdTable(_$AppDatabase db) =>
      db.branches.createAlias('plan_incomes__target_branch_id__branches__id');

  $$BranchesTableProcessedTableManager? get targetBranchId {
    final $_column = $_itemColumn<String>('target_branch_id');
    if ($_column == null) return null;
    final manager = $$BranchesTableTableManager(
      $_db,
      $_db.branches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_targetBranchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$EntriesTable, List<EntryRecord>>
  _entriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.entries,
    aliasName: 'plan_incomes__id__entries__plan_income_id',
  );

  $$EntriesTableProcessedTableManager get entriesRefs {
    final manager = $$EntriesTableTableManager(
      $_db,
      $_db.entries,
    ).filter((f) => f.planIncomeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_entriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlanIncomesTableFilterComposer
    extends Composer<_$AppDatabase, $PlanIncomesTable> {
  $$PlanIncomesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$MonthlyPlansTableFilterComposer get planId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableFilterComposer get entryId {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableFilterComposer get targetBranchId {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetBranchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> entriesRefs(
    Expression<bool> Function($$EntriesTableFilterComposer f) f,
  ) {
    final $$EntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.planIncomeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableFilterComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanIncomesTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanIncomesTable> {
  $$PlanIncomesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$MonthlyPlansTableOrderingComposer get planId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableOrderingComposer get entryId {
    final $$EntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableOrderingComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableOrderingComposer get targetBranchId {
    final $$BranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetBranchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableOrderingComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanIncomesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanIncomesTable> {
  $$PlanIncomesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get distribution => $composableBuilder(
    column: $table.distribution,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$MonthlyPlansTableAnnotationComposer get planId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$EntriesTableAnnotationComposer get entryId {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.entryId,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableAnnotationComposer get targetBranchId {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.targetBranchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> entriesRefs<T extends Object>(
    Expression<T> Function($$EntriesTableAnnotationComposer a) f,
  ) {
    final $$EntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.entries,
      getReferencedColumn: (t) => t.planIncomeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.entries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlanIncomesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanIncomesTable,
          PlanIncomeRecord,
          $$PlanIncomesTableFilterComposer,
          $$PlanIncomesTableOrderingComposer,
          $$PlanIncomesTableAnnotationComposer,
          $$PlanIncomesTableCreateCompanionBuilder,
          $$PlanIncomesTableUpdateCompanionBuilder,
          (PlanIncomeRecord, $$PlanIncomesTableReferences),
          PlanIncomeRecord,
          PrefetchHooks Function({
            bool planId,
            bool entryId,
            bool targetBranchId,
            bool entriesRefs,
          })
        > {
  $$PlanIncomesTableTableManager(_$AppDatabase db, $PlanIncomesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanIncomesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanIncomesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanIncomesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> entryId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> distribution = const Value.absent(),
                Value<String?> targetBranchId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanIncomesCompanion(
                id: id,
                planId: planId,
                entryId: entryId,
                amount: amount,
                distribution: distribution,
                targetBranchId: targetBranchId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required String entryId,
                required int amount,
                Value<String> distribution = const Value.absent(),
                Value<String?> targetBranchId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanIncomesCompanion.insert(
                id: id,
                planId: planId,
                entryId: entryId,
                amount: amount,
                distribution: distribution,
                targetBranchId: targetBranchId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanIncomesTable, PlanIncomeRecord>(table),
                  $$PlanIncomesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                entryId = false,
                targetBranchId = false,
                entriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (entriesRefs) db.entries],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanIncomesTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanIncomesTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (entryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.entryId,
                            referencedTable: $$PlanIncomesTableReferences
                                ._entryIdTable(db),
                            referencedColumn: $$PlanIncomesTableReferences
                                ._entryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (targetBranchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.targetBranchId,
                            referencedTable: $$PlanIncomesTableReferences
                                ._targetBranchIdTable(db),
                            referencedColumn: $$PlanIncomesTableReferences
                                ._targetBranchIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (entriesRefs)
                        await $_getPrefetchedDataByColumns<
                          PlanIncomeRecord,
                          $PlanIncomesTable,
                          EntryRecord,
                          $EntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PlanIncomesTableReferences
                              ._entriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PlanIncomesTableReferences(
                                db,
                                table,
                                p0,
                              ).entriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'plan_income_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PlanIncomesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanIncomesTable,
      PlanIncomeRecord,
      $$PlanIncomesTableFilterComposer,
      $$PlanIncomesTableOrderingComposer,
      $$PlanIncomesTableAnnotationComposer,
      $$PlanIncomesTableCreateCompanionBuilder,
      $$PlanIncomesTableUpdateCompanionBuilder,
      (PlanIncomeRecord, $$PlanIncomesTableReferences),
      PlanIncomeRecord,
      PrefetchHooks Function({
        bool planId,
        bool entryId,
        bool targetBranchId,
        bool entriesRefs,
      })
    >;
typedef $$EntriesTableCreateCompanionBuilder = EntriesCompanion Function({
  Value<String> coverage,
  Value<int> itemExtra,
  Value<String?> installment,
  required String id,
  required String containerId,
  required String kind,
  required int amount,
  required String title,
  Value<String?> categoryId,
  Value<String?> branchId,
  Value<String?> planIncomeId,
  Value<String?> note,
  required DateTime occurredAt,
  Value<String?> transferGroupId,
  Value<String?> reconciliationId,
  Value<String?> attachmentPath,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$EntriesTableUpdateCompanionBuilder = EntriesCompanion Function({
  Value<String> coverage,
  Value<int> itemExtra,
  Value<String?> installment,
  Value<String> id,
  Value<String> containerId,
  Value<String> kind,
  Value<int> amount,
  Value<String> title,
  Value<String?> categoryId,
  Value<String?> branchId,
  Value<String?> planIncomeId,
  Value<String?> note,
  Value<DateTime> occurredAt,
  Value<String?> transferGroupId,
  Value<String?> reconciliationId,
  Value<String?> attachmentPath,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$EntriesTableReferences
    extends BaseReferences<_$AppDatabase, $EntriesTable, EntryRecord> {
  $$EntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ContainersTable _containerIdTable(_$AppDatabase db) =>
      db.containers.createAlias('entries__container_id__containers__id');

  $$ContainersTableProcessedTableManager get containerId {
    final $_column = $_itemColumn<String>('container_id')!;

    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_containerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('entries__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BranchesTable _branchIdTable(_$AppDatabase db) =>
      db.branches.createAlias('entries__branch_id__branches__id');

  $$BranchesTableProcessedTableManager? get branchId {
    final $_column = $_itemColumn<String>('branch_id');
    if ($_column == null) return null;
    final manager = $$BranchesTableTableManager(
      $_db,
      $_db.branches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_branchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PlanIncomesTable _planIncomeIdTable(_$AppDatabase db) =>
      db.planIncomes.createAlias('entries__plan_income_id__plan_incomes__id');

  $$PlanIncomesTableProcessedTableManager? get planIncomeId {
    final $_column = $_itemColumn<String>('plan_income_id');
    if ($_column == null) return null;
    final manager = $$PlanIncomesTableTableManager(
      $_db,
      $_db.planIncomes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIncomeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ReconciliationsTable _reconciliationIdTable(_$AppDatabase db) => db
      .reconciliations
      .createAlias('entries__reconciliation_id__reconciliations__id');

  $$ReconciliationsTableProcessedTableManager? get reconciliationId {
    final $_column = $_itemColumn<String>('reconciliation_id');
    if ($_column == null) return null;
    final manager = $$ReconciliationsTableTableManager(
      $_db,
      $_db.reconciliations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_reconciliationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PlanIncomesTable, List<PlanIncomeRecord>>
  _planIncomesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.planIncomes,
    aliasName: 'entries__id__plan_incomes__entry_id',
  );

  $$PlanIncomesTableProcessedTableManager get planIncomesRefs {
    final manager = $$PlanIncomesTableTableManager(
      $_db,
      $_db.planIncomes,
    ).filter((f) => f.entryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_planIncomesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EntriesTableFilterComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get coverage => $composableBuilder(
    column: $table.coverage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemExtra => $composableBuilder(
    column: $table.itemExtra,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get transferGroupId => $composableBuilder(
    column: $table.transferGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attachmentPath => $composableBuilder(
    column: $table.attachmentPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get deletedAt =>
      $composableBuilder(
        column: $table.deletedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ContainersTableFilterComposer get containerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableFilterComposer get branchId {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanIncomesTableFilterComposer get planIncomeId {
    final $$PlanIncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planIncomeId,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableFilterComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReconciliationsTableFilterComposer get reconciliationId {
    final $$ReconciliationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reconciliationId,
      referencedTable: $db.reconciliations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReconciliationsTableFilterComposer(
            $db: $db,
            $table: $db.reconciliations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> planIncomesRefs(
    Expression<bool> Function($$PlanIncomesTableFilterComposer f) f,
  ) {
    final $$PlanIncomesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableFilterComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get coverage => $composableBuilder(
    column: $table.coverage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemExtra => $composableBuilder(
    column: $table.itemExtra,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transferGroupId => $composableBuilder(
    column: $table.transferGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attachmentPath => $composableBuilder(
    column: $table.attachmentPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContainersTableOrderingComposer get containerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableOrderingComposer get branchId {
    final $$BranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableOrderingComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanIncomesTableOrderingComposer get planIncomeId {
    final $$PlanIncomesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planIncomeId,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableOrderingComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReconciliationsTableOrderingComposer get reconciliationId {
    final $$ReconciliationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reconciliationId,
      referencedTable: $db.reconciliations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReconciliationsTableOrderingComposer(
            $db: $db,
            $table: $db.reconciliations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EntriesTable> {
  $$EntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get coverage =>
      $composableBuilder(column: $table.coverage, builder: (column) => column);

  GeneratedColumn<int> get itemExtra =>
      $composableBuilder(column: $table.itemExtra, builder: (column) => column);

  GeneratedColumn<String> get installment => $composableBuilder(
    column: $table.installment,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get occurredAt =>
      $composableBuilder(
        column: $table.occurredAt,
        builder: (column) => column,
      );

  GeneratedColumn<String> get transferGroupId => $composableBuilder(
    column: $table.transferGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attachmentPath => $composableBuilder(
    column: $table.attachmentPath,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime?, int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$ContainersTableAnnotationComposer get containerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableAnnotationComposer get branchId {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PlanIncomesTableAnnotationComposer get planIncomeId {
    final $$PlanIncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planIncomeId,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ReconciliationsTableAnnotationComposer get reconciliationId {
    final $$ReconciliationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.reconciliationId,
      referencedTable: $db.reconciliations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReconciliationsTableAnnotationComposer(
            $db: $db,
            $table: $db.reconciliations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> planIncomesRefs<T extends Object>(
    Expression<T> Function($$PlanIncomesTableAnnotationComposer a) f,
  ) {
    final $$PlanIncomesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.planIncomes,
      getReferencedColumn: (t) => t.entryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlanIncomesTableAnnotationComposer(
            $db: $db,
            $table: $db.planIncomes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EntriesTable,
          EntryRecord,
          $$EntriesTableFilterComposer,
          $$EntriesTableOrderingComposer,
          $$EntriesTableAnnotationComposer,
          $$EntriesTableCreateCompanionBuilder,
          $$EntriesTableUpdateCompanionBuilder,
          (EntryRecord, $$EntriesTableReferences),
          EntryRecord,
          PrefetchHooks Function({
            bool containerId,
            bool categoryId,
            bool branchId,
            bool planIncomeId,
            bool reconciliationId,
            bool planIncomesRefs,
          })
        > {
  $$EntriesTableTableManager(_$AppDatabase db, $EntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> coverage = const Value.absent(),
                Value<int> itemExtra = const Value.absent(),
                Value<String?> installment = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> containerId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> branchId = const Value.absent(),
                Value<String?> planIncomeId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String?> transferGroupId = const Value.absent(),
                Value<String?> reconciliationId = const Value.absent(),
                Value<String?> attachmentPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion(
                coverage: coverage,
                itemExtra: itemExtra,
                installment: installment,
                id: id,
                containerId: containerId,
                kind: kind,
                amount: amount,
                title: title,
                categoryId: categoryId,
                branchId: branchId,
                planIncomeId: planIncomeId,
                note: note,
                occurredAt: occurredAt,
                transferGroupId: transferGroupId,
                reconciliationId: reconciliationId,
                attachmentPath: attachmentPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> coverage = const Value.absent(),
                Value<int> itemExtra = const Value.absent(),
                Value<String?> installment = const Value.absent(),
                required String id,
                required String containerId,
                required String kind,
                required int amount,
                required String title,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> branchId = const Value.absent(),
                Value<String?> planIncomeId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                required DateTime occurredAt,
                Value<String?> transferGroupId = const Value.absent(),
                Value<String?> reconciliationId = const Value.absent(),
                Value<String?> attachmentPath = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntriesCompanion.insert(
                coverage: coverage,
                itemExtra: itemExtra,
                installment: installment,
                id: id,
                containerId: containerId,
                kind: kind,
                amount: amount,
                title: title,
                categoryId: categoryId,
                branchId: branchId,
                planIncomeId: planIncomeId,
                note: note,
                occurredAt: occurredAt,
                transferGroupId: transferGroupId,
                reconciliationId: reconciliationId,
                attachmentPath: attachmentPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntriesTable, EntryRecord>(table),
                  $$EntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                containerId = false,
                categoryId = false,
                branchId = false,
                planIncomeId = false,
                reconciliationId = false,
                planIncomesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (planIncomesRefs) db.planIncomes,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (containerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.containerId,
                            referencedTable: $$EntriesTableReferences
                                ._containerIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._containerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$EntriesTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (branchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.branchId,
                            referencedTable: $$EntriesTableReferences
                                ._branchIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._branchIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planIncomeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planIncomeId,
                            referencedTable: $$EntriesTableReferences
                                ._planIncomeIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._planIncomeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (reconciliationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.reconciliationId,
                            referencedTable: $$EntriesTableReferences
                                ._reconciliationIdTable(db),
                            referencedColumn: $$EntriesTableReferences
                                ._reconciliationIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (planIncomesRefs)
                        await $_getPrefetchedDataByColumns<
                          EntryRecord,
                          $EntriesTable,
                          PlanIncomeRecord,
                          $PlanIncomesTable
                        >(
                          currentTable: table,
                          referencedTable: $$EntriesTableReferences
                              ._planIncomesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$EntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).planIncomesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$EntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EntriesTable,
      EntryRecord,
      $$EntriesTableFilterComposer,
      $$EntriesTableOrderingComposer,
      $$EntriesTableAnnotationComposer,
      $$EntriesTableCreateCompanionBuilder,
      $$EntriesTableUpdateCompanionBuilder,
      (EntryRecord, $$EntriesTableReferences),
      EntryRecord,
      PrefetchHooks Function({
        bool containerId,
        bool categoryId,
        bool branchId,
        bool planIncomeId,
        bool reconciliationId,
        bool planIncomesRefs,
      })
    >;
typedef $$PlanBranchLimitsTableCreateCompanionBuilder =
    PlanBranchLimitsCompanion Function({
      Value<String> schedule,
      Value<String?> carrySpec,
      Value<int> sumItems,
      Value<String> name,
      Value<String> icon,
      Value<String> color,
      Value<String> kind,
      Value<String?> linkedContainerId,
      Value<String> monthEndRule,
      Value<int> alertAtBp,
      required String id,
      required String planId,
      required String branchId,
      Value<int> sortOrder,
      required String limitMode,
      Value<int?> limitValue,
      Value<int> computedLimit,
      Value<int> carriedIn,
      Value<int> effectiveLimit,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PlanBranchLimitsTableUpdateCompanionBuilder =
    PlanBranchLimitsCompanion Function({
      Value<String> schedule,
      Value<String?> carrySpec,
      Value<int> sumItems,
      Value<String> name,
      Value<String> icon,
      Value<String> color,
      Value<String> kind,
      Value<String?> linkedContainerId,
      Value<String> monthEndRule,
      Value<int> alertAtBp,
      Value<String> id,
      Value<String> planId,
      Value<String> branchId,
      Value<int> sortOrder,
      Value<String> limitMode,
      Value<int?> limitValue,
      Value<int> computedLimit,
      Value<int> carriedIn,
      Value<int> effectiveLimit,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$PlanBranchLimitsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $PlanBranchLimitsTable,
          PlanBranchLimitRecord
        > {
  $$PlanBranchLimitsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ContainersTable _linkedContainerIdTable(_$AppDatabase db) => db
      .containers
      .createAlias('plan_branch_limits__linked_container_id__containers__id');

  $$ContainersTableProcessedTableManager? get linkedContainerId {
    final $_column = $_itemColumn<String>('linked_container_id');
    if ($_column == null) return null;
    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_linkedContainerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MonthlyPlansTable _planIdTable(_$AppDatabase db) => db.monthlyPlans
      .createAlias('plan_branch_limits__plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BranchesTable _branchIdTable(_$AppDatabase db) =>
      db.branches.createAlias('plan_branch_limits__branch_id__branches__id');

  $$BranchesTableProcessedTableManager get branchId {
    final $_column = $_itemColumn<String>('branch_id')!;

    final manager = $$BranchesTableTableManager(
      $_db,
      $_db.branches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_branchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PlanBranchLimitsTableFilterComposer
    extends Composer<_$AppDatabase, $PlanBranchLimitsTable> {
  $$PlanBranchLimitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get carrySpec => $composableBuilder(
    column: $table.carrySpec,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sumItems => $composableBuilder(
    column: $table.sumItems,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alertAtBp => $composableBuilder(
    column: $table.alertAtBp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get limitMode => $composableBuilder(
    column: $table.limitMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get computedLimit => $composableBuilder(
    column: $table.computedLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carriedIn => $composableBuilder(
    column: $table.carriedIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get effectiveLimit => $composableBuilder(
    column: $table.effectiveLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get createdAt =>
      $composableBuilder(
        column: $table.createdAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$ContainersTableFilterComposer get linkedContainerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableFilterComposer get planId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableFilterComposer get branchId {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBranchLimitsTableOrderingComposer
    extends Composer<_$AppDatabase, $PlanBranchLimitsTable> {
  $$PlanBranchLimitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get carrySpec => $composableBuilder(
    column: $table.carrySpec,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sumItems => $composableBuilder(
    column: $table.sumItems,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alertAtBp => $composableBuilder(
    column: $table.alertAtBp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get limitMode => $composableBuilder(
    column: $table.limitMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get computedLimit => $composableBuilder(
    column: $table.computedLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carriedIn => $composableBuilder(
    column: $table.carriedIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get effectiveLimit => $composableBuilder(
    column: $table.effectiveLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ContainersTableOrderingComposer get linkedContainerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableOrderingComposer get planId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableOrderingComposer get branchId {
    final $$BranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableOrderingComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBranchLimitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlanBranchLimitsTable> {
  $$PlanBranchLimitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumn<String> get carrySpec =>
      $composableBuilder(column: $table.carrySpec, builder: (column) => column);

  GeneratedColumn<int> get sumItems =>
      $composableBuilder(column: $table.sumItems, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get monthEndRule => $composableBuilder(
    column: $table.monthEndRule,
    builder: (column) => column,
  );

  GeneratedColumn<int> get alertAtBp =>
      $composableBuilder(column: $table.alertAtBp, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get limitMode =>
      $composableBuilder(column: $table.limitMode, builder: (column) => column);

  GeneratedColumn<int> get limitValue => $composableBuilder(
    column: $table.limitValue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get computedLimit => $composableBuilder(
    column: $table.computedLimit,
    builder: (column) => column,
  );

  GeneratedColumn<int> get carriedIn =>
      $composableBuilder(column: $table.carriedIn, builder: (column) => column);

  GeneratedColumn<int> get effectiveLimit => $composableBuilder(
    column: $table.effectiveLimit,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime, int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ContainersTableAnnotationComposer get linkedContainerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.linkedContainerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableAnnotationComposer get planId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableAnnotationComposer get branchId {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PlanBranchLimitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlanBranchLimitsTable,
          PlanBranchLimitRecord,
          $$PlanBranchLimitsTableFilterComposer,
          $$PlanBranchLimitsTableOrderingComposer,
          $$PlanBranchLimitsTableAnnotationComposer,
          $$PlanBranchLimitsTableCreateCompanionBuilder,
          $$PlanBranchLimitsTableUpdateCompanionBuilder,
          (PlanBranchLimitRecord, $$PlanBranchLimitsTableReferences),
          PlanBranchLimitRecord,
          PrefetchHooks Function({
            bool linkedContainerId,
            bool planId,
            bool branchId,
          })
        > {
  $$PlanBranchLimitsTableTableManager(
    _$AppDatabase db,
    $PlanBranchLimitsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlanBranchLimitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlanBranchLimitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlanBranchLimitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> schedule = const Value.absent(),
                Value<String?> carrySpec = const Value.absent(),
                Value<int> sumItems = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> linkedContainerId = const Value.absent(),
                Value<String> monthEndRule = const Value.absent(),
                Value<int> alertAtBp = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> limitMode = const Value.absent(),
                Value<int?> limitValue = const Value.absent(),
                Value<int> computedLimit = const Value.absent(),
                Value<int> carriedIn = const Value.absent(),
                Value<int> effectiveLimit = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlanBranchLimitsCompanion(
                schedule: schedule,
                carrySpec: carrySpec,
                sumItems: sumItems,
                name: name,
                icon: icon,
                color: color,
                kind: kind,
                linkedContainerId: linkedContainerId,
                monthEndRule: monthEndRule,
                alertAtBp: alertAtBp,
                id: id,
                planId: planId,
                branchId: branchId,
                sortOrder: sortOrder,
                limitMode: limitMode,
                limitValue: limitValue,
                computedLimit: computedLimit,
                carriedIn: carriedIn,
                effectiveLimit: effectiveLimit,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> schedule = const Value.absent(),
                Value<String?> carrySpec = const Value.absent(),
                Value<int> sumItems = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<String> color = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> linkedContainerId = const Value.absent(),
                Value<String> monthEndRule = const Value.absent(),
                Value<int> alertAtBp = const Value.absent(),
                required String id,
                required String planId,
                required String branchId,
                Value<int> sortOrder = const Value.absent(),
                required String limitMode,
                Value<int?> limitValue = const Value.absent(),
                Value<int> computedLimit = const Value.absent(),
                Value<int> carriedIn = const Value.absent(),
                Value<int> effectiveLimit = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlanBranchLimitsCompanion.insert(
                schedule: schedule,
                carrySpec: carrySpec,
                sumItems: sumItems,
                name: name,
                icon: icon,
                color: color,
                kind: kind,
                linkedContainerId: linkedContainerId,
                monthEndRule: monthEndRule,
                alertAtBp: alertAtBp,
                id: id,
                planId: planId,
                branchId: branchId,
                sortOrder: sortOrder,
                limitMode: limitMode,
                limitValue: limitValue,
                computedLimit: computedLimit,
                carriedIn: carriedIn,
                effectiveLimit: effectiveLimit,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlanBranchLimitsTable, PlanBranchLimitRecord>(
                    table,
                  ),
                  $$PlanBranchLimitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({linkedContainerId = false, planId = false, branchId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (linkedContainerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.linkedContainerId,
                            referencedTable: $$PlanBranchLimitsTableReferences
                                ._linkedContainerIdTable(db),
                            referencedColumn: $$PlanBranchLimitsTableReferences
                                ._linkedContainerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$PlanBranchLimitsTableReferences
                                ._planIdTable(db),
                            referencedColumn: $$PlanBranchLimitsTableReferences
                                ._planIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (branchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.branchId,
                            referencedTable: $$PlanBranchLimitsTableReferences
                                ._branchIdTable(db),
                            referencedColumn: $$PlanBranchLimitsTableReferences
                                ._branchIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$PlanBranchLimitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlanBranchLimitsTable,
      PlanBranchLimitRecord,
      $$PlanBranchLimitsTableFilterComposer,
      $$PlanBranchLimitsTableOrderingComposer,
      $$PlanBranchLimitsTableAnnotationComposer,
      $$PlanBranchLimitsTableCreateCompanionBuilder,
      $$PlanBranchLimitsTableUpdateCompanionBuilder,
      (PlanBranchLimitRecord, $$PlanBranchLimitsTableReferences),
      PlanBranchLimitRecord,
      PrefetchHooks Function({
        bool linkedContainerId,
        bool planId,
        bool branchId,
      })
    >;
typedef $$CategoryBranchMapTableCreateCompanionBuilder =
    CategoryBranchMapCompanion Function({
      required String categoryId,
      required String branchId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CategoryBranchMapTableUpdateCompanionBuilder =
    CategoryBranchMapCompanion Function({
      Value<String> categoryId,
      Value<String> branchId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$CategoryBranchMapTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CategoryBranchMapTable,
          CategoryBranchMapRecord
        > {
  $$CategoryBranchMapTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('category_branch_map__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<String>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BranchesTable _branchIdTable(_$AppDatabase db) =>
      db.branches.createAlias('category_branch_map__branch_id__branches__id');

  $$BranchesTableProcessedTableManager get branchId {
    final $_column = $_itemColumn<String>('branch_id')!;

    final manager = $$BranchesTableTableManager(
      $_db,
      $_db.branches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_branchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoryBranchMapTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryBranchMapTable> {
  $$CategoryBranchMapTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableFilterComposer get branchId {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryBranchMapTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryBranchMapTable> {
  $$CategoryBranchMapTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableOrderingComposer get branchId {
    final $$BranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableOrderingComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryBranchMapTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryBranchMapTable> {
  $$CategoryBranchMapTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BranchesTableAnnotationComposer get branchId {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryBranchMapTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryBranchMapTable,
          CategoryBranchMapRecord,
          $$CategoryBranchMapTableFilterComposer,
          $$CategoryBranchMapTableOrderingComposer,
          $$CategoryBranchMapTableAnnotationComposer,
          $$CategoryBranchMapTableCreateCompanionBuilder,
          $$CategoryBranchMapTableUpdateCompanionBuilder,
          (CategoryBranchMapRecord, $$CategoryBranchMapTableReferences),
          CategoryBranchMapRecord,
          PrefetchHooks Function({bool categoryId, bool branchId})
        > {
  $$CategoryBranchMapTableTableManager(
    _$AppDatabase db,
    $CategoryBranchMapTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryBranchMapTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryBranchMapTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryBranchMapTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> categoryId = const Value.absent(),
                Value<String> branchId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryBranchMapCompanion(
                categoryId: categoryId,
                branchId: branchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String categoryId,
                required String branchId,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CategoryBranchMapCompanion.insert(
                categoryId: categoryId,
                branchId: branchId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryBranchMapTable, CategoryBranchMapRecord>(
                    table,
                  ),
                  $$CategoryBranchMapTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false, branchId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$CategoryBranchMapTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$CategoryBranchMapTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (branchId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.branchId,
                        referencedTable: $$CategoryBranchMapTableReferences
                            ._branchIdTable(db),
                        referencedColumn: $$CategoryBranchMapTableReferences
                            ._branchIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CategoryBranchMapTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryBranchMapTable,
      CategoryBranchMapRecord,
      $$CategoryBranchMapTableFilterComposer,
      $$CategoryBranchMapTableOrderingComposer,
      $$CategoryBranchMapTableAnnotationComposer,
      $$CategoryBranchMapTableCreateCompanionBuilder,
      $$CategoryBranchMapTableUpdateCompanionBuilder,
      (CategoryBranchMapRecord, $$CategoryBranchMapTableReferences),
      CategoryBranchMapRecord,
      PrefetchHooks Function({bool categoryId, bool branchId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<String> defaultCurrency,
  Value<int> monthStartDay,
  Value<int> rebalanceReminderDays,
  Value<int> hideBalances,
  Value<int> lockEnabled,
  Value<String> themeMode,
  required DateTime updatedAt,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<String> defaultCurrency,
  Value<int> monthStartDay,
  Value<int> rebalanceReminderDays,
  Value<int> hideBalances,
  Value<int> lockEnabled,
  Value<String> themeMode,
  Value<DateTime> updatedAt,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultCurrency => $composableBuilder(
    column: $table.defaultCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rebalanceReminderDays => $composableBuilder(
    column: $table.rebalanceReminderDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hideBalances => $composableBuilder(
    column: $table.hideBalances,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lockEnabled => $composableBuilder(
    column: $table.lockEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get updatedAt =>
      $composableBuilder(
        column: $table.updatedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultCurrency => $composableBuilder(
    column: $table.defaultCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rebalanceReminderDays => $composableBuilder(
    column: $table.rebalanceReminderDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hideBalances => $composableBuilder(
    column: $table.hideBalances,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lockEnabled => $composableBuilder(
    column: $table.lockEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get defaultCurrency => $composableBuilder(
    column: $table.defaultCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthStartDay => $composableBuilder(
    column: $table.monthStartDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rebalanceReminderDays => $composableBuilder(
    column: $table.rebalanceReminderDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hideBalances => $composableBuilder(
    column: $table.hideBalances,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lockEnabled => $composableBuilder(
    column: $table.lockEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          SettingsRecord,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            SettingsRecord,
            BaseReferences<_$AppDatabase, $SettingsTable, SettingsRecord>,
          ),
          SettingsRecord,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> defaultCurrency = const Value.absent(),
                Value<int> monthStartDay = const Value.absent(),
                Value<int> rebalanceReminderDays = const Value.absent(),
                Value<int> hideBalances = const Value.absent(),
                Value<int> lockEnabled = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                defaultCurrency: defaultCurrency,
                monthStartDay: monthStartDay,
                rebalanceReminderDays: rebalanceReminderDays,
                hideBalances: hideBalances,
                lockEnabled: lockEnabled,
                themeMode: themeMode,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> defaultCurrency = const Value.absent(),
                Value<int> monthStartDay = const Value.absent(),
                Value<int> rebalanceReminderDays = const Value.absent(),
                Value<int> hideBalances = const Value.absent(),
                Value<int> lockEnabled = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                required DateTime updatedAt,
              }) => SettingsCompanion.insert(
                id: id,
                defaultCurrency: defaultCurrency,
                monthStartDay: monthStartDay,
                rebalanceReminderDays: rebalanceReminderDays,
                hideBalances: hideBalances,
                lockEnabled: lockEnabled,
                themeMode: themeMode,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, SettingsRecord>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, SettingsRecord>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      SettingsRecord,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        SettingsRecord,
        BaseReferences<_$AppDatabase, $SettingsTable, SettingsRecord>,
      ),
      SettingsRecord,
      PrefetchHooks Function()
    >;
typedef $$NotificationEventsTableCreateCompanionBuilder =
    NotificationEventsCompanion Function({
      required String id,
      required String eventType,
      Value<String?> branchId,
      Value<String?> planId,
      Value<String?> containerId,
      required DateTime firedAt,
      Value<int> rowid,
    });
typedef $$NotificationEventsTableUpdateCompanionBuilder =
    NotificationEventsCompanion Function({
      Value<String> id,
      Value<String> eventType,
      Value<String?> branchId,
      Value<String?> planId,
      Value<String?> containerId,
      Value<DateTime> firedAt,
      Value<int> rowid,
    });

final class $$NotificationEventsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $NotificationEventsTable,
          NotificationEventRecord
        > {
  $$NotificationEventsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BranchesTable _branchIdTable(_$AppDatabase db) =>
      db.branches.createAlias('notification_events__branch_id__branches__id');

  $$BranchesTableProcessedTableManager? get branchId {
    final $_column = $_itemColumn<String>('branch_id');
    if ($_column == null) return null;
    final manager = $$BranchesTableTableManager(
      $_db,
      $_db.branches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_branchIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MonthlyPlansTable _planIdTable(_$AppDatabase db) => db.monthlyPlans
      .createAlias('notification_events__plan_id__monthly_plans__id');

  $$MonthlyPlansTableProcessedTableManager? get planId {
    final $_column = $_itemColumn<String>('plan_id');
    if ($_column == null) return null;
    final manager = $$MonthlyPlansTableTableManager(
      $_db,
      $_db.monthlyPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ContainersTable _containerIdTable(_$AppDatabase db) => db.containers
      .createAlias('notification_events__container_id__containers__id');

  $$ContainersTableProcessedTableManager? get containerId {
    final $_column = $_itemColumn<String>('container_id');
    if ($_column == null) return null;
    final manager = $$ContainersTableTableManager(
      $_db,
      $_db.containers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_containerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$NotificationEventsTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get firedAt =>
      $composableBuilder(
        column: $table.firedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BranchesTableFilterComposer get branchId {
    final $$BranchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableFilterComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableFilterComposer get planId {
    final $$MonthlyPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableFilterComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContainersTableFilterComposer get containerId {
    final $$ContainersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableFilterComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firedAt => $composableBuilder(
    column: $table.firedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BranchesTableOrderingComposer get branchId {
    final $$BranchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableOrderingComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableOrderingComposer get planId {
    final $$MonthlyPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableOrderingComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContainersTableOrderingComposer get containerId {
    final $$ContainersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableOrderingComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationEventsTable> {
  $$NotificationEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get firedAt =>
      $composableBuilder(column: $table.firedAt, builder: (column) => column);

  $$BranchesTableAnnotationComposer get branchId {
    final $$BranchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.branchId,
      referencedTable: $db.branches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BranchesTableAnnotationComposer(
            $db: $db,
            $table: $db.branches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MonthlyPlansTableAnnotationComposer get planId {
    final $$MonthlyPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.monthlyPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MonthlyPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.monthlyPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ContainersTableAnnotationComposer get containerId {
    final $$ContainersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.containerId,
      referencedTable: $db.containers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContainersTableAnnotationComposer(
            $db: $db,
            $table: $db.containers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$NotificationEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationEventsTable,
          NotificationEventRecord,
          $$NotificationEventsTableFilterComposer,
          $$NotificationEventsTableOrderingComposer,
          $$NotificationEventsTableAnnotationComposer,
          $$NotificationEventsTableCreateCompanionBuilder,
          $$NotificationEventsTableUpdateCompanionBuilder,
          (NotificationEventRecord, $$NotificationEventsTableReferences),
          NotificationEventRecord,
          PrefetchHooks Function({bool branchId, bool planId, bool containerId})
        > {
  $$NotificationEventsTableTableManager(
    _$AppDatabase db,
    $NotificationEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationEventsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String?> branchId = const Value.absent(),
                Value<String?> planId = const Value.absent(),
                Value<String?> containerId = const Value.absent(),
                Value<DateTime> firedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationEventsCompanion(
                id: id,
                eventType: eventType,
                branchId: branchId,
                planId: planId,
                containerId: containerId,
                firedAt: firedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventType,
                Value<String?> branchId = const Value.absent(),
                Value<String?> planId = const Value.absent(),
                Value<String?> containerId = const Value.absent(),
                required DateTime firedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotificationEventsCompanion.insert(
                id: id,
                eventType: eventType,
                branchId: branchId,
                planId: planId,
                containerId: containerId,
                firedAt: firedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $NotificationEventsTable,
                    NotificationEventRecord
                  >(table),
                  $$NotificationEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({branchId = false, planId = false, containerId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (branchId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.branchId,
                            referencedTable: $$NotificationEventsTableReferences
                                ._branchIdTable(db),
                            referencedColumn:
                                $$NotificationEventsTableReferences
                                    ._branchIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable: $$NotificationEventsTableReferences
                                ._planIdTable(db),
                            referencedColumn:
                                $$NotificationEventsTableReferences
                                    ._planIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (containerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.containerId,
                            referencedTable: $$NotificationEventsTableReferences
                                ._containerIdTable(db),
                            referencedColumn:
                                $$NotificationEventsTableReferences
                                    ._containerIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$NotificationEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationEventsTable,
      NotificationEventRecord,
      $$NotificationEventsTableFilterComposer,
      $$NotificationEventsTableOrderingComposer,
      $$NotificationEventsTableAnnotationComposer,
      $$NotificationEventsTableCreateCompanionBuilder,
      $$NotificationEventsTableUpdateCompanionBuilder,
      (NotificationEventRecord, $$NotificationEventsTableReferences),
      NotificationEventRecord,
      PrefetchHooks Function({bool branchId, bool planId, bool containerId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContainersTableTableManager get containers =>
      $$ContainersTableTableManager(_db, _db.containers);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$BranchesTableTableManager get branches =>
      $$BranchesTableTableManager(_db, _db.branches);
  $$MonthlyPlansTableTableManager get monthlyPlans =>
      $$MonthlyPlansTableTableManager(_db, _db.monthlyPlans);
  $$ReconciliationsTableTableManager get reconciliations =>
      $$ReconciliationsTableTableManager(_db, _db.reconciliations);
  $$PlanIncomesTableTableManager get planIncomes =>
      $$PlanIncomesTableTableManager(_db, _db.planIncomes);
  $$EntriesTableTableManager get entries =>
      $$EntriesTableTableManager(_db, _db.entries);
  $$PlanBranchLimitsTableTableManager get planBranchLimits =>
      $$PlanBranchLimitsTableTableManager(_db, _db.planBranchLimits);
  $$CategoryBranchMapTableTableManager get categoryBranchMap =>
      $$CategoryBranchMapTableTableManager(_db, _db.categoryBranchMap);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$NotificationEventsTableTableManager get notificationEvents =>
      $$NotificationEventsTableTableManager(_db, _db.notificationEvents);
}
