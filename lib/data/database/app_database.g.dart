// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> birthDate =
      GeneratedColumn<String>(
        'birth_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($UserProfilesTable.$converterbirthDate);
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gender?>($UserProfilesTable.$convertergendern);
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<ProfileCondition>, String>
  conditions =
      GeneratedColumn<String>(
        'conditions',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<ProfileCondition>>(
        $UserProfilesTable.$converterconditions,
      );
  static const VerificationMeta _essentialMonthlyExpenseMeta =
      const VerificationMeta('essentialMonthlyExpense');
  @override
  late final GeneratedColumn<int> essentialMonthlyExpense =
      GeneratedColumn<int>(
        'essential_monthly_expense',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _coverageMonthsMeta = const VerificationMeta(
    'coverageMonths',
  );
  @override
  late final GeneratedColumn<int> coverageMonths = GeneratedColumn<int>(
    'coverage_months',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    birthDate,
    gender,
    photoPath,
    conditions,
    essentialMonthlyExpense,
    coverageMonths,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('essential_monthly_expense')) {
      context.handle(
        _essentialMonthlyExpenseMeta,
        essentialMonthlyExpense.isAcceptableOrUnknown(
          data['essential_monthly_expense']!,
          _essentialMonthlyExpenseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_essentialMonthlyExpenseMeta);
    }
    if (data.containsKey('coverage_months')) {
      context.handle(
        _coverageMonthsMeta,
        coverageMonths.isAcceptableOrUnknown(
          data['coverage_months']!,
          _coverageMonthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_coverageMonthsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      birthDate: $UserProfilesTable.$converterbirthDate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birth_date'],
        )!,
      ),
      gender: $UserProfilesTable.$convertergendern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        ),
      ),
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      conditions: $UserProfilesTable.$converterconditions.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}conditions'],
        )!,
      ),
      essentialMonthlyExpense: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}essential_monthly_expense'],
      )!,
      coverageMonths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coverage_months'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterbirthDate =
      const CalendarDateConverter();
  static TypeConverter<Gender, String> $convertergender =
      const SnakeCaseEnumConverter(Gender.values);
  static TypeConverter<Gender?, String?> $convertergendern =
      NullAwareTypeConverter.wrap($convertergender);
  static TypeConverter<Set<ProfileCondition>, String> $converterconditions =
      const ProfileConditionsConverter();
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  /// Always 1: there is one profile per installation.
  final int id;
  final String name;
  final DateTime birthDate;
  final Gender? gender;
  final String? photoPath;
  final Set<ProfileCondition> conditions;
  final int essentialMonthlyExpense;
  final int coverageMonths;
  const UserProfileRow({
    required this.id,
    required this.name,
    required this.birthDate,
    this.gender,
    this.photoPath,
    required this.conditions,
    required this.essentialMonthlyExpense,
    required this.coverageMonths,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['birth_date'] = Variable<String>(
        $UserProfilesTable.$converterbirthDate.toSql(birthDate),
      );
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(
        $UserProfilesTable.$convertergendern.toSql(gender),
      );
    }
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    {
      map['conditions'] = Variable<String>(
        $UserProfilesTable.$converterconditions.toSql(conditions),
      );
    }
    map['essential_monthly_expense'] = Variable<int>(essentialMonthlyExpense);
    map['coverage_months'] = Variable<int>(coverageMonths);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      name: Value(name),
      birthDate: Value(birthDate),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      conditions: Value(conditions),
      essentialMonthlyExpense: Value(essentialMonthlyExpense),
      coverageMonths: Value(coverageMonths),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      birthDate: serializer.fromJson<DateTime>(json['birthDate']),
      gender: serializer.fromJson<Gender?>(json['gender']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      conditions: serializer.fromJson<Set<ProfileCondition>>(
        json['conditions'],
      ),
      essentialMonthlyExpense: serializer.fromJson<int>(
        json['essentialMonthlyExpense'],
      ),
      coverageMonths: serializer.fromJson<int>(json['coverageMonths']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'birthDate': serializer.toJson<DateTime>(birthDate),
      'gender': serializer.toJson<Gender?>(gender),
      'photoPath': serializer.toJson<String?>(photoPath),
      'conditions': serializer.toJson<Set<ProfileCondition>>(conditions),
      'essentialMonthlyExpense': serializer.toJson<int>(
        essentialMonthlyExpense,
      ),
      'coverageMonths': serializer.toJson<int>(coverageMonths),
    };
  }

  UserProfileRow copyWith({
    int? id,
    String? name,
    DateTime? birthDate,
    Value<Gender?> gender = const Value.absent(),
    Value<String?> photoPath = const Value.absent(),
    Set<ProfileCondition>? conditions,
    int? essentialMonthlyExpense,
    int? coverageMonths,
  }) => UserProfileRow(
    id: id ?? this.id,
    name: name ?? this.name,
    birthDate: birthDate ?? this.birthDate,
    gender: gender.present ? gender.value : this.gender,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    conditions: conditions ?? this.conditions,
    essentialMonthlyExpense:
        essentialMonthlyExpense ?? this.essentialMonthlyExpense,
    coverageMonths: coverageMonths ?? this.coverageMonths,
  );
  UserProfileRow copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      gender: data.gender.present ? data.gender.value : this.gender,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      conditions: data.conditions.present
          ? data.conditions.value
          : this.conditions,
      essentialMonthlyExpense: data.essentialMonthlyExpense.present
          ? data.essentialMonthlyExpense.value
          : this.essentialMonthlyExpense,
      coverageMonths: data.coverageMonths.present
          ? data.coverageMonths.value
          : this.coverageMonths,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('birthDate: $birthDate, ')
          ..write('gender: $gender, ')
          ..write('photoPath: $photoPath, ')
          ..write('conditions: $conditions, ')
          ..write('essentialMonthlyExpense: $essentialMonthlyExpense, ')
          ..write('coverageMonths: $coverageMonths')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    birthDate,
    gender,
    photoPath,
    conditions,
    essentialMonthlyExpense,
    coverageMonths,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.birthDate == this.birthDate &&
          other.gender == this.gender &&
          other.photoPath == this.photoPath &&
          other.conditions == this.conditions &&
          other.essentialMonthlyExpense == this.essentialMonthlyExpense &&
          other.coverageMonths == this.coverageMonths);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> birthDate;
  final Value<Gender?> gender;
  final Value<String?> photoPath;
  final Value<Set<ProfileCondition>> conditions;
  final Value<int> essentialMonthlyExpense;
  final Value<int> coverageMonths;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.gender = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.conditions = const Value.absent(),
    this.essentialMonthlyExpense = const Value.absent(),
    this.coverageMonths = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime birthDate,
    this.gender = const Value.absent(),
    this.photoPath = const Value.absent(),
    required Set<ProfileCondition> conditions,
    required int essentialMonthlyExpense,
    required int coverageMonths,
  }) : name = Value(name),
       birthDate = Value(birthDate),
       conditions = Value(conditions),
       essentialMonthlyExpense = Value(essentialMonthlyExpense),
       coverageMonths = Value(coverageMonths);
  static Insertable<UserProfileRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? birthDate,
    Expression<String>? gender,
    Expression<String>? photoPath,
    Expression<String>? conditions,
    Expression<int>? essentialMonthlyExpense,
    Expression<int>? coverageMonths,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (birthDate != null) 'birth_date': birthDate,
      if (gender != null) 'gender': gender,
      if (photoPath != null) 'photo_path': photoPath,
      if (conditions != null) 'conditions': conditions,
      if (essentialMonthlyExpense != null)
        'essential_monthly_expense': essentialMonthlyExpense,
      if (coverageMonths != null) 'coverage_months': coverageMonths,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? birthDate,
    Value<Gender?>? gender,
    Value<String?>? photoPath,
    Value<Set<ProfileCondition>>? conditions,
    Value<int>? essentialMonthlyExpense,
    Value<int>? coverageMonths,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      gender: gender ?? this.gender,
      photoPath: photoPath ?? this.photoPath,
      conditions: conditions ?? this.conditions,
      essentialMonthlyExpense:
          essentialMonthlyExpense ?? this.essentialMonthlyExpense,
      coverageMonths: coverageMonths ?? this.coverageMonths,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(
        $UserProfilesTable.$converterbirthDate.toSql(birthDate.value),
      );
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $UserProfilesTable.$convertergendern.toSql(gender.value),
      );
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (conditions.present) {
      map['conditions'] = Variable<String>(
        $UserProfilesTable.$converterconditions.toSql(conditions.value),
      );
    }
    if (essentialMonthlyExpense.present) {
      map['essential_monthly_expense'] = Variable<int>(
        essentialMonthlyExpense.value,
      );
    }
    if (coverageMonths.present) {
      map['coverage_months'] = Variable<int>(coverageMonths.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('birthDate: $birthDate, ')
          ..write('gender: $gender, ')
          ..write('photoPath: $photoPath, ')
          ..write('conditions: $conditions, ')
          ..write('essentialMonthlyExpense: $essentialMonthlyExpense, ')
          ..write('coverageMonths: $coverageMonths')
          ..write(')'))
        .toString();
  }
}

class $EnvelopesTable extends Envelopes
    with TableInfo<$EnvelopesTable, EnvelopeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EnvelopesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  @override
  late final GeneratedColumnWithTypeConverter<EnvelopeKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EnvelopeKind>($EnvelopesTable.$converterkind);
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
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, kind, sortOrder, isArchived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'envelopes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EnvelopeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  EnvelopeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EnvelopeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $EnvelopesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
    );
  }

  @override
  $EnvelopesTable createAlias(String alias) {
    return $EnvelopesTable(attachedDatabase, alias);
  }

  static TypeConverter<EnvelopeKind, String> $converterkind =
      const SnakeCaseEnumConverter(EnvelopeKind.values);
}

class EnvelopeRow extends DataClass implements Insertable<EnvelopeRow> {
  final int id;
  final String name;
  final EnvelopeKind kind;
  final int sortOrder;
  final bool isArchived;
  const EnvelopeRow({
    required this.id,
    required this.name,
    required this.kind,
    required this.sortOrder,
    required this.isArchived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $EnvelopesTable.$converterkind.toSql(kind),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  EnvelopesCompanion toCompanion(bool nullToAbsent) {
    return EnvelopesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
    );
  }

  factory EnvelopeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EnvelopeRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<EnvelopeKind>(json['kind']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<EnvelopeKind>(kind),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  EnvelopeRow copyWith({
    int? id,
    String? name,
    EnvelopeKind? kind,
    int? sortOrder,
    bool? isArchived,
  }) => EnvelopeRow(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
  );
  EnvelopeRow copyWithCompanion(EnvelopesCompanion data) {
    return EnvelopeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopeRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, kind, sortOrder, isArchived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EnvelopeRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived);
}

class EnvelopesCompanion extends UpdateCompanion<EnvelopeRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<EnvelopeKind> kind;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  const EnvelopesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
  });
  EnvelopesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required EnvelopeKind kind,
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
  }) : name = Value(name),
       kind = Value(kind);
  static Insertable<EnvelopeRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
    });
  }

  EnvelopesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<EnvelopeKind>? kind,
    Value<int>? sortOrder,
    Value<bool>? isArchived,
  }) {
    return EnvelopesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $EnvelopesTable.$converterkind.toSql(kind.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EnvelopesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, DebtRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  @override
  late final GeneratedColumnWithTypeConverter<DebtCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DebtCategory>($DebtsTable.$convertercategory);
  static const VerificationMeta _remainingPrincipalMeta =
      const VerificationMeta('remainingPrincipal');
  @override
  late final GeneratedColumn<int> remainingPrincipal = GeneratedColumn<int>(
    'remaining_principal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyInstallmentMeta =
      const VerificationMeta('monthlyInstallment');
  @override
  late final GeneratedColumn<int> monthlyInstallment = GeneratedColumn<int>(
    'monthly_installment',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, String> dueDate =
      GeneratedColumn<String>(
        'due_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($DebtsTable.$converterdueDaten);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    remainingPrincipal,
    monthlyInstallment,
    dueDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('remaining_principal')) {
      context.handle(
        _remainingPrincipalMeta,
        remainingPrincipal.isAcceptableOrUnknown(
          data['remaining_principal']!,
          _remainingPrincipalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_remainingPrincipalMeta);
    }
    if (data.containsKey('monthly_installment')) {
      context.handle(
        _monthlyInstallmentMeta,
        monthlyInstallment.isAcceptableOrUnknown(
          data['monthly_installment']!,
          _monthlyInstallmentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyInstallmentMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $DebtsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      remainingPrincipal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remaining_principal'],
      )!,
      monthlyInstallment: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_installment'],
      )!,
      dueDate: $DebtsTable.$converterdueDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}due_date'],
        ),
      ),
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }

  static TypeConverter<DebtCategory, String> $convertercategory =
      const SnakeCaseEnumConverter(DebtCategory.values);
  static TypeConverter<DateTime, String> $converterdueDate =
      const CalendarDateConverter();
  static TypeConverter<DateTime?, String?> $converterdueDaten =
      NullAwareTypeConverter.wrap($converterdueDate);
}

class DebtRow extends DataClass implements Insertable<DebtRow> {
  final int id;
  final String name;
  final DebtCategory category;
  final int remainingPrincipal;
  final int monthlyInstallment;
  final DateTime? dueDate;
  const DebtRow({
    required this.id,
    required this.name,
    required this.category,
    required this.remainingPrincipal,
    required this.monthlyInstallment,
    this.dueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $DebtsTable.$convertercategory.toSql(category),
      );
    }
    map['remaining_principal'] = Variable<int>(remainingPrincipal);
    map['monthly_installment'] = Variable<int>(monthlyInstallment);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<String>(
        $DebtsTable.$converterdueDaten.toSql(dueDate),
      );
    }
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      remainingPrincipal: Value(remainingPrincipal),
      monthlyInstallment: Value(monthlyInstallment),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
    );
  }

  factory DebtRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: serializer.fromJson<DebtCategory>(json['category']),
      remainingPrincipal: serializer.fromJson<int>(json['remainingPrincipal']),
      monthlyInstallment: serializer.fromJson<int>(json['monthlyInstallment']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<DebtCategory>(category),
      'remainingPrincipal': serializer.toJson<int>(remainingPrincipal),
      'monthlyInstallment': serializer.toJson<int>(monthlyInstallment),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
    };
  }

  DebtRow copyWith({
    int? id,
    String? name,
    DebtCategory? category,
    int? remainingPrincipal,
    int? monthlyInstallment,
    Value<DateTime?> dueDate = const Value.absent(),
  }) => DebtRow(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    remainingPrincipal: remainingPrincipal ?? this.remainingPrincipal,
    monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
  );
  DebtRow copyWithCompanion(DebtsCompanion data) {
    return DebtRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      remainingPrincipal: data.remainingPrincipal.present
          ? data.remainingPrincipal.value
          : this.remainingPrincipal,
      monthlyInstallment: data.monthlyInstallment.present
          ? data.monthlyInstallment.value
          : this.monthlyInstallment,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('remainingPrincipal: $remainingPrincipal, ')
          ..write('monthlyInstallment: $monthlyInstallment, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    remainingPrincipal,
    monthlyInstallment,
    dueDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.remainingPrincipal == this.remainingPrincipal &&
          other.monthlyInstallment == this.monthlyInstallment &&
          other.dueDate == this.dueDate);
}

class DebtsCompanion extends UpdateCompanion<DebtRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<DebtCategory> category;
  final Value<int> remainingPrincipal;
  final Value<int> monthlyInstallment;
  final Value<DateTime?> dueDate;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.remainingPrincipal = const Value.absent(),
    this.monthlyInstallment = const Value.absent(),
    this.dueDate = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DebtCategory category,
    required int remainingPrincipal,
    required int monthlyInstallment,
    this.dueDate = const Value.absent(),
  }) : name = Value(name),
       category = Value(category),
       remainingPrincipal = Value(remainingPrincipal),
       monthlyInstallment = Value(monthlyInstallment);
  static Insertable<DebtRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<int>? remainingPrincipal,
    Expression<int>? monthlyInstallment,
    Expression<String>? dueDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (remainingPrincipal != null) 'remaining_principal': remainingPrincipal,
      if (monthlyInstallment != null) 'monthly_installment': monthlyInstallment,
      if (dueDate != null) 'due_date': dueDate,
    });
  }

  DebtsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DebtCategory>? category,
    Value<int>? remainingPrincipal,
    Value<int>? monthlyInstallment,
    Value<DateTime?>? dueDate,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      remainingPrincipal: remainingPrincipal ?? this.remainingPrincipal,
      monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
      dueDate: dueDate ?? this.dueDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $DebtsTable.$convertercategory.toSql(category.value),
      );
    }
    if (remainingPrincipal.present) {
      map['remaining_principal'] = Variable<int>(remainingPrincipal.value);
    }
    if (monthlyInstallment.present) {
      map['monthly_installment'] = Variable<int>(monthlyInstallment.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<String>(
        $DebtsTable.$converterdueDaten.toSql(dueDate.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('remainingPrincipal: $remainingPrincipal, ')
          ..write('monthlyInstallment: $monthlyInstallment, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }
}

class $RiskItemsTable extends RiskItems
    with TableInfo<$RiskItemsTable, RiskItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RiskItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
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
  static const VerificationMeta _estimatedCostMeta = const VerificationMeta(
    'estimatedCost',
  );
  @override
  late final GeneratedColumn<int> estimatedCost = GeneratedColumn<int>(
    'estimated_cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, estimatedCost];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'risk_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<RiskItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('estimated_cost')) {
      context.handle(
        _estimatedCostMeta,
        estimatedCost.isAcceptableOrUnknown(
          data['estimated_cost']!,
          _estimatedCostMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedCostMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RiskItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RiskItemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      estimatedCost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_cost'],
      )!,
    );
  }

  @override
  $RiskItemsTable createAlias(String alias) {
    return $RiskItemsTable(attachedDatabase, alias);
  }
}

class RiskItemRow extends DataClass implements Insertable<RiskItemRow> {
  final int id;
  final String name;
  final int estimatedCost;
  const RiskItemRow({
    required this.id,
    required this.name,
    required this.estimatedCost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['estimated_cost'] = Variable<int>(estimatedCost);
    return map;
  }

  RiskItemsCompanion toCompanion(bool nullToAbsent) {
    return RiskItemsCompanion(
      id: Value(id),
      name: Value(name),
      estimatedCost: Value(estimatedCost),
    );
  }

  factory RiskItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RiskItemRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      estimatedCost: serializer.fromJson<int>(json['estimatedCost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'estimatedCost': serializer.toJson<int>(estimatedCost),
    };
  }

  RiskItemRow copyWith({int? id, String? name, int? estimatedCost}) =>
      RiskItemRow(
        id: id ?? this.id,
        name: name ?? this.name,
        estimatedCost: estimatedCost ?? this.estimatedCost,
      );
  RiskItemRow copyWithCompanion(RiskItemsCompanion data) {
    return RiskItemRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      estimatedCost: data.estimatedCost.present
          ? data.estimatedCost.value
          : this.estimatedCost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RiskItemRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('estimatedCost: $estimatedCost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, estimatedCost);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RiskItemRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.estimatedCost == this.estimatedCost);
}

class RiskItemsCompanion extends UpdateCompanion<RiskItemRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> estimatedCost;
  const RiskItemsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.estimatedCost = const Value.absent(),
  });
  RiskItemsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int estimatedCost,
  }) : name = Value(name),
       estimatedCost = Value(estimatedCost);
  static Insertable<RiskItemRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? estimatedCost,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (estimatedCost != null) 'estimated_cost': estimatedCost,
    });
  }

  RiskItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? estimatedCost,
  }) {
    return RiskItemsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      estimatedCost: estimatedCost ?? this.estimatedCost,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (estimatedCost.present) {
      map['estimated_cost'] = Variable<int>(estimatedCost.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RiskItemsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('estimatedCost: $estimatedCost')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TransactionType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TransactionType>($TransactionsTable.$convertertype);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => ComparableExpr(amount).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromEnvelopeIdMeta = const VerificationMeta(
    'fromEnvelopeId',
  );
  @override
  late final GeneratedColumn<int> fromEnvelopeId = GeneratedColumn<int>(
    'from_envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES envelopes (id)',
    ),
  );
  static const VerificationMeta _toEnvelopeIdMeta = const VerificationMeta(
    'toEnvelopeId',
  );
  @override
  late final GeneratedColumn<int> toEnvelopeId = GeneratedColumn<int>(
    'to_envelope_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES envelopes (id)',
    ),
  );
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES debts (id) ON DELETE SET NULL',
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
      ).withConverter<DateTime>($TransactionsTable.$converteroccurredAt);
  @override
  late final GeneratedColumnWithTypeConverter<InputSource, String> inputSource =
      GeneratedColumn<String>(
        'input_source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<InputSource>($TransactionsTable.$converterinputSource);
  static const VerificationMeta _principalAmountMeta = const VerificationMeta(
    'principalAmount',
  );
  @override
  late final GeneratedColumn<int> principalAmount = GeneratedColumn<int>(
    'principal_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    type,
    amount,
    fromEnvelopeId,
    toEnvelopeId,
    debtId,
    note,
    occurredAt,
    inputSource,
    principalAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('from_envelope_id')) {
      context.handle(
        _fromEnvelopeIdMeta,
        fromEnvelopeId.isAcceptableOrUnknown(
          data['from_envelope_id']!,
          _fromEnvelopeIdMeta,
        ),
      );
    }
    if (data.containsKey('to_envelope_id')) {
      context.handle(
        _toEnvelopeIdMeta,
        toEnvelopeId.isAcceptableOrUnknown(
          data['to_envelope_id']!,
          _toEnvelopeIdMeta,
        ),
      );
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('principal_amount')) {
      context.handle(
        _principalAmountMeta,
        principalAmount.isAcceptableOrUnknown(
          data['principal_amount']!,
          _principalAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      type: $TransactionsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      fromEnvelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_envelope_id'],
      ),
      toEnvelopeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_envelope_id'],
      ),
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      occurredAt: $TransactionsTable.$converteroccurredAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}occurred_at'],
        )!,
      ),
      inputSource: $TransactionsTable.$converterinputSource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}input_source'],
        )!,
      ),
      principalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_amount'],
      ),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<TransactionType, String> $convertertype =
      const SnakeCaseEnumConverter(TransactionType.values);
  static TypeConverter<DateTime, int> $converteroccurredAt =
      const UtcDateTimeConverter();
  static TypeConverter<InputSource, String> $converterinputSource =
      const SnakeCaseEnumConverter(InputSource.values);
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final int id;
  final TransactionType type;
  final int amount;

  /// The foreign keys stop an envelope that has transactions from being
  /// deleted, which would silently change the history.
  final int? fromEnvelopeId;
  final int? toEnvelopeId;
  final int? debtId;
  final String? note;
  final DateTime occurredAt;
  final InputSource inputSource;

  /// Added in schema version 2.
  final int? principalAmount;
  const TransactionRow({
    required this.id,
    required this.type,
    required this.amount,
    this.fromEnvelopeId,
    this.toEnvelopeId,
    this.debtId,
    this.note,
    required this.occurredAt,
    required this.inputSource,
    this.principalAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['type'] = Variable<String>(
        $TransactionsTable.$convertertype.toSql(type),
      );
    }
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || fromEnvelopeId != null) {
      map['from_envelope_id'] = Variable<int>(fromEnvelopeId);
    }
    if (!nullToAbsent || toEnvelopeId != null) {
      map['to_envelope_id'] = Variable<int>(toEnvelopeId);
    }
    if (!nullToAbsent || debtId != null) {
      map['debt_id'] = Variable<int>(debtId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['occurred_at'] = Variable<int>(
        $TransactionsTable.$converteroccurredAt.toSql(occurredAt),
      );
    }
    {
      map['input_source'] = Variable<String>(
        $TransactionsTable.$converterinputSource.toSql(inputSource),
      );
    }
    if (!nullToAbsent || principalAmount != null) {
      map['principal_amount'] = Variable<int>(principalAmount);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      type: Value(type),
      amount: Value(amount),
      fromEnvelopeId: fromEnvelopeId == null && nullToAbsent
          ? const Value.absent()
          : Value(fromEnvelopeId),
      toEnvelopeId: toEnvelopeId == null && nullToAbsent
          ? const Value.absent()
          : Value(toEnvelopeId),
      debtId: debtId == null && nullToAbsent
          ? const Value.absent()
          : Value(debtId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      occurredAt: Value(occurredAt),
      inputSource: Value(inputSource),
      principalAmount: principalAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(principalAmount),
    );
  }

  factory TransactionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<int>(json['id']),
      type: serializer.fromJson<TransactionType>(json['type']),
      amount: serializer.fromJson<int>(json['amount']),
      fromEnvelopeId: serializer.fromJson<int?>(json['fromEnvelopeId']),
      toEnvelopeId: serializer.fromJson<int?>(json['toEnvelopeId']),
      debtId: serializer.fromJson<int?>(json['debtId']),
      note: serializer.fromJson<String?>(json['note']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      inputSource: serializer.fromJson<InputSource>(json['inputSource']),
      principalAmount: serializer.fromJson<int?>(json['principalAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'type': serializer.toJson<TransactionType>(type),
      'amount': serializer.toJson<int>(amount),
      'fromEnvelopeId': serializer.toJson<int?>(fromEnvelopeId),
      'toEnvelopeId': serializer.toJson<int?>(toEnvelopeId),
      'debtId': serializer.toJson<int?>(debtId),
      'note': serializer.toJson<String?>(note),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'inputSource': serializer.toJson<InputSource>(inputSource),
      'principalAmount': serializer.toJson<int?>(principalAmount),
    };
  }

  TransactionRow copyWith({
    int? id,
    TransactionType? type,
    int? amount,
    Value<int?> fromEnvelopeId = const Value.absent(),
    Value<int?> toEnvelopeId = const Value.absent(),
    Value<int?> debtId = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? occurredAt,
    InputSource? inputSource,
    Value<int?> principalAmount = const Value.absent(),
  }) => TransactionRow(
    id: id ?? this.id,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    fromEnvelopeId: fromEnvelopeId.present
        ? fromEnvelopeId.value
        : this.fromEnvelopeId,
    toEnvelopeId: toEnvelopeId.present ? toEnvelopeId.value : this.toEnvelopeId,
    debtId: debtId.present ? debtId.value : this.debtId,
    note: note.present ? note.value : this.note,
    occurredAt: occurredAt ?? this.occurredAt,
    inputSource: inputSource ?? this.inputSource,
    principalAmount: principalAmount.present
        ? principalAmount.value
        : this.principalAmount,
  );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromEnvelopeId: data.fromEnvelopeId.present
          ? data.fromEnvelopeId.value
          : this.fromEnvelopeId,
      toEnvelopeId: data.toEnvelopeId.present
          ? data.toEnvelopeId.value
          : this.toEnvelopeId,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      note: data.note.present ? data.note.value : this.note,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      inputSource: data.inputSource.present
          ? data.inputSource.value
          : this.inputSource,
      principalAmount: data.principalAmount.present
          ? data.principalAmount.value
          : this.principalAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('fromEnvelopeId: $fromEnvelopeId, ')
          ..write('toEnvelopeId: $toEnvelopeId, ')
          ..write('debtId: $debtId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('inputSource: $inputSource, ')
          ..write('principalAmount: $principalAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    type,
    amount,
    fromEnvelopeId,
    toEnvelopeId,
    debtId,
    note,
    occurredAt,
    inputSource,
    principalAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.fromEnvelopeId == this.fromEnvelopeId &&
          other.toEnvelopeId == this.toEnvelopeId &&
          other.debtId == this.debtId &&
          other.note == this.note &&
          other.occurredAt == this.occurredAt &&
          other.inputSource == this.inputSource &&
          other.principalAmount == this.principalAmount);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<int> id;
  final Value<TransactionType> type;
  final Value<int> amount;
  final Value<int?> fromEnvelopeId;
  final Value<int?> toEnvelopeId;
  final Value<int?> debtId;
  final Value<String?> note;
  final Value<DateTime> occurredAt;
  final Value<InputSource> inputSource;
  final Value<int?> principalAmount;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromEnvelopeId = const Value.absent(),
    this.toEnvelopeId = const Value.absent(),
    this.debtId = const Value.absent(),
    this.note = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.inputSource = const Value.absent(),
    this.principalAmount = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required TransactionType type,
    required int amount,
    this.fromEnvelopeId = const Value.absent(),
    this.toEnvelopeId = const Value.absent(),
    this.debtId = const Value.absent(),
    this.note = const Value.absent(),
    required DateTime occurredAt,
    required InputSource inputSource,
    this.principalAmount = const Value.absent(),
  }) : type = Value(type),
       amount = Value(amount),
       occurredAt = Value(occurredAt),
       inputSource = Value(inputSource);
  static Insertable<TransactionRow> custom({
    Expression<int>? id,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<int>? fromEnvelopeId,
    Expression<int>? toEnvelopeId,
    Expression<int>? debtId,
    Expression<String>? note,
    Expression<int>? occurredAt,
    Expression<String>? inputSource,
    Expression<int>? principalAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (fromEnvelopeId != null) 'from_envelope_id': fromEnvelopeId,
      if (toEnvelopeId != null) 'to_envelope_id': toEnvelopeId,
      if (debtId != null) 'debt_id': debtId,
      if (note != null) 'note': note,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (inputSource != null) 'input_source': inputSource,
      if (principalAmount != null) 'principal_amount': principalAmount,
    });
  }

  TransactionsCompanion copyWith({
    Value<int>? id,
    Value<TransactionType>? type,
    Value<int>? amount,
    Value<int?>? fromEnvelopeId,
    Value<int?>? toEnvelopeId,
    Value<int?>? debtId,
    Value<String?>? note,
    Value<DateTime>? occurredAt,
    Value<InputSource>? inputSource,
    Value<int?>? principalAmount,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      fromEnvelopeId: fromEnvelopeId ?? this.fromEnvelopeId,
      toEnvelopeId: toEnvelopeId ?? this.toEnvelopeId,
      debtId: debtId ?? this.debtId,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      inputSource: inputSource ?? this.inputSource,
      principalAmount: principalAmount ?? this.principalAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $TransactionsTable.$convertertype.toSql(type.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (fromEnvelopeId.present) {
      map['from_envelope_id'] = Variable<int>(fromEnvelopeId.value);
    }
    if (toEnvelopeId.present) {
      map['to_envelope_id'] = Variable<int>(toEnvelopeId.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(
        $TransactionsTable.$converteroccurredAt.toSql(occurredAt.value),
      );
    }
    if (inputSource.present) {
      map['input_source'] = Variable<String>(
        $TransactionsTable.$converterinputSource.toSql(inputSource.value),
      );
    }
    if (principalAmount.present) {
      map['principal_amount'] = Variable<int>(principalAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('fromEnvelopeId: $fromEnvelopeId, ')
          ..write('toEnvelopeId: $toEnvelopeId, ')
          ..write('debtId: $debtId, ')
          ..write('note: $note, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('inputSource: $inputSource, ')
          ..write('principalAmount: $principalAmount')
          ..write(')'))
        .toString();
  }
}

class $LevelStatusesTable extends LevelStatuses
    with TableInfo<$LevelStatusesTable, LevelStatusRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LevelStatusesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<ResilienceLevel, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ResilienceLevel>($LevelStatusesTable.$converterlevel);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> achievedAt =
      GeneratedColumn<int>(
        'achieved_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($LevelStatusesTable.$converterachievedAt);
  static const VerificationMeta _isRefillingMeta = const VerificationMeta(
    'isRefilling',
  );
  @override
  late final GeneratedColumn<bool> isRefilling = GeneratedColumn<bool>(
    'is_refilling',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_refilling" IN (0, 1))',
    ),
  );
  static const VerificationMeta _lastTargetMeta = const VerificationMeta(
    'lastTarget',
  );
  @override
  late final GeneratedColumn<int> lastTarget = GeneratedColumn<int>(
    'last_target',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    level,
    achievedAt,
    isRefilling,
    lastTarget,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'level_status';
  @override
  VerificationContext validateIntegrity(
    Insertable<LevelStatusRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('is_refilling')) {
      context.handle(
        _isRefillingMeta,
        isRefilling.isAcceptableOrUnknown(
          data['is_refilling']!,
          _isRefillingMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isRefillingMeta);
    }
    if (data.containsKey('last_target')) {
      context.handle(
        _lastTargetMeta,
        lastTarget.isAcceptableOrUnknown(data['last_target']!, _lastTargetMeta),
      );
    } else if (isInserting) {
      context.missing(_lastTargetMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {level};
  @override
  LevelStatusRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LevelStatusRow(
      level: $LevelStatusesTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      achievedAt: $LevelStatusesTable.$converterachievedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}achieved_at'],
        )!,
      ),
      isRefilling: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_refilling'],
      )!,
      lastTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_target'],
      )!,
    );
  }

  @override
  $LevelStatusesTable createAlias(String alias) {
    return $LevelStatusesTable(attachedDatabase, alias);
  }

  static TypeConverter<ResilienceLevel, String> $converterlevel =
      const SnakeCaseEnumConverter(ResilienceLevel.values);
  static TypeConverter<DateTime, int> $converterachievedAt =
      const UtcDateTimeConverter();
}

class LevelStatusRow extends DataClass implements Insertable<LevelStatusRow> {
  final ResilienceLevel level;
  final DateTime achievedAt;
  final bool isRefilling;
  final int lastTarget;
  const LevelStatusRow({
    required this.level,
    required this.achievedAt,
    required this.isRefilling,
    required this.lastTarget,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['level'] = Variable<String>(
        $LevelStatusesTable.$converterlevel.toSql(level),
      );
    }
    {
      map['achieved_at'] = Variable<int>(
        $LevelStatusesTable.$converterachievedAt.toSql(achievedAt),
      );
    }
    map['is_refilling'] = Variable<bool>(isRefilling);
    map['last_target'] = Variable<int>(lastTarget);
    return map;
  }

  LevelStatusesCompanion toCompanion(bool nullToAbsent) {
    return LevelStatusesCompanion(
      level: Value(level),
      achievedAt: Value(achievedAt),
      isRefilling: Value(isRefilling),
      lastTarget: Value(lastTarget),
    );
  }

  factory LevelStatusRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LevelStatusRow(
      level: serializer.fromJson<ResilienceLevel>(json['level']),
      achievedAt: serializer.fromJson<DateTime>(json['achievedAt']),
      isRefilling: serializer.fromJson<bool>(json['isRefilling']),
      lastTarget: serializer.fromJson<int>(json['lastTarget']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'level': serializer.toJson<ResilienceLevel>(level),
      'achievedAt': serializer.toJson<DateTime>(achievedAt),
      'isRefilling': serializer.toJson<bool>(isRefilling),
      'lastTarget': serializer.toJson<int>(lastTarget),
    };
  }

  LevelStatusRow copyWith({
    ResilienceLevel? level,
    DateTime? achievedAt,
    bool? isRefilling,
    int? lastTarget,
  }) => LevelStatusRow(
    level: level ?? this.level,
    achievedAt: achievedAt ?? this.achievedAt,
    isRefilling: isRefilling ?? this.isRefilling,
    lastTarget: lastTarget ?? this.lastTarget,
  );
  LevelStatusRow copyWithCompanion(LevelStatusesCompanion data) {
    return LevelStatusRow(
      level: data.level.present ? data.level.value : this.level,
      achievedAt: data.achievedAt.present
          ? data.achievedAt.value
          : this.achievedAt,
      isRefilling: data.isRefilling.present
          ? data.isRefilling.value
          : this.isRefilling,
      lastTarget: data.lastTarget.present
          ? data.lastTarget.value
          : this.lastTarget,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LevelStatusRow(')
          ..write('level: $level, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('isRefilling: $isRefilling, ')
          ..write('lastTarget: $lastTarget')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(level, achievedAt, isRefilling, lastTarget);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LevelStatusRow &&
          other.level == this.level &&
          other.achievedAt == this.achievedAt &&
          other.isRefilling == this.isRefilling &&
          other.lastTarget == this.lastTarget);
}

class LevelStatusesCompanion extends UpdateCompanion<LevelStatusRow> {
  final Value<ResilienceLevel> level;
  final Value<DateTime> achievedAt;
  final Value<bool> isRefilling;
  final Value<int> lastTarget;
  final Value<int> rowid;
  const LevelStatusesCompanion({
    this.level = const Value.absent(),
    this.achievedAt = const Value.absent(),
    this.isRefilling = const Value.absent(),
    this.lastTarget = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LevelStatusesCompanion.insert({
    required ResilienceLevel level,
    required DateTime achievedAt,
    required bool isRefilling,
    required int lastTarget,
    this.rowid = const Value.absent(),
  }) : level = Value(level),
       achievedAt = Value(achievedAt),
       isRefilling = Value(isRefilling),
       lastTarget = Value(lastTarget);
  static Insertable<LevelStatusRow> custom({
    Expression<String>? level,
    Expression<int>? achievedAt,
    Expression<bool>? isRefilling,
    Expression<int>? lastTarget,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (level != null) 'level': level,
      if (achievedAt != null) 'achieved_at': achievedAt,
      if (isRefilling != null) 'is_refilling': isRefilling,
      if (lastTarget != null) 'last_target': lastTarget,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LevelStatusesCompanion copyWith({
    Value<ResilienceLevel>? level,
    Value<DateTime>? achievedAt,
    Value<bool>? isRefilling,
    Value<int>? lastTarget,
    Value<int>? rowid,
  }) {
    return LevelStatusesCompanion(
      level: level ?? this.level,
      achievedAt: achievedAt ?? this.achievedAt,
      isRefilling: isRefilling ?? this.isRefilling,
      lastTarget: lastTarget ?? this.lastTarget,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (level.present) {
      map['level'] = Variable<String>(
        $LevelStatusesTable.$converterlevel.toSql(level.value),
      );
    }
    if (achievedAt.present) {
      map['achieved_at'] = Variable<int>(
        $LevelStatusesTable.$converterachievedAt.toSql(achievedAt.value),
      );
    }
    if (isRefilling.present) {
      map['is_refilling'] = Variable<bool>(isRefilling.value);
    }
    if (lastTarget.present) {
      map['last_target'] = Variable<int>(lastTarget.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LevelStatusesCompanion(')
          ..write('level: $level, ')
          ..write('achievedAt: $achievedAt, ')
          ..write('isRefilling: $isRefilling, ')
          ..write('lastTarget: $lastTarget, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $EnvelopesTable envelopes = $EnvelopesTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $RiskItemsTable riskItems = $RiskItemsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $LevelStatusesTable levelStatuses = $LevelStatusesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    userProfiles,
    envelopes,
    debts,
    riskItems,
    transactions,
    levelStatuses,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'debts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('transactions', kind: UpdateKind.update)],
    ),
  ]);
}
