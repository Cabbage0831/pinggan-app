// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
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
  static const VerificationMeta _authUidMeta = const VerificationMeta(
    'authUid',
  );
  @override
  late final GeneratedColumn<String> authUid = GeneratedColumn<String>(
    'auth_uid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Sex, String> sex =
      GeneratedColumn<String>(
        'sex',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Sex>($ProfilesTable.$convertersex);
  static const VerificationMeta _birthYearMeta = const VerificationMeta(
    'birthYear',
  );
  @override
  late final GeneratedColumn<int> birthYear = GeneratedColumn<int>(
    'birth_year',
    aliasedName,
    false,
    check: () => ComparableExpr(birthYear).isBetweenValues(1900, 2100),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    false,
    check: () => ComparableExpr(heightCm).isBetweenValues(100, 250),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ActivityLevel, String>
  activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<ActivityLevel>($ProfilesTable.$converteractivityLevel);
  static const VerificationMeta _trainingDaysPerWeekMeta =
      const VerificationMeta('trainingDaysPerWeek');
  @override
  late final GeneratedColumn<int> trainingDaysPerWeek = GeneratedColumn<int>(
    'training_days_per_week',
    aliasedName,
    false,
    check: () => ComparableExpr(trainingDaysPerWeek).isBetweenValues(0, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UnitSystem, String> unitSystem =
      GeneratedColumn<String>(
        'unit_system',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(UnitSystem.metric.name),
      ).withConverter<UnitSystem>($ProfilesTable.$converterunitSystem);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favouritePremiseCodeMeta =
      const VerificationMeta('favouritePremiseCode');
  @override
  late final GeneratedColumn<int> favouritePremiseCode = GeneratedColumn<int>(
    'favourite_premise_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weeklyBudgetRmMeta = const VerificationMeta(
    'weeklyBudgetRm',
  );
  @override
  late final GeneratedColumn<double> weeklyBudgetRm = GeneratedColumn<double>(
    'weekly_budget_rm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _moreOnTrainingDaysMeta =
      const VerificationMeta('moreOnTrainingDays');
  @override
  late final GeneratedColumn<bool> moreOnTrainingDays = GeneratedColumn<bool>(
    'more_on_training_days',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("more_on_training_days" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    authUid,
    sex,
    birthYear,
    heightCm,
    activityLevel,
    trainingDaysPerWeek,
    unitSystem,
    state,
    district,
    favouritePremiseCode,
    weeklyBudgetRm,
    moreOnTrainingDays,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('auth_uid')) {
      context.handle(
        _authUidMeta,
        authUid.isAcceptableOrUnknown(data['auth_uid']!, _authUidMeta),
      );
    }
    if (data.containsKey('birth_year')) {
      context.handle(
        _birthYearMeta,
        birthYear.isAcceptableOrUnknown(data['birth_year']!, _birthYearMeta),
      );
    } else if (isInserting) {
      context.missing(_birthYearMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightCmMeta);
    }
    if (data.containsKey('training_days_per_week')) {
      context.handle(
        _trainingDaysPerWeekMeta,
        trainingDaysPerWeek.isAcceptableOrUnknown(
          data['training_days_per_week']!,
          _trainingDaysPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trainingDaysPerWeekMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
    }
    if (data.containsKey('favourite_premise_code')) {
      context.handle(
        _favouritePremiseCodeMeta,
        favouritePremiseCode.isAcceptableOrUnknown(
          data['favourite_premise_code']!,
          _favouritePremiseCodeMeta,
        ),
      );
    }
    if (data.containsKey('weekly_budget_rm')) {
      context.handle(
        _weeklyBudgetRmMeta,
        weeklyBudgetRm.isAcceptableOrUnknown(
          data['weekly_budget_rm']!,
          _weeklyBudgetRmMeta,
        ),
      );
    }
    if (data.containsKey('more_on_training_days')) {
      context.handle(
        _moreOnTrainingDaysMeta,
        moreOnTrainingDays.isAcceptableOrUnknown(
          data['more_on_training_days']!,
          _moreOnTrainingDaysMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      authUid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auth_uid'],
      ),
      sex: $ProfilesTable.$convertersex.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sex'],
        )!,
      ),
      birthYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}birth_year'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      )!,
      activityLevel: $ProfilesTable.$converteractivityLevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}activity_level'],
        )!,
      ),
      trainingDaysPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}training_days_per_week'],
      )!,
      unitSystem: $ProfilesTable.$converterunitSystem.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit_system'],
        )!,
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
      favouritePremiseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}favourite_premise_code'],
      ),
      weeklyBudgetRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weekly_budget_rm'],
      ),
      moreOnTrainingDays: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}more_on_training_days'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Sex, String, String> $convertersex =
      const EnumNameConverter<Sex>(Sex.values);
  static JsonTypeConverter2<ActivityLevel, String, String>
  $converteractivityLevel = const EnumNameConverter<ActivityLevel>(
    ActivityLevel.values,
  );
  static JsonTypeConverter2<UnitSystem, String, String> $converterunitSystem =
      const EnumNameConverter<UnitSystem>(UnitSystem.values);
}

class Profile extends DataClass implements Insertable<Profile> {
  final DateTime updatedAt;
  final bool deleted;
  final int id;

  /// Firebase user ID once signed in (Phase 2).
  final String? authUid;
  final Sex sex;
  final int birthYear;
  final double heightCm;
  final ActivityLevel activityLevel;
  final int trainingDaysPerWeek;
  final UnitSystem unitSystem;

  /// Location used to pick local prices (FR-ACC-7).
  final String state;
  final String district;
  final int? favouritePremiseCode;

  /// Weekly food budget (FR-COST-12); null = no budget.
  final double? weeklyBudgetRm;

  /// "More on Training Days": training days of the split get 10% more
  /// calories and the other days fewer (item 14). Added in schema 5.
  final bool moreOnTrainingDays;
  final DateTime createdAt;
  const Profile({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    this.authUid,
    required this.sex,
    required this.birthYear,
    required this.heightCm,
    required this.activityLevel,
    required this.trainingDaysPerWeek,
    required this.unitSystem,
    required this.state,
    required this.district,
    this.favouritePremiseCode,
    this.weeklyBudgetRm,
    required this.moreOnTrainingDays,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || authUid != null) {
      map['auth_uid'] = Variable<String>(authUid);
    }
    {
      map['sex'] = Variable<String>($ProfilesTable.$convertersex.toSql(sex));
    }
    map['birth_year'] = Variable<int>(birthYear);
    map['height_cm'] = Variable<double>(heightCm);
    {
      map['activity_level'] = Variable<String>(
        $ProfilesTable.$converteractivityLevel.toSql(activityLevel),
      );
    }
    map['training_days_per_week'] = Variable<int>(trainingDaysPerWeek);
    {
      map['unit_system'] = Variable<String>(
        $ProfilesTable.$converterunitSystem.toSql(unitSystem),
      );
    }
    map['state'] = Variable<String>(state);
    map['district'] = Variable<String>(district);
    if (!nullToAbsent || favouritePremiseCode != null) {
      map['favourite_premise_code'] = Variable<int>(favouritePremiseCode);
    }
    if (!nullToAbsent || weeklyBudgetRm != null) {
      map['weekly_budget_rm'] = Variable<double>(weeklyBudgetRm);
    }
    map['more_on_training_days'] = Variable<bool>(moreOnTrainingDays);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      authUid: authUid == null && nullToAbsent
          ? const Value.absent()
          : Value(authUid),
      sex: Value(sex),
      birthYear: Value(birthYear),
      heightCm: Value(heightCm),
      activityLevel: Value(activityLevel),
      trainingDaysPerWeek: Value(trainingDaysPerWeek),
      unitSystem: Value(unitSystem),
      state: Value(state),
      district: Value(district),
      favouritePremiseCode: favouritePremiseCode == null && nullToAbsent
          ? const Value.absent()
          : Value(favouritePremiseCode),
      weeklyBudgetRm: weeklyBudgetRm == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyBudgetRm),
      moreOnTrainingDays: Value(moreOnTrainingDays),
      createdAt: Value(createdAt),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<int>(json['id']),
      authUid: serializer.fromJson<String?>(json['authUid']),
      sex: $ProfilesTable.$convertersex.fromJson(
        serializer.fromJson<String>(json['sex']),
      ),
      birthYear: serializer.fromJson<int>(json['birthYear']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      activityLevel: $ProfilesTable.$converteractivityLevel.fromJson(
        serializer.fromJson<String>(json['activityLevel']),
      ),
      trainingDaysPerWeek: serializer.fromJson<int>(
        json['trainingDaysPerWeek'],
      ),
      unitSystem: $ProfilesTable.$converterunitSystem.fromJson(
        serializer.fromJson<String>(json['unitSystem']),
      ),
      state: serializer.fromJson<String>(json['state']),
      district: serializer.fromJson<String>(json['district']),
      favouritePremiseCode: serializer.fromJson<int?>(
        json['favouritePremiseCode'],
      ),
      weeklyBudgetRm: serializer.fromJson<double?>(json['weeklyBudgetRm']),
      moreOnTrainingDays: serializer.fromJson<bool>(json['moreOnTrainingDays']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<int>(id),
      'authUid': serializer.toJson<String?>(authUid),
      'sex': serializer.toJson<String>(
        $ProfilesTable.$convertersex.toJson(sex),
      ),
      'birthYear': serializer.toJson<int>(birthYear),
      'heightCm': serializer.toJson<double>(heightCm),
      'activityLevel': serializer.toJson<String>(
        $ProfilesTable.$converteractivityLevel.toJson(activityLevel),
      ),
      'trainingDaysPerWeek': serializer.toJson<int>(trainingDaysPerWeek),
      'unitSystem': serializer.toJson<String>(
        $ProfilesTable.$converterunitSystem.toJson(unitSystem),
      ),
      'state': serializer.toJson<String>(state),
      'district': serializer.toJson<String>(district),
      'favouritePremiseCode': serializer.toJson<int?>(favouritePremiseCode),
      'weeklyBudgetRm': serializer.toJson<double?>(weeklyBudgetRm),
      'moreOnTrainingDays': serializer.toJson<bool>(moreOnTrainingDays),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Profile copyWith({
    DateTime? updatedAt,
    bool? deleted,
    int? id,
    Value<String?> authUid = const Value.absent(),
    Sex? sex,
    int? birthYear,
    double? heightCm,
    ActivityLevel? activityLevel,
    int? trainingDaysPerWeek,
    UnitSystem? unitSystem,
    String? state,
    String? district,
    Value<int?> favouritePremiseCode = const Value.absent(),
    Value<double?> weeklyBudgetRm = const Value.absent(),
    bool? moreOnTrainingDays,
    DateTime? createdAt,
  }) => Profile(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    authUid: authUid.present ? authUid.value : this.authUid,
    sex: sex ?? this.sex,
    birthYear: birthYear ?? this.birthYear,
    heightCm: heightCm ?? this.heightCm,
    activityLevel: activityLevel ?? this.activityLevel,
    trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
    unitSystem: unitSystem ?? this.unitSystem,
    state: state ?? this.state,
    district: district ?? this.district,
    favouritePremiseCode: favouritePremiseCode.present
        ? favouritePremiseCode.value
        : this.favouritePremiseCode,
    weeklyBudgetRm: weeklyBudgetRm.present
        ? weeklyBudgetRm.value
        : this.weeklyBudgetRm,
    moreOnTrainingDays: moreOnTrainingDays ?? this.moreOnTrainingDays,
    createdAt: createdAt ?? this.createdAt,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      authUid: data.authUid.present ? data.authUid.value : this.authUid,
      sex: data.sex.present ? data.sex.value : this.sex,
      birthYear: data.birthYear.present ? data.birthYear.value : this.birthYear,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      trainingDaysPerWeek: data.trainingDaysPerWeek.present
          ? data.trainingDaysPerWeek.value
          : this.trainingDaysPerWeek,
      unitSystem: data.unitSystem.present
          ? data.unitSystem.value
          : this.unitSystem,
      state: data.state.present ? data.state.value : this.state,
      district: data.district.present ? data.district.value : this.district,
      favouritePremiseCode: data.favouritePremiseCode.present
          ? data.favouritePremiseCode.value
          : this.favouritePremiseCode,
      weeklyBudgetRm: data.weeklyBudgetRm.present
          ? data.weeklyBudgetRm.value
          : this.weeklyBudgetRm,
      moreOnTrainingDays: data.moreOnTrainingDays.present
          ? data.moreOnTrainingDays.value
          : this.moreOnTrainingDays,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('authUid: $authUid, ')
          ..write('sex: $sex, ')
          ..write('birthYear: $birthYear, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('trainingDaysPerWeek: $trainingDaysPerWeek, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('state: $state, ')
          ..write('district: $district, ')
          ..write('favouritePremiseCode: $favouritePremiseCode, ')
          ..write('weeklyBudgetRm: $weeklyBudgetRm, ')
          ..write('moreOnTrainingDays: $moreOnTrainingDays, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    authUid,
    sex,
    birthYear,
    heightCm,
    activityLevel,
    trainingDaysPerWeek,
    unitSystem,
    state,
    district,
    favouritePremiseCode,
    weeklyBudgetRm,
    moreOnTrainingDays,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.authUid == this.authUid &&
          other.sex == this.sex &&
          other.birthYear == this.birthYear &&
          other.heightCm == this.heightCm &&
          other.activityLevel == this.activityLevel &&
          other.trainingDaysPerWeek == this.trainingDaysPerWeek &&
          other.unitSystem == this.unitSystem &&
          other.state == this.state &&
          other.district == this.district &&
          other.favouritePremiseCode == this.favouritePremiseCode &&
          other.weeklyBudgetRm == this.weeklyBudgetRm &&
          other.moreOnTrainingDays == this.moreOnTrainingDays &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<int> id;
  final Value<String?> authUid;
  final Value<Sex> sex;
  final Value<int> birthYear;
  final Value<double> heightCm;
  final Value<ActivityLevel> activityLevel;
  final Value<int> trainingDaysPerWeek;
  final Value<UnitSystem> unitSystem;
  final Value<String> state;
  final Value<String> district;
  final Value<int?> favouritePremiseCode;
  final Value<double?> weeklyBudgetRm;
  final Value<bool> moreOnTrainingDays;
  final Value<DateTime> createdAt;
  const ProfilesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.authUid = const Value.absent(),
    this.sex = const Value.absent(),
    this.birthYear = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.trainingDaysPerWeek = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.state = const Value.absent(),
    this.district = const Value.absent(),
    this.favouritePremiseCode = const Value.absent(),
    this.weeklyBudgetRm = const Value.absent(),
    this.moreOnTrainingDays = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.authUid = const Value.absent(),
    required Sex sex,
    required int birthYear,
    required double heightCm,
    required ActivityLevel activityLevel,
    required int trainingDaysPerWeek,
    this.unitSystem = const Value.absent(),
    required String state,
    required String district,
    this.favouritePremiseCode = const Value.absent(),
    this.weeklyBudgetRm = const Value.absent(),
    this.moreOnTrainingDays = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : sex = Value(sex),
       birthYear = Value(birthYear),
       heightCm = Value(heightCm),
       activityLevel = Value(activityLevel),
       trainingDaysPerWeek = Value(trainingDaysPerWeek),
       state = Value(state),
       district = Value(district);
  static Insertable<Profile> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<int>? id,
    Expression<String>? authUid,
    Expression<String>? sex,
    Expression<int>? birthYear,
    Expression<double>? heightCm,
    Expression<String>? activityLevel,
    Expression<int>? trainingDaysPerWeek,
    Expression<String>? unitSystem,
    Expression<String>? state,
    Expression<String>? district,
    Expression<int>? favouritePremiseCode,
    Expression<double>? weeklyBudgetRm,
    Expression<bool>? moreOnTrainingDays,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (authUid != null) 'auth_uid': authUid,
      if (sex != null) 'sex': sex,
      if (birthYear != null) 'birth_year': birthYear,
      if (heightCm != null) 'height_cm': heightCm,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (trainingDaysPerWeek != null)
        'training_days_per_week': trainingDaysPerWeek,
      if (unitSystem != null) 'unit_system': unitSystem,
      if (state != null) 'state': state,
      if (district != null) 'district': district,
      if (favouritePremiseCode != null)
        'favourite_premise_code': favouritePremiseCode,
      if (weeklyBudgetRm != null) 'weekly_budget_rm': weeklyBudgetRm,
      if (moreOnTrainingDays != null)
        'more_on_training_days': moreOnTrainingDays,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ProfilesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<int>? id,
    Value<String?>? authUid,
    Value<Sex>? sex,
    Value<int>? birthYear,
    Value<double>? heightCm,
    Value<ActivityLevel>? activityLevel,
    Value<int>? trainingDaysPerWeek,
    Value<UnitSystem>? unitSystem,
    Value<String>? state,
    Value<String>? district,
    Value<int?>? favouritePremiseCode,
    Value<double?>? weeklyBudgetRm,
    Value<bool>? moreOnTrainingDays,
    Value<DateTime>? createdAt,
  }) {
    return ProfilesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      authUid: authUid ?? this.authUid,
      sex: sex ?? this.sex,
      birthYear: birthYear ?? this.birthYear,
      heightCm: heightCm ?? this.heightCm,
      activityLevel: activityLevel ?? this.activityLevel,
      trainingDaysPerWeek: trainingDaysPerWeek ?? this.trainingDaysPerWeek,
      unitSystem: unitSystem ?? this.unitSystem,
      state: state ?? this.state,
      district: district ?? this.district,
      favouritePremiseCode: favouritePremiseCode ?? this.favouritePremiseCode,
      weeklyBudgetRm: weeklyBudgetRm ?? this.weeklyBudgetRm,
      moreOnTrainingDays: moreOnTrainingDays ?? this.moreOnTrainingDays,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (authUid.present) {
      map['auth_uid'] = Variable<String>(authUid.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(
        $ProfilesTable.$convertersex.toSql(sex.value),
      );
    }
    if (birthYear.present) {
      map['birth_year'] = Variable<int>(birthYear.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(
        $ProfilesTable.$converteractivityLevel.toSql(activityLevel.value),
      );
    }
    if (trainingDaysPerWeek.present) {
      map['training_days_per_week'] = Variable<int>(trainingDaysPerWeek.value);
    }
    if (unitSystem.present) {
      map['unit_system'] = Variable<String>(
        $ProfilesTable.$converterunitSystem.toSql(unitSystem.value),
      );
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (favouritePremiseCode.present) {
      map['favourite_premise_code'] = Variable<int>(favouritePremiseCode.value);
    }
    if (weeklyBudgetRm.present) {
      map['weekly_budget_rm'] = Variable<double>(weeklyBudgetRm.value);
    }
    if (moreOnTrainingDays.present) {
      map['more_on_training_days'] = Variable<bool>(moreOnTrainingDays.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('authUid: $authUid, ')
          ..write('sex: $sex, ')
          ..write('birthYear: $birthYear, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('trainingDaysPerWeek: $trainingDaysPerWeek, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('state: $state, ')
          ..write('district: $district, ')
          ..write('favouritePremiseCode: $favouritePremiseCode, ')
          ..write('weeklyBudgetRm: $weeklyBudgetRm, ')
          ..write('moreOnTrainingDays: $moreOnTrainingDays, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GoalType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GoalType>($GoalsTable.$convertertype);
  static const VerificationMeta _rateKgPerWeekMeta = const VerificationMeta(
    'rateKgPerWeek',
  );
  @override
  late final GeneratedColumn<double> rateKgPerWeek = GeneratedColumn<double>(
    'rate_kg_per_week',
    aliasedName,
    false,
    check: () => ComparableExpr(rateKgPerWeek).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalTargetMeta = const VerificationMeta(
    'kcalTarget',
  );
  @override
  late final GeneratedColumn<int> kcalTarget = GeneratedColumn<int>(
    'kcal_target',
    aliasedName,
    false,
    check: () => ComparableExpr(kcalTarget).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
    'protein_g',
    aliasedName,
    false,
    check: () => ComparableExpr(proteinG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbGMeta = const VerificationMeta('carbG');
  @override
  late final GeneratedColumn<int> carbG = GeneratedColumn<int>(
    'carb_g',
    aliasedName,
    false,
    check: () => ComparableExpr(carbG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<int> fatG = GeneratedColumn<int>(
    'fat_g',
    aliasedName,
    false,
    check: () => ComparableExpr(fatG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    check: () => isIsoDate(startDate),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _limitOverrideAckMeta = const VerificationMeta(
    'limitOverrideAck',
  );
  @override
  late final GeneratedColumn<bool> limitOverrideAck = GeneratedColumn<bool>(
    'limit_override_ack',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("limit_override_ack" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    type,
    rateKgPerWeek,
    kcalTarget,
    proteinG,
    carbG,
    fatG,
    startDate,
    limitOverrideAck,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('rate_kg_per_week')) {
      context.handle(
        _rateKgPerWeekMeta,
        rateKgPerWeek.isAcceptableOrUnknown(
          data['rate_kg_per_week']!,
          _rateKgPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rateKgPerWeekMeta);
    }
    if (data.containsKey('kcal_target')) {
      context.handle(
        _kcalTargetMeta,
        kcalTarget.isAcceptableOrUnknown(data['kcal_target']!, _kcalTargetMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalTargetMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carb_g')) {
      context.handle(
        _carbGMeta,
        carbG.isAcceptableOrUnknown(data['carb_g']!, _carbGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('limit_override_ack')) {
      context.handle(
        _limitOverrideAckMeta,
        limitOverrideAck.isAcceptableOrUnknown(
          data['limit_override_ack']!,
          _limitOverrideAckMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      type: $GoalsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      rateKgPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rate_kg_per_week'],
      )!,
      kcalTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal_target'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_g'],
      )!,
      carbG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carb_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_g'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      limitOverrideAck: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}limit_override_ack'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GoalType, String, String> $convertertype =
      const EnumNameConverter<GoalType>(GoalType.values);
}

class Goal extends DataClass implements Insertable<Goal> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final GoalType type;

  /// Size of the weekly change, always ≥ 0; [type] gives the direction.
  final double rateKgPerWeek;
  final int kcalTarget;
  final int proteinG;
  final int carbG;
  final int fatG;
  final String startDate;

  /// The user confirmed the warning to go past a safety limit (FR-ACC-11).
  final bool limitOverrideAck;
  const Goal({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.type,
    required this.rateKgPerWeek,
    required this.kcalTarget,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    required this.startDate,
    required this.limitOverrideAck,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    {
      map['type'] = Variable<String>($GoalsTable.$convertertype.toSql(type));
    }
    map['rate_kg_per_week'] = Variable<double>(rateKgPerWeek);
    map['kcal_target'] = Variable<int>(kcalTarget);
    map['protein_g'] = Variable<int>(proteinG);
    map['carb_g'] = Variable<int>(carbG);
    map['fat_g'] = Variable<int>(fatG);
    map['start_date'] = Variable<String>(startDate);
    map['limit_override_ack'] = Variable<bool>(limitOverrideAck);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      type: Value(type),
      rateKgPerWeek: Value(rateKgPerWeek),
      kcalTarget: Value(kcalTarget),
      proteinG: Value(proteinG),
      carbG: Value(carbG),
      fatG: Value(fatG),
      startDate: Value(startDate),
      limitOverrideAck: Value(limitOverrideAck),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      type: $GoalsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      rateKgPerWeek: serializer.fromJson<double>(json['rateKgPerWeek']),
      kcalTarget: serializer.fromJson<int>(json['kcalTarget']),
      proteinG: serializer.fromJson<int>(json['proteinG']),
      carbG: serializer.fromJson<int>(json['carbG']),
      fatG: serializer.fromJson<int>(json['fatG']),
      startDate: serializer.fromJson<String>(json['startDate']),
      limitOverrideAck: serializer.fromJson<bool>(json['limitOverrideAck']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String>(
        $GoalsTable.$convertertype.toJson(type),
      ),
      'rateKgPerWeek': serializer.toJson<double>(rateKgPerWeek),
      'kcalTarget': serializer.toJson<int>(kcalTarget),
      'proteinG': serializer.toJson<int>(proteinG),
      'carbG': serializer.toJson<int>(carbG),
      'fatG': serializer.toJson<int>(fatG),
      'startDate': serializer.toJson<String>(startDate),
      'limitOverrideAck': serializer.toJson<bool>(limitOverrideAck),
    };
  }

  Goal copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    GoalType? type,
    double? rateKgPerWeek,
    int? kcalTarget,
    int? proteinG,
    int? carbG,
    int? fatG,
    String? startDate,
    bool? limitOverrideAck,
  }) => Goal(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    type: type ?? this.type,
    rateKgPerWeek: rateKgPerWeek ?? this.rateKgPerWeek,
    kcalTarget: kcalTarget ?? this.kcalTarget,
    proteinG: proteinG ?? this.proteinG,
    carbG: carbG ?? this.carbG,
    fatG: fatG ?? this.fatG,
    startDate: startDate ?? this.startDate,
    limitOverrideAck: limitOverrideAck ?? this.limitOverrideAck,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      rateKgPerWeek: data.rateKgPerWeek.present
          ? data.rateKgPerWeek.value
          : this.rateKgPerWeek,
      kcalTarget: data.kcalTarget.present
          ? data.kcalTarget.value
          : this.kcalTarget,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbG: data.carbG.present ? data.carbG.value : this.carbG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      limitOverrideAck: data.limitOverrideAck.present
          ? data.limitOverrideAck.value
          : this.limitOverrideAck,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('rateKgPerWeek: $rateKgPerWeek, ')
          ..write('kcalTarget: $kcalTarget, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG, ')
          ..write('startDate: $startDate, ')
          ..write('limitOverrideAck: $limitOverrideAck')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    type,
    rateKgPerWeek,
    kcalTarget,
    proteinG,
    carbG,
    fatG,
    startDate,
    limitOverrideAck,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.type == this.type &&
          other.rateKgPerWeek == this.rateKgPerWeek &&
          other.kcalTarget == this.kcalTarget &&
          other.proteinG == this.proteinG &&
          other.carbG == this.carbG &&
          other.fatG == this.fatG &&
          other.startDate == this.startDate &&
          other.limitOverrideAck == this.limitOverrideAck);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<GoalType> type;
  final Value<double> rateKgPerWeek;
  final Value<int> kcalTarget;
  final Value<int> proteinG;
  final Value<int> carbG;
  final Value<int> fatG;
  final Value<String> startDate;
  final Value<bool> limitOverrideAck;
  final Value<int> rowid;
  const GoalsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.rateKgPerWeek = const Value.absent(),
    this.kcalTarget = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.startDate = const Value.absent(),
    this.limitOverrideAck = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required GoalType type,
    required double rateKgPerWeek,
    required int kcalTarget,
    required int proteinG,
    required int carbG,
    required int fatG,
    required String startDate,
    this.limitOverrideAck = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type),
       rateKgPerWeek = Value(rateKgPerWeek),
       kcalTarget = Value(kcalTarget),
       proteinG = Value(proteinG),
       carbG = Value(carbG),
       fatG = Value(fatG),
       startDate = Value(startDate);
  static Insertable<Goal> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? type,
    Expression<double>? rateKgPerWeek,
    Expression<int>? kcalTarget,
    Expression<int>? proteinG,
    Expression<int>? carbG,
    Expression<int>? fatG,
    Expression<String>? startDate,
    Expression<bool>? limitOverrideAck,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (rateKgPerWeek != null) 'rate_kg_per_week': rateKgPerWeek,
      if (kcalTarget != null) 'kcal_target': kcalTarget,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbG != null) 'carb_g': carbG,
      if (fatG != null) 'fat_g': fatG,
      if (startDate != null) 'start_date': startDate,
      if (limitOverrideAck != null) 'limit_override_ack': limitOverrideAck,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<GoalType>? type,
    Value<double>? rateKgPerWeek,
    Value<int>? kcalTarget,
    Value<int>? proteinG,
    Value<int>? carbG,
    Value<int>? fatG,
    Value<String>? startDate,
    Value<bool>? limitOverrideAck,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      type: type ?? this.type,
      rateKgPerWeek: rateKgPerWeek ?? this.rateKgPerWeek,
      kcalTarget: kcalTarget ?? this.kcalTarget,
      proteinG: proteinG ?? this.proteinG,
      carbG: carbG ?? this.carbG,
      fatG: fatG ?? this.fatG,
      startDate: startDate ?? this.startDate,
      limitOverrideAck: limitOverrideAck ?? this.limitOverrideAck,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $GoalsTable.$convertertype.toSql(type.value),
      );
    }
    if (rateKgPerWeek.present) {
      map['rate_kg_per_week'] = Variable<double>(rateKgPerWeek.value);
    }
    if (kcalTarget.present) {
      map['kcal_target'] = Variable<int>(kcalTarget.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (carbG.present) {
      map['carb_g'] = Variable<int>(carbG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<int>(fatG.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (limitOverrideAck.present) {
      map['limit_override_ack'] = Variable<bool>(limitOverrideAck.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('rateKgPerWeek: $rateKgPerWeek, ')
          ..write('kcalTarget: $kcalTarget, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG, ')
          ..write('startDate: $startDate, ')
          ..write('limitOverrideAck: $limitOverrideAck, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BodyMetricsTable extends BodyMetrics
    with TableInfo<$BodyMetricsTable, BodyMetric> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMetricsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(weightKg).isBetweenValues(20, 400),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyFatPctMeta = const VerificationMeta(
    'bodyFatPct',
  );
  @override
  late final GeneratedColumn<double> bodyFatPct = GeneratedColumn<double>(
    'body_fat_pct',
    aliasedName,
    true,
    check: () => ComparableExpr(bodyFatPct).isBetweenValues(2, 70),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    date,
    weightKg,
    bodyFatPct,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_metrics';
  @override
  VerificationContext validateIntegrity(
    Insertable<BodyMetric> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('body_fat_pct')) {
      context.handle(
        _bodyFatPctMeta,
        bodyFatPct.isAcceptableOrUnknown(
          data['body_fat_pct']!,
          _bodyFatPctMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {date},
  ];
  @override
  BodyMetric map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMetric(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      bodyFatPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body_fat_pct'],
      ),
    );
  }

  @override
  $BodyMetricsTable createAlias(String alias) {
    return $BodyMetricsTable(attachedDatabase, alias);
  }
}

class BodyMetric extends DataClass implements Insertable<BodyMetric> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String date;
  final double weightKg;
  final double? bodyFatPct;
  const BodyMetric({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.date,
    required this.weightKg,
    this.bodyFatPct,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || bodyFatPct != null) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct);
    }
    return map;
  }

  BodyMetricsCompanion toCompanion(bool nullToAbsent) {
    return BodyMetricsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      date: Value(date),
      weightKg: Value(weightKg),
      bodyFatPct: bodyFatPct == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPct),
    );
  }

  factory BodyMetric.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMetric(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      bodyFatPct: serializer.fromJson<double?>(json['bodyFatPct']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'weightKg': serializer.toJson<double>(weightKg),
      'bodyFatPct': serializer.toJson<double?>(bodyFatPct),
    };
  }

  BodyMetric copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? date,
    double? weightKg,
    Value<double?> bodyFatPct = const Value.absent(),
  }) => BodyMetric(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    date: date ?? this.date,
    weightKg: weightKg ?? this.weightKg,
    bodyFatPct: bodyFatPct.present ? bodyFatPct.value : this.bodyFatPct,
  );
  BodyMetric copyWithCompanion(BodyMetricsCompanion data) {
    return BodyMetric(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      bodyFatPct: data.bodyFatPct.present
          ? data.bodyFatPct.value
          : this.bodyFatPct,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMetric(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyFatPct: $bodyFatPct')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deleted, id, date, weightKg, bodyFatPct);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMetric &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.date == this.date &&
          other.weightKg == this.weightKg &&
          other.bodyFatPct == this.bodyFatPct);
}

class BodyMetricsCompanion extends UpdateCompanion<BodyMetric> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> date;
  final Value<double> weightKg;
  final Value<double?> bodyFatPct;
  final Value<int> rowid;
  const BodyMetricsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.bodyFatPct = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BodyMetricsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String date,
    required double weightKg,
    this.bodyFatPct = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       weightKg = Value(weightKg);
  static Insertable<BodyMetric> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? date,
    Expression<double>? weightKg,
    Expression<double>? bodyFatPct,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (weightKg != null) 'weight_kg': weightKg,
      if (bodyFatPct != null) 'body_fat_pct': bodyFatPct,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BodyMetricsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? date,
    Value<double>? weightKg,
    Value<double?>? bodyFatPct,
    Value<int>? rowid,
  }) {
    return BodyMetricsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      date: date ?? this.date,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPct: bodyFatPct ?? this.bodyFatPct,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (bodyFatPct.present) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMetricsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('weightKg: $weightKg, ')
          ..write('bodyFatPct: $bodyFatPct, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RemindersTable extends Reminders
    with TableInfo<$RemindersTable, Reminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RemindersTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<ReminderKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReminderKind>($RemindersTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<MealSlot?, String> slot =
      GeneratedColumn<String>(
        'slot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<MealSlot?>($RemindersTable.$converterslotn);
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    true,
    check: () => ComparableExpr(minuteOfDay).isBetweenValues(0, 1439),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    true,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    slot,
    minuteOfDay,
    enabled,
    weekday,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {kind, slot},
  ];
  @override
  Reminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $RemindersTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      slot: $RemindersTable.$converterslotn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slot'],
        ),
      ),
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      ),
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      ),
    );
  }

  @override
  $RemindersTable createAlias(String alias) {
    return $RemindersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReminderKind, String, String> $converterkind =
      const EnumNameConverter<ReminderKind>(ReminderKind.values);
  static JsonTypeConverter2<MealSlot, String, String> $converterslot =
      const EnumNameConverter<MealSlot>(MealSlot.values);
  static JsonTypeConverter2<MealSlot?, String?, String?> $converterslotn =
      JsonTypeConverter2.asNullable($converterslot);
}

class Reminder extends DataClass implements Insertable<Reminder> {
  final int id;
  final ReminderKind kind;

  /// The meal slot for a meal reminder; null otherwise.
  final MealSlot? slot;
  final int? minuteOfDay;
  final bool enabled;

  /// Null for the reminder itself: its switch and usual time. 1 (Monday)
  /// to 7 for one day that differs: another workout time, or a weigh-in day
  /// turned off. Added in schema 8.
  final int? weekday;
  const Reminder({
    required this.id,
    required this.kind,
    this.slot,
    this.minuteOfDay,
    required this.enabled,
    this.weekday,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || slot != null) {
      map['slot'] = Variable<String>(
        $RemindersTable.$converterslotn.toSql(slot),
      );
    }
    if (!nullToAbsent || minuteOfDay != null) {
      map['minute_of_day'] = Variable<int>(minuteOfDay);
    }
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || weekday != null) {
      map['weekday'] = Variable<int>(weekday);
    }
    return map;
  }

  RemindersCompanion toCompanion(bool nullToAbsent) {
    return RemindersCompanion(
      id: Value(id),
      kind: Value(kind),
      slot: slot == null && nullToAbsent ? const Value.absent() : Value(slot),
      minuteOfDay: minuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteOfDay),
      enabled: Value(enabled),
      weekday: weekday == null && nullToAbsent
          ? const Value.absent()
          : Value(weekday),
    );
  }

  factory Reminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reminder(
      id: serializer.fromJson<int>(json['id']),
      kind: $RemindersTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      slot: $RemindersTable.$converterslotn.fromJson(
        serializer.fromJson<String?>(json['slot']),
      ),
      minuteOfDay: serializer.fromJson<int?>(json['minuteOfDay']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      weekday: serializer.fromJson<int?>(json['weekday']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(
        $RemindersTable.$converterkind.toJson(kind),
      ),
      'slot': serializer.toJson<String?>(
        $RemindersTable.$converterslotn.toJson(slot),
      ),
      'minuteOfDay': serializer.toJson<int?>(minuteOfDay),
      'enabled': serializer.toJson<bool>(enabled),
      'weekday': serializer.toJson<int?>(weekday),
    };
  }

  Reminder copyWith({
    int? id,
    ReminderKind? kind,
    Value<MealSlot?> slot = const Value.absent(),
    Value<int?> minuteOfDay = const Value.absent(),
    bool? enabled,
    Value<int?> weekday = const Value.absent(),
  }) => Reminder(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    slot: slot.present ? slot.value : this.slot,
    minuteOfDay: minuteOfDay.present ? minuteOfDay.value : this.minuteOfDay,
    enabled: enabled ?? this.enabled,
    weekday: weekday.present ? weekday.value : this.weekday,
  );
  Reminder copyWithCompanion(RemindersCompanion data) {
    return Reminder(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      slot: data.slot.present ? data.slot.value : this.slot,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reminder(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('slot: $slot, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('enabled: $enabled, ')
          ..write('weekday: $weekday')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, kind, slot, minuteOfDay, enabled, weekday);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reminder &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.slot == this.slot &&
          other.minuteOfDay == this.minuteOfDay &&
          other.enabled == this.enabled &&
          other.weekday == this.weekday);
}

class RemindersCompanion extends UpdateCompanion<Reminder> {
  final Value<int> id;
  final Value<ReminderKind> kind;
  final Value<MealSlot?> slot;
  final Value<int?> minuteOfDay;
  final Value<bool> enabled;
  final Value<int?> weekday;
  const RemindersCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.slot = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.enabled = const Value.absent(),
    this.weekday = const Value.absent(),
  });
  RemindersCompanion.insert({
    this.id = const Value.absent(),
    required ReminderKind kind,
    this.slot = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.enabled = const Value.absent(),
    this.weekday = const Value.absent(),
  }) : kind = Value(kind);
  static Insertable<Reminder> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? slot,
    Expression<int>? minuteOfDay,
    Expression<bool>? enabled,
    Expression<int>? weekday,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (slot != null) 'slot': slot,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (enabled != null) 'enabled': enabled,
      if (weekday != null) 'weekday': weekday,
    });
  }

  RemindersCompanion copyWith({
    Value<int>? id,
    Value<ReminderKind>? kind,
    Value<MealSlot?>? slot,
    Value<int?>? minuteOfDay,
    Value<bool>? enabled,
    Value<int?>? weekday,
  }) {
    return RemindersCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      slot: slot ?? this.slot,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      enabled: enabled ?? this.enabled,
      weekday: weekday ?? this.weekday,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RemindersTable.$converterkind.toSql(kind.value),
      );
    }
    if (slot.present) {
      map['slot'] = Variable<String>(
        $RemindersTable.$converterslotn.toSql(slot.value),
      );
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RemindersCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('slot: $slot, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('enabled: $enabled, ')
          ..write('weekday: $weekday')
          ..write(')'))
        .toString();
  }
}

class $AppMetaTable extends AppMeta with TableInfo<$AppMetaTable, AppMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppMetaTable createAlias(String alias) {
    return $AppMetaTable(attachedDatabase, alias);
  }
}

class AppMetaData extends DataClass implements Insertable<AppMetaData> {
  final String key;
  final String value;
  const AppMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppMetaCompanion toCompanion(bool nullToAbsent) {
    return AppMetaCompanion(key: Value(key), value: Value(value));
  }

  factory AppMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppMetaData copyWith({String? key, String? value}) =>
      AppMetaData(key: key ?? this.key, value: value ?? this.value);
  AppMetaData copyWithCompanion(AppMetaCompanion data) {
    return AppMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class AppMetaCompanion extends UpdateCompanion<AppMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TargetAdjustmentsTable extends TargetAdjustments
    with TableInfo<$TargetAdjustmentsTable, TargetAdjustment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TargetAdjustmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<String> goalId = GeneratedColumn<String>(
    'goal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CheckInOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CheckInOutcome>(
        $TargetAdjustmentsTable.$converteroutcome,
      );
  @override
  late final GeneratedColumnWithTypeConverter<CheckInReason?, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<CheckInReason?>(
        $TargetAdjustmentsTable.$converterreasonn,
      );
  static const VerificationMeta _windowStartMeta = const VerificationMeta(
    'windowStart',
  );
  @override
  late final GeneratedColumn<String> windowStart = GeneratedColumn<String>(
    'window_start',
    aliasedName,
    false,
    check: () => isIsoDate(windowStart),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _windowEndMeta = const VerificationMeta(
    'windowEnd',
  );
  @override
  late final GeneratedColumn<String> windowEnd = GeneratedColumn<String>(
    'window_end',
    aliasedName,
    false,
    check: () => isIsoDate(windowEnd),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weighInsMeta = const VerificationMeta(
    'weighIns',
  );
  @override
  late final GeneratedColumn<int> weighIns = GeneratedColumn<int>(
    'weigh_ins',
    aliasedName,
    false,
    check: () => ComparableExpr(weighIns).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completeDaysMeta = const VerificationMeta(
    'completeDays',
  );
  @override
  late final GeneratedColumn<int> completeDays = GeneratedColumn<int>(
    'complete_days',
    aliasedName,
    false,
    check: () => ComparableExpr(completeDays).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avgIntakeKcalMeta = const VerificationMeta(
    'avgIntakeKcal',
  );
  @override
  late final GeneratedColumn<double> avgIntakeKcal = GeneratedColumn<double>(
    'avg_intake_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trendKgPerWeekMeta = const VerificationMeta(
    'trendKgPerWeek',
  );
  @override
  late final GeneratedColumn<double> trendKgPerWeek = GeneratedColumn<double>(
    'trend_kg_per_week',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trendWeightKgMeta = const VerificationMeta(
    'trendWeightKg',
  );
  @override
  late final GeneratedColumn<double> trendWeightKg = GeneratedColumn<double>(
    'trend_weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _measuredBurnKcalMeta = const VerificationMeta(
    'measuredBurnKcal',
  );
  @override
  late final GeneratedColumn<double> measuredBurnKcal = GeneratedColumn<double>(
    'measured_burn_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _previousBurnKcalMeta = const VerificationMeta(
    'previousBurnKcal',
  );
  @override
  late final GeneratedColumn<double> previousBurnKcal = GeneratedColumn<double>(
    'previous_burn_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _burnKcalMeta = const VerificationMeta(
    'burnKcal',
  );
  @override
  late final GeneratedColumn<double> burnKcal = GeneratedColumn<double>(
    'burn_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formulaBurnKcalMeta = const VerificationMeta(
    'formulaBurnKcal',
  );
  @override
  late final GeneratedColumn<double> formulaBurnKcal = GeneratedColumn<double>(
    'formula_burn_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _oldKcalMeta = const VerificationMeta(
    'oldKcal',
  );
  @override
  late final GeneratedColumn<int> oldKcal = GeneratedColumn<int>(
    'old_kcal',
    aliasedName,
    false,
    check: () => ComparableExpr(oldKcal).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldProteinGMeta = const VerificationMeta(
    'oldProteinG',
  );
  @override
  late final GeneratedColumn<int> oldProteinG = GeneratedColumn<int>(
    'old_protein_g',
    aliasedName,
    false,
    check: () => ComparableExpr(oldProteinG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldCarbGMeta = const VerificationMeta(
    'oldCarbG',
  );
  @override
  late final GeneratedColumn<int> oldCarbG = GeneratedColumn<int>(
    'old_carb_g',
    aliasedName,
    false,
    check: () => ComparableExpr(oldCarbG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldFatGMeta = const VerificationMeta(
    'oldFatG',
  );
  @override
  late final GeneratedColumn<int> oldFatG = GeneratedColumn<int>(
    'old_fat_g',
    aliasedName,
    false,
    check: () => ComparableExpr(oldFatG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalTargetMeta = const VerificationMeta(
    'kcalTarget',
  );
  @override
  late final GeneratedColumn<int> kcalTarget = GeneratedColumn<int>(
    'kcal_target',
    aliasedName,
    false,
    check: () => ComparableExpr(kcalTarget).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
    'protein_g',
    aliasedName,
    false,
    check: () => ComparableExpr(proteinG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbGMeta = const VerificationMeta('carbG');
  @override
  late final GeneratedColumn<int> carbG = GeneratedColumn<int>(
    'carb_g',
    aliasedName,
    false,
    check: () => ComparableExpr(carbG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<int> fatG = GeneratedColumn<int>(
    'fat_g',
    aliasedName,
    false,
    check: () => ComparableExpr(fatG).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    goalId,
    date,
    outcome,
    reason,
    windowStart,
    windowEnd,
    weighIns,
    completeDays,
    avgIntakeKcal,
    trendKgPerWeek,
    trendWeightKg,
    measuredBurnKcal,
    previousBurnKcal,
    burnKcal,
    formulaBurnKcal,
    oldKcal,
    oldProteinG,
    oldCarbG,
    oldFatG,
    kcalTarget,
    proteinG,
    carbG,
    fatG,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'target_adjustments';
  @override
  VerificationContext validateIntegrity(
    Insertable<TargetAdjustment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_goalIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('window_start')) {
      context.handle(
        _windowStartMeta,
        windowStart.isAcceptableOrUnknown(
          data['window_start']!,
          _windowStartMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_windowStartMeta);
    }
    if (data.containsKey('window_end')) {
      context.handle(
        _windowEndMeta,
        windowEnd.isAcceptableOrUnknown(data['window_end']!, _windowEndMeta),
      );
    } else if (isInserting) {
      context.missing(_windowEndMeta);
    }
    if (data.containsKey('weigh_ins')) {
      context.handle(
        _weighInsMeta,
        weighIns.isAcceptableOrUnknown(data['weigh_ins']!, _weighInsMeta),
      );
    } else if (isInserting) {
      context.missing(_weighInsMeta);
    }
    if (data.containsKey('complete_days')) {
      context.handle(
        _completeDaysMeta,
        completeDays.isAcceptableOrUnknown(
          data['complete_days']!,
          _completeDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completeDaysMeta);
    }
    if (data.containsKey('avg_intake_kcal')) {
      context.handle(
        _avgIntakeKcalMeta,
        avgIntakeKcal.isAcceptableOrUnknown(
          data['avg_intake_kcal']!,
          _avgIntakeKcalMeta,
        ),
      );
    }
    if (data.containsKey('trend_kg_per_week')) {
      context.handle(
        _trendKgPerWeekMeta,
        trendKgPerWeek.isAcceptableOrUnknown(
          data['trend_kg_per_week']!,
          _trendKgPerWeekMeta,
        ),
      );
    }
    if (data.containsKey('trend_weight_kg')) {
      context.handle(
        _trendWeightKgMeta,
        trendWeightKg.isAcceptableOrUnknown(
          data['trend_weight_kg']!,
          _trendWeightKgMeta,
        ),
      );
    }
    if (data.containsKey('measured_burn_kcal')) {
      context.handle(
        _measuredBurnKcalMeta,
        measuredBurnKcal.isAcceptableOrUnknown(
          data['measured_burn_kcal']!,
          _measuredBurnKcalMeta,
        ),
      );
    }
    if (data.containsKey('previous_burn_kcal')) {
      context.handle(
        _previousBurnKcalMeta,
        previousBurnKcal.isAcceptableOrUnknown(
          data['previous_burn_kcal']!,
          _previousBurnKcalMeta,
        ),
      );
    }
    if (data.containsKey('burn_kcal')) {
      context.handle(
        _burnKcalMeta,
        burnKcal.isAcceptableOrUnknown(data['burn_kcal']!, _burnKcalMeta),
      );
    }
    if (data.containsKey('formula_burn_kcal')) {
      context.handle(
        _formulaBurnKcalMeta,
        formulaBurnKcal.isAcceptableOrUnknown(
          data['formula_burn_kcal']!,
          _formulaBurnKcalMeta,
        ),
      );
    }
    if (data.containsKey('old_kcal')) {
      context.handle(
        _oldKcalMeta,
        oldKcal.isAcceptableOrUnknown(data['old_kcal']!, _oldKcalMeta),
      );
    } else if (isInserting) {
      context.missing(_oldKcalMeta);
    }
    if (data.containsKey('old_protein_g')) {
      context.handle(
        _oldProteinGMeta,
        oldProteinG.isAcceptableOrUnknown(
          data['old_protein_g']!,
          _oldProteinGMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_oldProteinGMeta);
    }
    if (data.containsKey('old_carb_g')) {
      context.handle(
        _oldCarbGMeta,
        oldCarbG.isAcceptableOrUnknown(data['old_carb_g']!, _oldCarbGMeta),
      );
    } else if (isInserting) {
      context.missing(_oldCarbGMeta);
    }
    if (data.containsKey('old_fat_g')) {
      context.handle(
        _oldFatGMeta,
        oldFatG.isAcceptableOrUnknown(data['old_fat_g']!, _oldFatGMeta),
      );
    } else if (isInserting) {
      context.missing(_oldFatGMeta);
    }
    if (data.containsKey('kcal_target')) {
      context.handle(
        _kcalTargetMeta,
        kcalTarget.isAcceptableOrUnknown(data['kcal_target']!, _kcalTargetMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalTargetMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carb_g')) {
      context.handle(
        _carbGMeta,
        carbG.isAcceptableOrUnknown(data['carb_g']!, _carbGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TargetAdjustment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TargetAdjustment(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      outcome: $TargetAdjustmentsTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      reason: $TargetAdjustmentsTable.$converterreasonn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        ),
      ),
      windowStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}window_start'],
      )!,
      windowEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}window_end'],
      )!,
      weighIns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weigh_ins'],
      )!,
      completeDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}complete_days'],
      )!,
      avgIntakeKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_intake_kcal'],
      ),
      trendKgPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trend_kg_per_week'],
      ),
      trendWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}trend_weight_kg'],
      ),
      measuredBurnKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}measured_burn_kcal'],
      ),
      previousBurnKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_burn_kcal'],
      ),
      burnKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}burn_kcal'],
      ),
      formulaBurnKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}formula_burn_kcal'],
      ),
      oldKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_kcal'],
      )!,
      oldProteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_protein_g'],
      )!,
      oldCarbG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_carb_g'],
      )!,
      oldFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}old_fat_g'],
      )!,
      kcalTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kcal_target'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}protein_g'],
      )!,
      carbG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carb_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fat_g'],
      )!,
    );
  }

  @override
  $TargetAdjustmentsTable createAlias(String alias) {
    return $TargetAdjustmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CheckInOutcome, String, String> $converteroutcome =
      const EnumNameConverter<CheckInOutcome>(CheckInOutcome.values);
  static JsonTypeConverter2<CheckInReason, String, String> $converterreason =
      const EnumNameConverter<CheckInReason>(CheckInReason.values);
  static JsonTypeConverter2<CheckInReason?, String?, String?>
  $converterreasonn = JsonTypeConverter2.asNullable($converterreason);
}

class TargetAdjustment extends DataClass
    implements Insertable<TargetAdjustment> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String goalId;

  /// The day it was answered; new targets apply from this day.
  final String date;
  final CheckInOutcome outcome;
  final CheckInReason? reason;
  final String windowStart;
  final String windowEnd;
  final int weighIns;
  final int completeDays;

  /// The working; all null when there wasn't enough data.
  final double? avgIntakeKcal;
  final double? trendKgPerWeek;
  final double? trendWeightKg;
  final double? measuredBurnKcal;
  final double? previousBurnKcal;
  final double? burnKcal;
  final double? formulaBurnKcal;
  final int oldKcal;
  final int oldProteinG;
  final int oldCarbG;
  final int oldFatG;
  final int kcalTarget;
  final int proteinG;
  final int carbG;
  final int fatG;
  const TargetAdjustment({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.goalId,
    required this.date,
    required this.outcome,
    this.reason,
    required this.windowStart,
    required this.windowEnd,
    required this.weighIns,
    required this.completeDays,
    this.avgIntakeKcal,
    this.trendKgPerWeek,
    this.trendWeightKg,
    this.measuredBurnKcal,
    this.previousBurnKcal,
    this.burnKcal,
    this.formulaBurnKcal,
    required this.oldKcal,
    required this.oldProteinG,
    required this.oldCarbG,
    required this.oldFatG,
    required this.kcalTarget,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['goal_id'] = Variable<String>(goalId);
    map['date'] = Variable<String>(date);
    {
      map['outcome'] = Variable<String>(
        $TargetAdjustmentsTable.$converteroutcome.toSql(outcome),
      );
    }
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(
        $TargetAdjustmentsTable.$converterreasonn.toSql(reason),
      );
    }
    map['window_start'] = Variable<String>(windowStart);
    map['window_end'] = Variable<String>(windowEnd);
    map['weigh_ins'] = Variable<int>(weighIns);
    map['complete_days'] = Variable<int>(completeDays);
    if (!nullToAbsent || avgIntakeKcal != null) {
      map['avg_intake_kcal'] = Variable<double>(avgIntakeKcal);
    }
    if (!nullToAbsent || trendKgPerWeek != null) {
      map['trend_kg_per_week'] = Variable<double>(trendKgPerWeek);
    }
    if (!nullToAbsent || trendWeightKg != null) {
      map['trend_weight_kg'] = Variable<double>(trendWeightKg);
    }
    if (!nullToAbsent || measuredBurnKcal != null) {
      map['measured_burn_kcal'] = Variable<double>(measuredBurnKcal);
    }
    if (!nullToAbsent || previousBurnKcal != null) {
      map['previous_burn_kcal'] = Variable<double>(previousBurnKcal);
    }
    if (!nullToAbsent || burnKcal != null) {
      map['burn_kcal'] = Variable<double>(burnKcal);
    }
    if (!nullToAbsent || formulaBurnKcal != null) {
      map['formula_burn_kcal'] = Variable<double>(formulaBurnKcal);
    }
    map['old_kcal'] = Variable<int>(oldKcal);
    map['old_protein_g'] = Variable<int>(oldProteinG);
    map['old_carb_g'] = Variable<int>(oldCarbG);
    map['old_fat_g'] = Variable<int>(oldFatG);
    map['kcal_target'] = Variable<int>(kcalTarget);
    map['protein_g'] = Variable<int>(proteinG);
    map['carb_g'] = Variable<int>(carbG);
    map['fat_g'] = Variable<int>(fatG);
    return map;
  }

  TargetAdjustmentsCompanion toCompanion(bool nullToAbsent) {
    return TargetAdjustmentsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      goalId: Value(goalId),
      date: Value(date),
      outcome: Value(outcome),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      windowStart: Value(windowStart),
      windowEnd: Value(windowEnd),
      weighIns: Value(weighIns),
      completeDays: Value(completeDays),
      avgIntakeKcal: avgIntakeKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(avgIntakeKcal),
      trendKgPerWeek: trendKgPerWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(trendKgPerWeek),
      trendWeightKg: trendWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(trendWeightKg),
      measuredBurnKcal: measuredBurnKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(measuredBurnKcal),
      previousBurnKcal: previousBurnKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBurnKcal),
      burnKcal: burnKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(burnKcal),
      formulaBurnKcal: formulaBurnKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(formulaBurnKcal),
      oldKcal: Value(oldKcal),
      oldProteinG: Value(oldProteinG),
      oldCarbG: Value(oldCarbG),
      oldFatG: Value(oldFatG),
      kcalTarget: Value(kcalTarget),
      proteinG: Value(proteinG),
      carbG: Value(carbG),
      fatG: Value(fatG),
    );
  }

  factory TargetAdjustment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TargetAdjustment(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      goalId: serializer.fromJson<String>(json['goalId']),
      date: serializer.fromJson<String>(json['date']),
      outcome: $TargetAdjustmentsTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      reason: $TargetAdjustmentsTable.$converterreasonn.fromJson(
        serializer.fromJson<String?>(json['reason']),
      ),
      windowStart: serializer.fromJson<String>(json['windowStart']),
      windowEnd: serializer.fromJson<String>(json['windowEnd']),
      weighIns: serializer.fromJson<int>(json['weighIns']),
      completeDays: serializer.fromJson<int>(json['completeDays']),
      avgIntakeKcal: serializer.fromJson<double?>(json['avgIntakeKcal']),
      trendKgPerWeek: serializer.fromJson<double?>(json['trendKgPerWeek']),
      trendWeightKg: serializer.fromJson<double?>(json['trendWeightKg']),
      measuredBurnKcal: serializer.fromJson<double?>(json['measuredBurnKcal']),
      previousBurnKcal: serializer.fromJson<double?>(json['previousBurnKcal']),
      burnKcal: serializer.fromJson<double?>(json['burnKcal']),
      formulaBurnKcal: serializer.fromJson<double?>(json['formulaBurnKcal']),
      oldKcal: serializer.fromJson<int>(json['oldKcal']),
      oldProteinG: serializer.fromJson<int>(json['oldProteinG']),
      oldCarbG: serializer.fromJson<int>(json['oldCarbG']),
      oldFatG: serializer.fromJson<int>(json['oldFatG']),
      kcalTarget: serializer.fromJson<int>(json['kcalTarget']),
      proteinG: serializer.fromJson<int>(json['proteinG']),
      carbG: serializer.fromJson<int>(json['carbG']),
      fatG: serializer.fromJson<int>(json['fatG']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'goalId': serializer.toJson<String>(goalId),
      'date': serializer.toJson<String>(date),
      'outcome': serializer.toJson<String>(
        $TargetAdjustmentsTable.$converteroutcome.toJson(outcome),
      ),
      'reason': serializer.toJson<String?>(
        $TargetAdjustmentsTable.$converterreasonn.toJson(reason),
      ),
      'windowStart': serializer.toJson<String>(windowStart),
      'windowEnd': serializer.toJson<String>(windowEnd),
      'weighIns': serializer.toJson<int>(weighIns),
      'completeDays': serializer.toJson<int>(completeDays),
      'avgIntakeKcal': serializer.toJson<double?>(avgIntakeKcal),
      'trendKgPerWeek': serializer.toJson<double?>(trendKgPerWeek),
      'trendWeightKg': serializer.toJson<double?>(trendWeightKg),
      'measuredBurnKcal': serializer.toJson<double?>(measuredBurnKcal),
      'previousBurnKcal': serializer.toJson<double?>(previousBurnKcal),
      'burnKcal': serializer.toJson<double?>(burnKcal),
      'formulaBurnKcal': serializer.toJson<double?>(formulaBurnKcal),
      'oldKcal': serializer.toJson<int>(oldKcal),
      'oldProteinG': serializer.toJson<int>(oldProteinG),
      'oldCarbG': serializer.toJson<int>(oldCarbG),
      'oldFatG': serializer.toJson<int>(oldFatG),
      'kcalTarget': serializer.toJson<int>(kcalTarget),
      'proteinG': serializer.toJson<int>(proteinG),
      'carbG': serializer.toJson<int>(carbG),
      'fatG': serializer.toJson<int>(fatG),
    };
  }

  TargetAdjustment copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? goalId,
    String? date,
    CheckInOutcome? outcome,
    Value<CheckInReason?> reason = const Value.absent(),
    String? windowStart,
    String? windowEnd,
    int? weighIns,
    int? completeDays,
    Value<double?> avgIntakeKcal = const Value.absent(),
    Value<double?> trendKgPerWeek = const Value.absent(),
    Value<double?> trendWeightKg = const Value.absent(),
    Value<double?> measuredBurnKcal = const Value.absent(),
    Value<double?> previousBurnKcal = const Value.absent(),
    Value<double?> burnKcal = const Value.absent(),
    Value<double?> formulaBurnKcal = const Value.absent(),
    int? oldKcal,
    int? oldProteinG,
    int? oldCarbG,
    int? oldFatG,
    int? kcalTarget,
    int? proteinG,
    int? carbG,
    int? fatG,
  }) => TargetAdjustment(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    goalId: goalId ?? this.goalId,
    date: date ?? this.date,
    outcome: outcome ?? this.outcome,
    reason: reason.present ? reason.value : this.reason,
    windowStart: windowStart ?? this.windowStart,
    windowEnd: windowEnd ?? this.windowEnd,
    weighIns: weighIns ?? this.weighIns,
    completeDays: completeDays ?? this.completeDays,
    avgIntakeKcal: avgIntakeKcal.present
        ? avgIntakeKcal.value
        : this.avgIntakeKcal,
    trendKgPerWeek: trendKgPerWeek.present
        ? trendKgPerWeek.value
        : this.trendKgPerWeek,
    trendWeightKg: trendWeightKg.present
        ? trendWeightKg.value
        : this.trendWeightKg,
    measuredBurnKcal: measuredBurnKcal.present
        ? measuredBurnKcal.value
        : this.measuredBurnKcal,
    previousBurnKcal: previousBurnKcal.present
        ? previousBurnKcal.value
        : this.previousBurnKcal,
    burnKcal: burnKcal.present ? burnKcal.value : this.burnKcal,
    formulaBurnKcal: formulaBurnKcal.present
        ? formulaBurnKcal.value
        : this.formulaBurnKcal,
    oldKcal: oldKcal ?? this.oldKcal,
    oldProteinG: oldProteinG ?? this.oldProteinG,
    oldCarbG: oldCarbG ?? this.oldCarbG,
    oldFatG: oldFatG ?? this.oldFatG,
    kcalTarget: kcalTarget ?? this.kcalTarget,
    proteinG: proteinG ?? this.proteinG,
    carbG: carbG ?? this.carbG,
    fatG: fatG ?? this.fatG,
  );
  TargetAdjustment copyWithCompanion(TargetAdjustmentsCompanion data) {
    return TargetAdjustment(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      date: data.date.present ? data.date.value : this.date,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      reason: data.reason.present ? data.reason.value : this.reason,
      windowStart: data.windowStart.present
          ? data.windowStart.value
          : this.windowStart,
      windowEnd: data.windowEnd.present ? data.windowEnd.value : this.windowEnd,
      weighIns: data.weighIns.present ? data.weighIns.value : this.weighIns,
      completeDays: data.completeDays.present
          ? data.completeDays.value
          : this.completeDays,
      avgIntakeKcal: data.avgIntakeKcal.present
          ? data.avgIntakeKcal.value
          : this.avgIntakeKcal,
      trendKgPerWeek: data.trendKgPerWeek.present
          ? data.trendKgPerWeek.value
          : this.trendKgPerWeek,
      trendWeightKg: data.trendWeightKg.present
          ? data.trendWeightKg.value
          : this.trendWeightKg,
      measuredBurnKcal: data.measuredBurnKcal.present
          ? data.measuredBurnKcal.value
          : this.measuredBurnKcal,
      previousBurnKcal: data.previousBurnKcal.present
          ? data.previousBurnKcal.value
          : this.previousBurnKcal,
      burnKcal: data.burnKcal.present ? data.burnKcal.value : this.burnKcal,
      formulaBurnKcal: data.formulaBurnKcal.present
          ? data.formulaBurnKcal.value
          : this.formulaBurnKcal,
      oldKcal: data.oldKcal.present ? data.oldKcal.value : this.oldKcal,
      oldProteinG: data.oldProteinG.present
          ? data.oldProteinG.value
          : this.oldProteinG,
      oldCarbG: data.oldCarbG.present ? data.oldCarbG.value : this.oldCarbG,
      oldFatG: data.oldFatG.present ? data.oldFatG.value : this.oldFatG,
      kcalTarget: data.kcalTarget.present
          ? data.kcalTarget.value
          : this.kcalTarget,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbG: data.carbG.present ? data.carbG.value : this.carbG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TargetAdjustment(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('outcome: $outcome, ')
          ..write('reason: $reason, ')
          ..write('windowStart: $windowStart, ')
          ..write('windowEnd: $windowEnd, ')
          ..write('weighIns: $weighIns, ')
          ..write('completeDays: $completeDays, ')
          ..write('avgIntakeKcal: $avgIntakeKcal, ')
          ..write('trendKgPerWeek: $trendKgPerWeek, ')
          ..write('trendWeightKg: $trendWeightKg, ')
          ..write('measuredBurnKcal: $measuredBurnKcal, ')
          ..write('previousBurnKcal: $previousBurnKcal, ')
          ..write('burnKcal: $burnKcal, ')
          ..write('formulaBurnKcal: $formulaBurnKcal, ')
          ..write('oldKcal: $oldKcal, ')
          ..write('oldProteinG: $oldProteinG, ')
          ..write('oldCarbG: $oldCarbG, ')
          ..write('oldFatG: $oldFatG, ')
          ..write('kcalTarget: $kcalTarget, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    updatedAt,
    deleted,
    id,
    goalId,
    date,
    outcome,
    reason,
    windowStart,
    windowEnd,
    weighIns,
    completeDays,
    avgIntakeKcal,
    trendKgPerWeek,
    trendWeightKg,
    measuredBurnKcal,
    previousBurnKcal,
    burnKcal,
    formulaBurnKcal,
    oldKcal,
    oldProteinG,
    oldCarbG,
    oldFatG,
    kcalTarget,
    proteinG,
    carbG,
    fatG,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TargetAdjustment &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.goalId == this.goalId &&
          other.date == this.date &&
          other.outcome == this.outcome &&
          other.reason == this.reason &&
          other.windowStart == this.windowStart &&
          other.windowEnd == this.windowEnd &&
          other.weighIns == this.weighIns &&
          other.completeDays == this.completeDays &&
          other.avgIntakeKcal == this.avgIntakeKcal &&
          other.trendKgPerWeek == this.trendKgPerWeek &&
          other.trendWeightKg == this.trendWeightKg &&
          other.measuredBurnKcal == this.measuredBurnKcal &&
          other.previousBurnKcal == this.previousBurnKcal &&
          other.burnKcal == this.burnKcal &&
          other.formulaBurnKcal == this.formulaBurnKcal &&
          other.oldKcal == this.oldKcal &&
          other.oldProteinG == this.oldProteinG &&
          other.oldCarbG == this.oldCarbG &&
          other.oldFatG == this.oldFatG &&
          other.kcalTarget == this.kcalTarget &&
          other.proteinG == this.proteinG &&
          other.carbG == this.carbG &&
          other.fatG == this.fatG);
}

class TargetAdjustmentsCompanion extends UpdateCompanion<TargetAdjustment> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> goalId;
  final Value<String> date;
  final Value<CheckInOutcome> outcome;
  final Value<CheckInReason?> reason;
  final Value<String> windowStart;
  final Value<String> windowEnd;
  final Value<int> weighIns;
  final Value<int> completeDays;
  final Value<double?> avgIntakeKcal;
  final Value<double?> trendKgPerWeek;
  final Value<double?> trendWeightKg;
  final Value<double?> measuredBurnKcal;
  final Value<double?> previousBurnKcal;
  final Value<double?> burnKcal;
  final Value<double?> formulaBurnKcal;
  final Value<int> oldKcal;
  final Value<int> oldProteinG;
  final Value<int> oldCarbG;
  final Value<int> oldFatG;
  final Value<int> kcalTarget;
  final Value<int> proteinG;
  final Value<int> carbG;
  final Value<int> fatG;
  final Value<int> rowid;
  const TargetAdjustmentsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.goalId = const Value.absent(),
    this.date = const Value.absent(),
    this.outcome = const Value.absent(),
    this.reason = const Value.absent(),
    this.windowStart = const Value.absent(),
    this.windowEnd = const Value.absent(),
    this.weighIns = const Value.absent(),
    this.completeDays = const Value.absent(),
    this.avgIntakeKcal = const Value.absent(),
    this.trendKgPerWeek = const Value.absent(),
    this.trendWeightKg = const Value.absent(),
    this.measuredBurnKcal = const Value.absent(),
    this.previousBurnKcal = const Value.absent(),
    this.burnKcal = const Value.absent(),
    this.formulaBurnKcal = const Value.absent(),
    this.oldKcal = const Value.absent(),
    this.oldProteinG = const Value.absent(),
    this.oldCarbG = const Value.absent(),
    this.oldFatG = const Value.absent(),
    this.kcalTarget = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TargetAdjustmentsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String goalId,
    required String date,
    required CheckInOutcome outcome,
    this.reason = const Value.absent(),
    required String windowStart,
    required String windowEnd,
    required int weighIns,
    required int completeDays,
    this.avgIntakeKcal = const Value.absent(),
    this.trendKgPerWeek = const Value.absent(),
    this.trendWeightKg = const Value.absent(),
    this.measuredBurnKcal = const Value.absent(),
    this.previousBurnKcal = const Value.absent(),
    this.burnKcal = const Value.absent(),
    this.formulaBurnKcal = const Value.absent(),
    required int oldKcal,
    required int oldProteinG,
    required int oldCarbG,
    required int oldFatG,
    required int kcalTarget,
    required int proteinG,
    required int carbG,
    required int fatG,
    this.rowid = const Value.absent(),
  }) : goalId = Value(goalId),
       date = Value(date),
       outcome = Value(outcome),
       windowStart = Value(windowStart),
       windowEnd = Value(windowEnd),
       weighIns = Value(weighIns),
       completeDays = Value(completeDays),
       oldKcal = Value(oldKcal),
       oldProteinG = Value(oldProteinG),
       oldCarbG = Value(oldCarbG),
       oldFatG = Value(oldFatG),
       kcalTarget = Value(kcalTarget),
       proteinG = Value(proteinG),
       carbG = Value(carbG),
       fatG = Value(fatG);
  static Insertable<TargetAdjustment> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? goalId,
    Expression<String>? date,
    Expression<String>? outcome,
    Expression<String>? reason,
    Expression<String>? windowStart,
    Expression<String>? windowEnd,
    Expression<int>? weighIns,
    Expression<int>? completeDays,
    Expression<double>? avgIntakeKcal,
    Expression<double>? trendKgPerWeek,
    Expression<double>? trendWeightKg,
    Expression<double>? measuredBurnKcal,
    Expression<double>? previousBurnKcal,
    Expression<double>? burnKcal,
    Expression<double>? formulaBurnKcal,
    Expression<int>? oldKcal,
    Expression<int>? oldProteinG,
    Expression<int>? oldCarbG,
    Expression<int>? oldFatG,
    Expression<int>? kcalTarget,
    Expression<int>? proteinG,
    Expression<int>? carbG,
    Expression<int>? fatG,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (goalId != null) 'goal_id': goalId,
      if (date != null) 'date': date,
      if (outcome != null) 'outcome': outcome,
      if (reason != null) 'reason': reason,
      if (windowStart != null) 'window_start': windowStart,
      if (windowEnd != null) 'window_end': windowEnd,
      if (weighIns != null) 'weigh_ins': weighIns,
      if (completeDays != null) 'complete_days': completeDays,
      if (avgIntakeKcal != null) 'avg_intake_kcal': avgIntakeKcal,
      if (trendKgPerWeek != null) 'trend_kg_per_week': trendKgPerWeek,
      if (trendWeightKg != null) 'trend_weight_kg': trendWeightKg,
      if (measuredBurnKcal != null) 'measured_burn_kcal': measuredBurnKcal,
      if (previousBurnKcal != null) 'previous_burn_kcal': previousBurnKcal,
      if (burnKcal != null) 'burn_kcal': burnKcal,
      if (formulaBurnKcal != null) 'formula_burn_kcal': formulaBurnKcal,
      if (oldKcal != null) 'old_kcal': oldKcal,
      if (oldProteinG != null) 'old_protein_g': oldProteinG,
      if (oldCarbG != null) 'old_carb_g': oldCarbG,
      if (oldFatG != null) 'old_fat_g': oldFatG,
      if (kcalTarget != null) 'kcal_target': kcalTarget,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbG != null) 'carb_g': carbG,
      if (fatG != null) 'fat_g': fatG,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TargetAdjustmentsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? goalId,
    Value<String>? date,
    Value<CheckInOutcome>? outcome,
    Value<CheckInReason?>? reason,
    Value<String>? windowStart,
    Value<String>? windowEnd,
    Value<int>? weighIns,
    Value<int>? completeDays,
    Value<double?>? avgIntakeKcal,
    Value<double?>? trendKgPerWeek,
    Value<double?>? trendWeightKg,
    Value<double?>? measuredBurnKcal,
    Value<double?>? previousBurnKcal,
    Value<double?>? burnKcal,
    Value<double?>? formulaBurnKcal,
    Value<int>? oldKcal,
    Value<int>? oldProteinG,
    Value<int>? oldCarbG,
    Value<int>? oldFatG,
    Value<int>? kcalTarget,
    Value<int>? proteinG,
    Value<int>? carbG,
    Value<int>? fatG,
    Value<int>? rowid,
  }) {
    return TargetAdjustmentsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      date: date ?? this.date,
      outcome: outcome ?? this.outcome,
      reason: reason ?? this.reason,
      windowStart: windowStart ?? this.windowStart,
      windowEnd: windowEnd ?? this.windowEnd,
      weighIns: weighIns ?? this.weighIns,
      completeDays: completeDays ?? this.completeDays,
      avgIntakeKcal: avgIntakeKcal ?? this.avgIntakeKcal,
      trendKgPerWeek: trendKgPerWeek ?? this.trendKgPerWeek,
      trendWeightKg: trendWeightKg ?? this.trendWeightKg,
      measuredBurnKcal: measuredBurnKcal ?? this.measuredBurnKcal,
      previousBurnKcal: previousBurnKcal ?? this.previousBurnKcal,
      burnKcal: burnKcal ?? this.burnKcal,
      formulaBurnKcal: formulaBurnKcal ?? this.formulaBurnKcal,
      oldKcal: oldKcal ?? this.oldKcal,
      oldProteinG: oldProteinG ?? this.oldProteinG,
      oldCarbG: oldCarbG ?? this.oldCarbG,
      oldFatG: oldFatG ?? this.oldFatG,
      kcalTarget: kcalTarget ?? this.kcalTarget,
      proteinG: proteinG ?? this.proteinG,
      carbG: carbG ?? this.carbG,
      fatG: fatG ?? this.fatG,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<String>(goalId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $TargetAdjustmentsTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $TargetAdjustmentsTable.$converterreasonn.toSql(reason.value),
      );
    }
    if (windowStart.present) {
      map['window_start'] = Variable<String>(windowStart.value);
    }
    if (windowEnd.present) {
      map['window_end'] = Variable<String>(windowEnd.value);
    }
    if (weighIns.present) {
      map['weigh_ins'] = Variable<int>(weighIns.value);
    }
    if (completeDays.present) {
      map['complete_days'] = Variable<int>(completeDays.value);
    }
    if (avgIntakeKcal.present) {
      map['avg_intake_kcal'] = Variable<double>(avgIntakeKcal.value);
    }
    if (trendKgPerWeek.present) {
      map['trend_kg_per_week'] = Variable<double>(trendKgPerWeek.value);
    }
    if (trendWeightKg.present) {
      map['trend_weight_kg'] = Variable<double>(trendWeightKg.value);
    }
    if (measuredBurnKcal.present) {
      map['measured_burn_kcal'] = Variable<double>(measuredBurnKcal.value);
    }
    if (previousBurnKcal.present) {
      map['previous_burn_kcal'] = Variable<double>(previousBurnKcal.value);
    }
    if (burnKcal.present) {
      map['burn_kcal'] = Variable<double>(burnKcal.value);
    }
    if (formulaBurnKcal.present) {
      map['formula_burn_kcal'] = Variable<double>(formulaBurnKcal.value);
    }
    if (oldKcal.present) {
      map['old_kcal'] = Variable<int>(oldKcal.value);
    }
    if (oldProteinG.present) {
      map['old_protein_g'] = Variable<int>(oldProteinG.value);
    }
    if (oldCarbG.present) {
      map['old_carb_g'] = Variable<int>(oldCarbG.value);
    }
    if (oldFatG.present) {
      map['old_fat_g'] = Variable<int>(oldFatG.value);
    }
    if (kcalTarget.present) {
      map['kcal_target'] = Variable<int>(kcalTarget.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (carbG.present) {
      map['carb_g'] = Variable<int>(carbG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<int>(fatG.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TargetAdjustmentsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('goalId: $goalId, ')
          ..write('date: $date, ')
          ..write('outcome: $outcome, ')
          ..write('reason: $reason, ')
          ..write('windowStart: $windowStart, ')
          ..write('windowEnd: $windowEnd, ')
          ..write('weighIns: $weighIns, ')
          ..write('completeDays: $completeDays, ')
          ..write('avgIntakeKcal: $avgIntakeKcal, ')
          ..write('trendKgPerWeek: $trendKgPerWeek, ')
          ..write('trendWeightKg: $trendWeightKg, ')
          ..write('measuredBurnKcal: $measuredBurnKcal, ')
          ..write('previousBurnKcal: $previousBurnKcal, ')
          ..write('burnKcal: $burnKcal, ')
          ..write('formulaBurnKcal: $formulaBurnKcal, ')
          ..write('oldKcal: $oldKcal, ')
          ..write('oldProteinG: $oldProteinG, ')
          ..write('oldCarbG: $oldCarbG, ')
          ..write('oldFatG: $oldFatG, ')
          ..write('kcalTarget: $kcalTarget, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdaptivePausesTable extends AdaptivePauses
    with TableInfo<$AdaptivePausesTable, AdaptivePause> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdaptivePausesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    false,
    check: () => isIsoDate(startDate),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<String> endDate = GeneratedColumn<String>(
    'end_date',
    aliasedName,
    true,
    check: () => isIsoDate(endDate),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PauseReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PauseReason>($AdaptivePausesTable.$converterreason);
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    startDate,
    endDate,
    reason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'adaptive_pauses';
  @override
  VerificationContext validateIntegrity(
    Insertable<AdaptivePause> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AdaptivePause map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdaptivePause(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}end_date'],
      ),
      reason: $AdaptivePausesTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
    );
  }

  @override
  $AdaptivePausesTable createAlias(String alias) {
    return $AdaptivePausesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PauseReason, String, String> $converterreason =
      const EnumNameConverter<PauseReason>(PauseReason.values);
}

class AdaptivePause extends DataClass implements Insertable<AdaptivePause> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String startDate;
  final String? endDate;
  final PauseReason reason;
  const AdaptivePause({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.startDate,
    this.endDate,
    required this.reason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['start_date'] = Variable<String>(startDate);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(endDate);
    }
    {
      map['reason'] = Variable<String>(
        $AdaptivePausesTable.$converterreason.toSql(reason),
      );
    }
    return map;
  }

  AdaptivePausesCompanion toCompanion(bool nullToAbsent) {
    return AdaptivePausesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      startDate: Value(startDate),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      reason: Value(reason),
    );
  }

  factory AdaptivePause.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdaptivePause(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      startDate: serializer.fromJson<String>(json['startDate']),
      endDate: serializer.fromJson<String?>(json['endDate']),
      reason: $AdaptivePausesTable.$converterreason.fromJson(
        serializer.fromJson<String>(json['reason']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'startDate': serializer.toJson<String>(startDate),
      'endDate': serializer.toJson<String?>(endDate),
      'reason': serializer.toJson<String>(
        $AdaptivePausesTable.$converterreason.toJson(reason),
      ),
    };
  }

  AdaptivePause copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? startDate,
    Value<String?> endDate = const Value.absent(),
    PauseReason? reason,
  }) => AdaptivePause(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    endDate: endDate.present ? endDate.value : this.endDate,
    reason: reason ?? this.reason,
  );
  AdaptivePause copyWithCompanion(AdaptivePausesCompanion data) {
    return AdaptivePause(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      reason: data.reason.present ? data.reason.value : this.reason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdaptivePause(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('reason: $reason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deleted, id, startDate, endDate, reason);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdaptivePause &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.reason == this.reason);
}

class AdaptivePausesCompanion extends UpdateCompanion<AdaptivePause> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> startDate;
  final Value<String?> endDate;
  final Value<PauseReason> reason;
  final Value<int> rowid;
  const AdaptivePausesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.reason = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdaptivePausesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String startDate,
    this.endDate = const Value.absent(),
    required PauseReason reason,
    this.rowid = const Value.absent(),
  }) : startDate = Value(startDate),
       reason = Value(reason);
  static Insertable<AdaptivePause> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? startDate,
    Expression<String>? endDate,
    Expression<String>? reason,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (reason != null) 'reason': reason,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdaptivePausesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? startDate,
    Value<String?>? endDate,
    Value<PauseReason>? reason,
    Value<int>? rowid,
  }) {
    return AdaptivePausesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(endDate.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $AdaptivePausesTable.$converterreason.toSql(reason.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdaptivePausesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('reason: $reason, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayMarksTable extends DayMarks with TableInfo<$DayMarksTable, DayMark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skippedBreakfastMeta = const VerificationMeta(
    'skippedBreakfast',
  );
  @override
  late final GeneratedColumn<bool> skippedBreakfast = GeneratedColumn<bool>(
    'skipped_breakfast',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped_breakfast" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _skippedLunchMeta = const VerificationMeta(
    'skippedLunch',
  );
  @override
  late final GeneratedColumn<bool> skippedLunch = GeneratedColumn<bool>(
    'skipped_lunch',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped_lunch" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _skippedDinnerMeta = const VerificationMeta(
    'skippedDinner',
  );
  @override
  late final GeneratedColumn<bool> skippedDinner = GeneratedColumn<bool>(
    'skipped_dinner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped_dinner" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _partlyLoggedMeta = const VerificationMeta(
    'partlyLogged',
  );
  @override
  late final GeneratedColumn<bool> partlyLogged = GeneratedColumn<bool>(
    'partly_logged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("partly_logged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    date,
    skippedBreakfast,
    skippedLunch,
    skippedDinner,
    partlyLogged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayMark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('skipped_breakfast')) {
      context.handle(
        _skippedBreakfastMeta,
        skippedBreakfast.isAcceptableOrUnknown(
          data['skipped_breakfast']!,
          _skippedBreakfastMeta,
        ),
      );
    }
    if (data.containsKey('skipped_lunch')) {
      context.handle(
        _skippedLunchMeta,
        skippedLunch.isAcceptableOrUnknown(
          data['skipped_lunch']!,
          _skippedLunchMeta,
        ),
      );
    }
    if (data.containsKey('skipped_dinner')) {
      context.handle(
        _skippedDinnerMeta,
        skippedDinner.isAcceptableOrUnknown(
          data['skipped_dinner']!,
          _skippedDinnerMeta,
        ),
      );
    }
    if (data.containsKey('partly_logged')) {
      context.handle(
        _partlyLoggedMeta,
        partlyLogged.isAcceptableOrUnknown(
          data['partly_logged']!,
          _partlyLoggedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DayMark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayMark(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      skippedBreakfast: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped_breakfast'],
      )!,
      skippedLunch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped_lunch'],
      )!,
      skippedDinner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped_dinner'],
      )!,
      partlyLogged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}partly_logged'],
      )!,
    );
  }

  @override
  $DayMarksTable createAlias(String alias) {
    return $DayMarksTable(attachedDatabase, alias);
  }
}

class DayMark extends DataClass implements Insertable<DayMark> {
  final DateTime updatedAt;
  final bool deleted;
  final String date;
  final bool skippedBreakfast;
  final bool skippedLunch;
  final bool skippedDinner;
  final bool partlyLogged;
  const DayMark({
    required this.updatedAt,
    required this.deleted,
    required this.date,
    required this.skippedBreakfast,
    required this.skippedLunch,
    required this.skippedDinner,
    required this.partlyLogged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['date'] = Variable<String>(date);
    map['skipped_breakfast'] = Variable<bool>(skippedBreakfast);
    map['skipped_lunch'] = Variable<bool>(skippedLunch);
    map['skipped_dinner'] = Variable<bool>(skippedDinner);
    map['partly_logged'] = Variable<bool>(partlyLogged);
    return map;
  }

  DayMarksCompanion toCompanion(bool nullToAbsent) {
    return DayMarksCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      date: Value(date),
      skippedBreakfast: Value(skippedBreakfast),
      skippedLunch: Value(skippedLunch),
      skippedDinner: Value(skippedDinner),
      partlyLogged: Value(partlyLogged),
    );
  }

  factory DayMark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayMark(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      date: serializer.fromJson<String>(json['date']),
      skippedBreakfast: serializer.fromJson<bool>(json['skippedBreakfast']),
      skippedLunch: serializer.fromJson<bool>(json['skippedLunch']),
      skippedDinner: serializer.fromJson<bool>(json['skippedDinner']),
      partlyLogged: serializer.fromJson<bool>(json['partlyLogged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'date': serializer.toJson<String>(date),
      'skippedBreakfast': serializer.toJson<bool>(skippedBreakfast),
      'skippedLunch': serializer.toJson<bool>(skippedLunch),
      'skippedDinner': serializer.toJson<bool>(skippedDinner),
      'partlyLogged': serializer.toJson<bool>(partlyLogged),
    };
  }

  DayMark copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? date,
    bool? skippedBreakfast,
    bool? skippedLunch,
    bool? skippedDinner,
    bool? partlyLogged,
  }) => DayMark(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    date: date ?? this.date,
    skippedBreakfast: skippedBreakfast ?? this.skippedBreakfast,
    skippedLunch: skippedLunch ?? this.skippedLunch,
    skippedDinner: skippedDinner ?? this.skippedDinner,
    partlyLogged: partlyLogged ?? this.partlyLogged,
  );
  DayMark copyWithCompanion(DayMarksCompanion data) {
    return DayMark(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      date: data.date.present ? data.date.value : this.date,
      skippedBreakfast: data.skippedBreakfast.present
          ? data.skippedBreakfast.value
          : this.skippedBreakfast,
      skippedLunch: data.skippedLunch.present
          ? data.skippedLunch.value
          : this.skippedLunch,
      skippedDinner: data.skippedDinner.present
          ? data.skippedDinner.value
          : this.skippedDinner,
      partlyLogged: data.partlyLogged.present
          ? data.partlyLogged.value
          : this.partlyLogged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayMark(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('date: $date, ')
          ..write('skippedBreakfast: $skippedBreakfast, ')
          ..write('skippedLunch: $skippedLunch, ')
          ..write('skippedDinner: $skippedDinner, ')
          ..write('partlyLogged: $partlyLogged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    date,
    skippedBreakfast,
    skippedLunch,
    skippedDinner,
    partlyLogged,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayMark &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.date == this.date &&
          other.skippedBreakfast == this.skippedBreakfast &&
          other.skippedLunch == this.skippedLunch &&
          other.skippedDinner == this.skippedDinner &&
          other.partlyLogged == this.partlyLogged);
}

class DayMarksCompanion extends UpdateCompanion<DayMark> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> date;
  final Value<bool> skippedBreakfast;
  final Value<bool> skippedLunch;
  final Value<bool> skippedDinner;
  final Value<bool> partlyLogged;
  final Value<int> rowid;
  const DayMarksCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.date = const Value.absent(),
    this.skippedBreakfast = const Value.absent(),
    this.skippedLunch = const Value.absent(),
    this.skippedDinner = const Value.absent(),
    this.partlyLogged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayMarksCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    required String date,
    this.skippedBreakfast = const Value.absent(),
    this.skippedLunch = const Value.absent(),
    this.skippedDinner = const Value.absent(),
    this.partlyLogged = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DayMark> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? date,
    Expression<bool>? skippedBreakfast,
    Expression<bool>? skippedLunch,
    Expression<bool>? skippedDinner,
    Expression<bool>? partlyLogged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (date != null) 'date': date,
      if (skippedBreakfast != null) 'skipped_breakfast': skippedBreakfast,
      if (skippedLunch != null) 'skipped_lunch': skippedLunch,
      if (skippedDinner != null) 'skipped_dinner': skippedDinner,
      if (partlyLogged != null) 'partly_logged': partlyLogged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayMarksCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? date,
    Value<bool>? skippedBreakfast,
    Value<bool>? skippedLunch,
    Value<bool>? skippedDinner,
    Value<bool>? partlyLogged,
    Value<int>? rowid,
  }) {
    return DayMarksCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      date: date ?? this.date,
      skippedBreakfast: skippedBreakfast ?? this.skippedBreakfast,
      skippedLunch: skippedLunch ?? this.skippedLunch,
      skippedDinner: skippedDinner ?? this.skippedDinner,
      partlyLogged: partlyLogged ?? this.partlyLogged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (skippedBreakfast.present) {
      map['skipped_breakfast'] = Variable<bool>(skippedBreakfast.value);
    }
    if (skippedLunch.present) {
      map['skipped_lunch'] = Variable<bool>(skippedLunch.value);
    }
    if (skippedDinner.present) {
      map['skipped_dinner'] = Variable<bool>(skippedDinner.value);
    }
    if (partlyLogged.present) {
      map['partly_logged'] = Variable<bool>(partlyLogged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayMarksCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('date: $date, ')
          ..write('skippedBreakfast: $skippedBreakfast, ')
          ..write('skippedLunch: $skippedLunch, ')
          ..write('skippedDinner: $skippedDinner, ')
          ..write('partlyLogged: $partlyLogged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodsTable extends Foods with TableInfo<$FoodsTable, Food> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
    'brand',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 60),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FoodSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FoodSource>($FoodsTable.$convertersource);
  @override
  late final GeneratedColumnWithTypeConverter<FoodKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<FoodKind>($FoodsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<FoodGroup?, String> foodGroup =
      GeneratedColumn<String>(
        'food_group',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<FoodGroup?>($FoodsTable.$converterfoodGroupn);
  static const VerificationMeta _kcal100gMeta = const VerificationMeta(
    'kcal100g',
  );
  @override
  late final GeneratedColumn<double> kcal100g = GeneratedColumn<double>(
    'kcal100g',
    aliasedName,
    false,
    check: () => ComparableExpr(kcal100g).isBetweenValues(0, 900),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _protein100gMeta = const VerificationMeta(
    'protein100g',
  );
  @override
  late final GeneratedColumn<double> protein100g = GeneratedColumn<double>(
    'protein100g',
    aliasedName,
    false,
    check: () => ComparableExpr(protein100g).isBetweenValues(0, 100),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carb100gMeta = const VerificationMeta(
    'carb100g',
  );
  @override
  late final GeneratedColumn<double> carb100g = GeneratedColumn<double>(
    'carb100g',
    aliasedName,
    false,
    check: () => ComparableExpr(carb100g).isBetweenValues(0, 100),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fat100gMeta = const VerificationMeta(
    'fat100g',
  );
  @override
  late final GeneratedColumn<double> fat100g = GeneratedColumn<double>(
    'fat100g',
    aliasedName,
    false,
    check: () => ComparableExpr(fat100g).isBetweenValues(0, 100),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sugar100gMeta = const VerificationMeta(
    'sugar100g',
  );
  @override
  late final GeneratedColumn<double> sugar100g = GeneratedColumn<double>(
    'sugar100g',
    aliasedName,
    true,
    check: () => ComparableExpr(sugar100g).isBetweenValues(0, 100),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fibre100gMeta = const VerificationMeta(
    'fibre100g',
  );
  @override
  late final GeneratedColumn<double> fibre100g = GeneratedColumn<double>(
    'fibre100g',
    aliasedName,
    true,
    check: () => ComparableExpr(fibre100g).isBetweenValues(0, 100),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMg100gMeta = const VerificationMeta(
    'sodiumMg100g',
  );
  @override
  late final GeneratedColumn<double> sodiumMg100g = GeneratedColumn<double>(
    'sodium_mg100g',
    aliasedName,
    true,
    check: () => ComparableExpr(sodiumMg100g).isBetweenValues(0, 100000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ediblePortionPctMeta = const VerificationMeta(
    'ediblePortionPct',
  );
  @override
  late final GeneratedColumn<double> ediblePortionPct = GeneratedColumn<double>(
    'edible_portion_pct',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(ediblePortionPct).isBiggerThanValue(0) &
        ComparableExpr(ediblePortionPct).isSmallerOrEqualValue(100),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(100.0),
  );
  static const VerificationMeta _cookedYieldFactorMeta = const VerificationMeta(
    'cookedYieldFactor',
  );
  @override
  late final GeneratedColumn<double> cookedYieldFactor =
      GeneratedColumn<double>(
        'cooked_yield_factor',
        aliasedName,
        true,
        check: () => ComparableExpr(cookedYieldFactor).isBiggerThanValue(0),
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _densityGPerMlMeta = const VerificationMeta(
    'densityGPerMl',
  );
  @override
  late final GeneratedColumn<double> densityGPerMl = GeneratedColumn<double>(
    'density_g_per_ml',
    aliasedName,
    true,
    check: () => ComparableExpr(densityGPerMl).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _macrosEstimatedMeta = const VerificationMeta(
    'macrosEstimated',
  );
  @override
  late final GeneratedColumn<bool> macrosEstimated = GeneratedColumn<bool>(
    'macros_estimated',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("macros_estimated" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _searchNamesMeta = const VerificationMeta(
    'searchNames',
  );
  @override
  late final GeneratedColumn<String> searchNames = GeneratedColumn<String>(
    'search_names',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    name,
    brand,
    source,
    kind,
    foodGroup,
    kcal100g,
    protein100g,
    carb100g,
    fat100g,
    sugar100g,
    fibre100g,
    sodiumMg100g,
    ediblePortionPct,
    cookedYieldFactor,
    densityGPerMl,
    macrosEstimated,
    searchNames,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'foods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Food> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    if (data.containsKey('brand')) {
      context.handle(
        _brandMeta,
        brand.isAcceptableOrUnknown(data['brand']!, _brandMeta),
      );
    }
    if (data.containsKey('kcal100g')) {
      context.handle(
        _kcal100gMeta,
        kcal100g.isAcceptableOrUnknown(data['kcal100g']!, _kcal100gMeta),
      );
    } else if (isInserting) {
      context.missing(_kcal100gMeta);
    }
    if (data.containsKey('protein100g')) {
      context.handle(
        _protein100gMeta,
        protein100g.isAcceptableOrUnknown(
          data['protein100g']!,
          _protein100gMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_protein100gMeta);
    }
    if (data.containsKey('carb100g')) {
      context.handle(
        _carb100gMeta,
        carb100g.isAcceptableOrUnknown(data['carb100g']!, _carb100gMeta),
      );
    } else if (isInserting) {
      context.missing(_carb100gMeta);
    }
    if (data.containsKey('fat100g')) {
      context.handle(
        _fat100gMeta,
        fat100g.isAcceptableOrUnknown(data['fat100g']!, _fat100gMeta),
      );
    } else if (isInserting) {
      context.missing(_fat100gMeta);
    }
    if (data.containsKey('sugar100g')) {
      context.handle(
        _sugar100gMeta,
        sugar100g.isAcceptableOrUnknown(data['sugar100g']!, _sugar100gMeta),
      );
    }
    if (data.containsKey('fibre100g')) {
      context.handle(
        _fibre100gMeta,
        fibre100g.isAcceptableOrUnknown(data['fibre100g']!, _fibre100gMeta),
      );
    }
    if (data.containsKey('sodium_mg100g')) {
      context.handle(
        _sodiumMg100gMeta,
        sodiumMg100g.isAcceptableOrUnknown(
          data['sodium_mg100g']!,
          _sodiumMg100gMeta,
        ),
      );
    }
    if (data.containsKey('edible_portion_pct')) {
      context.handle(
        _ediblePortionPctMeta,
        ediblePortionPct.isAcceptableOrUnknown(
          data['edible_portion_pct']!,
          _ediblePortionPctMeta,
        ),
      );
    }
    if (data.containsKey('cooked_yield_factor')) {
      context.handle(
        _cookedYieldFactorMeta,
        cookedYieldFactor.isAcceptableOrUnknown(
          data['cooked_yield_factor']!,
          _cookedYieldFactorMeta,
        ),
      );
    }
    if (data.containsKey('density_g_per_ml')) {
      context.handle(
        _densityGPerMlMeta,
        densityGPerMl.isAcceptableOrUnknown(
          data['density_g_per_ml']!,
          _densityGPerMlMeta,
        ),
      );
    }
    if (data.containsKey('macros_estimated')) {
      context.handle(
        _macrosEstimatedMeta,
        macrosEstimated.isAcceptableOrUnknown(
          data['macros_estimated']!,
          _macrosEstimatedMeta,
        ),
      );
    }
    if (data.containsKey('search_names')) {
      context.handle(
        _searchNamesMeta,
        searchNames.isAcceptableOrUnknown(
          data['search_names']!,
          _searchNamesMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Food map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Food(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      brand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}brand'],
      ),
      source: $FoodsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      kind: $FoodsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      foodGroup: $FoodsTable.$converterfoodGroupn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}food_group'],
        ),
      ),
      kcal100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal100g'],
      )!,
      protein100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein100g'],
      )!,
      carb100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carb100g'],
      )!,
      fat100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat100g'],
      )!,
      sugar100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sugar100g'],
      ),
      fibre100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fibre100g'],
      ),
      sodiumMg100g: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg100g'],
      ),
      ediblePortionPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}edible_portion_pct'],
      )!,
      cookedYieldFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cooked_yield_factor'],
      ),
      densityGPerMl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}density_g_per_ml'],
      ),
      macrosEstimated: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}macros_estimated'],
      )!,
      searchNames: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}search_names'],
      ),
    );
  }

  @override
  $FoodsTable createAlias(String alias) {
    return $FoodsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<FoodSource, String, String> $convertersource =
      const EnumNameConverter<FoodSource>(FoodSource.values);
  static JsonTypeConverter2<FoodKind, String, String> $converterkind =
      const EnumNameConverter<FoodKind>(FoodKind.values);
  static JsonTypeConverter2<FoodGroup, String, String> $converterfoodGroup =
      const EnumNameConverter<FoodGroup>(FoodGroup.values);
  static JsonTypeConverter2<FoodGroup?, String?, String?> $converterfoodGroupn =
      JsonTypeConverter2.asNullable($converterfoodGroup);
}

class Food extends DataClass implements Insertable<Food> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;

  /// Maker of a packaged food, e.g. "Gardenia" (FR-LOG-10).
  final String? brand;
  final FoodSource source;
  final FoodKind kind;

  /// Null for the user's own foods unless they pick one.
  final FoodGroup? foodGroup;
  final double kcal100g;
  final double protein100g;
  final double carb100g;
  final double fat100g;
  final double? sugar100g;
  final double? fibre100g;

  /// Milligrams per 100 g (labels print sodium in mg).
  final double? sodiumMg100g;

  /// Share of the bought weight that is eaten (bones, shells, peel).
  final double ediblePortionPct;

  /// Cooked weight ÷ raw weight, where the source gives one (FR-LOG-4).
  final double? cookedYieldFactor;

  /// Grams per millilitre, for foods logged in ml (FR-LOG-2).
  final double? densityGPerMl;

  /// Carbs and fat were filled in from the calories, not entered (a quick
  /// estimate of a dish eaten out). Added in schema 2.
  final bool macrosEstimated;

  /// Other names search also matches, comma-separated, e.g. "chicken fillet,
  /// isi ayam" for chicken breast. Set for bundled foods. Added in schema 4.
  final String? searchNames;
  const Food({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
    this.brand,
    required this.source,
    required this.kind,
    this.foodGroup,
    required this.kcal100g,
    required this.protein100g,
    required this.carb100g,
    required this.fat100g,
    this.sugar100g,
    this.fibre100g,
    this.sodiumMg100g,
    required this.ediblePortionPct,
    this.cookedYieldFactor,
    this.densityGPerMl,
    required this.macrosEstimated,
    this.searchNames,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    {
      map['source'] = Variable<String>(
        $FoodsTable.$convertersource.toSql(source),
      );
    }
    {
      map['kind'] = Variable<String>($FoodsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || foodGroup != null) {
      map['food_group'] = Variable<String>(
        $FoodsTable.$converterfoodGroupn.toSql(foodGroup),
      );
    }
    map['kcal100g'] = Variable<double>(kcal100g);
    map['protein100g'] = Variable<double>(protein100g);
    map['carb100g'] = Variable<double>(carb100g);
    map['fat100g'] = Variable<double>(fat100g);
    if (!nullToAbsent || sugar100g != null) {
      map['sugar100g'] = Variable<double>(sugar100g);
    }
    if (!nullToAbsent || fibre100g != null) {
      map['fibre100g'] = Variable<double>(fibre100g);
    }
    if (!nullToAbsent || sodiumMg100g != null) {
      map['sodium_mg100g'] = Variable<double>(sodiumMg100g);
    }
    map['edible_portion_pct'] = Variable<double>(ediblePortionPct);
    if (!nullToAbsent || cookedYieldFactor != null) {
      map['cooked_yield_factor'] = Variable<double>(cookedYieldFactor);
    }
    if (!nullToAbsent || densityGPerMl != null) {
      map['density_g_per_ml'] = Variable<double>(densityGPerMl);
    }
    map['macros_estimated'] = Variable<bool>(macrosEstimated);
    if (!nullToAbsent || searchNames != null) {
      map['search_names'] = Variable<String>(searchNames);
    }
    return map;
  }

  FoodsCompanion toCompanion(bool nullToAbsent) {
    return FoodsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      brand: brand == null && nullToAbsent
          ? const Value.absent()
          : Value(brand),
      source: Value(source),
      kind: Value(kind),
      foodGroup: foodGroup == null && nullToAbsent
          ? const Value.absent()
          : Value(foodGroup),
      kcal100g: Value(kcal100g),
      protein100g: Value(protein100g),
      carb100g: Value(carb100g),
      fat100g: Value(fat100g),
      sugar100g: sugar100g == null && nullToAbsent
          ? const Value.absent()
          : Value(sugar100g),
      fibre100g: fibre100g == null && nullToAbsent
          ? const Value.absent()
          : Value(fibre100g),
      sodiumMg100g: sodiumMg100g == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg100g),
      ediblePortionPct: Value(ediblePortionPct),
      cookedYieldFactor: cookedYieldFactor == null && nullToAbsent
          ? const Value.absent()
          : Value(cookedYieldFactor),
      densityGPerMl: densityGPerMl == null && nullToAbsent
          ? const Value.absent()
          : Value(densityGPerMl),
      macrosEstimated: Value(macrosEstimated),
      searchNames: searchNames == null && nullToAbsent
          ? const Value.absent()
          : Value(searchNames),
    );
  }

  factory Food.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Food(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      source: $FoodsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      kind: $FoodsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      foodGroup: $FoodsTable.$converterfoodGroupn.fromJson(
        serializer.fromJson<String?>(json['foodGroup']),
      ),
      kcal100g: serializer.fromJson<double>(json['kcal100g']),
      protein100g: serializer.fromJson<double>(json['protein100g']),
      carb100g: serializer.fromJson<double>(json['carb100g']),
      fat100g: serializer.fromJson<double>(json['fat100g']),
      sugar100g: serializer.fromJson<double?>(json['sugar100g']),
      fibre100g: serializer.fromJson<double?>(json['fibre100g']),
      sodiumMg100g: serializer.fromJson<double?>(json['sodiumMg100g']),
      ediblePortionPct: serializer.fromJson<double>(json['ediblePortionPct']),
      cookedYieldFactor: serializer.fromJson<double?>(
        json['cookedYieldFactor'],
      ),
      densityGPerMl: serializer.fromJson<double?>(json['densityGPerMl']),
      macrosEstimated: serializer.fromJson<bool>(json['macrosEstimated']),
      searchNames: serializer.fromJson<String?>(json['searchNames']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'source': serializer.toJson<String>(
        $FoodsTable.$convertersource.toJson(source),
      ),
      'kind': serializer.toJson<String>(
        $FoodsTable.$converterkind.toJson(kind),
      ),
      'foodGroup': serializer.toJson<String?>(
        $FoodsTable.$converterfoodGroupn.toJson(foodGroup),
      ),
      'kcal100g': serializer.toJson<double>(kcal100g),
      'protein100g': serializer.toJson<double>(protein100g),
      'carb100g': serializer.toJson<double>(carb100g),
      'fat100g': serializer.toJson<double>(fat100g),
      'sugar100g': serializer.toJson<double?>(sugar100g),
      'fibre100g': serializer.toJson<double?>(fibre100g),
      'sodiumMg100g': serializer.toJson<double?>(sodiumMg100g),
      'ediblePortionPct': serializer.toJson<double>(ediblePortionPct),
      'cookedYieldFactor': serializer.toJson<double?>(cookedYieldFactor),
      'densityGPerMl': serializer.toJson<double?>(densityGPerMl),
      'macrosEstimated': serializer.toJson<bool>(macrosEstimated),
      'searchNames': serializer.toJson<String?>(searchNames),
    };
  }

  Food copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
    Value<String?> brand = const Value.absent(),
    FoodSource? source,
    FoodKind? kind,
    Value<FoodGroup?> foodGroup = const Value.absent(),
    double? kcal100g,
    double? protein100g,
    double? carb100g,
    double? fat100g,
    Value<double?> sugar100g = const Value.absent(),
    Value<double?> fibre100g = const Value.absent(),
    Value<double?> sodiumMg100g = const Value.absent(),
    double? ediblePortionPct,
    Value<double?> cookedYieldFactor = const Value.absent(),
    Value<double?> densityGPerMl = const Value.absent(),
    bool? macrosEstimated,
    Value<String?> searchNames = const Value.absent(),
  }) => Food(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand.present ? brand.value : this.brand,
    source: source ?? this.source,
    kind: kind ?? this.kind,
    foodGroup: foodGroup.present ? foodGroup.value : this.foodGroup,
    kcal100g: kcal100g ?? this.kcal100g,
    protein100g: protein100g ?? this.protein100g,
    carb100g: carb100g ?? this.carb100g,
    fat100g: fat100g ?? this.fat100g,
    sugar100g: sugar100g.present ? sugar100g.value : this.sugar100g,
    fibre100g: fibre100g.present ? fibre100g.value : this.fibre100g,
    sodiumMg100g: sodiumMg100g.present ? sodiumMg100g.value : this.sodiumMg100g,
    ediblePortionPct: ediblePortionPct ?? this.ediblePortionPct,
    cookedYieldFactor: cookedYieldFactor.present
        ? cookedYieldFactor.value
        : this.cookedYieldFactor,
    densityGPerMl: densityGPerMl.present
        ? densityGPerMl.value
        : this.densityGPerMl,
    macrosEstimated: macrosEstimated ?? this.macrosEstimated,
    searchNames: searchNames.present ? searchNames.value : this.searchNames,
  );
  Food copyWithCompanion(FoodsCompanion data) {
    return Food(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      source: data.source.present ? data.source.value : this.source,
      kind: data.kind.present ? data.kind.value : this.kind,
      foodGroup: data.foodGroup.present ? data.foodGroup.value : this.foodGroup,
      kcal100g: data.kcal100g.present ? data.kcal100g.value : this.kcal100g,
      protein100g: data.protein100g.present
          ? data.protein100g.value
          : this.protein100g,
      carb100g: data.carb100g.present ? data.carb100g.value : this.carb100g,
      fat100g: data.fat100g.present ? data.fat100g.value : this.fat100g,
      sugar100g: data.sugar100g.present ? data.sugar100g.value : this.sugar100g,
      fibre100g: data.fibre100g.present ? data.fibre100g.value : this.fibre100g,
      sodiumMg100g: data.sodiumMg100g.present
          ? data.sodiumMg100g.value
          : this.sodiumMg100g,
      ediblePortionPct: data.ediblePortionPct.present
          ? data.ediblePortionPct.value
          : this.ediblePortionPct,
      cookedYieldFactor: data.cookedYieldFactor.present
          ? data.cookedYieldFactor.value
          : this.cookedYieldFactor,
      densityGPerMl: data.densityGPerMl.present
          ? data.densityGPerMl.value
          : this.densityGPerMl,
      macrosEstimated: data.macrosEstimated.present
          ? data.macrosEstimated.value
          : this.macrosEstimated,
      searchNames: data.searchNames.present
          ? data.searchNames.value
          : this.searchNames,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Food(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('foodGroup: $foodGroup, ')
          ..write('kcal100g: $kcal100g, ')
          ..write('protein100g: $protein100g, ')
          ..write('carb100g: $carb100g, ')
          ..write('fat100g: $fat100g, ')
          ..write('sugar100g: $sugar100g, ')
          ..write('fibre100g: $fibre100g, ')
          ..write('sodiumMg100g: $sodiumMg100g, ')
          ..write('ediblePortionPct: $ediblePortionPct, ')
          ..write('cookedYieldFactor: $cookedYieldFactor, ')
          ..write('densityGPerMl: $densityGPerMl, ')
          ..write('macrosEstimated: $macrosEstimated, ')
          ..write('searchNames: $searchNames')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    name,
    brand,
    source,
    kind,
    foodGroup,
    kcal100g,
    protein100g,
    carb100g,
    fat100g,
    sugar100g,
    fibre100g,
    sodiumMg100g,
    ediblePortionPct,
    cookedYieldFactor,
    densityGPerMl,
    macrosEstimated,
    searchNames,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Food &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.source == this.source &&
          other.kind == this.kind &&
          other.foodGroup == this.foodGroup &&
          other.kcal100g == this.kcal100g &&
          other.protein100g == this.protein100g &&
          other.carb100g == this.carb100g &&
          other.fat100g == this.fat100g &&
          other.sugar100g == this.sugar100g &&
          other.fibre100g == this.fibre100g &&
          other.sodiumMg100g == this.sodiumMg100g &&
          other.ediblePortionPct == this.ediblePortionPct &&
          other.cookedYieldFactor == this.cookedYieldFactor &&
          other.densityGPerMl == this.densityGPerMl &&
          other.macrosEstimated == this.macrosEstimated &&
          other.searchNames == this.searchNames);
}

class FoodsCompanion extends UpdateCompanion<Food> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> brand;
  final Value<FoodSource> source;
  final Value<FoodKind> kind;
  final Value<FoodGroup?> foodGroup;
  final Value<double> kcal100g;
  final Value<double> protein100g;
  final Value<double> carb100g;
  final Value<double> fat100g;
  final Value<double?> sugar100g;
  final Value<double?> fibre100g;
  final Value<double?> sodiumMg100g;
  final Value<double> ediblePortionPct;
  final Value<double?> cookedYieldFactor;
  final Value<double?> densityGPerMl;
  final Value<bool> macrosEstimated;
  final Value<String?> searchNames;
  final Value<int> rowid;
  const FoodsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.source = const Value.absent(),
    this.kind = const Value.absent(),
    this.foodGroup = const Value.absent(),
    this.kcal100g = const Value.absent(),
    this.protein100g = const Value.absent(),
    this.carb100g = const Value.absent(),
    this.fat100g = const Value.absent(),
    this.sugar100g = const Value.absent(),
    this.fibre100g = const Value.absent(),
    this.sodiumMg100g = const Value.absent(),
    this.ediblePortionPct = const Value.absent(),
    this.cookedYieldFactor = const Value.absent(),
    this.densityGPerMl = const Value.absent(),
    this.macrosEstimated = const Value.absent(),
    this.searchNames = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    required FoodSource source,
    required FoodKind kind,
    this.foodGroup = const Value.absent(),
    required double kcal100g,
    required double protein100g,
    required double carb100g,
    required double fat100g,
    this.sugar100g = const Value.absent(),
    this.fibre100g = const Value.absent(),
    this.sodiumMg100g = const Value.absent(),
    this.ediblePortionPct = const Value.absent(),
    this.cookedYieldFactor = const Value.absent(),
    this.densityGPerMl = const Value.absent(),
    this.macrosEstimated = const Value.absent(),
    this.searchNames = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       source = Value(source),
       kind = Value(kind),
       kcal100g = Value(kcal100g),
       protein100g = Value(protein100g),
       carb100g = Value(carb100g),
       fat100g = Value(fat100g);
  static Insertable<Food> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? source,
    Expression<String>? kind,
    Expression<String>? foodGroup,
    Expression<double>? kcal100g,
    Expression<double>? protein100g,
    Expression<double>? carb100g,
    Expression<double>? fat100g,
    Expression<double>? sugar100g,
    Expression<double>? fibre100g,
    Expression<double>? sodiumMg100g,
    Expression<double>? ediblePortionPct,
    Expression<double>? cookedYieldFactor,
    Expression<double>? densityGPerMl,
    Expression<bool>? macrosEstimated,
    Expression<String>? searchNames,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (source != null) 'source': source,
      if (kind != null) 'kind': kind,
      if (foodGroup != null) 'food_group': foodGroup,
      if (kcal100g != null) 'kcal100g': kcal100g,
      if (protein100g != null) 'protein100g': protein100g,
      if (carb100g != null) 'carb100g': carb100g,
      if (fat100g != null) 'fat100g': fat100g,
      if (sugar100g != null) 'sugar100g': sugar100g,
      if (fibre100g != null) 'fibre100g': fibre100g,
      if (sodiumMg100g != null) 'sodium_mg100g': sodiumMg100g,
      if (ediblePortionPct != null) 'edible_portion_pct': ediblePortionPct,
      if (cookedYieldFactor != null) 'cooked_yield_factor': cookedYieldFactor,
      if (densityGPerMl != null) 'density_g_per_ml': densityGPerMl,
      if (macrosEstimated != null) 'macros_estimated': macrosEstimated,
      if (searchNames != null) 'search_names': searchNames,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? brand,
    Value<FoodSource>? source,
    Value<FoodKind>? kind,
    Value<FoodGroup?>? foodGroup,
    Value<double>? kcal100g,
    Value<double>? protein100g,
    Value<double>? carb100g,
    Value<double>? fat100g,
    Value<double?>? sugar100g,
    Value<double?>? fibre100g,
    Value<double?>? sodiumMg100g,
    Value<double>? ediblePortionPct,
    Value<double?>? cookedYieldFactor,
    Value<double?>? densityGPerMl,
    Value<bool>? macrosEstimated,
    Value<String?>? searchNames,
    Value<int>? rowid,
  }) {
    return FoodsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      source: source ?? this.source,
      kind: kind ?? this.kind,
      foodGroup: foodGroup ?? this.foodGroup,
      kcal100g: kcal100g ?? this.kcal100g,
      protein100g: protein100g ?? this.protein100g,
      carb100g: carb100g ?? this.carb100g,
      fat100g: fat100g ?? this.fat100g,
      sugar100g: sugar100g ?? this.sugar100g,
      fibre100g: fibre100g ?? this.fibre100g,
      sodiumMg100g: sodiumMg100g ?? this.sodiumMg100g,
      ediblePortionPct: ediblePortionPct ?? this.ediblePortionPct,
      cookedYieldFactor: cookedYieldFactor ?? this.cookedYieldFactor,
      densityGPerMl: densityGPerMl ?? this.densityGPerMl,
      macrosEstimated: macrosEstimated ?? this.macrosEstimated,
      searchNames: searchNames ?? this.searchNames,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $FoodsTable.$convertersource.toSql(source.value),
      );
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $FoodsTable.$converterkind.toSql(kind.value),
      );
    }
    if (foodGroup.present) {
      map['food_group'] = Variable<String>(
        $FoodsTable.$converterfoodGroupn.toSql(foodGroup.value),
      );
    }
    if (kcal100g.present) {
      map['kcal100g'] = Variable<double>(kcal100g.value);
    }
    if (protein100g.present) {
      map['protein100g'] = Variable<double>(protein100g.value);
    }
    if (carb100g.present) {
      map['carb100g'] = Variable<double>(carb100g.value);
    }
    if (fat100g.present) {
      map['fat100g'] = Variable<double>(fat100g.value);
    }
    if (sugar100g.present) {
      map['sugar100g'] = Variable<double>(sugar100g.value);
    }
    if (fibre100g.present) {
      map['fibre100g'] = Variable<double>(fibre100g.value);
    }
    if (sodiumMg100g.present) {
      map['sodium_mg100g'] = Variable<double>(sodiumMg100g.value);
    }
    if (ediblePortionPct.present) {
      map['edible_portion_pct'] = Variable<double>(ediblePortionPct.value);
    }
    if (cookedYieldFactor.present) {
      map['cooked_yield_factor'] = Variable<double>(cookedYieldFactor.value);
    }
    if (densityGPerMl.present) {
      map['density_g_per_ml'] = Variable<double>(densityGPerMl.value);
    }
    if (macrosEstimated.present) {
      map['macros_estimated'] = Variable<bool>(macrosEstimated.value);
    }
    if (searchNames.present) {
      map['search_names'] = Variable<String>(searchNames.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('source: $source, ')
          ..write('kind: $kind, ')
          ..write('foodGroup: $foodGroup, ')
          ..write('kcal100g: $kcal100g, ')
          ..write('protein100g: $protein100g, ')
          ..write('carb100g: $carb100g, ')
          ..write('fat100g: $fat100g, ')
          ..write('sugar100g: $sugar100g, ')
          ..write('fibre100g: $fibre100g, ')
          ..write('sodiumMg100g: $sodiumMg100g, ')
          ..write('ediblePortionPct: $ediblePortionPct, ')
          ..write('cookedYieldFactor: $cookedYieldFactor, ')
          ..write('densityGPerMl: $densityGPerMl, ')
          ..write('macrosEstimated: $macrosEstimated, ')
          ..write('searchNames: $searchNames, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoodServingsTable extends FoodServings
    with TableInfo<$FoodServingsTable, FoodServing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodServingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    check: () => ComparableExpr(grams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, foodId, name, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_servings';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodServing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {foodId, name},
  ];
  @override
  FoodServing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodServing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $FoodServingsTable createAlias(String alias) {
    return $FoodServingsTable(attachedDatabase, alias);
  }
}

class FoodServing extends DataClass implements Insertable<FoodServing> {
  final int id;
  final String foodId;
  final String name;
  final double grams;
  const FoodServing({
    required this.id,
    required this.foodId,
    required this.name,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['food_id'] = Variable<String>(foodId);
    map['name'] = Variable<String>(name);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  FoodServingsCompanion toCompanion(bool nullToAbsent) {
    return FoodServingsCompanion(
      id: Value(id),
      foodId: Value(foodId),
      name: Value(name),
      grams: Value(grams),
    );
  }

  factory FoodServing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodServing(
      id: serializer.fromJson<int>(json['id']),
      foodId: serializer.fromJson<String>(json['foodId']),
      name: serializer.fromJson<String>(json['name']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'foodId': serializer.toJson<String>(foodId),
      'name': serializer.toJson<String>(name),
      'grams': serializer.toJson<double>(grams),
    };
  }

  FoodServing copyWith({
    int? id,
    String? foodId,
    String? name,
    double? grams,
  }) => FoodServing(
    id: id ?? this.id,
    foodId: foodId ?? this.foodId,
    name: name ?? this.name,
    grams: grams ?? this.grams,
  );
  FoodServing copyWithCompanion(FoodServingsCompanion data) {
    return FoodServing(
      id: data.id.present ? data.id.value : this.id,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodServing(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('name: $name, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, foodId, name, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodServing &&
          other.id == this.id &&
          other.foodId == this.foodId &&
          other.name == this.name &&
          other.grams == this.grams);
}

class FoodServingsCompanion extends UpdateCompanion<FoodServing> {
  final Value<int> id;
  final Value<String> foodId;
  final Value<String> name;
  final Value<double> grams;
  const FoodServingsCompanion({
    this.id = const Value.absent(),
    this.foodId = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
  });
  FoodServingsCompanion.insert({
    this.id = const Value.absent(),
    required String foodId,
    required String name,
    required double grams,
  }) : foodId = Value(foodId),
       name = Value(name),
       grams = Value(grams);
  static Insertable<FoodServing> custom({
    Expression<int>? id,
    Expression<String>? foodId,
    Expression<String>? name,
    Expression<double>? grams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (foodId != null) 'food_id': foodId,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
    });
  }

  FoodServingsCompanion copyWith({
    Value<int>? id,
    Value<String>? foodId,
    Value<String>? name,
    Value<double>? grams,
  }) {
    return FoodServingsCompanion(
      id: id ?? this.id,
      foodId: foodId ?? this.foodId,
      name: name ?? this.name,
      grams: grams ?? this.grams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodServingsCompanion(')
          ..write('id: $id, ')
          ..write('foodId: $foodId, ')
          ..write('name: $name, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cookedWeightGMeta = const VerificationMeta(
    'cookedWeightG',
  );
  @override
  late final GeneratedColumn<double> cookedWeightG = GeneratedColumn<double>(
    'cooked_weight_g',
    aliasedName,
    false,
    check: () => ComparableExpr(cookedWeightG).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<int> servings = GeneratedColumn<int>(
    'servings',
    aliasedName,
    false,
    check: () => ComparableExpr(servings).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    name,
    cookedWeightG,
    servings,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    if (data.containsKey('cooked_weight_g')) {
      context.handle(
        _cookedWeightGMeta,
        cookedWeightG.isAcceptableOrUnknown(
          data['cooked_weight_g']!,
          _cookedWeightGMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_cookedWeightGMeta);
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    } else if (isInserting) {
      context.missing(_servingsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      cookedWeightG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cooked_weight_g'],
      )!,
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}servings'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;
  final double cookedWeightG;
  final int servings;
  const Recipe({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
    required this.cookedWeightG,
    required this.servings,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['cooked_weight_g'] = Variable<double>(cookedWeightG);
    map['servings'] = Variable<int>(servings);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      cookedWeightG: Value(cookedWeightG),
      servings: Value(servings),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      cookedWeightG: serializer.fromJson<double>(json['cookedWeightG']),
      servings: serializer.fromJson<int>(json['servings']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'cookedWeightG': serializer.toJson<double>(cookedWeightG),
      'servings': serializer.toJson<int>(servings),
    };
  }

  Recipe copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
    double? cookedWeightG,
    int? servings,
  }) => Recipe(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    cookedWeightG: cookedWeightG ?? this.cookedWeightG,
    servings: servings ?? this.servings,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      cookedWeightG: data.cookedWeightG.present
          ? data.cookedWeightG.value
          : this.cookedWeightG,
      servings: data.servings.present ? data.servings.value : this.servings,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cookedWeightG: $cookedWeightG, ')
          ..write('servings: $servings')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deleted, id, name, cookedWeightG, servings);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.cookedWeightG == this.cookedWeightG &&
          other.servings == this.servings);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<double> cookedWeightG;
  final Value<int> servings;
  final Value<int> rowid;
  const RecipesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.cookedWeightG = const Value.absent(),
    this.servings = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    required double cookedWeightG,
    required int servings,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       cookedWeightG = Value(cookedWeightG),
       servings = Value(servings);
  static Insertable<Recipe> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? cookedWeightG,
    Expression<int>? servings,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (cookedWeightG != null) 'cooked_weight_g': cookedWeightG,
      if (servings != null) 'servings': servings,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<double>? cookedWeightG,
    Value<int>? servings,
    Value<int>? rowid,
  }) {
    return RecipesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      cookedWeightG: cookedWeightG ?? this.cookedWeightG,
      servings: servings ?? this.servings,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (cookedWeightG.present) {
      map['cooked_weight_g'] = Variable<double>(cookedWeightG.value);
    }
    if (servings.present) {
      map['servings'] = Variable<int>(servings.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('cookedWeightG: $cookedWeightG, ')
          ..write('servings: $servings, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipeItemsTable extends RecipeItems
    with TableInfo<$RecipeItemsTable, RecipeItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipeItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    check: () => ComparableExpr(grams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, recipeId, foodId, grams];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipe_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecipeItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recipeIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecipeItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecipeItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
    );
  }

  @override
  $RecipeItemsTable createAlias(String alias) {
    return $RecipeItemsTable(attachedDatabase, alias);
  }
}

class RecipeItem extends DataClass implements Insertable<RecipeItem> {
  final int id;
  final String recipeId;
  final String foodId;
  final double grams;
  const RecipeItem({
    required this.id,
    required this.recipeId,
    required this.foodId,
    required this.grams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recipe_id'] = Variable<String>(recipeId);
    map['food_id'] = Variable<String>(foodId);
    map['grams'] = Variable<double>(grams);
    return map;
  }

  RecipeItemsCompanion toCompanion(bool nullToAbsent) {
    return RecipeItemsCompanion(
      id: Value(id),
      recipeId: Value(recipeId),
      foodId: Value(foodId),
      grams: Value(grams),
    );
  }

  factory RecipeItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecipeItem(
      id: serializer.fromJson<int>(json['id']),
      recipeId: serializer.fromJson<String>(json['recipeId']),
      foodId: serializer.fromJson<String>(json['foodId']),
      grams: serializer.fromJson<double>(json['grams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recipeId': serializer.toJson<String>(recipeId),
      'foodId': serializer.toJson<String>(foodId),
      'grams': serializer.toJson<double>(grams),
    };
  }

  RecipeItem copyWith({
    int? id,
    String? recipeId,
    String? foodId,
    double? grams,
  }) => RecipeItem(
    id: id ?? this.id,
    recipeId: recipeId ?? this.recipeId,
    foodId: foodId ?? this.foodId,
    grams: grams ?? this.grams,
  );
  RecipeItem copyWithCompanion(RecipeItemsCompanion data) {
    return RecipeItem(
      id: data.id.present ? data.id.value : this.id,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      grams: data.grams.present ? data.grams.value : this.grams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecipeItem(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recipeId, foodId, grams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecipeItem &&
          other.id == this.id &&
          other.recipeId == this.recipeId &&
          other.foodId == this.foodId &&
          other.grams == this.grams);
}

class RecipeItemsCompanion extends UpdateCompanion<RecipeItem> {
  final Value<int> id;
  final Value<String> recipeId;
  final Value<String> foodId;
  final Value<double> grams;
  const RecipeItemsCompanion({
    this.id = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.grams = const Value.absent(),
  });
  RecipeItemsCompanion.insert({
    this.id = const Value.absent(),
    required String recipeId,
    required String foodId,
    required double grams,
  }) : recipeId = Value(recipeId),
       foodId = Value(foodId),
       grams = Value(grams);
  static Insertable<RecipeItem> custom({
    Expression<int>? id,
    Expression<String>? recipeId,
    Expression<String>? foodId,
    Expression<double>? grams,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recipeId != null) 'recipe_id': recipeId,
      if (foodId != null) 'food_id': foodId,
      if (grams != null) 'grams': grams,
    });
  }

  RecipeItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? recipeId,
    Value<String>? foodId,
    Value<double>? grams,
  }) {
    return RecipeItemsCompanion(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      foodId: foodId ?? this.foodId,
      grams: grams ?? this.grams,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipeItemsCompanion(')
          ..write('id: $id, ')
          ..write('recipeId: $recipeId, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams')
          ..write(')'))
        .toString();
  }
}

class $SavedMealsTable extends SavedMeals
    with TableInfo<$SavedMealsTable, SavedMeal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [updatedAt, deleted, id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMeal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMeal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMeal(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SavedMealsTable createAlias(String alias) {
    return $SavedMealsTable(attachedDatabase, alias);
  }
}

class SavedMeal extends DataClass implements Insertable<SavedMeal> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;
  const SavedMeal({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  SavedMealsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
    );
  }

  factory SavedMeal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMeal(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  SavedMeal copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
  }) => SavedMeal(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
  );
  SavedMeal copyWithCompanion(SavedMealsCompanion data) {
    return SavedMeal(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMeal(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, deleted, id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMeal &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name);
}

class SavedMealsCompanion extends UpdateCompanion<SavedMeal> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<int> rowid;
  const SavedMealsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMealsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<SavedMeal> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMealsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return SavedMealsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedMealItemsTable extends SavedMealItems
    with TableInfo<$SavedMealItemsTable, SavedMealItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _savedMealIdMeta = const VerificationMeta(
    'savedMealId',
  );
  @override
  late final GeneratedColumn<String> savedMealId = GeneratedColumn<String>(
    'saved_meal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_meals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    check: () => ComparableExpr(grams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCookedMeta = const VerificationMeta(
    'isCooked',
  );
  @override
  late final GeneratedColumn<bool> isCooked = GeneratedColumn<bool>(
    'is_cooked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_cooked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    savedMealId,
    foodId,
    recipeId,
    grams,
    isCooked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meal_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMealItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('saved_meal_id')) {
      context.handle(
        _savedMealIdMeta,
        savedMealId.isAcceptableOrUnknown(
          data['saved_meal_id']!,
          _savedMealIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savedMealIdMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('is_cooked')) {
      context.handle(
        _isCookedMeta,
        isCooked.isAcceptableOrUnknown(data['is_cooked']!, _isCookedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMealItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMealItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      savedMealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_meal_id'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      ),
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      isCooked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_cooked'],
      )!,
    );
  }

  @override
  $SavedMealItemsTable createAlias(String alias) {
    return $SavedMealItemsTable(attachedDatabase, alias);
  }
}

class SavedMealItem extends DataClass implements Insertable<SavedMealItem> {
  final int id;
  final String savedMealId;
  final String? foodId;
  final String? recipeId;
  final double grams;
  final bool isCooked;
  const SavedMealItem({
    required this.id,
    required this.savedMealId,
    this.foodId,
    this.recipeId,
    required this.grams,
    required this.isCooked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['saved_meal_id'] = Variable<String>(savedMealId);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<String>(foodId);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<String>(recipeId);
    }
    map['grams'] = Variable<double>(grams);
    map['is_cooked'] = Variable<bool>(isCooked);
    return map;
  }

  SavedMealItemsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealItemsCompanion(
      id: Value(id),
      savedMealId: Value(savedMealId),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      grams: Value(grams),
      isCooked: Value(isCooked),
    );
  }

  factory SavedMealItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMealItem(
      id: serializer.fromJson<int>(json['id']),
      savedMealId: serializer.fromJson<String>(json['savedMealId']),
      foodId: serializer.fromJson<String?>(json['foodId']),
      recipeId: serializer.fromJson<String?>(json['recipeId']),
      grams: serializer.fromJson<double>(json['grams']),
      isCooked: serializer.fromJson<bool>(json['isCooked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'savedMealId': serializer.toJson<String>(savedMealId),
      'foodId': serializer.toJson<String?>(foodId),
      'recipeId': serializer.toJson<String?>(recipeId),
      'grams': serializer.toJson<double>(grams),
      'isCooked': serializer.toJson<bool>(isCooked),
    };
  }

  SavedMealItem copyWith({
    int? id,
    String? savedMealId,
    Value<String?> foodId = const Value.absent(),
    Value<String?> recipeId = const Value.absent(),
    double? grams,
    bool? isCooked,
  }) => SavedMealItem(
    id: id ?? this.id,
    savedMealId: savedMealId ?? this.savedMealId,
    foodId: foodId.present ? foodId.value : this.foodId,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    grams: grams ?? this.grams,
    isCooked: isCooked ?? this.isCooked,
  );
  SavedMealItem copyWithCompanion(SavedMealItemsCompanion data) {
    return SavedMealItem(
      id: data.id.present ? data.id.value : this.id,
      savedMealId: data.savedMealId.present
          ? data.savedMealId.value
          : this.savedMealId,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      grams: data.grams.present ? data.grams.value : this.grams,
      isCooked: data.isCooked.present ? data.isCooked.value : this.isCooked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItem(')
          ..write('id: $id, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('grams: $grams, ')
          ..write('isCooked: $isCooked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, savedMealId, foodId, recipeId, grams, isCooked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMealItem &&
          other.id == this.id &&
          other.savedMealId == this.savedMealId &&
          other.foodId == this.foodId &&
          other.recipeId == this.recipeId &&
          other.grams == this.grams &&
          other.isCooked == this.isCooked);
}

class SavedMealItemsCompanion extends UpdateCompanion<SavedMealItem> {
  final Value<int> id;
  final Value<String> savedMealId;
  final Value<String?> foodId;
  final Value<String?> recipeId;
  final Value<double> grams;
  final Value<bool> isCooked;
  const SavedMealItemsCompanion({
    this.id = const Value.absent(),
    this.savedMealId = const Value.absent(),
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.grams = const Value.absent(),
    this.isCooked = const Value.absent(),
  });
  SavedMealItemsCompanion.insert({
    this.id = const Value.absent(),
    required String savedMealId,
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    required double grams,
    this.isCooked = const Value.absent(),
  }) : savedMealId = Value(savedMealId),
       grams = Value(grams);
  static Insertable<SavedMealItem> custom({
    Expression<int>? id,
    Expression<String>? savedMealId,
    Expression<String>? foodId,
    Expression<String>? recipeId,
    Expression<double>? grams,
    Expression<bool>? isCooked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (savedMealId != null) 'saved_meal_id': savedMealId,
      if (foodId != null) 'food_id': foodId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (grams != null) 'grams': grams,
      if (isCooked != null) 'is_cooked': isCooked,
    });
  }

  SavedMealItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? savedMealId,
    Value<String?>? foodId,
    Value<String?>? recipeId,
    Value<double>? grams,
    Value<bool>? isCooked,
  }) {
    return SavedMealItemsCompanion(
      id: id ?? this.id,
      savedMealId: savedMealId ?? this.savedMealId,
      foodId: foodId ?? this.foodId,
      recipeId: recipeId ?? this.recipeId,
      grams: grams ?? this.grams,
      isCooked: isCooked ?? this.isCooked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (savedMealId.present) {
      map['saved_meal_id'] = Variable<String>(savedMealId.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (isCooked.present) {
      map['is_cooked'] = Variable<bool>(isCooked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItemsCompanion(')
          ..write('id: $id, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('grams: $grams, ')
          ..write('isCooked: $isCooked')
          ..write(')'))
        .toString();
  }
}

class $MealPaymentsTable extends MealPayments
    with TableInfo<$MealPaymentsTable, MealPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealSlot, String> slot =
      GeneratedColumn<String>(
        'slot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MealSlot>($MealPaymentsTable.$converterslot);
  static const VerificationMeta _priceRmMeta = const VerificationMeta(
    'priceRm',
  );
  @override
  late final GeneratedColumn<double> priceRm = GeneratedColumn<double>(
    'price_rm',
    aliasedName,
    false,
    check: () => ComparableExpr(priceRm).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    date,
    slot,
    priceRm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('price_rm')) {
      context.handle(
        _priceRmMeta,
        priceRm.isAcceptableOrUnknown(data['price_rm']!, _priceRmMeta),
      );
    } else if (isInserting) {
      context.missing(_priceRmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPayment(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      slot: $MealPaymentsTable.$converterslot.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slot'],
        )!,
      ),
      priceRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_rm'],
      )!,
    );
  }

  @override
  $MealPaymentsTable createAlias(String alias) {
    return $MealPaymentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MealSlot, String, String> $converterslot =
      const EnumNameConverter<MealSlot>(MealSlot.values);
}

class MealPayment extends DataClass implements Insertable<MealPayment> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String date;
  final MealSlot slot;
  final double priceRm;
  const MealPayment({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.date,
    required this.slot,
    required this.priceRm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    {
      map['slot'] = Variable<String>(
        $MealPaymentsTable.$converterslot.toSql(slot),
      );
    }
    map['price_rm'] = Variable<double>(priceRm);
    return map;
  }

  MealPaymentsCompanion toCompanion(bool nullToAbsent) {
    return MealPaymentsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      date: Value(date),
      slot: Value(slot),
      priceRm: Value(priceRm),
    );
  }

  factory MealPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPayment(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      slot: $MealPaymentsTable.$converterslot.fromJson(
        serializer.fromJson<String>(json['slot']),
      ),
      priceRm: serializer.fromJson<double>(json['priceRm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'slot': serializer.toJson<String>(
        $MealPaymentsTable.$converterslot.toJson(slot),
      ),
      'priceRm': serializer.toJson<double>(priceRm),
    };
  }

  MealPayment copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? date,
    MealSlot? slot,
    double? priceRm,
  }) => MealPayment(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    priceRm: priceRm ?? this.priceRm,
  );
  MealPayment copyWithCompanion(MealPaymentsCompanion data) {
    return MealPayment(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      slot: data.slot.present ? data.slot.value : this.slot,
      priceRm: data.priceRm.present ? data.priceRm.value : this.priceRm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPayment(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('priceRm: $priceRm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(updatedAt, deleted, id, date, slot, priceRm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPayment &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.date == this.date &&
          other.slot == this.slot &&
          other.priceRm == this.priceRm);
}

class MealPaymentsCompanion extends UpdateCompanion<MealPayment> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> date;
  final Value<MealSlot> slot;
  final Value<double> priceRm;
  final Value<int> rowid;
  const MealPaymentsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.slot = const Value.absent(),
    this.priceRm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealPaymentsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String date,
    required MealSlot slot,
    required double priceRm,
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       slot = Value(slot),
       priceRm = Value(priceRm);
  static Insertable<MealPayment> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? slot,
    Expression<double>? priceRm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (slot != null) 'slot': slot,
      if (priceRm != null) 'price_rm': priceRm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealPaymentsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? date,
    Value<MealSlot>? slot,
    Value<double>? priceRm,
    Value<int>? rowid,
  }) {
    return MealPaymentsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      priceRm: priceRm ?? this.priceRm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(
        $MealPaymentsTable.$converterslot.toSql(slot.value),
      );
    }
    if (priceRm.present) {
      map['price_rm'] = Variable<double>(priceRm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPaymentsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('priceRm: $priceRm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealEntriesTable extends MealEntries
    with TableInfo<$MealEntriesTable, MealEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealSlot, String> slot =
      GeneratedColumn<String>(
        'slot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MealSlot>($MealEntriesTable.$converterslot);
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _recipeIdMeta = const VerificationMeta(
    'recipeId',
  );
  @override
  late final GeneratedColumn<String> recipeId = GeneratedColumn<String>(
    'recipe_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recipes (id)',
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
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    check: () => ComparableExpr(grams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCookedMeta = const VerificationMeta(
    'isCooked',
  );
  @override
  late final GeneratedColumn<bool> isCooked = GeneratedColumn<bool>(
    'is_cooked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_cooked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    false,
    check: () => ComparableExpr(kcal).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    check: () => ComparableExpr(proteinG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carbGMeta = const VerificationMeta('carbG');
  @override
  late final GeneratedColumn<double> carbG = GeneratedColumn<double>(
    'carb_g',
    aliasedName,
    false,
    check: () => ComparableExpr(carbG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    check: () => ComparableExpr(fatG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costRmMeta = const VerificationMeta('costRm');
  @override
  late final GeneratedColumn<double> costRm = GeneratedColumn<double>(
    'cost_rm',
    aliasedName,
    true,
    check: () => ComparableExpr(costRm).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PriceLevel?, String> priceLevel =
      GeneratedColumn<String>(
        'price_level',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<PriceLevel?>($MealEntriesTable.$converterpriceLeveln);
  static const VerificationMeta _priceDateMeta = const VerificationMeta(
    'priceDate',
  );
  @override
  late final GeneratedColumn<String> priceDate = GeneratedColumn<String>(
    'price_date',
    aliasedName,
    true,
    check: () => isIsoDate(priceDate),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CostMethod, String> costMethod =
      GeneratedColumn<String>(
        'cost_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(CostMethod.ingredients.name),
      ).withConverter<CostMethod>($MealEntriesTable.$convertercostMethod);
  static const VerificationMeta _mealPaymentIdMeta = const VerificationMeta(
    'mealPaymentId',
  );
  @override
  late final GeneratedColumn<String> mealPaymentId = GeneratedColumn<String>(
    'meal_payment_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_payments (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<InputMethod, String> inputMethod =
      GeneratedColumn<String>(
        'input_method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(InputMethod.manual.name),
      ).withConverter<InputMethod>($MealEntriesTable.$converterinputMethod);
  static const VerificationMeta _photoMeta = const VerificationMeta('photo');
  @override
  late final GeneratedColumn<String> photo = GeneratedColumn<String>(
    'photo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    date,
    slot,
    foodId,
    recipeId,
    name,
    grams,
    isCooked,
    kcal,
    proteinG,
    carbG,
    fatG,
    costRm,
    priceLevel,
    priceDate,
    costMethod,
    mealPaymentId,
    inputMethod,
    photo,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('recipe_id')) {
      context.handle(
        _recipeIdMeta,
        recipeId.isAcceptableOrUnknown(data['recipe_id']!, _recipeIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('is_cooked')) {
      context.handle(
        _isCookedMeta,
        isCooked.isAcceptableOrUnknown(data['is_cooked']!, _isCookedMeta),
      );
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    } else if (isInserting) {
      context.missing(_kcalMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carb_g')) {
      context.handle(
        _carbGMeta,
        carbG.isAcceptableOrUnknown(data['carb_g']!, _carbGMeta),
      );
    } else if (isInserting) {
      context.missing(_carbGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('cost_rm')) {
      context.handle(
        _costRmMeta,
        costRm.isAcceptableOrUnknown(data['cost_rm']!, _costRmMeta),
      );
    }
    if (data.containsKey('price_date')) {
      context.handle(
        _priceDateMeta,
        priceDate.isAcceptableOrUnknown(data['price_date']!, _priceDateMeta),
      );
    }
    if (data.containsKey('meal_payment_id')) {
      context.handle(
        _mealPaymentIdMeta,
        mealPaymentId.isAcceptableOrUnknown(
          data['meal_payment_id']!,
          _mealPaymentIdMeta,
        ),
      );
    }
    if (data.containsKey('photo')) {
      context.handle(
        _photoMeta,
        photo.isAcceptableOrUnknown(data['photo']!, _photoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealEntry(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      slot: $MealEntriesTable.$converterslot.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slot'],
        )!,
      ),
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      ),
      recipeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      isCooked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_cooked'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carb_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      costRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cost_rm'],
      ),
      priceLevel: $MealEntriesTable.$converterpriceLeveln.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}price_level'],
        ),
      ),
      priceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_date'],
      ),
      costMethod: $MealEntriesTable.$convertercostMethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cost_method'],
        )!,
      ),
      mealPaymentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_payment_id'],
      ),
      inputMethod: $MealEntriesTable.$converterinputMethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}input_method'],
        )!,
      ),
      photo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MealEntriesTable createAlias(String alias) {
    return $MealEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MealSlot, String, String> $converterslot =
      const EnumNameConverter<MealSlot>(MealSlot.values);
  static JsonTypeConverter2<PriceLevel, String, String> $converterpriceLevel =
      const EnumNameConverter<PriceLevel>(PriceLevel.values);
  static JsonTypeConverter2<PriceLevel?, String?, String?>
  $converterpriceLeveln = JsonTypeConverter2.asNullable($converterpriceLevel);
  static JsonTypeConverter2<CostMethod, String, String> $convertercostMethod =
      const EnumNameConverter<CostMethod>(CostMethod.values);
  static JsonTypeConverter2<InputMethod, String, String> $converterinputMethod =
      const EnumNameConverter<InputMethod>(InputMethod.values);
}

class MealEntry extends DataClass implements Insertable<MealEntry> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String date;
  final MealSlot slot;
  final String? foodId;
  final String? recipeId;

  /// Name at save time, so the entry still reads right if the food changes.
  final String name;
  final double grams;
  final bool isCooked;
  final double kcal;
  final double proteinG;
  final double carbG;
  final double fatG;

  /// Null when no price could be found and the user skipped entering one.
  final double? costRm;
  final PriceLevel? priceLevel;
  final String? priceDate;
  final CostMethod costMethod;
  final String? mealPaymentId;
  final InputMethod inputMethod;

  /// File name of the meal's photo in the app's photo folder, for meals
  /// logged with Snap Meal (roadmap item 11). Null when there's none or it
  /// was auto-deleted. Added in schema 3.
  final String? photo;
  final DateTime createdAt;
  const MealEntry({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.date,
    required this.slot,
    this.foodId,
    this.recipeId,
    required this.name,
    required this.grams,
    required this.isCooked,
    required this.kcal,
    required this.proteinG,
    required this.carbG,
    required this.fatG,
    this.costRm,
    this.priceLevel,
    this.priceDate,
    required this.costMethod,
    this.mealPaymentId,
    required this.inputMethod,
    this.photo,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    {
      map['slot'] = Variable<String>(
        $MealEntriesTable.$converterslot.toSql(slot),
      );
    }
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<String>(foodId);
    }
    if (!nullToAbsent || recipeId != null) {
      map['recipe_id'] = Variable<String>(recipeId);
    }
    map['name'] = Variable<String>(name);
    map['grams'] = Variable<double>(grams);
    map['is_cooked'] = Variable<bool>(isCooked);
    map['kcal'] = Variable<double>(kcal);
    map['protein_g'] = Variable<double>(proteinG);
    map['carb_g'] = Variable<double>(carbG);
    map['fat_g'] = Variable<double>(fatG);
    if (!nullToAbsent || costRm != null) {
      map['cost_rm'] = Variable<double>(costRm);
    }
    if (!nullToAbsent || priceLevel != null) {
      map['price_level'] = Variable<String>(
        $MealEntriesTable.$converterpriceLeveln.toSql(priceLevel),
      );
    }
    if (!nullToAbsent || priceDate != null) {
      map['price_date'] = Variable<String>(priceDate);
    }
    {
      map['cost_method'] = Variable<String>(
        $MealEntriesTable.$convertercostMethod.toSql(costMethod),
      );
    }
    if (!nullToAbsent || mealPaymentId != null) {
      map['meal_payment_id'] = Variable<String>(mealPaymentId);
    }
    {
      map['input_method'] = Variable<String>(
        $MealEntriesTable.$converterinputMethod.toSql(inputMethod),
      );
    }
    if (!nullToAbsent || photo != null) {
      map['photo'] = Variable<String>(photo);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MealEntriesCompanion toCompanion(bool nullToAbsent) {
    return MealEntriesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      date: Value(date),
      slot: Value(slot),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      recipeId: recipeId == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeId),
      name: Value(name),
      grams: Value(grams),
      isCooked: Value(isCooked),
      kcal: Value(kcal),
      proteinG: Value(proteinG),
      carbG: Value(carbG),
      fatG: Value(fatG),
      costRm: costRm == null && nullToAbsent
          ? const Value.absent()
          : Value(costRm),
      priceLevel: priceLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(priceLevel),
      priceDate: priceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(priceDate),
      costMethod: Value(costMethod),
      mealPaymentId: mealPaymentId == null && nullToAbsent
          ? const Value.absent()
          : Value(mealPaymentId),
      inputMethod: Value(inputMethod),
      photo: photo == null && nullToAbsent
          ? const Value.absent()
          : Value(photo),
      createdAt: Value(createdAt),
    );
  }

  factory MealEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealEntry(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      slot: $MealEntriesTable.$converterslot.fromJson(
        serializer.fromJson<String>(json['slot']),
      ),
      foodId: serializer.fromJson<String?>(json['foodId']),
      recipeId: serializer.fromJson<String?>(json['recipeId']),
      name: serializer.fromJson<String>(json['name']),
      grams: serializer.fromJson<double>(json['grams']),
      isCooked: serializer.fromJson<bool>(json['isCooked']),
      kcal: serializer.fromJson<double>(json['kcal']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbG: serializer.fromJson<double>(json['carbG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      costRm: serializer.fromJson<double?>(json['costRm']),
      priceLevel: $MealEntriesTable.$converterpriceLeveln.fromJson(
        serializer.fromJson<String?>(json['priceLevel']),
      ),
      priceDate: serializer.fromJson<String?>(json['priceDate']),
      costMethod: $MealEntriesTable.$convertercostMethod.fromJson(
        serializer.fromJson<String>(json['costMethod']),
      ),
      mealPaymentId: serializer.fromJson<String?>(json['mealPaymentId']),
      inputMethod: $MealEntriesTable.$converterinputMethod.fromJson(
        serializer.fromJson<String>(json['inputMethod']),
      ),
      photo: serializer.fromJson<String?>(json['photo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'slot': serializer.toJson<String>(
        $MealEntriesTable.$converterslot.toJson(slot),
      ),
      'foodId': serializer.toJson<String?>(foodId),
      'recipeId': serializer.toJson<String?>(recipeId),
      'name': serializer.toJson<String>(name),
      'grams': serializer.toJson<double>(grams),
      'isCooked': serializer.toJson<bool>(isCooked),
      'kcal': serializer.toJson<double>(kcal),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbG': serializer.toJson<double>(carbG),
      'fatG': serializer.toJson<double>(fatG),
      'costRm': serializer.toJson<double?>(costRm),
      'priceLevel': serializer.toJson<String?>(
        $MealEntriesTable.$converterpriceLeveln.toJson(priceLevel),
      ),
      'priceDate': serializer.toJson<String?>(priceDate),
      'costMethod': serializer.toJson<String>(
        $MealEntriesTable.$convertercostMethod.toJson(costMethod),
      ),
      'mealPaymentId': serializer.toJson<String?>(mealPaymentId),
      'inputMethod': serializer.toJson<String>(
        $MealEntriesTable.$converterinputMethod.toJson(inputMethod),
      ),
      'photo': serializer.toJson<String?>(photo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MealEntry copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? date,
    MealSlot? slot,
    Value<String?> foodId = const Value.absent(),
    Value<String?> recipeId = const Value.absent(),
    String? name,
    double? grams,
    bool? isCooked,
    double? kcal,
    double? proteinG,
    double? carbG,
    double? fatG,
    Value<double?> costRm = const Value.absent(),
    Value<PriceLevel?> priceLevel = const Value.absent(),
    Value<String?> priceDate = const Value.absent(),
    CostMethod? costMethod,
    Value<String?> mealPaymentId = const Value.absent(),
    InputMethod? inputMethod,
    Value<String?> photo = const Value.absent(),
    DateTime? createdAt,
  }) => MealEntry(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    date: date ?? this.date,
    slot: slot ?? this.slot,
    foodId: foodId.present ? foodId.value : this.foodId,
    recipeId: recipeId.present ? recipeId.value : this.recipeId,
    name: name ?? this.name,
    grams: grams ?? this.grams,
    isCooked: isCooked ?? this.isCooked,
    kcal: kcal ?? this.kcal,
    proteinG: proteinG ?? this.proteinG,
    carbG: carbG ?? this.carbG,
    fatG: fatG ?? this.fatG,
    costRm: costRm.present ? costRm.value : this.costRm,
    priceLevel: priceLevel.present ? priceLevel.value : this.priceLevel,
    priceDate: priceDate.present ? priceDate.value : this.priceDate,
    costMethod: costMethod ?? this.costMethod,
    mealPaymentId: mealPaymentId.present
        ? mealPaymentId.value
        : this.mealPaymentId,
    inputMethod: inputMethod ?? this.inputMethod,
    photo: photo.present ? photo.value : this.photo,
    createdAt: createdAt ?? this.createdAt,
  );
  MealEntry copyWithCompanion(MealEntriesCompanion data) {
    return MealEntry(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      slot: data.slot.present ? data.slot.value : this.slot,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      recipeId: data.recipeId.present ? data.recipeId.value : this.recipeId,
      name: data.name.present ? data.name.value : this.name,
      grams: data.grams.present ? data.grams.value : this.grams,
      isCooked: data.isCooked.present ? data.isCooked.value : this.isCooked,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbG: data.carbG.present ? data.carbG.value : this.carbG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      costRm: data.costRm.present ? data.costRm.value : this.costRm,
      priceLevel: data.priceLevel.present
          ? data.priceLevel.value
          : this.priceLevel,
      priceDate: data.priceDate.present ? data.priceDate.value : this.priceDate,
      costMethod: data.costMethod.present
          ? data.costMethod.value
          : this.costMethod,
      mealPaymentId: data.mealPaymentId.present
          ? data.mealPaymentId.value
          : this.mealPaymentId,
      inputMethod: data.inputMethod.present
          ? data.inputMethod.value
          : this.inputMethod,
      photo: data.photo.present ? data.photo.value : this.photo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealEntry(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('isCooked: $isCooked, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG, ')
          ..write('costRm: $costRm, ')
          ..write('priceLevel: $priceLevel, ')
          ..write('priceDate: $priceDate, ')
          ..write('costMethod: $costMethod, ')
          ..write('mealPaymentId: $mealPaymentId, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('photo: $photo, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    updatedAt,
    deleted,
    id,
    date,
    slot,
    foodId,
    recipeId,
    name,
    grams,
    isCooked,
    kcal,
    proteinG,
    carbG,
    fatG,
    costRm,
    priceLevel,
    priceDate,
    costMethod,
    mealPaymentId,
    inputMethod,
    photo,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealEntry &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.date == this.date &&
          other.slot == this.slot &&
          other.foodId == this.foodId &&
          other.recipeId == this.recipeId &&
          other.name == this.name &&
          other.grams == this.grams &&
          other.isCooked == this.isCooked &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.carbG == this.carbG &&
          other.fatG == this.fatG &&
          other.costRm == this.costRm &&
          other.priceLevel == this.priceLevel &&
          other.priceDate == this.priceDate &&
          other.costMethod == this.costMethod &&
          other.mealPaymentId == this.mealPaymentId &&
          other.inputMethod == this.inputMethod &&
          other.photo == this.photo &&
          other.createdAt == this.createdAt);
}

class MealEntriesCompanion extends UpdateCompanion<MealEntry> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> date;
  final Value<MealSlot> slot;
  final Value<String?> foodId;
  final Value<String?> recipeId;
  final Value<String> name;
  final Value<double> grams;
  final Value<bool> isCooked;
  final Value<double> kcal;
  final Value<double> proteinG;
  final Value<double> carbG;
  final Value<double> fatG;
  final Value<double?> costRm;
  final Value<PriceLevel?> priceLevel;
  final Value<String?> priceDate;
  final Value<CostMethod> costMethod;
  final Value<String?> mealPaymentId;
  final Value<InputMethod> inputMethod;
  final Value<String?> photo;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MealEntriesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.slot = const Value.absent(),
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    this.name = const Value.absent(),
    this.grams = const Value.absent(),
    this.isCooked = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.costRm = const Value.absent(),
    this.priceLevel = const Value.absent(),
    this.priceDate = const Value.absent(),
    this.costMethod = const Value.absent(),
    this.mealPaymentId = const Value.absent(),
    this.inputMethod = const Value.absent(),
    this.photo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealEntriesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String date,
    required MealSlot slot,
    this.foodId = const Value.absent(),
    this.recipeId = const Value.absent(),
    required String name,
    required double grams,
    this.isCooked = const Value.absent(),
    required double kcal,
    required double proteinG,
    required double carbG,
    required double fatG,
    this.costRm = const Value.absent(),
    this.priceLevel = const Value.absent(),
    this.priceDate = const Value.absent(),
    this.costMethod = const Value.absent(),
    this.mealPaymentId = const Value.absent(),
    this.inputMethod = const Value.absent(),
    this.photo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       slot = Value(slot),
       name = Value(name),
       grams = Value(grams),
       kcal = Value(kcal),
       proteinG = Value(proteinG),
       carbG = Value(carbG),
       fatG = Value(fatG);
  static Insertable<MealEntry> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? slot,
    Expression<String>? foodId,
    Expression<String>? recipeId,
    Expression<String>? name,
    Expression<double>? grams,
    Expression<bool>? isCooked,
    Expression<double>? kcal,
    Expression<double>? proteinG,
    Expression<double>? carbG,
    Expression<double>? fatG,
    Expression<double>? costRm,
    Expression<String>? priceLevel,
    Expression<String>? priceDate,
    Expression<String>? costMethod,
    Expression<String>? mealPaymentId,
    Expression<String>? inputMethod,
    Expression<String>? photo,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (slot != null) 'slot': slot,
      if (foodId != null) 'food_id': foodId,
      if (recipeId != null) 'recipe_id': recipeId,
      if (name != null) 'name': name,
      if (grams != null) 'grams': grams,
      if (isCooked != null) 'is_cooked': isCooked,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbG != null) 'carb_g': carbG,
      if (fatG != null) 'fat_g': fatG,
      if (costRm != null) 'cost_rm': costRm,
      if (priceLevel != null) 'price_level': priceLevel,
      if (priceDate != null) 'price_date': priceDate,
      if (costMethod != null) 'cost_method': costMethod,
      if (mealPaymentId != null) 'meal_payment_id': mealPaymentId,
      if (inputMethod != null) 'input_method': inputMethod,
      if (photo != null) 'photo': photo,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealEntriesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? date,
    Value<MealSlot>? slot,
    Value<String?>? foodId,
    Value<String?>? recipeId,
    Value<String>? name,
    Value<double>? grams,
    Value<bool>? isCooked,
    Value<double>? kcal,
    Value<double>? proteinG,
    Value<double>? carbG,
    Value<double>? fatG,
    Value<double?>? costRm,
    Value<PriceLevel?>? priceLevel,
    Value<String?>? priceDate,
    Value<CostMethod>? costMethod,
    Value<String?>? mealPaymentId,
    Value<InputMethod>? inputMethod,
    Value<String?>? photo,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MealEntriesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      date: date ?? this.date,
      slot: slot ?? this.slot,
      foodId: foodId ?? this.foodId,
      recipeId: recipeId ?? this.recipeId,
      name: name ?? this.name,
      grams: grams ?? this.grams,
      isCooked: isCooked ?? this.isCooked,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      carbG: carbG ?? this.carbG,
      fatG: fatG ?? this.fatG,
      costRm: costRm ?? this.costRm,
      priceLevel: priceLevel ?? this.priceLevel,
      priceDate: priceDate ?? this.priceDate,
      costMethod: costMethod ?? this.costMethod,
      mealPaymentId: mealPaymentId ?? this.mealPaymentId,
      inputMethod: inputMethod ?? this.inputMethod,
      photo: photo ?? this.photo,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(
        $MealEntriesTable.$converterslot.toSql(slot.value),
      );
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (recipeId.present) {
      map['recipe_id'] = Variable<String>(recipeId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (isCooked.present) {
      map['is_cooked'] = Variable<bool>(isCooked.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbG.present) {
      map['carb_g'] = Variable<double>(carbG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (costRm.present) {
      map['cost_rm'] = Variable<double>(costRm.value);
    }
    if (priceLevel.present) {
      map['price_level'] = Variable<String>(
        $MealEntriesTable.$converterpriceLeveln.toSql(priceLevel.value),
      );
    }
    if (priceDate.present) {
      map['price_date'] = Variable<String>(priceDate.value);
    }
    if (costMethod.present) {
      map['cost_method'] = Variable<String>(
        $MealEntriesTable.$convertercostMethod.toSql(costMethod.value),
      );
    }
    if (mealPaymentId.present) {
      map['meal_payment_id'] = Variable<String>(mealPaymentId.value);
    }
    if (inputMethod.present) {
      map['input_method'] = Variable<String>(
        $MealEntriesTable.$converterinputMethod.toSql(inputMethod.value),
      );
    }
    if (photo.present) {
      map['photo'] = Variable<String>(photo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealEntriesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('slot: $slot, ')
          ..write('foodId: $foodId, ')
          ..write('recipeId: $recipeId, ')
          ..write('name: $name, ')
          ..write('grams: $grams, ')
          ..write('isCooked: $isCooked, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbG: $carbG, ')
          ..write('fatG: $fatG, ')
          ..write('costRm: $costRm, ')
          ..write('priceLevel: $priceLevel, ')
          ..write('priceDate: $priceDate, ')
          ..write('costMethod: $costMethod, ')
          ..write('mealPaymentId: $mealPaymentId, ')
          ..write('inputMethod: $inputMethod, ')
          ..write('photo: $photo, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PcItemsTable extends PcItems with TableInfo<$PcItemsTable, PcItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PcItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemCodeMeta = const VerificationMeta(
    'itemCode',
  );
  @override
  late final GeneratedColumn<int> itemCode = GeneratedColumn<int>(
    'item_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _itemMeta = const VerificationMeta('item');
  @override
  late final GeneratedColumn<String> item = GeneratedColumn<String>(
    'item',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemGroupMeta = const VerificationMeta(
    'itemGroup',
  );
  @override
  late final GeneratedColumn<String> itemGroup = GeneratedColumn<String>(
    'item_group',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _itemCategoryMeta = const VerificationMeta(
    'itemCategory',
  );
  @override
  late final GeneratedColumn<String> itemCategory = GeneratedColumn<String>(
    'item_category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemCode,
    item,
    unit,
    itemGroup,
    itemCategory,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pc_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PcItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_code')) {
      context.handle(
        _itemCodeMeta,
        itemCode.isAcceptableOrUnknown(data['item_code']!, _itemCodeMeta),
      );
    }
    if (data.containsKey('item')) {
      context.handle(
        _itemMeta,
        item.isAcceptableOrUnknown(data['item']!, _itemMeta),
      );
    } else if (isInserting) {
      context.missing(_itemMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('item_group')) {
      context.handle(
        _itemGroupMeta,
        itemGroup.isAcceptableOrUnknown(data['item_group']!, _itemGroupMeta),
      );
    } else if (isInserting) {
      context.missing(_itemGroupMeta);
    }
    if (data.containsKey('item_category')) {
      context.handle(
        _itemCategoryMeta,
        itemCategory.isAcceptableOrUnknown(
          data['item_category']!,
          _itemCategoryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_itemCategoryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemCode};
  @override
  PcItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PcItem(
      itemCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_code'],
      )!,
      item: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      itemGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_group'],
      )!,
      itemCategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_category'],
      )!,
    );
  }

  @override
  $PcItemsTable createAlias(String alias) {
    return $PcItemsTable(attachedDatabase, alias);
  }
}

class PcItem extends DataClass implements Insertable<PcItem> {
  final int itemCode;
  final String item;
  final String unit;
  final String itemGroup;
  final String itemCategory;
  const PcItem({
    required this.itemCode,
    required this.item,
    required this.unit,
    required this.itemGroup,
    required this.itemCategory,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_code'] = Variable<int>(itemCode);
    map['item'] = Variable<String>(item);
    map['unit'] = Variable<String>(unit);
    map['item_group'] = Variable<String>(itemGroup);
    map['item_category'] = Variable<String>(itemCategory);
    return map;
  }

  PcItemsCompanion toCompanion(bool nullToAbsent) {
    return PcItemsCompanion(
      itemCode: Value(itemCode),
      item: Value(item),
      unit: Value(unit),
      itemGroup: Value(itemGroup),
      itemCategory: Value(itemCategory),
    );
  }

  factory PcItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PcItem(
      itemCode: serializer.fromJson<int>(json['itemCode']),
      item: serializer.fromJson<String>(json['item']),
      unit: serializer.fromJson<String>(json['unit']),
      itemGroup: serializer.fromJson<String>(json['itemGroup']),
      itemCategory: serializer.fromJson<String>(json['itemCategory']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemCode': serializer.toJson<int>(itemCode),
      'item': serializer.toJson<String>(item),
      'unit': serializer.toJson<String>(unit),
      'itemGroup': serializer.toJson<String>(itemGroup),
      'itemCategory': serializer.toJson<String>(itemCategory),
    };
  }

  PcItem copyWith({
    int? itemCode,
    String? item,
    String? unit,
    String? itemGroup,
    String? itemCategory,
  }) => PcItem(
    itemCode: itemCode ?? this.itemCode,
    item: item ?? this.item,
    unit: unit ?? this.unit,
    itemGroup: itemGroup ?? this.itemGroup,
    itemCategory: itemCategory ?? this.itemCategory,
  );
  PcItem copyWithCompanion(PcItemsCompanion data) {
    return PcItem(
      itemCode: data.itemCode.present ? data.itemCode.value : this.itemCode,
      item: data.item.present ? data.item.value : this.item,
      unit: data.unit.present ? data.unit.value : this.unit,
      itemGroup: data.itemGroup.present ? data.itemGroup.value : this.itemGroup,
      itemCategory: data.itemCategory.present
          ? data.itemCategory.value
          : this.itemCategory,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PcItem(')
          ..write('itemCode: $itemCode, ')
          ..write('item: $item, ')
          ..write('unit: $unit, ')
          ..write('itemGroup: $itemGroup, ')
          ..write('itemCategory: $itemCategory')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(itemCode, item, unit, itemGroup, itemCategory);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PcItem &&
          other.itemCode == this.itemCode &&
          other.item == this.item &&
          other.unit == this.unit &&
          other.itemGroup == this.itemGroup &&
          other.itemCategory == this.itemCategory);
}

class PcItemsCompanion extends UpdateCompanion<PcItem> {
  final Value<int> itemCode;
  final Value<String> item;
  final Value<String> unit;
  final Value<String> itemGroup;
  final Value<String> itemCategory;
  const PcItemsCompanion({
    this.itemCode = const Value.absent(),
    this.item = const Value.absent(),
    this.unit = const Value.absent(),
    this.itemGroup = const Value.absent(),
    this.itemCategory = const Value.absent(),
  });
  PcItemsCompanion.insert({
    this.itemCode = const Value.absent(),
    required String item,
    required String unit,
    required String itemGroup,
    required String itemCategory,
  }) : item = Value(item),
       unit = Value(unit),
       itemGroup = Value(itemGroup),
       itemCategory = Value(itemCategory);
  static Insertable<PcItem> custom({
    Expression<int>? itemCode,
    Expression<String>? item,
    Expression<String>? unit,
    Expression<String>? itemGroup,
    Expression<String>? itemCategory,
  }) {
    return RawValuesInsertable({
      if (itemCode != null) 'item_code': itemCode,
      if (item != null) 'item': item,
      if (unit != null) 'unit': unit,
      if (itemGroup != null) 'item_group': itemGroup,
      if (itemCategory != null) 'item_category': itemCategory,
    });
  }

  PcItemsCompanion copyWith({
    Value<int>? itemCode,
    Value<String>? item,
    Value<String>? unit,
    Value<String>? itemGroup,
    Value<String>? itemCategory,
  }) {
    return PcItemsCompanion(
      itemCode: itemCode ?? this.itemCode,
      item: item ?? this.item,
      unit: unit ?? this.unit,
      itemGroup: itemGroup ?? this.itemGroup,
      itemCategory: itemCategory ?? this.itemCategory,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemCode.present) {
      map['item_code'] = Variable<int>(itemCode.value);
    }
    if (item.present) {
      map['item'] = Variable<String>(item.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (itemGroup.present) {
      map['item_group'] = Variable<String>(itemGroup.value);
    }
    if (itemCategory.present) {
      map['item_category'] = Variable<String>(itemCategory.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PcItemsCompanion(')
          ..write('itemCode: $itemCode, ')
          ..write('item: $item, ')
          ..write('unit: $unit, ')
          ..write('itemGroup: $itemGroup, ')
          ..write('itemCategory: $itemCategory')
          ..write(')'))
        .toString();
  }
}

class $PcPremisesTable extends PcPremises
    with TableInfo<$PcPremisesTable, PcPremise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PcPremisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _premiseCodeMeta = const VerificationMeta(
    'premiseCode',
  );
  @override
  late final GeneratedColumn<int> premiseCode = GeneratedColumn<int>(
    'premise_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _premiseMeta = const VerificationMeta(
    'premise',
  );
  @override
  late final GeneratedColumn<String> premise = GeneratedColumn<String>(
    'premise',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _premiseTypeMeta = const VerificationMeta(
    'premiseType',
  );
  @override
  late final GeneratedColumn<String> premiseType = GeneratedColumn<String>(
    'premise_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    premiseCode,
    premise,
    premiseType,
    district,
    state,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pc_premises';
  @override
  VerificationContext validateIntegrity(
    Insertable<PcPremise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('premise_code')) {
      context.handle(
        _premiseCodeMeta,
        premiseCode.isAcceptableOrUnknown(
          data['premise_code']!,
          _premiseCodeMeta,
        ),
      );
    }
    if (data.containsKey('premise')) {
      context.handle(
        _premiseMeta,
        premise.isAcceptableOrUnknown(data['premise']!, _premiseMeta),
      );
    } else if (isInserting) {
      context.missing(_premiseMeta);
    }
    if (data.containsKey('premise_type')) {
      context.handle(
        _premiseTypeMeta,
        premiseType.isAcceptableOrUnknown(
          data['premise_type']!,
          _premiseTypeMeta,
        ),
      );
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {premiseCode};
  @override
  PcPremise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PcPremise(
      premiseCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}premise_code'],
      )!,
      premise: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}premise'],
      )!,
      premiseType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}premise_type'],
      ),
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
    );
  }

  @override
  $PcPremisesTable createAlias(String alias) {
    return $PcPremisesTable(attachedDatabase, alias);
  }
}

class PcPremise extends DataClass implements Insertable<PcPremise> {
  final int premiseCode;
  final String premise;
  final String? premiseType;
  final String district;
  final String state;
  const PcPremise({
    required this.premiseCode,
    required this.premise,
    this.premiseType,
    required this.district,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['premise_code'] = Variable<int>(premiseCode);
    map['premise'] = Variable<String>(premise);
    if (!nullToAbsent || premiseType != null) {
      map['premise_type'] = Variable<String>(premiseType);
    }
    map['district'] = Variable<String>(district);
    map['state'] = Variable<String>(state);
    return map;
  }

  PcPremisesCompanion toCompanion(bool nullToAbsent) {
    return PcPremisesCompanion(
      premiseCode: Value(premiseCode),
      premise: Value(premise),
      premiseType: premiseType == null && nullToAbsent
          ? const Value.absent()
          : Value(premiseType),
      district: Value(district),
      state: Value(state),
    );
  }

  factory PcPremise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PcPremise(
      premiseCode: serializer.fromJson<int>(json['premiseCode']),
      premise: serializer.fromJson<String>(json['premise']),
      premiseType: serializer.fromJson<String?>(json['premiseType']),
      district: serializer.fromJson<String>(json['district']),
      state: serializer.fromJson<String>(json['state']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'premiseCode': serializer.toJson<int>(premiseCode),
      'premise': serializer.toJson<String>(premise),
      'premiseType': serializer.toJson<String?>(premiseType),
      'district': serializer.toJson<String>(district),
      'state': serializer.toJson<String>(state),
    };
  }

  PcPremise copyWith({
    int? premiseCode,
    String? premise,
    Value<String?> premiseType = const Value.absent(),
    String? district,
    String? state,
  }) => PcPremise(
    premiseCode: premiseCode ?? this.premiseCode,
    premise: premise ?? this.premise,
    premiseType: premiseType.present ? premiseType.value : this.premiseType,
    district: district ?? this.district,
    state: state ?? this.state,
  );
  PcPremise copyWithCompanion(PcPremisesCompanion data) {
    return PcPremise(
      premiseCode: data.premiseCode.present
          ? data.premiseCode.value
          : this.premiseCode,
      premise: data.premise.present ? data.premise.value : this.premise,
      premiseType: data.premiseType.present
          ? data.premiseType.value
          : this.premiseType,
      district: data.district.present ? data.district.value : this.district,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PcPremise(')
          ..write('premiseCode: $premiseCode, ')
          ..write('premise: $premise, ')
          ..write('premiseType: $premiseType, ')
          ..write('district: $district, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(premiseCode, premise, premiseType, district, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PcPremise &&
          other.premiseCode == this.premiseCode &&
          other.premise == this.premise &&
          other.premiseType == this.premiseType &&
          other.district == this.district &&
          other.state == this.state);
}

class PcPremisesCompanion extends UpdateCompanion<PcPremise> {
  final Value<int> premiseCode;
  final Value<String> premise;
  final Value<String?> premiseType;
  final Value<String> district;
  final Value<String> state;
  const PcPremisesCompanion({
    this.premiseCode = const Value.absent(),
    this.premise = const Value.absent(),
    this.premiseType = const Value.absent(),
    this.district = const Value.absent(),
    this.state = const Value.absent(),
  });
  PcPremisesCompanion.insert({
    this.premiseCode = const Value.absent(),
    required String premise,
    this.premiseType = const Value.absent(),
    required String district,
    required String state,
  }) : premise = Value(premise),
       district = Value(district),
       state = Value(state);
  static Insertable<PcPremise> custom({
    Expression<int>? premiseCode,
    Expression<String>? premise,
    Expression<String>? premiseType,
    Expression<String>? district,
    Expression<String>? state,
  }) {
    return RawValuesInsertable({
      if (premiseCode != null) 'premise_code': premiseCode,
      if (premise != null) 'premise': premise,
      if (premiseType != null) 'premise_type': premiseType,
      if (district != null) 'district': district,
      if (state != null) 'state': state,
    });
  }

  PcPremisesCompanion copyWith({
    Value<int>? premiseCode,
    Value<String>? premise,
    Value<String?>? premiseType,
    Value<String>? district,
    Value<String>? state,
  }) {
    return PcPremisesCompanion(
      premiseCode: premiseCode ?? this.premiseCode,
      premise: premise ?? this.premise,
      premiseType: premiseType ?? this.premiseType,
      district: district ?? this.district,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (premiseCode.present) {
      map['premise_code'] = Variable<int>(premiseCode.value);
    }
    if (premise.present) {
      map['premise'] = Variable<String>(premise.value);
    }
    if (premiseType.present) {
      map['premise_type'] = Variable<String>(premiseType.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PcPremisesCompanion(')
          ..write('premiseCode: $premiseCode, ')
          ..write('premise: $premise, ')
          ..write('premiseType: $premiseType, ')
          ..write('district: $district, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

class $FoodPriceMapsTable extends FoodPriceMaps
    with TableInfo<$FoodPriceMapsTable, FoodPriceMap> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodPriceMapsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _itemCodeMeta = const VerificationMeta(
    'itemCode',
  );
  @override
  late final GeneratedColumn<int> itemCode = GeneratedColumn<int>(
    'item_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gramsPerUnitMeta = const VerificationMeta(
    'gramsPerUnit',
  );
  @override
  late final GeneratedColumn<double> gramsPerUnit = GeneratedColumn<double>(
    'grams_per_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(gramsPerUnit).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mappingConfidenceMeta = const VerificationMeta(
    'mappingConfidence',
  );
  @override
  late final GeneratedColumn<double> mappingConfidence =
      GeneratedColumn<double>(
        'mapping_confidence',
        aliasedName,
        false,
        check: () => ComparableExpr(mappingConfidence).isBetweenValues(0, 1),
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(1.0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    foodId,
    itemCode,
    gramsPerUnit,
    mappingConfidence,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_price_maps';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodPriceMap> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('item_code')) {
      context.handle(
        _itemCodeMeta,
        itemCode.isAcceptableOrUnknown(data['item_code']!, _itemCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemCodeMeta);
    }
    if (data.containsKey('grams_per_unit')) {
      context.handle(
        _gramsPerUnitMeta,
        gramsPerUnit.isAcceptableOrUnknown(
          data['grams_per_unit']!,
          _gramsPerUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gramsPerUnitMeta);
    }
    if (data.containsKey('mapping_confidence')) {
      context.handle(
        _mappingConfidenceMeta,
        mappingConfidence.isAcceptableOrUnknown(
          data['mapping_confidence']!,
          _mappingConfidenceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {foodId};
  @override
  FoodPriceMap map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodPriceMap(
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      itemCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_code'],
      )!,
      gramsPerUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams_per_unit'],
      )!,
      mappingConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}mapping_confidence'],
      )!,
    );
  }

  @override
  $FoodPriceMapsTable createAlias(String alias) {
    return $FoodPriceMapsTable(attachedDatabase, alias);
  }
}

class FoodPriceMap extends DataClass implements Insertable<FoodPriceMap> {
  final String foodId;
  final int itemCode;
  final double gramsPerUnit;
  final double mappingConfidence;
  const FoodPriceMap({
    required this.foodId,
    required this.itemCode,
    required this.gramsPerUnit,
    required this.mappingConfidence,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['food_id'] = Variable<String>(foodId);
    map['item_code'] = Variable<int>(itemCode);
    map['grams_per_unit'] = Variable<double>(gramsPerUnit);
    map['mapping_confidence'] = Variable<double>(mappingConfidence);
    return map;
  }

  FoodPriceMapsCompanion toCompanion(bool nullToAbsent) {
    return FoodPriceMapsCompanion(
      foodId: Value(foodId),
      itemCode: Value(itemCode),
      gramsPerUnit: Value(gramsPerUnit),
      mappingConfidence: Value(mappingConfidence),
    );
  }

  factory FoodPriceMap.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodPriceMap(
      foodId: serializer.fromJson<String>(json['foodId']),
      itemCode: serializer.fromJson<int>(json['itemCode']),
      gramsPerUnit: serializer.fromJson<double>(json['gramsPerUnit']),
      mappingConfidence: serializer.fromJson<double>(json['mappingConfidence']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'foodId': serializer.toJson<String>(foodId),
      'itemCode': serializer.toJson<int>(itemCode),
      'gramsPerUnit': serializer.toJson<double>(gramsPerUnit),
      'mappingConfidence': serializer.toJson<double>(mappingConfidence),
    };
  }

  FoodPriceMap copyWith({
    String? foodId,
    int? itemCode,
    double? gramsPerUnit,
    double? mappingConfidence,
  }) => FoodPriceMap(
    foodId: foodId ?? this.foodId,
    itemCode: itemCode ?? this.itemCode,
    gramsPerUnit: gramsPerUnit ?? this.gramsPerUnit,
    mappingConfidence: mappingConfidence ?? this.mappingConfidence,
  );
  FoodPriceMap copyWithCompanion(FoodPriceMapsCompanion data) {
    return FoodPriceMap(
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      itemCode: data.itemCode.present ? data.itemCode.value : this.itemCode,
      gramsPerUnit: data.gramsPerUnit.present
          ? data.gramsPerUnit.value
          : this.gramsPerUnit,
      mappingConfidence: data.mappingConfidence.present
          ? data.mappingConfidence.value
          : this.mappingConfidence,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodPriceMap(')
          ..write('foodId: $foodId, ')
          ..write('itemCode: $itemCode, ')
          ..write('gramsPerUnit: $gramsPerUnit, ')
          ..write('mappingConfidence: $mappingConfidence')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(foodId, itemCode, gramsPerUnit, mappingConfidence);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodPriceMap &&
          other.foodId == this.foodId &&
          other.itemCode == this.itemCode &&
          other.gramsPerUnit == this.gramsPerUnit &&
          other.mappingConfidence == this.mappingConfidence);
}

class FoodPriceMapsCompanion extends UpdateCompanion<FoodPriceMap> {
  final Value<String> foodId;
  final Value<int> itemCode;
  final Value<double> gramsPerUnit;
  final Value<double> mappingConfidence;
  final Value<int> rowid;
  const FoodPriceMapsCompanion({
    this.foodId = const Value.absent(),
    this.itemCode = const Value.absent(),
    this.gramsPerUnit = const Value.absent(),
    this.mappingConfidence = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoodPriceMapsCompanion.insert({
    required String foodId,
    required int itemCode,
    required double gramsPerUnit,
    this.mappingConfidence = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : foodId = Value(foodId),
       itemCode = Value(itemCode),
       gramsPerUnit = Value(gramsPerUnit);
  static Insertable<FoodPriceMap> custom({
    Expression<String>? foodId,
    Expression<int>? itemCode,
    Expression<double>? gramsPerUnit,
    Expression<double>? mappingConfidence,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (foodId != null) 'food_id': foodId,
      if (itemCode != null) 'item_code': itemCode,
      if (gramsPerUnit != null) 'grams_per_unit': gramsPerUnit,
      if (mappingConfidence != null) 'mapping_confidence': mappingConfidence,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoodPriceMapsCompanion copyWith({
    Value<String>? foodId,
    Value<int>? itemCode,
    Value<double>? gramsPerUnit,
    Value<double>? mappingConfidence,
    Value<int>? rowid,
  }) {
    return FoodPriceMapsCompanion(
      foodId: foodId ?? this.foodId,
      itemCode: itemCode ?? this.itemCode,
      gramsPerUnit: gramsPerUnit ?? this.gramsPerUnit,
      mappingConfidence: mappingConfidence ?? this.mappingConfidence,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (itemCode.present) {
      map['item_code'] = Variable<int>(itemCode.value);
    }
    if (gramsPerUnit.present) {
      map['grams_per_unit'] = Variable<double>(gramsPerUnit.value);
    }
    if (mappingConfidence.present) {
      map['mapping_confidence'] = Variable<double>(mappingConfidence.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodPriceMapsCompanion(')
          ..write('foodId: $foodId, ')
          ..write('itemCode: $itemCode, ')
          ..write('gramsPerUnit: $gramsPerUnit, ')
          ..write('mappingConfidence: $mappingConfidence, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceSnapshotsTable extends PriceSnapshots
    with TableInfo<$PriceSnapshotsTable, PriceSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemCodeMeta = const VerificationMeta(
    'itemCode',
  );
  @override
  late final GeneratedColumn<int> itemCode = GeneratedColumn<int>(
    'item_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SnapshotLevel, String> level =
      GeneratedColumn<String>(
        'level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<SnapshotLevel>($PriceSnapshotsTable.$converterlevel);
  static const VerificationMeta _areaKeyMeta = const VerificationMeta(
    'areaKey',
  );
  @override
  late final GeneratedColumn<String> areaKey = GeneratedColumn<String>(
    'area_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medianRmMeta = const VerificationMeta(
    'medianRm',
  );
  @override
  late final GeneratedColumn<double> medianRm = GeneratedColumn<double>(
    'median_rm',
    aliasedName,
    false,
    check: () => ComparableExpr(medianRm).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minRmMeta = const VerificationMeta('minRm');
  @override
  late final GeneratedColumn<double> minRm = GeneratedColumn<double>(
    'min_rm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxRmMeta = const VerificationMeta('maxRm');
  @override
  late final GeneratedColumn<double> maxRm = GeneratedColumn<double>(
    'max_rm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nObsMeta = const VerificationMeta('nObs');
  @override
  late final GeneratedColumn<int> nObs = GeneratedColumn<int>(
    'n_obs',
    aliasedName,
    false,
    check: () => ComparableExpr(nObs).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _asOfDateMeta = const VerificationMeta(
    'asOfDate',
  );
  @override
  late final GeneratedColumn<String> asOfDate = GeneratedColumn<String>(
    'as_of_date',
    aliasedName,
    false,
    check: () => isIsoDate(asOfDate),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemCode,
    level,
    areaKey,
    medianRm,
    minRm,
    maxRm,
    nObs,
    asOfDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_code')) {
      context.handle(
        _itemCodeMeta,
        itemCode.isAcceptableOrUnknown(data['item_code']!, _itemCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_itemCodeMeta);
    }
    if (data.containsKey('area_key')) {
      context.handle(
        _areaKeyMeta,
        areaKey.isAcceptableOrUnknown(data['area_key']!, _areaKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_areaKeyMeta);
    }
    if (data.containsKey('median_rm')) {
      context.handle(
        _medianRmMeta,
        medianRm.isAcceptableOrUnknown(data['median_rm']!, _medianRmMeta),
      );
    } else if (isInserting) {
      context.missing(_medianRmMeta);
    }
    if (data.containsKey('min_rm')) {
      context.handle(
        _minRmMeta,
        minRm.isAcceptableOrUnknown(data['min_rm']!, _minRmMeta),
      );
    } else if (isInserting) {
      context.missing(_minRmMeta);
    }
    if (data.containsKey('max_rm')) {
      context.handle(
        _maxRmMeta,
        maxRm.isAcceptableOrUnknown(data['max_rm']!, _maxRmMeta),
      );
    } else if (isInserting) {
      context.missing(_maxRmMeta);
    }
    if (data.containsKey('n_obs')) {
      context.handle(
        _nObsMeta,
        nObs.isAcceptableOrUnknown(data['n_obs']!, _nObsMeta),
      );
    } else if (isInserting) {
      context.missing(_nObsMeta);
    }
    if (data.containsKey('as_of_date')) {
      context.handle(
        _asOfDateMeta,
        asOfDate.isAcceptableOrUnknown(data['as_of_date']!, _asOfDateMeta),
      );
    } else if (isInserting) {
      context.missing(_asOfDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemCode, level, areaKey};
  @override
  PriceSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceSnapshot(
      itemCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_code'],
      )!,
      level: $PriceSnapshotsTable.$converterlevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}level'],
        )!,
      ),
      areaKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}area_key'],
      )!,
      medianRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}median_rm'],
      )!,
      minRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}min_rm'],
      )!,
      maxRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_rm'],
      )!,
      nObs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n_obs'],
      )!,
      asOfDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}as_of_date'],
      )!,
    );
  }

  @override
  $PriceSnapshotsTable createAlias(String alias) {
    return $PriceSnapshotsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SnapshotLevel, String, String> $converterlevel =
      const EnumNameConverter<SnapshotLevel>(SnapshotLevel.values);
}

class PriceSnapshot extends DataClass implements Insertable<PriceSnapshot> {
  final int itemCode;
  final SnapshotLevel level;
  final String areaKey;
  final double medianRm;
  final double minRm;
  final double maxRm;
  final int nObs;
  final String asOfDate;
  const PriceSnapshot({
    required this.itemCode,
    required this.level,
    required this.areaKey,
    required this.medianRm,
    required this.minRm,
    required this.maxRm,
    required this.nObs,
    required this.asOfDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_code'] = Variable<int>(itemCode);
    {
      map['level'] = Variable<String>(
        $PriceSnapshotsTable.$converterlevel.toSql(level),
      );
    }
    map['area_key'] = Variable<String>(areaKey);
    map['median_rm'] = Variable<double>(medianRm);
    map['min_rm'] = Variable<double>(minRm);
    map['max_rm'] = Variable<double>(maxRm);
    map['n_obs'] = Variable<int>(nObs);
    map['as_of_date'] = Variable<String>(asOfDate);
    return map;
  }

  PriceSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return PriceSnapshotsCompanion(
      itemCode: Value(itemCode),
      level: Value(level),
      areaKey: Value(areaKey),
      medianRm: Value(medianRm),
      minRm: Value(minRm),
      maxRm: Value(maxRm),
      nObs: Value(nObs),
      asOfDate: Value(asOfDate),
    );
  }

  factory PriceSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceSnapshot(
      itemCode: serializer.fromJson<int>(json['itemCode']),
      level: $PriceSnapshotsTable.$converterlevel.fromJson(
        serializer.fromJson<String>(json['level']),
      ),
      areaKey: serializer.fromJson<String>(json['areaKey']),
      medianRm: serializer.fromJson<double>(json['medianRm']),
      minRm: serializer.fromJson<double>(json['minRm']),
      maxRm: serializer.fromJson<double>(json['maxRm']),
      nObs: serializer.fromJson<int>(json['nObs']),
      asOfDate: serializer.fromJson<String>(json['asOfDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemCode': serializer.toJson<int>(itemCode),
      'level': serializer.toJson<String>(
        $PriceSnapshotsTable.$converterlevel.toJson(level),
      ),
      'areaKey': serializer.toJson<String>(areaKey),
      'medianRm': serializer.toJson<double>(medianRm),
      'minRm': serializer.toJson<double>(minRm),
      'maxRm': serializer.toJson<double>(maxRm),
      'nObs': serializer.toJson<int>(nObs),
      'asOfDate': serializer.toJson<String>(asOfDate),
    };
  }

  PriceSnapshot copyWith({
    int? itemCode,
    SnapshotLevel? level,
    String? areaKey,
    double? medianRm,
    double? minRm,
    double? maxRm,
    int? nObs,
    String? asOfDate,
  }) => PriceSnapshot(
    itemCode: itemCode ?? this.itemCode,
    level: level ?? this.level,
    areaKey: areaKey ?? this.areaKey,
    medianRm: medianRm ?? this.medianRm,
    minRm: minRm ?? this.minRm,
    maxRm: maxRm ?? this.maxRm,
    nObs: nObs ?? this.nObs,
    asOfDate: asOfDate ?? this.asOfDate,
  );
  PriceSnapshot copyWithCompanion(PriceSnapshotsCompanion data) {
    return PriceSnapshot(
      itemCode: data.itemCode.present ? data.itemCode.value : this.itemCode,
      level: data.level.present ? data.level.value : this.level,
      areaKey: data.areaKey.present ? data.areaKey.value : this.areaKey,
      medianRm: data.medianRm.present ? data.medianRm.value : this.medianRm,
      minRm: data.minRm.present ? data.minRm.value : this.minRm,
      maxRm: data.maxRm.present ? data.maxRm.value : this.maxRm,
      nObs: data.nObs.present ? data.nObs.value : this.nObs,
      asOfDate: data.asOfDate.present ? data.asOfDate.value : this.asOfDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceSnapshot(')
          ..write('itemCode: $itemCode, ')
          ..write('level: $level, ')
          ..write('areaKey: $areaKey, ')
          ..write('medianRm: $medianRm, ')
          ..write('minRm: $minRm, ')
          ..write('maxRm: $maxRm, ')
          ..write('nObs: $nObs, ')
          ..write('asOfDate: $asOfDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    itemCode,
    level,
    areaKey,
    medianRm,
    minRm,
    maxRm,
    nObs,
    asOfDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceSnapshot &&
          other.itemCode == this.itemCode &&
          other.level == this.level &&
          other.areaKey == this.areaKey &&
          other.medianRm == this.medianRm &&
          other.minRm == this.minRm &&
          other.maxRm == this.maxRm &&
          other.nObs == this.nObs &&
          other.asOfDate == this.asOfDate);
}

class PriceSnapshotsCompanion extends UpdateCompanion<PriceSnapshot> {
  final Value<int> itemCode;
  final Value<SnapshotLevel> level;
  final Value<String> areaKey;
  final Value<double> medianRm;
  final Value<double> minRm;
  final Value<double> maxRm;
  final Value<int> nObs;
  final Value<String> asOfDate;
  final Value<int> rowid;
  const PriceSnapshotsCompanion({
    this.itemCode = const Value.absent(),
    this.level = const Value.absent(),
    this.areaKey = const Value.absent(),
    this.medianRm = const Value.absent(),
    this.minRm = const Value.absent(),
    this.maxRm = const Value.absent(),
    this.nObs = const Value.absent(),
    this.asOfDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceSnapshotsCompanion.insert({
    required int itemCode,
    required SnapshotLevel level,
    required String areaKey,
    required double medianRm,
    required double minRm,
    required double maxRm,
    required int nObs,
    required String asOfDate,
    this.rowid = const Value.absent(),
  }) : itemCode = Value(itemCode),
       level = Value(level),
       areaKey = Value(areaKey),
       medianRm = Value(medianRm),
       minRm = Value(minRm),
       maxRm = Value(maxRm),
       nObs = Value(nObs),
       asOfDate = Value(asOfDate);
  static Insertable<PriceSnapshot> custom({
    Expression<int>? itemCode,
    Expression<String>? level,
    Expression<String>? areaKey,
    Expression<double>? medianRm,
    Expression<double>? minRm,
    Expression<double>? maxRm,
    Expression<int>? nObs,
    Expression<String>? asOfDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemCode != null) 'item_code': itemCode,
      if (level != null) 'level': level,
      if (areaKey != null) 'area_key': areaKey,
      if (medianRm != null) 'median_rm': medianRm,
      if (minRm != null) 'min_rm': minRm,
      if (maxRm != null) 'max_rm': maxRm,
      if (nObs != null) 'n_obs': nObs,
      if (asOfDate != null) 'as_of_date': asOfDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceSnapshotsCompanion copyWith({
    Value<int>? itemCode,
    Value<SnapshotLevel>? level,
    Value<String>? areaKey,
    Value<double>? medianRm,
    Value<double>? minRm,
    Value<double>? maxRm,
    Value<int>? nObs,
    Value<String>? asOfDate,
    Value<int>? rowid,
  }) {
    return PriceSnapshotsCompanion(
      itemCode: itemCode ?? this.itemCode,
      level: level ?? this.level,
      areaKey: areaKey ?? this.areaKey,
      medianRm: medianRm ?? this.medianRm,
      minRm: minRm ?? this.minRm,
      maxRm: maxRm ?? this.maxRm,
      nObs: nObs ?? this.nObs,
      asOfDate: asOfDate ?? this.asOfDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemCode.present) {
      map['item_code'] = Variable<int>(itemCode.value);
    }
    if (level.present) {
      map['level'] = Variable<String>(
        $PriceSnapshotsTable.$converterlevel.toSql(level.value),
      );
    }
    if (areaKey.present) {
      map['area_key'] = Variable<String>(areaKey.value);
    }
    if (medianRm.present) {
      map['median_rm'] = Variable<double>(medianRm.value);
    }
    if (minRm.present) {
      map['min_rm'] = Variable<double>(minRm.value);
    }
    if (maxRm.present) {
      map['max_rm'] = Variable<double>(maxRm.value);
    }
    if (nObs.present) {
      map['n_obs'] = Variable<int>(nObs.value);
    }
    if (asOfDate.present) {
      map['as_of_date'] = Variable<String>(asOfDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceSnapshotsCompanion(')
          ..write('itemCode: $itemCode, ')
          ..write('level: $level, ')
          ..write('areaKey: $areaKey, ')
          ..write('medianRm: $medianRm, ')
          ..write('minRm: $minRm, ')
          ..write('maxRm: $maxRm, ')
          ..write('nObs: $nObs, ')
          ..write('asOfDate: $asOfDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PriceOverridesTable extends PriceOverrides
    with TableInfo<$PriceOverridesTable, PriceOverride> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _priceRmMeta = const VerificationMeta(
    'priceRm',
  );
  @override
  late final GeneratedColumn<double> priceRm = GeneratedColumn<double>(
    'price_rm',
    aliasedName,
    false,
    check: () => ComparableExpr(priceRm).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitGramsMeta = const VerificationMeta(
    'unitGrams',
  );
  @override
  late final GeneratedColumn<double> unitGrams = GeneratedColumn<double>(
    'unit_grams',
    aliasedName,
    false,
    check: () => ComparableExpr(unitGrams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    foodId,
    priceRm,
    unitGrams,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceOverride> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_foodIdMeta);
    }
    if (data.containsKey('price_rm')) {
      context.handle(
        _priceRmMeta,
        priceRm.isAcceptableOrUnknown(data['price_rm']!, _priceRmMeta),
      );
    } else if (isInserting) {
      context.missing(_priceRmMeta);
    }
    if (data.containsKey('unit_grams')) {
      context.handle(
        _unitGramsMeta,
        unitGrams.isAcceptableOrUnknown(data['unit_grams']!, _unitGramsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitGramsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {foodId};
  @override
  PriceOverride map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceOverride(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      )!,
      priceRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_rm'],
      )!,
      unitGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_grams'],
      )!,
    );
  }

  @override
  $PriceOverridesTable createAlias(String alias) {
    return $PriceOverridesTable(attachedDatabase, alias);
  }
}

class PriceOverride extends DataClass implements Insertable<PriceOverride> {
  final DateTime updatedAt;
  final bool deleted;
  final String foodId;
  final double priceRm;
  final double unitGrams;
  const PriceOverride({
    required this.updatedAt,
    required this.deleted,
    required this.foodId,
    required this.priceRm,
    required this.unitGrams,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['food_id'] = Variable<String>(foodId);
    map['price_rm'] = Variable<double>(priceRm);
    map['unit_grams'] = Variable<double>(unitGrams);
    return map;
  }

  PriceOverridesCompanion toCompanion(bool nullToAbsent) {
    return PriceOverridesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      foodId: Value(foodId),
      priceRm: Value(priceRm),
      unitGrams: Value(unitGrams),
    );
  }

  factory PriceOverride.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceOverride(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      foodId: serializer.fromJson<String>(json['foodId']),
      priceRm: serializer.fromJson<double>(json['priceRm']),
      unitGrams: serializer.fromJson<double>(json['unitGrams']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'foodId': serializer.toJson<String>(foodId),
      'priceRm': serializer.toJson<double>(priceRm),
      'unitGrams': serializer.toJson<double>(unitGrams),
    };
  }

  PriceOverride copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? foodId,
    double? priceRm,
    double? unitGrams,
  }) => PriceOverride(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    foodId: foodId ?? this.foodId,
    priceRm: priceRm ?? this.priceRm,
    unitGrams: unitGrams ?? this.unitGrams,
  );
  PriceOverride copyWithCompanion(PriceOverridesCompanion data) {
    return PriceOverride(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      priceRm: data.priceRm.present ? data.priceRm.value : this.priceRm,
      unitGrams: data.unitGrams.present ? data.unitGrams.value : this.unitGrams,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceOverride(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('foodId: $foodId, ')
          ..write('priceRm: $priceRm, ')
          ..write('unitGrams: $unitGrams')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deleted, foodId, priceRm, unitGrams);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceOverride &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.foodId == this.foodId &&
          other.priceRm == this.priceRm &&
          other.unitGrams == this.unitGrams);
}

class PriceOverridesCompanion extends UpdateCompanion<PriceOverride> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> foodId;
  final Value<double> priceRm;
  final Value<double> unitGrams;
  final Value<int> rowid;
  const PriceOverridesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.foodId = const Value.absent(),
    this.priceRm = const Value.absent(),
    this.unitGrams = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PriceOverridesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    required String foodId,
    required double priceRm,
    required double unitGrams,
    this.rowid = const Value.absent(),
  }) : foodId = Value(foodId),
       priceRm = Value(priceRm),
       unitGrams = Value(unitGrams);
  static Insertable<PriceOverride> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? foodId,
    Expression<double>? priceRm,
    Expression<double>? unitGrams,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (foodId != null) 'food_id': foodId,
      if (priceRm != null) 'price_rm': priceRm,
      if (unitGrams != null) 'unit_grams': unitGrams,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PriceOverridesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? foodId,
    Value<double>? priceRm,
    Value<double>? unitGrams,
    Value<int>? rowid,
  }) {
    return PriceOverridesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      foodId: foodId ?? this.foodId,
      priceRm: priceRm ?? this.priceRm,
      unitGrams: unitGrams ?? this.unitGrams,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (priceRm.present) {
      map['price_rm'] = Variable<double>(priceRm.value);
    }
    if (unitGrams.present) {
      map['unit_grams'] = Variable<double>(unitGrams.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceOverridesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('foodId: $foodId, ')
          ..write('priceRm: $priceRm, ')
          ..write('unitGrams: $unitGrams, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptsTable extends Receipts with TableInfo<$ReceiptsTable, Receipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _storeNameMeta = const VerificationMeta(
    'storeName',
  );
  @override
  late final GeneratedColumn<String> storeName = GeneratedColumn<String>(
    'store_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalRmMeta = const VerificationMeta(
    'totalRm',
  );
  @override
  late final GeneratedColumn<double> totalRm = GeneratedColumn<double>(
    'total_rm',
    aliasedName,
    false,
    check: () => ComparableExpr(totalRm).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReceiptStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(ReceiptStatus.draft.name),
      ).withConverter<ReceiptStatus>($ReceiptsTable.$converterstatus);
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    storeName,
    date,
    totalRm,
    imagePath,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Receipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('store_name')) {
      context.handle(
        _storeNameMeta,
        storeName.isAcceptableOrUnknown(data['store_name']!, _storeNameMeta),
      );
    } else if (isInserting) {
      context.missing(_storeNameMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('total_rm')) {
      context.handle(
        _totalRmMeta,
        totalRm.isAcceptableOrUnknown(data['total_rm']!, _totalRmMeta),
      );
    } else if (isInserting) {
      context.missing(_totalRmMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Receipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Receipt(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      storeName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_name'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      totalRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_rm'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      status: $ReceiptsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
    );
  }

  @override
  $ReceiptsTable createAlias(String alias) {
    return $ReceiptsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReceiptStatus, String, String> $converterstatus =
      const EnumNameConverter<ReceiptStatus>(ReceiptStatus.values);
}

class Receipt extends DataClass implements Insertable<Receipt> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String storeName;
  final String date;
  final double totalRm;
  final String? imagePath;
  final ReceiptStatus status;
  const Receipt({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.storeName,
    required this.date,
    required this.totalRm,
    this.imagePath,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['store_name'] = Variable<String>(storeName);
    map['date'] = Variable<String>(date);
    map['total_rm'] = Variable<double>(totalRm);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    {
      map['status'] = Variable<String>(
        $ReceiptsTable.$converterstatus.toSql(status),
      );
    }
    return map;
  }

  ReceiptsCompanion toCompanion(bool nullToAbsent) {
    return ReceiptsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      storeName: Value(storeName),
      date: Value(date),
      totalRm: Value(totalRm),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      status: Value(status),
    );
  }

  factory Receipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Receipt(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      storeName: serializer.fromJson<String>(json['storeName']),
      date: serializer.fromJson<String>(json['date']),
      totalRm: serializer.fromJson<double>(json['totalRm']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      status: $ReceiptsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'storeName': serializer.toJson<String>(storeName),
      'date': serializer.toJson<String>(date),
      'totalRm': serializer.toJson<double>(totalRm),
      'imagePath': serializer.toJson<String?>(imagePath),
      'status': serializer.toJson<String>(
        $ReceiptsTable.$converterstatus.toJson(status),
      ),
    };
  }

  Receipt copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? storeName,
    String? date,
    double? totalRm,
    Value<String?> imagePath = const Value.absent(),
    ReceiptStatus? status,
  }) => Receipt(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    storeName: storeName ?? this.storeName,
    date: date ?? this.date,
    totalRm: totalRm ?? this.totalRm,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    status: status ?? this.status,
  );
  Receipt copyWithCompanion(ReceiptsCompanion data) {
    return Receipt(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      storeName: data.storeName.present ? data.storeName.value : this.storeName,
      date: data.date.present ? data.date.value : this.date,
      totalRm: data.totalRm.present ? data.totalRm.value : this.totalRm,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Receipt(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('date: $date, ')
          ..write('totalRm: $totalRm, ')
          ..write('imagePath: $imagePath, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    storeName,
    date,
    totalRm,
    imagePath,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Receipt &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.storeName == this.storeName &&
          other.date == this.date &&
          other.totalRm == this.totalRm &&
          other.imagePath == this.imagePath &&
          other.status == this.status);
}

class ReceiptsCompanion extends UpdateCompanion<Receipt> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> storeName;
  final Value<String> date;
  final Value<double> totalRm;
  final Value<String?> imagePath;
  final Value<ReceiptStatus> status;
  final Value<int> rowid;
  const ReceiptsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.storeName = const Value.absent(),
    this.date = const Value.absent(),
    this.totalRm = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String storeName,
    required String date,
    required double totalRm,
    this.imagePath = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : storeName = Value(storeName),
       date = Value(date),
       totalRm = Value(totalRm);
  static Insertable<Receipt> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? storeName,
    Expression<String>? date,
    Expression<double>? totalRm,
    Expression<String>? imagePath,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (storeName != null) 'store_name': storeName,
      if (date != null) 'date': date,
      if (totalRm != null) 'total_rm': totalRm,
      if (imagePath != null) 'image_path': imagePath,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? storeName,
    Value<String>? date,
    Value<double>? totalRm,
    Value<String?>? imagePath,
    Value<ReceiptStatus>? status,
    Value<int>? rowid,
  }) {
    return ReceiptsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      storeName: storeName ?? this.storeName,
      date: date ?? this.date,
      totalRm: totalRm ?? this.totalRm,
      imagePath: imagePath ?? this.imagePath,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (storeName.present) {
      map['store_name'] = Variable<String>(storeName.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (totalRm.present) {
      map['total_rm'] = Variable<double>(totalRm.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $ReceiptsTable.$converterstatus.toSql(status.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('storeName: $storeName, ')
          ..write('date: $date, ')
          ..write('totalRm: $totalRm, ')
          ..write('imagePath: $imagePath, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReceiptLinesTable extends ReceiptLines
    with TableInfo<$ReceiptLinesTable, ReceiptLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReceiptLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _receiptIdMeta = const VerificationMeta(
    'receiptId',
  );
  @override
  late final GeneratedColumn<String> receiptId = GeneratedColumn<String>(
    'receipt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES receipts (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rawTextMeta = const VerificationMeta(
    'rawText',
  );
  @override
  late final GeneratedColumn<String> rawText = GeneratedColumn<String>(
    'raw_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _itemCodeMeta = const VerificationMeta(
    'itemCode',
  );
  @override
  late final GeneratedColumn<int> itemCode = GeneratedColumn<int>(
    'item_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _packGramsMeta = const VerificationMeta(
    'packGrams',
  );
  @override
  late final GeneratedColumn<double> packGrams = GeneratedColumn<double>(
    'pack_grams',
    aliasedName,
    true,
    check: () => ComparableExpr(packGrams).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lineTotalRmMeta = const VerificationMeta(
    'lineTotalRm',
  );
  @override
  late final GeneratedColumn<double> lineTotalRm = GeneratedColumn<double>(
    'line_total_rm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePerGMeta = const VerificationMeta(
    'pricePerG',
  );
  @override
  late final GeneratedColumn<double> pricePerG = GeneratedColumn<double>(
    'price_per_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confirmedMeta = const VerificationMeta(
    'confirmed',
  );
  @override
  late final GeneratedColumn<bool> confirmed = GeneratedColumn<bool>(
    'confirmed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("confirmed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    receiptId,
    rawText,
    foodId,
    itemCode,
    quantity,
    packGrams,
    lineTotalRm,
    pricePerG,
    confirmed,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'receipt_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReceiptLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('receipt_id')) {
      context.handle(
        _receiptIdMeta,
        receiptId.isAcceptableOrUnknown(data['receipt_id']!, _receiptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_receiptIdMeta);
    }
    if (data.containsKey('raw_text')) {
      context.handle(
        _rawTextMeta,
        rawText.isAcceptableOrUnknown(data['raw_text']!, _rawTextMeta),
      );
    } else if (isInserting) {
      context.missing(_rawTextMeta);
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('item_code')) {
      context.handle(
        _itemCodeMeta,
        itemCode.isAcceptableOrUnknown(data['item_code']!, _itemCodeMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('pack_grams')) {
      context.handle(
        _packGramsMeta,
        packGrams.isAcceptableOrUnknown(data['pack_grams']!, _packGramsMeta),
      );
    }
    if (data.containsKey('line_total_rm')) {
      context.handle(
        _lineTotalRmMeta,
        lineTotalRm.isAcceptableOrUnknown(
          data['line_total_rm']!,
          _lineTotalRmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lineTotalRmMeta);
    }
    if (data.containsKey('price_per_g')) {
      context.handle(
        _pricePerGMeta,
        pricePerG.isAcceptableOrUnknown(data['price_per_g']!, _pricePerGMeta),
      );
    }
    if (data.containsKey('confirmed')) {
      context.handle(
        _confirmedMeta,
        confirmed.isAcceptableOrUnknown(data['confirmed']!, _confirmedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReceiptLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReceiptLine(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      receiptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receipt_id'],
      )!,
      rawText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raw_text'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      ),
      itemCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}item_code'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      packGrams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pack_grams'],
      ),
      lineTotalRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}line_total_rm'],
      )!,
      pricePerG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}price_per_g'],
      ),
      confirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}confirmed'],
      )!,
    );
  }

  @override
  $ReceiptLinesTable createAlias(String alias) {
    return $ReceiptLinesTable(attachedDatabase, alias);
  }
}

class ReceiptLine extends DataClass implements Insertable<ReceiptLine> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String receiptId;
  final String rawText;
  final String? foodId;
  final int? itemCode;
  final double quantity;
  final double? packGrams;
  final double lineTotalRm;
  final double? pricePerG;
  final bool confirmed;
  const ReceiptLine({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.receiptId,
    required this.rawText,
    this.foodId,
    this.itemCode,
    required this.quantity,
    this.packGrams,
    required this.lineTotalRm,
    this.pricePerG,
    required this.confirmed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['receipt_id'] = Variable<String>(receiptId);
    map['raw_text'] = Variable<String>(rawText);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<String>(foodId);
    }
    if (!nullToAbsent || itemCode != null) {
      map['item_code'] = Variable<int>(itemCode);
    }
    map['quantity'] = Variable<double>(quantity);
    if (!nullToAbsent || packGrams != null) {
      map['pack_grams'] = Variable<double>(packGrams);
    }
    map['line_total_rm'] = Variable<double>(lineTotalRm);
    if (!nullToAbsent || pricePerG != null) {
      map['price_per_g'] = Variable<double>(pricePerG);
    }
    map['confirmed'] = Variable<bool>(confirmed);
    return map;
  }

  ReceiptLinesCompanion toCompanion(bool nullToAbsent) {
    return ReceiptLinesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      receiptId: Value(receiptId),
      rawText: Value(rawText),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      itemCode: itemCode == null && nullToAbsent
          ? const Value.absent()
          : Value(itemCode),
      quantity: Value(quantity),
      packGrams: packGrams == null && nullToAbsent
          ? const Value.absent()
          : Value(packGrams),
      lineTotalRm: Value(lineTotalRm),
      pricePerG: pricePerG == null && nullToAbsent
          ? const Value.absent()
          : Value(pricePerG),
      confirmed: Value(confirmed),
    );
  }

  factory ReceiptLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReceiptLine(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      receiptId: serializer.fromJson<String>(json['receiptId']),
      rawText: serializer.fromJson<String>(json['rawText']),
      foodId: serializer.fromJson<String?>(json['foodId']),
      itemCode: serializer.fromJson<int?>(json['itemCode']),
      quantity: serializer.fromJson<double>(json['quantity']),
      packGrams: serializer.fromJson<double?>(json['packGrams']),
      lineTotalRm: serializer.fromJson<double>(json['lineTotalRm']),
      pricePerG: serializer.fromJson<double?>(json['pricePerG']),
      confirmed: serializer.fromJson<bool>(json['confirmed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'receiptId': serializer.toJson<String>(receiptId),
      'rawText': serializer.toJson<String>(rawText),
      'foodId': serializer.toJson<String?>(foodId),
      'itemCode': serializer.toJson<int?>(itemCode),
      'quantity': serializer.toJson<double>(quantity),
      'packGrams': serializer.toJson<double?>(packGrams),
      'lineTotalRm': serializer.toJson<double>(lineTotalRm),
      'pricePerG': serializer.toJson<double?>(pricePerG),
      'confirmed': serializer.toJson<bool>(confirmed),
    };
  }

  ReceiptLine copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? receiptId,
    String? rawText,
    Value<String?> foodId = const Value.absent(),
    Value<int?> itemCode = const Value.absent(),
    double? quantity,
    Value<double?> packGrams = const Value.absent(),
    double? lineTotalRm,
    Value<double?> pricePerG = const Value.absent(),
    bool? confirmed,
  }) => ReceiptLine(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    receiptId: receiptId ?? this.receiptId,
    rawText: rawText ?? this.rawText,
    foodId: foodId.present ? foodId.value : this.foodId,
    itemCode: itemCode.present ? itemCode.value : this.itemCode,
    quantity: quantity ?? this.quantity,
    packGrams: packGrams.present ? packGrams.value : this.packGrams,
    lineTotalRm: lineTotalRm ?? this.lineTotalRm,
    pricePerG: pricePerG.present ? pricePerG.value : this.pricePerG,
    confirmed: confirmed ?? this.confirmed,
  );
  ReceiptLine copyWithCompanion(ReceiptLinesCompanion data) {
    return ReceiptLine(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      receiptId: data.receiptId.present ? data.receiptId.value : this.receiptId,
      rawText: data.rawText.present ? data.rawText.value : this.rawText,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      itemCode: data.itemCode.present ? data.itemCode.value : this.itemCode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      packGrams: data.packGrams.present ? data.packGrams.value : this.packGrams,
      lineTotalRm: data.lineTotalRm.present
          ? data.lineTotalRm.value
          : this.lineTotalRm,
      pricePerG: data.pricePerG.present ? data.pricePerG.value : this.pricePerG,
      confirmed: data.confirmed.present ? data.confirmed.value : this.confirmed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptLine(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('rawText: $rawText, ')
          ..write('foodId: $foodId, ')
          ..write('itemCode: $itemCode, ')
          ..write('quantity: $quantity, ')
          ..write('packGrams: $packGrams, ')
          ..write('lineTotalRm: $lineTotalRm, ')
          ..write('pricePerG: $pricePerG, ')
          ..write('confirmed: $confirmed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    receiptId,
    rawText,
    foodId,
    itemCode,
    quantity,
    packGrams,
    lineTotalRm,
    pricePerG,
    confirmed,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReceiptLine &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.receiptId == this.receiptId &&
          other.rawText == this.rawText &&
          other.foodId == this.foodId &&
          other.itemCode == this.itemCode &&
          other.quantity == this.quantity &&
          other.packGrams == this.packGrams &&
          other.lineTotalRm == this.lineTotalRm &&
          other.pricePerG == this.pricePerG &&
          other.confirmed == this.confirmed);
}

class ReceiptLinesCompanion extends UpdateCompanion<ReceiptLine> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> receiptId;
  final Value<String> rawText;
  final Value<String?> foodId;
  final Value<int?> itemCode;
  final Value<double> quantity;
  final Value<double?> packGrams;
  final Value<double> lineTotalRm;
  final Value<double?> pricePerG;
  final Value<bool> confirmed;
  final Value<int> rowid;
  const ReceiptLinesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.receiptId = const Value.absent(),
    this.rawText = const Value.absent(),
    this.foodId = const Value.absent(),
    this.itemCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.packGrams = const Value.absent(),
    this.lineTotalRm = const Value.absent(),
    this.pricePerG = const Value.absent(),
    this.confirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReceiptLinesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String receiptId,
    required String rawText,
    this.foodId = const Value.absent(),
    this.itemCode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.packGrams = const Value.absent(),
    required double lineTotalRm,
    this.pricePerG = const Value.absent(),
    this.confirmed = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : receiptId = Value(receiptId),
       rawText = Value(rawText),
       lineTotalRm = Value(lineTotalRm);
  static Insertable<ReceiptLine> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? receiptId,
    Expression<String>? rawText,
    Expression<String>? foodId,
    Expression<int>? itemCode,
    Expression<double>? quantity,
    Expression<double>? packGrams,
    Expression<double>? lineTotalRm,
    Expression<double>? pricePerG,
    Expression<bool>? confirmed,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (receiptId != null) 'receipt_id': receiptId,
      if (rawText != null) 'raw_text': rawText,
      if (foodId != null) 'food_id': foodId,
      if (itemCode != null) 'item_code': itemCode,
      if (quantity != null) 'quantity': quantity,
      if (packGrams != null) 'pack_grams': packGrams,
      if (lineTotalRm != null) 'line_total_rm': lineTotalRm,
      if (pricePerG != null) 'price_per_g': pricePerG,
      if (confirmed != null) 'confirmed': confirmed,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReceiptLinesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? receiptId,
    Value<String>? rawText,
    Value<String?>? foodId,
    Value<int?>? itemCode,
    Value<double>? quantity,
    Value<double?>? packGrams,
    Value<double>? lineTotalRm,
    Value<double?>? pricePerG,
    Value<bool>? confirmed,
    Value<int>? rowid,
  }) {
    return ReceiptLinesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      receiptId: receiptId ?? this.receiptId,
      rawText: rawText ?? this.rawText,
      foodId: foodId ?? this.foodId,
      itemCode: itemCode ?? this.itemCode,
      quantity: quantity ?? this.quantity,
      packGrams: packGrams ?? this.packGrams,
      lineTotalRm: lineTotalRm ?? this.lineTotalRm,
      pricePerG: pricePerG ?? this.pricePerG,
      confirmed: confirmed ?? this.confirmed,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (receiptId.present) {
      map['receipt_id'] = Variable<String>(receiptId.value);
    }
    if (rawText.present) {
      map['raw_text'] = Variable<String>(rawText.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (itemCode.present) {
      map['item_code'] = Variable<int>(itemCode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (packGrams.present) {
      map['pack_grams'] = Variable<double>(packGrams.value);
    }
    if (lineTotalRm.present) {
      map['line_total_rm'] = Variable<double>(lineTotalRm.value);
    }
    if (pricePerG.present) {
      map['price_per_g'] = Variable<double>(pricePerG.value);
    }
    if (confirmed.present) {
      map['confirmed'] = Variable<bool>(confirmed.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReceiptLinesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('receiptId: $receiptId, ')
          ..write('rawText: $rawText, ')
          ..write('foodId: $foodId, ')
          ..write('itemCode: $itemCode, ')
          ..write('quantity: $quantity, ')
          ..write('packGrams: $packGrams, ')
          ..write('lineTotalRm: $lineTotalRm, ')
          ..write('pricePerG: $pricePerG, ')
          ..write('confirmed: $confirmed, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExercisesTable extends Exercises
    with TableInfo<$ExercisesTable, Exercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Muscle, String> primaryMuscle =
      GeneratedColumn<String>(
        'primary_muscle',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Muscle>($ExercisesTable.$converterprimaryMuscle);
  @override
  late final GeneratedColumnWithTypeConverter<List<Muscle>, String>
  secondaryMuscles = GeneratedColumn<String>(
    'secondary_muscles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  ).withConverter<List<Muscle>>($ExercisesTable.$convertersecondaryMuscles);
  @override
  late final GeneratedColumnWithTypeConverter<Equipment, String> equipment =
      GeneratedColumn<String>(
        'equipment',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Equipment>($ExercisesTable.$converterequipment);
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    name,
    primaryMuscle,
    secondaryMuscles,
    equipment,
    isCustom,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<Exercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Exercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Exercise(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      primaryMuscle: $ExercisesTable.$converterprimaryMuscle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}primary_muscle'],
        )!,
      ),
      secondaryMuscles: $ExercisesTable.$convertersecondaryMuscles.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}secondary_muscles'],
        )!,
      ),
      equipment: $ExercisesTable.$converterequipment.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}equipment'],
        )!,
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
    );
  }

  @override
  $ExercisesTable createAlias(String alias) {
    return $ExercisesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Muscle, String, String> $converterprimaryMuscle =
      const EnumNameConverter<Muscle>(Muscle.values);
  static TypeConverter<List<Muscle>, String> $convertersecondaryMuscles =
      const MuscleListConverter();
  static JsonTypeConverter2<Equipment, String, String> $converterequipment =
      const EnumNameConverter<Equipment>(Equipment.values);
}

class Exercise extends DataClass implements Insertable<Exercise> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;
  final Muscle primaryMuscle;
  final List<Muscle> secondaryMuscles;
  final Equipment equipment;
  final bool isCustom;
  const Exercise({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.isCustom,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['primary_muscle'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscle.toSql(primaryMuscle),
      );
    }
    {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(secondaryMuscles),
      );
    }
    {
      map['equipment'] = Variable<String>(
        $ExercisesTable.$converterequipment.toSql(equipment),
      );
    }
    map['is_custom'] = Variable<bool>(isCustom);
    return map;
  }

  ExercisesCompanion toCompanion(bool nullToAbsent) {
    return ExercisesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      primaryMuscle: Value(primaryMuscle),
      secondaryMuscles: Value(secondaryMuscles),
      equipment: Value(equipment),
      isCustom: Value(isCustom),
    );
  }

  factory Exercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Exercise(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      primaryMuscle: $ExercisesTable.$converterprimaryMuscle.fromJson(
        serializer.fromJson<String>(json['primaryMuscle']),
      ),
      secondaryMuscles: serializer.fromJson<List<Muscle>>(
        json['secondaryMuscles'],
      ),
      equipment: $ExercisesTable.$converterequipment.fromJson(
        serializer.fromJson<String>(json['equipment']),
      ),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'primaryMuscle': serializer.toJson<String>(
        $ExercisesTable.$converterprimaryMuscle.toJson(primaryMuscle),
      ),
      'secondaryMuscles': serializer.toJson<List<Muscle>>(secondaryMuscles),
      'equipment': serializer.toJson<String>(
        $ExercisesTable.$converterequipment.toJson(equipment),
      ),
      'isCustom': serializer.toJson<bool>(isCustom),
    };
  }

  Exercise copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
    Muscle? primaryMuscle,
    List<Muscle>? secondaryMuscles,
    Equipment? equipment,
    bool? isCustom,
  }) => Exercise(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    primaryMuscle: primaryMuscle ?? this.primaryMuscle,
    secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
    equipment: equipment ?? this.equipment,
    isCustom: isCustom ?? this.isCustom,
  );
  Exercise copyWithCompanion(ExercisesCompanion data) {
    return Exercise(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      primaryMuscle: data.primaryMuscle.present
          ? data.primaryMuscle.value
          : this.primaryMuscle,
      secondaryMuscles: data.secondaryMuscles.present
          ? data.secondaryMuscles.value
          : this.secondaryMuscles,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Exercise(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('equipment: $equipment, ')
          ..write('isCustom: $isCustom')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    name,
    primaryMuscle,
    secondaryMuscles,
    equipment,
    isCustom,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Exercise &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.primaryMuscle == this.primaryMuscle &&
          other.secondaryMuscles == this.secondaryMuscles &&
          other.equipment == this.equipment &&
          other.isCustom == this.isCustom);
}

class ExercisesCompanion extends UpdateCompanion<Exercise> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<Muscle> primaryMuscle;
  final Value<List<Muscle>> secondaryMuscles;
  final Value<Equipment> equipment;
  final Value<bool> isCustom;
  final Value<int> rowid;
  const ExercisesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.primaryMuscle = const Value.absent(),
    this.secondaryMuscles = const Value.absent(),
    this.equipment = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExercisesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    required Muscle primaryMuscle,
    this.secondaryMuscles = const Value.absent(),
    required Equipment equipment,
    this.isCustom = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       primaryMuscle = Value(primaryMuscle),
       equipment = Value(equipment);
  static Insertable<Exercise> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? primaryMuscle,
    Expression<String>? secondaryMuscles,
    Expression<String>? equipment,
    Expression<bool>? isCustom,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (primaryMuscle != null) 'primary_muscle': primaryMuscle,
      if (secondaryMuscles != null) 'secondary_muscles': secondaryMuscles,
      if (equipment != null) 'equipment': equipment,
      if (isCustom != null) 'is_custom': isCustom,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExercisesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<Muscle>? primaryMuscle,
    Value<List<Muscle>>? secondaryMuscles,
    Value<Equipment>? equipment,
    Value<bool>? isCustom,
    Value<int>? rowid,
  }) {
    return ExercisesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      primaryMuscle: primaryMuscle ?? this.primaryMuscle,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      equipment: equipment ?? this.equipment,
      isCustom: isCustom ?? this.isCustom,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (primaryMuscle.present) {
      map['primary_muscle'] = Variable<String>(
        $ExercisesTable.$converterprimaryMuscle.toSql(primaryMuscle.value),
      );
    }
    if (secondaryMuscles.present) {
      map['secondary_muscles'] = Variable<String>(
        $ExercisesTable.$convertersecondaryMuscles.toSql(
          secondaryMuscles.value,
        ),
      );
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(
        $ExercisesTable.$converterequipment.toSql(equipment.value),
      );
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExercisesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('primaryMuscle: $primaryMuscle, ')
          ..write('secondaryMuscles: $secondaryMuscles, ')
          ..write('equipment: $equipment, ')
          ..write('isCustom: $isCustom, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitsTable extends Splits with TableInfo<$SplitsTable, Split> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weeksMeta = const VerificationMeta('weeks');
  @override
  late final GeneratedColumn<int> weeks = GeneratedColumn<int>(
    'weeks',
    aliasedName,
    true,
    check: () => ComparableExpr(weeks).isBetweenValues(4, 8),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deloadWeekMeta = const VerificationMeta(
    'deloadWeek',
  );
  @override
  late final GeneratedColumn<int> deloadWeek = GeneratedColumn<int>(
    'deload_week',
    aliasedName,
    true,
    check: () => ComparableExpr(deloadWeek).isBetweenValues(1, 8),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    check: () => isIsoDate(startDate),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rollMissedDaysMeta = const VerificationMeta(
    'rollMissedDays',
  );
  @override
  late final GeneratedColumn<bool> rollMissedDays = GeneratedColumn<bool>(
    'roll_missed_days',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("roll_missed_days" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _queueStartMeta = const VerificationMeta(
    'queueStart',
  );
  @override
  late final GeneratedColumn<String> queueStart = GeneratedColumn<String>(
    'queue_start',
    aliasedName,
    true,
    check: () => isIsoDate(queueStart),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    name,
    weeks,
    deloadWeek,
    isActive,
    startDate,
    rollMissedDays,
    queueStart,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'splits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Split> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    if (data.containsKey('weeks')) {
      context.handle(
        _weeksMeta,
        weeks.isAcceptableOrUnknown(data['weeks']!, _weeksMeta),
      );
    }
    if (data.containsKey('deload_week')) {
      context.handle(
        _deloadWeekMeta,
        deloadWeek.isAcceptableOrUnknown(data['deload_week']!, _deloadWeekMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('roll_missed_days')) {
      context.handle(
        _rollMissedDaysMeta,
        rollMissedDays.isAcceptableOrUnknown(
          data['roll_missed_days']!,
          _rollMissedDaysMeta,
        ),
      );
    }
    if (data.containsKey('queue_start')) {
      context.handle(
        _queueStartMeta,
        queueStart.isAcceptableOrUnknown(data['queue_start']!, _queueStartMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Split map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Split(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weeks'],
      ),
      deloadWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deload_week'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      rollMissedDays: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}roll_missed_days'],
      )!,
      queueStart: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}queue_start'],
      ),
    );
  }

  @override
  $SplitsTable createAlias(String alias) {
    return $SplitsTable(attachedDatabase, alias);
  }
}

class Split extends DataClass implements Insertable<Split> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;
  final int? weeks;
  final int? deloadWeek;
  final bool isActive;
  final String? startDate;

  /// Roll missed days forward instead of skipping them (FR-SPLIT-6).
  final bool rollMissedDays;

  /// 'YYYY-MM-DD' the rolling calendar counts from, when later than
  /// [startDate]: the day training days last moved to other weekdays.
  final String? queueStart;
  const Split({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
    this.weeks,
    this.deloadWeek,
    required this.isActive,
    this.startDate,
    required this.rollMissedDays,
    this.queueStart,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || weeks != null) {
      map['weeks'] = Variable<int>(weeks);
    }
    if (!nullToAbsent || deloadWeek != null) {
      map['deload_week'] = Variable<int>(deloadWeek);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    map['roll_missed_days'] = Variable<bool>(rollMissedDays);
    if (!nullToAbsent || queueStart != null) {
      map['queue_start'] = Variable<String>(queueStart);
    }
    return map;
  }

  SplitsCompanion toCompanion(bool nullToAbsent) {
    return SplitsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      weeks: weeks == null && nullToAbsent
          ? const Value.absent()
          : Value(weeks),
      deloadWeek: deloadWeek == null && nullToAbsent
          ? const Value.absent()
          : Value(deloadWeek),
      isActive: Value(isActive),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      rollMissedDays: Value(rollMissedDays),
      queueStart: queueStart == null && nullToAbsent
          ? const Value.absent()
          : Value(queueStart),
    );
  }

  factory Split.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Split(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      weeks: serializer.fromJson<int?>(json['weeks']),
      deloadWeek: serializer.fromJson<int?>(json['deloadWeek']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      rollMissedDays: serializer.fromJson<bool>(json['rollMissedDays']),
      queueStart: serializer.fromJson<String?>(json['queueStart']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'weeks': serializer.toJson<int?>(weeks),
      'deloadWeek': serializer.toJson<int?>(deloadWeek),
      'isActive': serializer.toJson<bool>(isActive),
      'startDate': serializer.toJson<String?>(startDate),
      'rollMissedDays': serializer.toJson<bool>(rollMissedDays),
      'queueStart': serializer.toJson<String?>(queueStart),
    };
  }

  Split copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
    Value<int?> weeks = const Value.absent(),
    Value<int?> deloadWeek = const Value.absent(),
    bool? isActive,
    Value<String?> startDate = const Value.absent(),
    bool? rollMissedDays,
    Value<String?> queueStart = const Value.absent(),
  }) => Split(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    weeks: weeks.present ? weeks.value : this.weeks,
    deloadWeek: deloadWeek.present ? deloadWeek.value : this.deloadWeek,
    isActive: isActive ?? this.isActive,
    startDate: startDate.present ? startDate.value : this.startDate,
    rollMissedDays: rollMissedDays ?? this.rollMissedDays,
    queueStart: queueStart.present ? queueStart.value : this.queueStart,
  );
  Split copyWithCompanion(SplitsCompanion data) {
    return Split(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      weeks: data.weeks.present ? data.weeks.value : this.weeks,
      deloadWeek: data.deloadWeek.present
          ? data.deloadWeek.value
          : this.deloadWeek,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      rollMissedDays: data.rollMissedDays.present
          ? data.rollMissedDays.value
          : this.rollMissedDays,
      queueStart: data.queueStart.present
          ? data.queueStart.value
          : this.queueStart,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Split(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('deloadWeek: $deloadWeek, ')
          ..write('isActive: $isActive, ')
          ..write('startDate: $startDate, ')
          ..write('rollMissedDays: $rollMissedDays, ')
          ..write('queueStart: $queueStart')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    name,
    weeks,
    deloadWeek,
    isActive,
    startDate,
    rollMissedDays,
    queueStart,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Split &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.weeks == this.weeks &&
          other.deloadWeek == this.deloadWeek &&
          other.isActive == this.isActive &&
          other.startDate == this.startDate &&
          other.rollMissedDays == this.rollMissedDays &&
          other.queueStart == this.queueStart);
}

class SplitsCompanion extends UpdateCompanion<Split> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<int?> weeks;
  final Value<int?> deloadWeek;
  final Value<bool> isActive;
  final Value<String?> startDate;
  final Value<bool> rollMissedDays;
  final Value<String?> queueStart;
  final Value<int> rowid;
  const SplitsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.weeks = const Value.absent(),
    this.deloadWeek = const Value.absent(),
    this.isActive = const Value.absent(),
    this.startDate = const Value.absent(),
    this.rollMissedDays = const Value.absent(),
    this.queueStart = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.weeks = const Value.absent(),
    this.deloadWeek = const Value.absent(),
    this.isActive = const Value.absent(),
    this.startDate = const Value.absent(),
    this.rollMissedDays = const Value.absent(),
    this.queueStart = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Split> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? weeks,
    Expression<int>? deloadWeek,
    Expression<bool>? isActive,
    Expression<String>? startDate,
    Expression<bool>? rollMissedDays,
    Expression<String>? queueStart,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (weeks != null) 'weeks': weeks,
      if (deloadWeek != null) 'deload_week': deloadWeek,
      if (isActive != null) 'is_active': isActive,
      if (startDate != null) 'start_date': startDate,
      if (rollMissedDays != null) 'roll_missed_days': rollMissedDays,
      if (queueStart != null) 'queue_start': queueStart,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<int?>? weeks,
    Value<int?>? deloadWeek,
    Value<bool>? isActive,
    Value<String?>? startDate,
    Value<bool>? rollMissedDays,
    Value<String?>? queueStart,
    Value<int>? rowid,
  }) {
    return SplitsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      weeks: weeks ?? this.weeks,
      deloadWeek: deloadWeek ?? this.deloadWeek,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      rollMissedDays: rollMissedDays ?? this.rollMissedDays,
      queueStart: queueStart ?? this.queueStart,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weeks.present) {
      map['weeks'] = Variable<int>(weeks.value);
    }
    if (deloadWeek.present) {
      map['deload_week'] = Variable<int>(deloadWeek.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (rollMissedDays.present) {
      map['roll_missed_days'] = Variable<bool>(rollMissedDays.value);
    }
    if (queueStart.present) {
      map['queue_start'] = Variable<String>(queueStart.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('weeks: $weeks, ')
          ..write('deloadWeek: $deloadWeek, ')
          ..write('isActive: $isActive, ')
          ..write('startDate: $startDate, ')
          ..write('rollMissedDays: $rollMissedDays, ')
          ..write('queueStart: $queueStart, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitDaysTable extends SplitDays
    with TableInfo<$SplitDaysTable, SplitDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _splitIdMeta = const VerificationMeta(
    'splitId',
  );
  @override
  late final GeneratedColumn<String> splitId = GeneratedColumn<String>(
    'split_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES splits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    true,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRestMeta = const VerificationMeta('isRest');
  @override
  late final GeneratedColumn<bool> isRest = GeneratedColumn<bool>(
    'is_rest',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rest" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    splitId,
    position,
    name,
    weekday,
    isRest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitDay> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('split_id')) {
      context.handle(
        _splitIdMeta,
        splitId.isAcceptableOrUnknown(data['split_id']!, _splitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_splitIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    }
    if (data.containsKey('is_rest')) {
      context.handle(
        _isRestMeta,
        isRest.isAcceptableOrUnknown(data['is_rest']!, _isRestMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitDay(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      splitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      ),
      isRest: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rest'],
      )!,
    );
  }

  @override
  $SplitDaysTable createAlias(String alias) {
    return $SplitDaysTable(attachedDatabase, alias);
  }
}

class SplitDay extends DataClass implements Insertable<SplitDay> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String splitId;
  final int position;
  final String name;

  /// 1 = Monday … 7 = Sunday (Dart's DateTime.weekday); null = unscheduled.
  final int? weekday;
  final bool isRest;
  const SplitDay({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.splitId,
    required this.position,
    required this.name,
    this.weekday,
    required this.isRest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['split_id'] = Variable<String>(splitId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || weekday != null) {
      map['weekday'] = Variable<int>(weekday);
    }
    map['is_rest'] = Variable<bool>(isRest);
    return map;
  }

  SplitDaysCompanion toCompanion(bool nullToAbsent) {
    return SplitDaysCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      splitId: Value(splitId),
      position: Value(position),
      name: Value(name),
      weekday: weekday == null && nullToAbsent
          ? const Value.absent()
          : Value(weekday),
      isRest: Value(isRest),
    );
  }

  factory SplitDay.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitDay(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      splitId: serializer.fromJson<String>(json['splitId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      weekday: serializer.fromJson<int?>(json['weekday']),
      isRest: serializer.fromJson<bool>(json['isRest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'splitId': serializer.toJson<String>(splitId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'weekday': serializer.toJson<int?>(weekday),
      'isRest': serializer.toJson<bool>(isRest),
    };
  }

  SplitDay copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? splitId,
    int? position,
    String? name,
    Value<int?> weekday = const Value.absent(),
    bool? isRest,
  }) => SplitDay(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    splitId: splitId ?? this.splitId,
    position: position ?? this.position,
    name: name ?? this.name,
    weekday: weekday.present ? weekday.value : this.weekday,
    isRest: isRest ?? this.isRest,
  );
  SplitDay copyWithCompanion(SplitDaysCompanion data) {
    return SplitDay(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      splitId: data.splitId.present ? data.splitId.value : this.splitId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      isRest: data.isRest.present ? data.isRest.value : this.isRest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitDay(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('splitId: $splitId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('weekday: $weekday, ')
          ..write('isRest: $isRest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    splitId,
    position,
    name,
    weekday,
    isRest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitDay &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.splitId == this.splitId &&
          other.position == this.position &&
          other.name == this.name &&
          other.weekday == this.weekday &&
          other.isRest == this.isRest);
}

class SplitDaysCompanion extends UpdateCompanion<SplitDay> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> splitId;
  final Value<int> position;
  final Value<String> name;
  final Value<int?> weekday;
  final Value<bool> isRest;
  final Value<int> rowid;
  const SplitDaysCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.splitId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.weekday = const Value.absent(),
    this.isRest = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitDaysCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String splitId,
    required int position,
    required String name,
    this.weekday = const Value.absent(),
    this.isRest = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : splitId = Value(splitId),
       position = Value(position),
       name = Value(name);
  static Insertable<SplitDay> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? splitId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<int>? weekday,
    Expression<bool>? isRest,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (splitId != null) 'split_id': splitId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (weekday != null) 'weekday': weekday,
      if (isRest != null) 'is_rest': isRest,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitDaysCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? splitId,
    Value<int>? position,
    Value<String>? name,
    Value<int?>? weekday,
    Value<bool>? isRest,
    Value<int>? rowid,
  }) {
    return SplitDaysCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      splitId: splitId ?? this.splitId,
      position: position ?? this.position,
      name: name ?? this.name,
      weekday: weekday ?? this.weekday,
      isRest: isRest ?? this.isRest,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (splitId.present) {
      map['split_id'] = Variable<String>(splitId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (isRest.present) {
      map['is_rest'] = Variable<bool>(isRest.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitDaysCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('splitId: $splitId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('weekday: $weekday, ')
          ..write('isRest: $isRest, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitExercisesTable extends SplitExercises
    with TableInfo<$SplitExercisesTable, SplitExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _splitDayIdMeta = const VerificationMeta(
    'splitDayId',
  );
  @override
  late final GeneratedColumn<String> splitDayId = GeneratedColumn<String>(
    'split_day_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES split_days (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setsMeta = const VerificationMeta('sets');
  @override
  late final GeneratedColumn<int> sets = GeneratedColumn<int>(
    'sets',
    aliasedName,
    false,
    check: () => ComparableExpr(sets).isBetweenValues(1, 20),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repMinMeta = const VerificationMeta('repMin');
  @override
  late final GeneratedColumn<int> repMin = GeneratedColumn<int>(
    'rep_min',
    aliasedName,
    false,
    check: () => ComparableExpr(repMin).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repMaxMeta = const VerificationMeta('repMax');
  @override
  late final GeneratedColumn<int> repMax = GeneratedColumn<int>(
    'rep_max',
    aliasedName,
    false,
    check: () => ComparableExpr(repMax).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadKgMeta = const VerificationMeta('loadKg');
  @override
  late final GeneratedColumn<double> loadKg = GeneratedColumn<double>(
    'load_kg',
    aliasedName,
    true,
    check: () => ComparableExpr(loadKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    check: () => ComparableExpr(rpe).isBetweenValues(1, 10),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSMeta = const VerificationMeta('restS');
  @override
  late final GeneratedColumn<int> restS = GeneratedColumn<int>(
    'rest_s',
    aliasedName,
    false,
    check: () => ComparableExpr(restS).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120),
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    splitDayId,
    exerciseId,
    position,
    sets,
    repMin,
    repMax,
    loadKg,
    rpe,
    restS,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('split_day_id')) {
      context.handle(
        _splitDayIdMeta,
        splitDayId.isAcceptableOrUnknown(
          data['split_day_id']!,
          _splitDayIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_splitDayIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('sets')) {
      context.handle(
        _setsMeta,
        sets.isAcceptableOrUnknown(data['sets']!, _setsMeta),
      );
    } else if (isInserting) {
      context.missing(_setsMeta);
    }
    if (data.containsKey('rep_min')) {
      context.handle(
        _repMinMeta,
        repMin.isAcceptableOrUnknown(data['rep_min']!, _repMinMeta),
      );
    } else if (isInserting) {
      context.missing(_repMinMeta);
    }
    if (data.containsKey('rep_max')) {
      context.handle(
        _repMaxMeta,
        repMax.isAcceptableOrUnknown(data['rep_max']!, _repMaxMeta),
      );
    } else if (isInserting) {
      context.missing(_repMaxMeta);
    }
    if (data.containsKey('load_kg')) {
      context.handle(
        _loadKgMeta,
        loadKg.isAcceptableOrUnknown(data['load_kg']!, _loadKgMeta),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('rest_s')) {
      context.handle(
        _restSMeta,
        restS.isAcceptableOrUnknown(data['rest_s']!, _restSMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitExercise(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      splitDayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split_day_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      sets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sets'],
      )!,
      repMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rep_min'],
      )!,
      repMax: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rep_max'],
      )!,
      loadKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}load_kg'],
      ),
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      restS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_s'],
      )!,
    );
  }

  @override
  $SplitExercisesTable createAlias(String alias) {
    return $SplitExercisesTable(attachedDatabase, alias);
  }
}

class SplitExercise extends DataClass implements Insertable<SplitExercise> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String splitDayId;
  final String exerciseId;
  final int position;
  final int sets;
  final int repMin;
  final int repMax;
  final double? loadKg;
  final double? rpe;
  final int restS;
  const SplitExercise({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.splitDayId,
    required this.exerciseId,
    required this.position,
    required this.sets,
    required this.repMin,
    required this.repMax,
    this.loadKg,
    this.rpe,
    required this.restS,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['split_day_id'] = Variable<String>(splitDayId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['position'] = Variable<int>(position);
    map['sets'] = Variable<int>(sets);
    map['rep_min'] = Variable<int>(repMin);
    map['rep_max'] = Variable<int>(repMax);
    if (!nullToAbsent || loadKg != null) {
      map['load_kg'] = Variable<double>(loadKg);
    }
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['rest_s'] = Variable<int>(restS);
    return map;
  }

  SplitExercisesCompanion toCompanion(bool nullToAbsent) {
    return SplitExercisesCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      splitDayId: Value(splitDayId),
      exerciseId: Value(exerciseId),
      position: Value(position),
      sets: Value(sets),
      repMin: Value(repMin),
      repMax: Value(repMax),
      loadKg: loadKg == null && nullToAbsent
          ? const Value.absent()
          : Value(loadKg),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      restS: Value(restS),
    );
  }

  factory SplitExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitExercise(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      splitDayId: serializer.fromJson<String>(json['splitDayId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      position: serializer.fromJson<int>(json['position']),
      sets: serializer.fromJson<int>(json['sets']),
      repMin: serializer.fromJson<int>(json['repMin']),
      repMax: serializer.fromJson<int>(json['repMax']),
      loadKg: serializer.fromJson<double?>(json['loadKg']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      restS: serializer.fromJson<int>(json['restS']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'splitDayId': serializer.toJson<String>(splitDayId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'position': serializer.toJson<int>(position),
      'sets': serializer.toJson<int>(sets),
      'repMin': serializer.toJson<int>(repMin),
      'repMax': serializer.toJson<int>(repMax),
      'loadKg': serializer.toJson<double?>(loadKg),
      'rpe': serializer.toJson<double?>(rpe),
      'restS': serializer.toJson<int>(restS),
    };
  }

  SplitExercise copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? splitDayId,
    String? exerciseId,
    int? position,
    int? sets,
    int? repMin,
    int? repMax,
    Value<double?> loadKg = const Value.absent(),
    Value<double?> rpe = const Value.absent(),
    int? restS,
  }) => SplitExercise(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    splitDayId: splitDayId ?? this.splitDayId,
    exerciseId: exerciseId ?? this.exerciseId,
    position: position ?? this.position,
    sets: sets ?? this.sets,
    repMin: repMin ?? this.repMin,
    repMax: repMax ?? this.repMax,
    loadKg: loadKg.present ? loadKg.value : this.loadKg,
    rpe: rpe.present ? rpe.value : this.rpe,
    restS: restS ?? this.restS,
  );
  SplitExercise copyWithCompanion(SplitExercisesCompanion data) {
    return SplitExercise(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      splitDayId: data.splitDayId.present
          ? data.splitDayId.value
          : this.splitDayId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      position: data.position.present ? data.position.value : this.position,
      sets: data.sets.present ? data.sets.value : this.sets,
      repMin: data.repMin.present ? data.repMin.value : this.repMin,
      repMax: data.repMax.present ? data.repMax.value : this.repMax,
      loadKg: data.loadKg.present ? data.loadKg.value : this.loadKg,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      restS: data.restS.present ? data.restS.value : this.restS,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitExercise(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('splitDayId: $splitDayId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('sets: $sets, ')
          ..write('repMin: $repMin, ')
          ..write('repMax: $repMax, ')
          ..write('loadKg: $loadKg, ')
          ..write('rpe: $rpe, ')
          ..write('restS: $restS')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    splitDayId,
    exerciseId,
    position,
    sets,
    repMin,
    repMax,
    loadKg,
    rpe,
    restS,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitExercise &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.splitDayId == this.splitDayId &&
          other.exerciseId == this.exerciseId &&
          other.position == this.position &&
          other.sets == this.sets &&
          other.repMin == this.repMin &&
          other.repMax == this.repMax &&
          other.loadKg == this.loadKg &&
          other.rpe == this.rpe &&
          other.restS == this.restS);
}

class SplitExercisesCompanion extends UpdateCompanion<SplitExercise> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> splitDayId;
  final Value<String> exerciseId;
  final Value<int> position;
  final Value<int> sets;
  final Value<int> repMin;
  final Value<int> repMax;
  final Value<double?> loadKg;
  final Value<double?> rpe;
  final Value<int> restS;
  final Value<int> rowid;
  const SplitExercisesCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.splitDayId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.position = const Value.absent(),
    this.sets = const Value.absent(),
    this.repMin = const Value.absent(),
    this.repMax = const Value.absent(),
    this.loadKg = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restS = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitExercisesCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String splitDayId,
    required String exerciseId,
    required int position,
    required int sets,
    required int repMin,
    required int repMax,
    this.loadKg = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restS = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : splitDayId = Value(splitDayId),
       exerciseId = Value(exerciseId),
       position = Value(position),
       sets = Value(sets),
       repMin = Value(repMin),
       repMax = Value(repMax);
  static Insertable<SplitExercise> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? splitDayId,
    Expression<String>? exerciseId,
    Expression<int>? position,
    Expression<int>? sets,
    Expression<int>? repMin,
    Expression<int>? repMax,
    Expression<double>? loadKg,
    Expression<double>? rpe,
    Expression<int>? restS,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (splitDayId != null) 'split_day_id': splitDayId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (position != null) 'position': position,
      if (sets != null) 'sets': sets,
      if (repMin != null) 'rep_min': repMin,
      if (repMax != null) 'rep_max': repMax,
      if (loadKg != null) 'load_kg': loadKg,
      if (rpe != null) 'rpe': rpe,
      if (restS != null) 'rest_s': restS,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitExercisesCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? splitDayId,
    Value<String>? exerciseId,
    Value<int>? position,
    Value<int>? sets,
    Value<int>? repMin,
    Value<int>? repMax,
    Value<double?>? loadKg,
    Value<double?>? rpe,
    Value<int>? restS,
    Value<int>? rowid,
  }) {
    return SplitExercisesCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      splitDayId: splitDayId ?? this.splitDayId,
      exerciseId: exerciseId ?? this.exerciseId,
      position: position ?? this.position,
      sets: sets ?? this.sets,
      repMin: repMin ?? this.repMin,
      repMax: repMax ?? this.repMax,
      loadKg: loadKg ?? this.loadKg,
      rpe: rpe ?? this.rpe,
      restS: restS ?? this.restS,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (splitDayId.present) {
      map['split_day_id'] = Variable<String>(splitDayId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (sets.present) {
      map['sets'] = Variable<int>(sets.value);
    }
    if (repMin.present) {
      map['rep_min'] = Variable<int>(repMin.value);
    }
    if (repMax.present) {
      map['rep_max'] = Variable<int>(repMax.value);
    }
    if (loadKg.present) {
      map['load_kg'] = Variable<double>(loadKg.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (restS.present) {
      map['rest_s'] = Variable<int>(restS.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitExercisesCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('splitDayId: $splitDayId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('position: $position, ')
          ..write('sets: $sets, ')
          ..write('repMin: $repMin, ')
          ..write('repMax: $repMax, ')
          ..write('loadKg: $loadKg, ')
          ..write('rpe: $rpe, ')
          ..write('restS: $restS, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    check: () => isIsoDate(date),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _splitDayIdMeta = const VerificationMeta(
    'splitDayId',
  );
  @override
  late final GeneratedColumn<String> splitDayId = GeneratedColumn<String>(
    'split_day_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES split_days (id)',
    ),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    date,
    splitDayId,
    startedAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('split_day_id')) {
      context.handle(
        _splitDayIdMeta,
        splitDayId.isAcceptableOrUnknown(
          data['split_day_id']!,
          _splitDayIdMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      splitDayId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}split_day_id'],
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String date;
  final String? splitDayId;
  final DateTime startedAt;
  final DateTime? finishedAt;
  const WorkoutSession({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.date,
    this.splitDayId,
    required this.startedAt,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || splitDayId != null) {
      map['split_day_id'] = Variable<String>(splitDayId);
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      date: Value(date),
      splitDayId: splitDayId == null && nullToAbsent
          ? const Value.absent()
          : Value(splitDayId),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      date: serializer.fromJson<String>(json['date']),
      splitDayId: serializer.fromJson<String?>(json['splitDayId']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'date': serializer.toJson<String>(date),
      'splitDayId': serializer.toJson<String?>(splitDayId),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  WorkoutSession copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? date,
    Value<String?> splitDayId = const Value.absent(),
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
  }) => WorkoutSession(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    date: date ?? this.date,
    splitDayId: splitDayId.present ? splitDayId.value : this.splitDayId,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      date: data.date.present ? data.date.value : this.date,
      splitDayId: data.splitDayId.present
          ? data.splitDayId.value
          : this.splitDayId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('splitDayId: $splitDayId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    date,
    splitDayId,
    startedAt,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.date == this.date &&
          other.splitDayId == this.splitDayId &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> date;
  final Value<String?> splitDayId;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.date = const Value.absent(),
    this.splitDayId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String date,
    this.splitDayId = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date),
       startedAt = Value(startedAt);
  static Insertable<WorkoutSession> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? date,
    Expression<String>? splitDayId,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (date != null) 'date': date,
      if (splitDayId != null) 'split_day_id': splitDayId,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? date,
    Value<String?>? splitDayId,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      date: date ?? this.date,
      splitDayId: splitDayId ?? this.splitDayId,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (splitDayId.present) {
      map['split_day_id'] = Variable<String>(splitDayId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('date: $date, ')
          ..write('splitDayId: $splitDayId, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SetLogsTable extends SetLogs with TableInfo<$SetLogsTable, SetLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SetLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercises (id)',
    ),
  );
  static const VerificationMeta _setNoMeta = const VerificationMeta('setNo');
  @override
  late final GeneratedColumn<int> setNo = GeneratedColumn<int>(
    'set_no',
    aliasedName,
    false,
    check: () => ComparableExpr(setNo).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    check: () => ComparableExpr(reps).isBiggerOrEqualValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadKgMeta = const VerificationMeta('loadKg');
  @override
  late final GeneratedColumn<double> loadKg = GeneratedColumn<double>(
    'load_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(loadKg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    check: () => ComparableExpr(rpe).isBetweenValues(1, 10),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    sessionId,
    exerciseId,
    setNo,
    reps,
    loadKg,
    rpe,
    loggedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'set_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<SetLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_no')) {
      context.handle(
        _setNoMeta,
        setNo.isAcceptableOrUnknown(data['set_no']!, _setNoMeta),
      );
    } else if (isInserting) {
      context.missing(_setNoMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('load_kg')) {
      context.handle(
        _loadKgMeta,
        loadKg.isAcceptableOrUnknown(data['load_kg']!, _loadKgMeta),
      );
    } else if (isInserting) {
      context.missing(_loadKgMeta);
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, exerciseId, setNo},
  ];
  @override
  SetLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SetLog(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      setNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_no'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      loadKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}load_kg'],
      )!,
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
    );
  }

  @override
  $SetLogsTable createAlias(String alias) {
    return $SetLogsTable(attachedDatabase, alias);
  }
}

class SetLog extends DataClass implements Insertable<SetLog> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String sessionId;
  final String exerciseId;
  final int setNo;
  final int reps;
  final double loadKg;
  final double? rpe;
  final DateTime loggedAt;
  const SetLog({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.setNo,
    required this.reps,
    required this.loadKg,
    this.rpe,
    required this.loggedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['set_no'] = Variable<int>(setNo);
    map['reps'] = Variable<int>(reps);
    map['load_kg'] = Variable<double>(loadKg);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['logged_at'] = Variable<DateTime>(loggedAt);
    return map;
  }

  SetLogsCompanion toCompanion(bool nullToAbsent) {
    return SetLogsCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      sessionId: Value(sessionId),
      exerciseId: Value(exerciseId),
      setNo: Value(setNo),
      reps: Value(reps),
      loadKg: Value(loadKg),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      loggedAt: Value(loggedAt),
    );
  }

  factory SetLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SetLog(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      setNo: serializer.fromJson<int>(json['setNo']),
      reps: serializer.fromJson<int>(json['reps']),
      loadKg: serializer.fromJson<double>(json['loadKg']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'setNo': serializer.toJson<int>(setNo),
      'reps': serializer.toJson<int>(reps),
      'loadKg': serializer.toJson<double>(loadKg),
      'rpe': serializer.toJson<double?>(rpe),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
    };
  }

  SetLog copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? sessionId,
    String? exerciseId,
    int? setNo,
    int? reps,
    double? loadKg,
    Value<double?> rpe = const Value.absent(),
    DateTime? loggedAt,
  }) => SetLog(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    exerciseId: exerciseId ?? this.exerciseId,
    setNo: setNo ?? this.setNo,
    reps: reps ?? this.reps,
    loadKg: loadKg ?? this.loadKg,
    rpe: rpe.present ? rpe.value : this.rpe,
    loggedAt: loggedAt ?? this.loggedAt,
  );
  SetLog copyWithCompanion(SetLogsCompanion data) {
    return SetLog(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      setNo: data.setNo.present ? data.setNo.value : this.setNo,
      reps: data.reps.present ? data.reps.value : this.reps,
      loadKg: data.loadKg.present ? data.loadKg.value : this.loadKg,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SetLog(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('reps: $reps, ')
          ..write('loadKg: $loadKg, ')
          ..write('rpe: $rpe, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    updatedAt,
    deleted,
    id,
    sessionId,
    exerciseId,
    setNo,
    reps,
    loadKg,
    rpe,
    loggedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SetLog &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.exerciseId == this.exerciseId &&
          other.setNo == this.setNo &&
          other.reps == this.reps &&
          other.loadKg == this.loadKg &&
          other.rpe == this.rpe &&
          other.loggedAt == this.loggedAt);
}

class SetLogsCompanion extends UpdateCompanion<SetLog> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> exerciseId;
  final Value<int> setNo;
  final Value<int> reps;
  final Value<double> loadKg;
  final Value<double?> rpe;
  final Value<DateTime> loggedAt;
  final Value<int> rowid;
  const SetLogsCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.setNo = const Value.absent(),
    this.reps = const Value.absent(),
    this.loadKg = const Value.absent(),
    this.rpe = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SetLogsCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String sessionId,
    required String exerciseId,
    required int setNo,
    required int reps,
    required double loadKg,
    this.rpe = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       exerciseId = Value(exerciseId),
       setNo = Value(setNo),
       reps = Value(reps),
       loadKg = Value(loadKg);
  static Insertable<SetLog> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? exerciseId,
    Expression<int>? setNo,
    Expression<int>? reps,
    Expression<double>? loadKg,
    Expression<double>? rpe,
    Expression<DateTime>? loggedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (setNo != null) 'set_no': setNo,
      if (reps != null) 'reps': reps,
      if (loadKg != null) 'load_kg': loadKg,
      if (rpe != null) 'rpe': rpe,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SetLogsCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? exerciseId,
    Value<int>? setNo,
    Value<int>? reps,
    Value<double>? loadKg,
    Value<double?>? rpe,
    Value<DateTime>? loggedAt,
    Value<int>? rowid,
  }) {
    return SetLogsCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNo: setNo ?? this.setNo,
      reps: reps ?? this.reps,
      loadKg: loadKg ?? this.loadKg,
      rpe: rpe ?? this.rpe,
      loggedAt: loggedAt ?? this.loggedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (setNo.present) {
      map['set_no'] = Variable<int>(setNo.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (loadKg.present) {
      map['load_kg'] = Variable<double>(loadKg.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SetLogsCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNo: $setNo, ')
          ..write('reps: $reps, ')
          ..write('loadKg: $loadKg, ')
          ..write('rpe: $rpe, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealPlansTable extends MealPlans
    with TableInfo<$MealPlansTable, MealPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _followedMeta = const VerificationMeta(
    'followed',
  );
  @override
  late final GeneratedColumn<bool> followed = GeneratedColumn<bool>(
    'followed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("followed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    updatedAt,
    deleted,
    id,
    name,
    followed,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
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
    if (data.containsKey('followed')) {
      context.handle(
        _followedMeta,
        followed.isAcceptableOrUnknown(data['followed']!, _followedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlan(
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      followed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}followed'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MealPlansTable createAlias(String alias) {
    return $MealPlansTable(attachedDatabase, alias);
  }
}

class MealPlan extends DataClass implements Insertable<MealPlan> {
  final DateTime updatedAt;
  final bool deleted;
  final String id;
  final String name;
  final bool followed;
  final DateTime createdAt;
  const MealPlan({
    required this.updatedAt,
    required this.deleted,
    required this.id,
    required this.name,
    required this.followed,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['followed'] = Variable<bool>(followed);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MealPlansCompanion toCompanion(bool nullToAbsent) {
    return MealPlansCompanion(
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      id: Value(id),
      name: Value(name),
      followed: Value(followed),
      createdAt: Value(createdAt),
    );
  }

  factory MealPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlan(
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      followed: serializer.fromJson<bool>(json['followed']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'followed': serializer.toJson<bool>(followed),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  MealPlan copyWith({
    DateTime? updatedAt,
    bool? deleted,
    String? id,
    String? name,
    bool? followed,
    DateTime? createdAt,
  }) => MealPlan(
    updatedAt: updatedAt ?? this.updatedAt,
    deleted: deleted ?? this.deleted,
    id: id ?? this.id,
    name: name ?? this.name,
    followed: followed ?? this.followed,
    createdAt: createdAt ?? this.createdAt,
  );
  MealPlan copyWithCompanion(MealPlansCompanion data) {
    return MealPlan(
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      followed: data.followed.present ? data.followed.value : this.followed,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlan(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('followed: $followed, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(updatedAt, deleted, id, name, followed, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlan &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.id == this.id &&
          other.name == this.name &&
          other.followed == this.followed &&
          other.createdAt == this.createdAt);
}

class MealPlansCompanion extends UpdateCompanion<MealPlan> {
  final Value<DateTime> updatedAt;
  final Value<bool> deleted;
  final Value<String> id;
  final Value<String> name;
  final Value<bool> followed;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const MealPlansCompanion({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.followed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealPlansCompanion.insert({
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.followed = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<MealPlan> custom({
    Expression<DateTime>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? followed,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (followed != null) 'followed': followed,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealPlansCompanion copyWith({
    Value<DateTime>? updatedAt,
    Value<bool>? deleted,
    Value<String>? id,
    Value<String>? name,
    Value<bool>? followed,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return MealPlansCompanion(
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      id: id ?? this.id,
      name: name ?? this.name,
      followed: followed ?? this.followed,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (followed.present) {
      map['followed'] = Variable<bool>(followed.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlansCompanion(')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('followed: $followed, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealPlanItemsTable extends MealPlanItems
    with TableInfo<$MealPlanItemsTable, MealPlanItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlanItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meal_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _weekdayMeta = const VerificationMeta(
    'weekday',
  );
  @override
  late final GeneratedColumn<int> weekday = GeneratedColumn<int>(
    'weekday',
    aliasedName,
    false,
    check: () => ComparableExpr(weekday).isBetweenValues(1, 7),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MealSlot, String> slot =
      GeneratedColumn<String>(
        'slot',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MealSlot>($MealPlanItemsTable.$converterslot);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _foodIdMeta = const VerificationMeta('foodId');
  @override
  late final GeneratedColumn<String> foodId = GeneratedColumn<String>(
    'food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES foods (id)',
    ),
  );
  static const VerificationMeta _gramsMeta = const VerificationMeta('grams');
  @override
  late final GeneratedColumn<double> grams = GeneratedColumn<double>(
    'grams',
    aliasedName,
    false,
    check: () => ComparableExpr(grams).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eatingOutKcalMeta = const VerificationMeta(
    'eatingOutKcal',
  );
  @override
  late final GeneratedColumn<double> eatingOutKcal = GeneratedColumn<double>(
    'eating_out_kcal',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eatingOutProteinGMeta = const VerificationMeta(
    'eatingOutProteinG',
  );
  @override
  late final GeneratedColumn<double> eatingOutProteinG =
      GeneratedColumn<double>(
        'eating_out_protein_g',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _eatingOutPriceRmMeta = const VerificationMeta(
    'eatingOutPriceRm',
  );
  @override
  late final GeneratedColumn<double> eatingOutPriceRm = GeneratedColumn<double>(
    'eating_out_price_rm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    weekday,
    slot,
    position,
    foodId,
    grams,
    eatingOutKcal,
    eatingOutProteinG,
    eatingOutPriceRm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plan_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlanItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('weekday')) {
      context.handle(
        _weekdayMeta,
        weekday.isAcceptableOrUnknown(data['weekday']!, _weekdayMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdayMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('food_id')) {
      context.handle(
        _foodIdMeta,
        foodId.isAcceptableOrUnknown(data['food_id']!, _foodIdMeta),
      );
    }
    if (data.containsKey('grams')) {
      context.handle(
        _gramsMeta,
        grams.isAcceptableOrUnknown(data['grams']!, _gramsMeta),
      );
    } else if (isInserting) {
      context.missing(_gramsMeta);
    }
    if (data.containsKey('eating_out_kcal')) {
      context.handle(
        _eatingOutKcalMeta,
        eatingOutKcal.isAcceptableOrUnknown(
          data['eating_out_kcal']!,
          _eatingOutKcalMeta,
        ),
      );
    }
    if (data.containsKey('eating_out_protein_g')) {
      context.handle(
        _eatingOutProteinGMeta,
        eatingOutProteinG.isAcceptableOrUnknown(
          data['eating_out_protein_g']!,
          _eatingOutProteinGMeta,
        ),
      );
    }
    if (data.containsKey('eating_out_price_rm')) {
      context.handle(
        _eatingOutPriceRmMeta,
        eatingOutPriceRm.isAcceptableOrUnknown(
          data['eating_out_price_rm']!,
          _eatingOutPriceRmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealPlanItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlanItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      weekday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekday'],
      )!,
      slot: $MealPlanItemsTable.$converterslot.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}slot'],
        )!,
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      foodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_id'],
      ),
      grams: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grams'],
      )!,
      eatingOutKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}eating_out_kcal'],
      ),
      eatingOutProteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}eating_out_protein_g'],
      ),
      eatingOutPriceRm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}eating_out_price_rm'],
      ),
    );
  }

  @override
  $MealPlanItemsTable createAlias(String alias) {
    return $MealPlanItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MealSlot, String, String> $converterslot =
      const EnumNameConverter<MealSlot>(MealSlot.values);
}

class MealPlanItem extends DataClass implements Insertable<MealPlanItem> {
  final int id;
  final String planId;

  /// 1 = Monday … 7 = Sunday.
  final int weekday;
  final MealSlot slot;

  /// Order within the meal.
  final int position;
  final String? foodId;

  /// Raw grams eaten; 0 for a meal eaten out.
  final double grams;

  /// A meal eaten out: what it's expected to be (C1).
  final double? eatingOutKcal;
  final double? eatingOutProteinG;
  final double? eatingOutPriceRm;
  const MealPlanItem({
    required this.id,
    required this.planId,
    required this.weekday,
    required this.slot,
    required this.position,
    this.foodId,
    required this.grams,
    this.eatingOutKcal,
    this.eatingOutProteinG,
    this.eatingOutPriceRm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['plan_id'] = Variable<String>(planId);
    map['weekday'] = Variable<int>(weekday);
    {
      map['slot'] = Variable<String>(
        $MealPlanItemsTable.$converterslot.toSql(slot),
      );
    }
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || foodId != null) {
      map['food_id'] = Variable<String>(foodId);
    }
    map['grams'] = Variable<double>(grams);
    if (!nullToAbsent || eatingOutKcal != null) {
      map['eating_out_kcal'] = Variable<double>(eatingOutKcal);
    }
    if (!nullToAbsent || eatingOutProteinG != null) {
      map['eating_out_protein_g'] = Variable<double>(eatingOutProteinG);
    }
    if (!nullToAbsent || eatingOutPriceRm != null) {
      map['eating_out_price_rm'] = Variable<double>(eatingOutPriceRm);
    }
    return map;
  }

  MealPlanItemsCompanion toCompanion(bool nullToAbsent) {
    return MealPlanItemsCompanion(
      id: Value(id),
      planId: Value(planId),
      weekday: Value(weekday),
      slot: Value(slot),
      position: Value(position),
      foodId: foodId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodId),
      grams: Value(grams),
      eatingOutKcal: eatingOutKcal == null && nullToAbsent
          ? const Value.absent()
          : Value(eatingOutKcal),
      eatingOutProteinG: eatingOutProteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(eatingOutProteinG),
      eatingOutPriceRm: eatingOutPriceRm == null && nullToAbsent
          ? const Value.absent()
          : Value(eatingOutPriceRm),
    );
  }

  factory MealPlanItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlanItem(
      id: serializer.fromJson<int>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      weekday: serializer.fromJson<int>(json['weekday']),
      slot: $MealPlanItemsTable.$converterslot.fromJson(
        serializer.fromJson<String>(json['slot']),
      ),
      position: serializer.fromJson<int>(json['position']),
      foodId: serializer.fromJson<String?>(json['foodId']),
      grams: serializer.fromJson<double>(json['grams']),
      eatingOutKcal: serializer.fromJson<double?>(json['eatingOutKcal']),
      eatingOutProteinG: serializer.fromJson<double?>(
        json['eatingOutProteinG'],
      ),
      eatingOutPriceRm: serializer.fromJson<double?>(json['eatingOutPriceRm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'planId': serializer.toJson<String>(planId),
      'weekday': serializer.toJson<int>(weekday),
      'slot': serializer.toJson<String>(
        $MealPlanItemsTable.$converterslot.toJson(slot),
      ),
      'position': serializer.toJson<int>(position),
      'foodId': serializer.toJson<String?>(foodId),
      'grams': serializer.toJson<double>(grams),
      'eatingOutKcal': serializer.toJson<double?>(eatingOutKcal),
      'eatingOutProteinG': serializer.toJson<double?>(eatingOutProteinG),
      'eatingOutPriceRm': serializer.toJson<double?>(eatingOutPriceRm),
    };
  }

  MealPlanItem copyWith({
    int? id,
    String? planId,
    int? weekday,
    MealSlot? slot,
    int? position,
    Value<String?> foodId = const Value.absent(),
    double? grams,
    Value<double?> eatingOutKcal = const Value.absent(),
    Value<double?> eatingOutProteinG = const Value.absent(),
    Value<double?> eatingOutPriceRm = const Value.absent(),
  }) => MealPlanItem(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    weekday: weekday ?? this.weekday,
    slot: slot ?? this.slot,
    position: position ?? this.position,
    foodId: foodId.present ? foodId.value : this.foodId,
    grams: grams ?? this.grams,
    eatingOutKcal: eatingOutKcal.present
        ? eatingOutKcal.value
        : this.eatingOutKcal,
    eatingOutProteinG: eatingOutProteinG.present
        ? eatingOutProteinG.value
        : this.eatingOutProteinG,
    eatingOutPriceRm: eatingOutPriceRm.present
        ? eatingOutPriceRm.value
        : this.eatingOutPriceRm,
  );
  MealPlanItem copyWithCompanion(MealPlanItemsCompanion data) {
    return MealPlanItem(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      weekday: data.weekday.present ? data.weekday.value : this.weekday,
      slot: data.slot.present ? data.slot.value : this.slot,
      position: data.position.present ? data.position.value : this.position,
      foodId: data.foodId.present ? data.foodId.value : this.foodId,
      grams: data.grams.present ? data.grams.value : this.grams,
      eatingOutKcal: data.eatingOutKcal.present
          ? data.eatingOutKcal.value
          : this.eatingOutKcal,
      eatingOutProteinG: data.eatingOutProteinG.present
          ? data.eatingOutProteinG.value
          : this.eatingOutProteinG,
      eatingOutPriceRm: data.eatingOutPriceRm.present
          ? data.eatingOutPriceRm.value
          : this.eatingOutPriceRm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanItem(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('weekday: $weekday, ')
          ..write('slot: $slot, ')
          ..write('position: $position, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams, ')
          ..write('eatingOutKcal: $eatingOutKcal, ')
          ..write('eatingOutProteinG: $eatingOutProteinG, ')
          ..write('eatingOutPriceRm: $eatingOutPriceRm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    weekday,
    slot,
    position,
    foodId,
    grams,
    eatingOutKcal,
    eatingOutProteinG,
    eatingOutPriceRm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlanItem &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.weekday == this.weekday &&
          other.slot == this.slot &&
          other.position == this.position &&
          other.foodId == this.foodId &&
          other.grams == this.grams &&
          other.eatingOutKcal == this.eatingOutKcal &&
          other.eatingOutProteinG == this.eatingOutProteinG &&
          other.eatingOutPriceRm == this.eatingOutPriceRm);
}

class MealPlanItemsCompanion extends UpdateCompanion<MealPlanItem> {
  final Value<int> id;
  final Value<String> planId;
  final Value<int> weekday;
  final Value<MealSlot> slot;
  final Value<int> position;
  final Value<String?> foodId;
  final Value<double> grams;
  final Value<double?> eatingOutKcal;
  final Value<double?> eatingOutProteinG;
  final Value<double?> eatingOutPriceRm;
  const MealPlanItemsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.weekday = const Value.absent(),
    this.slot = const Value.absent(),
    this.position = const Value.absent(),
    this.foodId = const Value.absent(),
    this.grams = const Value.absent(),
    this.eatingOutKcal = const Value.absent(),
    this.eatingOutProteinG = const Value.absent(),
    this.eatingOutPriceRm = const Value.absent(),
  });
  MealPlanItemsCompanion.insert({
    this.id = const Value.absent(),
    required String planId,
    required int weekday,
    required MealSlot slot,
    this.position = const Value.absent(),
    this.foodId = const Value.absent(),
    required double grams,
    this.eatingOutKcal = const Value.absent(),
    this.eatingOutProteinG = const Value.absent(),
    this.eatingOutPriceRm = const Value.absent(),
  }) : planId = Value(planId),
       weekday = Value(weekday),
       slot = Value(slot),
       grams = Value(grams);
  static Insertable<MealPlanItem> custom({
    Expression<int>? id,
    Expression<String>? planId,
    Expression<int>? weekday,
    Expression<String>? slot,
    Expression<int>? position,
    Expression<String>? foodId,
    Expression<double>? grams,
    Expression<double>? eatingOutKcal,
    Expression<double>? eatingOutProteinG,
    Expression<double>? eatingOutPriceRm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (weekday != null) 'weekday': weekday,
      if (slot != null) 'slot': slot,
      if (position != null) 'position': position,
      if (foodId != null) 'food_id': foodId,
      if (grams != null) 'grams': grams,
      if (eatingOutKcal != null) 'eating_out_kcal': eatingOutKcal,
      if (eatingOutProteinG != null) 'eating_out_protein_g': eatingOutProteinG,
      if (eatingOutPriceRm != null) 'eating_out_price_rm': eatingOutPriceRm,
    });
  }

  MealPlanItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? planId,
    Value<int>? weekday,
    Value<MealSlot>? slot,
    Value<int>? position,
    Value<String?>? foodId,
    Value<double>? grams,
    Value<double?>? eatingOutKcal,
    Value<double?>? eatingOutProteinG,
    Value<double?>? eatingOutPriceRm,
  }) {
    return MealPlanItemsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      weekday: weekday ?? this.weekday,
      slot: slot ?? this.slot,
      position: position ?? this.position,
      foodId: foodId ?? this.foodId,
      grams: grams ?? this.grams,
      eatingOutKcal: eatingOutKcal ?? this.eatingOutKcal,
      eatingOutProteinG: eatingOutProteinG ?? this.eatingOutProteinG,
      eatingOutPriceRm: eatingOutPriceRm ?? this.eatingOutPriceRm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (weekday.present) {
      map['weekday'] = Variable<int>(weekday.value);
    }
    if (slot.present) {
      map['slot'] = Variable<String>(
        $MealPlanItemsTable.$converterslot.toSql(slot.value),
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (foodId.present) {
      map['food_id'] = Variable<String>(foodId.value);
    }
    if (grams.present) {
      map['grams'] = Variable<double>(grams.value);
    }
    if (eatingOutKcal.present) {
      map['eating_out_kcal'] = Variable<double>(eatingOutKcal.value);
    }
    if (eatingOutProteinG.present) {
      map['eating_out_protein_g'] = Variable<double>(eatingOutProteinG.value);
    }
    if (eatingOutPriceRm.present) {
      map['eating_out_price_rm'] = Variable<double>(eatingOutPriceRm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlanItemsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('weekday: $weekday, ')
          ..write('slot: $slot, ')
          ..write('position: $position, ')
          ..write('foodId: $foodId, ')
          ..write('grams: $grams, ')
          ..write('eatingOutKcal: $eatingOutKcal, ')
          ..write('eatingOutProteinG: $eatingOutProteinG, ')
          ..write('eatingOutPriceRm: $eatingOutPriceRm')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $BodyMetricsTable bodyMetrics = $BodyMetricsTable(this);
  late final $RemindersTable reminders = $RemindersTable(this);
  late final $AppMetaTable appMeta = $AppMetaTable(this);
  late final $TargetAdjustmentsTable targetAdjustments =
      $TargetAdjustmentsTable(this);
  late final $AdaptivePausesTable adaptivePauses = $AdaptivePausesTable(this);
  late final $DayMarksTable dayMarks = $DayMarksTable(this);
  late final $FoodsTable foods = $FoodsTable(this);
  late final $FoodServingsTable foodServings = $FoodServingsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $RecipeItemsTable recipeItems = $RecipeItemsTable(this);
  late final $SavedMealsTable savedMeals = $SavedMealsTable(this);
  late final $SavedMealItemsTable savedMealItems = $SavedMealItemsTable(this);
  late final $MealPaymentsTable mealPayments = $MealPaymentsTable(this);
  late final $MealEntriesTable mealEntries = $MealEntriesTable(this);
  late final $PcItemsTable pcItems = $PcItemsTable(this);
  late final $PcPremisesTable pcPremises = $PcPremisesTable(this);
  late final $FoodPriceMapsTable foodPriceMaps = $FoodPriceMapsTable(this);
  late final $PriceSnapshotsTable priceSnapshots = $PriceSnapshotsTable(this);
  late final $PriceOverridesTable priceOverrides = $PriceOverridesTable(this);
  late final $ReceiptsTable receipts = $ReceiptsTable(this);
  late final $ReceiptLinesTable receiptLines = $ReceiptLinesTable(this);
  late final $ExercisesTable exercises = $ExercisesTable(this);
  late final $SplitsTable splits = $SplitsTable(this);
  late final $SplitDaysTable splitDays = $SplitDaysTable(this);
  late final $SplitExercisesTable splitExercises = $SplitExercisesTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $SetLogsTable setLogs = $SetLogsTable(this);
  late final $MealPlansTable mealPlans = $MealPlansTable(this);
  late final $MealPlanItemsTable mealPlanItems = $MealPlanItemsTable(this);
  late final Index mealEntriesDate = Index(
    'meal_entries_date',
    'CREATE INDEX meal_entries_date ON meal_entries (date)',
  );
  late final Index receiptLinesFood = Index(
    'receipt_lines_food',
    'CREATE INDEX receipt_lines_food ON receipt_lines (food_id)',
  );
  late final Index setLogsExercise = Index(
    'set_logs_exercise',
    'CREATE INDEX set_logs_exercise ON set_logs (exercise_id)',
  );
  late final Index mealPlanItemsPlan = Index(
    'meal_plan_items_plan',
    'CREATE INDEX meal_plan_items_plan ON meal_plan_items (plan_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    goals,
    bodyMetrics,
    reminders,
    appMeta,
    targetAdjustments,
    adaptivePauses,
    dayMarks,
    foods,
    foodServings,
    recipes,
    recipeItems,
    savedMeals,
    savedMealItems,
    mealPayments,
    mealEntries,
    pcItems,
    pcPremises,
    foodPriceMaps,
    priceSnapshots,
    priceOverrides,
    receipts,
    receiptLines,
    exercises,
    splits,
    splitDays,
    splitExercises,
    workoutSessions,
    setLogs,
    mealPlans,
    mealPlanItems,
    mealEntriesDate,
    receiptLinesFood,
    setLogsExercise,
    mealPlanItemsPlan,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'foods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_servings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'recipes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('recipe_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'saved_meals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_meal_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meal_payments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_entries', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'foods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_price_maps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'receipts',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('receipt_lines', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'splits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('split_days', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'split_days',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('split_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('set_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meal_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_plan_items', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> id,
  Value<String?> authUid,
  required Sex sex,
  required int birthYear,
  required double heightCm,
  required ActivityLevel activityLevel,
  required int trainingDaysPerWeek,
  Value<UnitSystem> unitSystem,
  required String state,
  required String district,
  Value<int?> favouritePremiseCode,
  Value<double?> weeklyBudgetRm,
  Value<bool> moreOnTrainingDays,
  Value<DateTime> createdAt,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<int> id,
  Value<String?> authUid,
  Value<Sex> sex,
  Value<int> birthYear,
  Value<double> heightCm,
  Value<ActivityLevel> activityLevel,
  Value<int> trainingDaysPerWeek,
  Value<UnitSystem> unitSystem,
  Value<String> state,
  Value<String> district,
  Value<int?> favouritePremiseCode,
  Value<double?> weeklyBudgetRm,
  Value<bool> moreOnTrainingDays,
  Value<DateTime> createdAt,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authUid => $composableBuilder(
    column: $table.authUid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Sex, Sex, String> get sex =>
      $composableBuilder(
        column: $table.sex,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ActivityLevel, ActivityLevel, String>
  get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get trainingDaysPerWeek => $composableBuilder(
    column: $table.trainingDaysPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UnitSystem, UnitSystem, String>
  get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get favouritePremiseCode => $composableBuilder(
    column: $table.favouritePremiseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weeklyBudgetRm => $composableBuilder(
    column: $table.weeklyBudgetRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moreOnTrainingDays => $composableBuilder(
    column: $table.moreOnTrainingDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authUid => $composableBuilder(
    column: $table.authUid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get birthYear => $composableBuilder(
    column: $table.birthYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get trainingDaysPerWeek => $composableBuilder(
    column: $table.trainingDaysPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favouritePremiseCode => $composableBuilder(
    column: $table.favouritePremiseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weeklyBudgetRm => $composableBuilder(
    column: $table.weeklyBudgetRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moreOnTrainingDays => $composableBuilder(
    column: $table.moreOnTrainingDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get authUid =>
      $composableBuilder(column: $table.authUid, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Sex, String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get birthYear =>
      $composableBuilder(column: $table.birthYear, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ActivityLevel, String> get activityLevel =>
      $composableBuilder(
        column: $table.activityLevel,
        builder: (column) => column,
      );

  GeneratedColumn<int> get trainingDaysPerWeek => $composableBuilder(
    column: $table.trainingDaysPerWeek,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UnitSystem, String> get unitSystem =>
      $composableBuilder(
        column: $table.unitSystem,
        builder: (column) => column,
      );

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<int> get favouritePremiseCode => $composableBuilder(
    column: $table.favouritePremiseCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weeklyBudgetRm => $composableBuilder(
    column: $table.weeklyBudgetRm,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get moreOnTrainingDays => $composableBuilder(
    column: $table.moreOnTrainingDays,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
          Profile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> authUid = const Value.absent(),
                Value<Sex> sex = const Value.absent(),
                Value<int> birthYear = const Value.absent(),
                Value<double> heightCm = const Value.absent(),
                Value<ActivityLevel> activityLevel = const Value.absent(),
                Value<int> trainingDaysPerWeek = const Value.absent(),
                Value<UnitSystem> unitSystem = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> district = const Value.absent(),
                Value<int?> favouritePremiseCode = const Value.absent(),
                Value<double?> weeklyBudgetRm = const Value.absent(),
                Value<bool> moreOnTrainingDays = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfilesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                authUid: authUid,
                sex: sex,
                birthYear: birthYear,
                heightCm: heightCm,
                activityLevel: activityLevel,
                trainingDaysPerWeek: trainingDaysPerWeek,
                unitSystem: unitSystem,
                state: state,
                district: district,
                favouritePremiseCode: favouritePremiseCode,
                weeklyBudgetRm: weeklyBudgetRm,
                moreOnTrainingDays: moreOnTrainingDays,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> id = const Value.absent(),
                Value<String?> authUid = const Value.absent(),
                required Sex sex,
                required int birthYear,
                required double heightCm,
                required ActivityLevel activityLevel,
                required int trainingDaysPerWeek,
                Value<UnitSystem> unitSystem = const Value.absent(),
                required String state,
                required String district,
                Value<int?> favouritePremiseCode = const Value.absent(),
                Value<double?> weeklyBudgetRm = const Value.absent(),
                Value<bool> moreOnTrainingDays = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfilesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                authUid: authUid,
                sex: sex,
                birthYear: birthYear,
                heightCm: heightCm,
                activityLevel: activityLevel,
                trainingDaysPerWeek: trainingDaysPerWeek,
                unitSystem: unitSystem,
                state: state,
                district: district,
                favouritePremiseCode: favouritePremiseCode,
                weeklyBudgetRm: weeklyBudgetRm,
                moreOnTrainingDays: moreOnTrainingDays,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  BaseReferences<_$AppDatabase, $ProfilesTable, Profile>(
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

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, BaseReferences<_$AppDatabase, $ProfilesTable, Profile>),
      Profile,
      PrefetchHooks Function()
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required GoalType type,
  required double rateKgPerWeek,
  required int kcalTarget,
  required int proteinG,
  required int carbG,
  required int fatG,
  required String startDate,
  Value<bool> limitOverrideAck,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<GoalType> type,
  Value<double> rateKgPerWeek,
  Value<int> kcalTarget,
  Value<int> proteinG,
  Value<int> carbG,
  Value<int> fatG,
  Value<String> startDate,
  Value<bool> limitOverrideAck,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, Goal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TargetAdjustmentsTable, List<TargetAdjustment>>
  _targetAdjustmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.targetAdjustments,
        aliasName: 'goals__id__target_adjustments__goal_id',
      );

  $$TargetAdjustmentsTableProcessedTableManager get targetAdjustmentsRefs {
    final manager = $$TargetAdjustmentsTableTableManager(
      $_db,
      $_db.targetAdjustments,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _targetAdjustmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GoalType, GoalType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get limitOverrideAck => $composableBuilder(
    column: $table.limitOverrideAck,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> targetAdjustmentsRefs(
    Expression<bool> Function($$TargetAdjustmentsTableFilterComposer f) f,
  ) {
    final $$TargetAdjustmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.targetAdjustments,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TargetAdjustmentsTableFilterComposer(
            $db: $db,
            $table: $db.targetAdjustments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get limitOverrideAck => $composableBuilder(
    column: $table.limitOverrideAck,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GoalType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get rateKgPerWeek => $composableBuilder(
    column: $table.rateKgPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get carbG =>
      $composableBuilder(column: $table.carbG, builder: (column) => column);

  GeneratedColumn<int> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<bool> get limitOverrideAck => $composableBuilder(
    column: $table.limitOverrideAck,
    builder: (column) => column,
  );

  Expression<T> targetAdjustmentsRefs<T extends Object>(
    Expression<T> Function($$TargetAdjustmentsTableAnnotationComposer a) f,
  ) {
    final $$TargetAdjustmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.targetAdjustments,
          getReferencedColumn: (t) => t.goalId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TargetAdjustmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.targetAdjustments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, $$GoalsTableReferences),
          Goal,
          PrefetchHooks Function({bool targetAdjustmentsRefs})
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<GoalType> type = const Value.absent(),
                Value<double> rateKgPerWeek = const Value.absent(),
                Value<int> kcalTarget = const Value.absent(),
                Value<int> proteinG = const Value.absent(),
                Value<int> carbG = const Value.absent(),
                Value<int> fatG = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<bool> limitOverrideAck = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                type: type,
                rateKgPerWeek: rateKgPerWeek,
                kcalTarget: kcalTarget,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                startDate: startDate,
                limitOverrideAck: limitOverrideAck,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required GoalType type,
                required double rateKgPerWeek,
                required int kcalTarget,
                required int proteinG,
                required int carbG,
                required int fatG,
                required String startDate,
                Value<bool> limitOverrideAck = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                type: type,
                rateKgPerWeek: rateKgPerWeek,
                kcalTarget: kcalTarget,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                startDate: startDate,
                limitOverrideAck: limitOverrideAck,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({targetAdjustmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (targetAdjustmentsRefs) db.targetAdjustments,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (targetAdjustmentsRefs)
                    await $_getPrefetchedDataByColumns<
                      Goal,
                      $GoalsTable,
                      TargetAdjustment,
                      $TargetAdjustmentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$GoalsTableReferences
                          ._targetAdjustmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$GoalsTableReferences(
                        db,
                        table,
                        p0,
                      ).targetAdjustmentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'goal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, $$GoalsTableReferences),
      Goal,
      PrefetchHooks Function({bool targetAdjustmentsRefs})
    >;
typedef $$BodyMetricsTableCreateCompanionBuilder =
    BodyMetricsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String date,
      required double weightKg,
      Value<double?> bodyFatPct,
      Value<int> rowid,
    });
typedef $$BodyMetricsTableUpdateCompanionBuilder =
    BodyMetricsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> date,
      Value<double> weightKg,
      Value<double?> bodyFatPct,
      Value<int> rowid,
    });

class $$BodyMetricsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMetricsTable> {
  $$BodyMetricsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bodyFatPct => $composableBuilder(
    column: $table.bodyFatPct,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BodyMetricsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMetricsTable> {
  $$BodyMetricsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bodyFatPct => $composableBuilder(
    column: $table.bodyFatPct,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BodyMetricsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMetricsTable> {
  $$BodyMetricsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get bodyFatPct => $composableBuilder(
    column: $table.bodyFatPct,
    builder: (column) => column,
  );
}

class $$BodyMetricsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BodyMetricsTable,
          BodyMetric,
          $$BodyMetricsTableFilterComposer,
          $$BodyMetricsTableOrderingComposer,
          $$BodyMetricsTableAnnotationComposer,
          $$BodyMetricsTableCreateCompanionBuilder,
          $$BodyMetricsTableUpdateCompanionBuilder,
          (
            BodyMetric,
            BaseReferences<_$AppDatabase, $BodyMetricsTable, BodyMetric>,
          ),
          BodyMetric,
          PrefetchHooks Function()
        > {
  $$BodyMetricsTableTableManager(_$AppDatabase db, $BodyMetricsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMetricsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMetricsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMetricsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> bodyFatPct = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMetricsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                weightKg: weightKg,
                bodyFatPct: bodyFatPct,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String date,
                required double weightKg,
                Value<double?> bodyFatPct = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BodyMetricsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                weightKg: weightKg,
                bodyFatPct: bodyFatPct,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BodyMetricsTable, BodyMetric>(table),
                  BaseReferences<_$AppDatabase, $BodyMetricsTable, BodyMetric>(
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

typedef $$BodyMetricsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BodyMetricsTable,
      BodyMetric,
      $$BodyMetricsTableFilterComposer,
      $$BodyMetricsTableOrderingComposer,
      $$BodyMetricsTableAnnotationComposer,
      $$BodyMetricsTableCreateCompanionBuilder,
      $$BodyMetricsTableUpdateCompanionBuilder,
      (
        BodyMetric,
        BaseReferences<_$AppDatabase, $BodyMetricsTable, BodyMetric>,
      ),
      BodyMetric,
      PrefetchHooks Function()
    >;
typedef $$RemindersTableCreateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  required ReminderKind kind,
  Value<MealSlot?> slot,
  Value<int?> minuteOfDay,
  Value<bool> enabled,
  Value<int?> weekday,
});
typedef $$RemindersTableUpdateCompanionBuilder = RemindersCompanion Function({
  Value<int> id,
  Value<ReminderKind> kind,
  Value<MealSlot?> slot,
  Value<int?> minuteOfDay,
  Value<bool> enabled,
  Value<int?> weekday,
});

class $$RemindersTableFilterComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableFilterComposer({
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

  ColumnWithTypeConverterFilters<ReminderKind, ReminderKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MealSlot?, MealSlot, String> get slot =>
      $composableBuilder(
        column: $table.slot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RemindersTable> {
  $$RemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReminderKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealSlot?, String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);
}

class $$RemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RemindersTable,
          Reminder,
          $$RemindersTableFilterComposer,
          $$RemindersTableOrderingComposer,
          $$RemindersTableAnnotationComposer,
          $$RemindersTableCreateCompanionBuilder,
          $$RemindersTableUpdateCompanionBuilder,
          (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
          Reminder,
          PrefetchHooks Function()
        > {
  $$RemindersTableTableManager(_$AppDatabase db, $RemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<ReminderKind> kind = const Value.absent(),
                Value<MealSlot?> slot = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> weekday = const Value.absent(),
              }) => RemindersCompanion(
                id: id,
                kind: kind,
                slot: slot,
                minuteOfDay: minuteOfDay,
                enabled: enabled,
                weekday: weekday,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required ReminderKind kind,
                Value<MealSlot?> slot = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> weekday = const Value.absent(),
              }) => RemindersCompanion.insert(
                id: id,
                kind: kind,
                slot: slot,
                minuteOfDay: minuteOfDay,
                enabled: enabled,
                weekday: weekday,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RemindersTable, Reminder>(table),
                  BaseReferences<_$AppDatabase, $RemindersTable, Reminder>(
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

typedef $$RemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RemindersTable,
      Reminder,
      $$RemindersTableFilterComposer,
      $$RemindersTableOrderingComposer,
      $$RemindersTableAnnotationComposer,
      $$RemindersTableCreateCompanionBuilder,
      $$RemindersTableUpdateCompanionBuilder,
      (Reminder, BaseReferences<_$AppDatabase, $RemindersTable, Reminder>),
      Reminder,
      PrefetchHooks Function()
    >;
typedef $$AppMetaTableCreateCompanionBuilder = AppMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$AppMetaTableUpdateCompanionBuilder = AppMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$AppMetaTableFilterComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppMetaTable> {
  $$AppMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppMetaTable,
          AppMetaData,
          $$AppMetaTableFilterComposer,
          $$AppMetaTableOrderingComposer,
          $$AppMetaTableAnnotationComposer,
          $$AppMetaTableCreateCompanionBuilder,
          $$AppMetaTableUpdateCompanionBuilder,
          (
            AppMetaData,
            BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>,
          ),
          AppMetaData,
          PrefetchHooks Function()
        > {
  $$AppMetaTableTableManager(_$AppDatabase db, $AppMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => AppMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppMetaTable, AppMetaData>(table),
                  BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>(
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

typedef $$AppMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppMetaTable,
      AppMetaData,
      $$AppMetaTableFilterComposer,
      $$AppMetaTableOrderingComposer,
      $$AppMetaTableAnnotationComposer,
      $$AppMetaTableCreateCompanionBuilder,
      $$AppMetaTableUpdateCompanionBuilder,
      (AppMetaData, BaseReferences<_$AppDatabase, $AppMetaTable, AppMetaData>),
      AppMetaData,
      PrefetchHooks Function()
    >;
typedef $$TargetAdjustmentsTableCreateCompanionBuilder =
    TargetAdjustmentsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String goalId,
      required String date,
      required CheckInOutcome outcome,
      Value<CheckInReason?> reason,
      required String windowStart,
      required String windowEnd,
      required int weighIns,
      required int completeDays,
      Value<double?> avgIntakeKcal,
      Value<double?> trendKgPerWeek,
      Value<double?> trendWeightKg,
      Value<double?> measuredBurnKcal,
      Value<double?> previousBurnKcal,
      Value<double?> burnKcal,
      Value<double?> formulaBurnKcal,
      required int oldKcal,
      required int oldProteinG,
      required int oldCarbG,
      required int oldFatG,
      required int kcalTarget,
      required int proteinG,
      required int carbG,
      required int fatG,
      Value<int> rowid,
    });
typedef $$TargetAdjustmentsTableUpdateCompanionBuilder =
    TargetAdjustmentsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> goalId,
      Value<String> date,
      Value<CheckInOutcome> outcome,
      Value<CheckInReason?> reason,
      Value<String> windowStart,
      Value<String> windowEnd,
      Value<int> weighIns,
      Value<int> completeDays,
      Value<double?> avgIntakeKcal,
      Value<double?> trendKgPerWeek,
      Value<double?> trendWeightKg,
      Value<double?> measuredBurnKcal,
      Value<double?> previousBurnKcal,
      Value<double?> burnKcal,
      Value<double?> formulaBurnKcal,
      Value<int> oldKcal,
      Value<int> oldProteinG,
      Value<int> oldCarbG,
      Value<int> oldFatG,
      Value<int> kcalTarget,
      Value<int> proteinG,
      Value<int> carbG,
      Value<int> fatG,
      Value<int> rowid,
    });

final class $$TargetAdjustmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TargetAdjustmentsTable,
          TargetAdjustment
        > {
  $$TargetAdjustmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('target_adjustments__goal_id__goals__id');

  $$GoalsTableProcessedTableManager get goalId {
    final $_column = $_itemColumn<String>('goal_id')!;

    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TargetAdjustmentsTableFilterComposer
    extends Composer<_$AppDatabase, $TargetAdjustmentsTable> {
  $$TargetAdjustmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CheckInOutcome, CheckInOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CheckInReason?, CheckInReason, String>
  get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get windowStart => $composableBuilder(
    column: $table.windowStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get windowEnd => $composableBuilder(
    column: $table.windowEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weighIns => $composableBuilder(
    column: $table.weighIns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completeDays => $composableBuilder(
    column: $table.completeDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgIntakeKcal => $composableBuilder(
    column: $table.avgIntakeKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trendKgPerWeek => $composableBuilder(
    column: $table.trendKgPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get trendWeightKg => $composableBuilder(
    column: $table.trendWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get measuredBurnKcal => $composableBuilder(
    column: $table.measuredBurnKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get previousBurnKcal => $composableBuilder(
    column: $table.previousBurnKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get burnKcal => $composableBuilder(
    column: $table.burnKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get formulaBurnKcal => $composableBuilder(
    column: $table.formulaBurnKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oldKcal => $composableBuilder(
    column: $table.oldKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oldProteinG => $composableBuilder(
    column: $table.oldProteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oldCarbG => $composableBuilder(
    column: $table.oldCarbG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get oldFatG => $composableBuilder(
    column: $table.oldFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetAdjustmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $TargetAdjustmentsTable> {
  $$TargetAdjustmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get windowStart => $composableBuilder(
    column: $table.windowStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get windowEnd => $composableBuilder(
    column: $table.windowEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weighIns => $composableBuilder(
    column: $table.weighIns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completeDays => $composableBuilder(
    column: $table.completeDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgIntakeKcal => $composableBuilder(
    column: $table.avgIntakeKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trendKgPerWeek => $composableBuilder(
    column: $table.trendKgPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get trendWeightKg => $composableBuilder(
    column: $table.trendWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get measuredBurnKcal => $composableBuilder(
    column: $table.measuredBurnKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get previousBurnKcal => $composableBuilder(
    column: $table.previousBurnKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get burnKcal => $composableBuilder(
    column: $table.burnKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get formulaBurnKcal => $composableBuilder(
    column: $table.formulaBurnKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oldKcal => $composableBuilder(
    column: $table.oldKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oldProteinG => $composableBuilder(
    column: $table.oldProteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oldCarbG => $composableBuilder(
    column: $table.oldCarbG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get oldFatG => $composableBuilder(
    column: $table.oldFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetAdjustmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TargetAdjustmentsTable> {
  $$TargetAdjustmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CheckInOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CheckInReason?, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get windowStart => $composableBuilder(
    column: $table.windowStart,
    builder: (column) => column,
  );

  GeneratedColumn<String> get windowEnd =>
      $composableBuilder(column: $table.windowEnd, builder: (column) => column);

  GeneratedColumn<int> get weighIns =>
      $composableBuilder(column: $table.weighIns, builder: (column) => column);

  GeneratedColumn<int> get completeDays => $composableBuilder(
    column: $table.completeDays,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgIntakeKcal => $composableBuilder(
    column: $table.avgIntakeKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get trendKgPerWeek => $composableBuilder(
    column: $table.trendKgPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<double> get trendWeightKg => $composableBuilder(
    column: $table.trendWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get measuredBurnKcal => $composableBuilder(
    column: $table.measuredBurnKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get previousBurnKcal => $composableBuilder(
    column: $table.previousBurnKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get burnKcal =>
      $composableBuilder(column: $table.burnKcal, builder: (column) => column);

  GeneratedColumn<double> get formulaBurnKcal => $composableBuilder(
    column: $table.formulaBurnKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get oldKcal =>
      $composableBuilder(column: $table.oldKcal, builder: (column) => column);

  GeneratedColumn<int> get oldProteinG => $composableBuilder(
    column: $table.oldProteinG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get oldCarbG =>
      $composableBuilder(column: $table.oldCarbG, builder: (column) => column);

  GeneratedColumn<int> get oldFatG =>
      $composableBuilder(column: $table.oldFatG, builder: (column) => column);

  GeneratedColumn<int> get kcalTarget => $composableBuilder(
    column: $table.kcalTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get carbG =>
      $composableBuilder(column: $table.carbG, builder: (column) => column);

  GeneratedColumn<int> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TargetAdjustmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TargetAdjustmentsTable,
          TargetAdjustment,
          $$TargetAdjustmentsTableFilterComposer,
          $$TargetAdjustmentsTableOrderingComposer,
          $$TargetAdjustmentsTableAnnotationComposer,
          $$TargetAdjustmentsTableCreateCompanionBuilder,
          $$TargetAdjustmentsTableUpdateCompanionBuilder,
          (TargetAdjustment, $$TargetAdjustmentsTableReferences),
          TargetAdjustment,
          PrefetchHooks Function({bool goalId})
        > {
  $$TargetAdjustmentsTableTableManager(
    _$AppDatabase db,
    $TargetAdjustmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TargetAdjustmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TargetAdjustmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TargetAdjustmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> goalId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<CheckInOutcome> outcome = const Value.absent(),
                Value<CheckInReason?> reason = const Value.absent(),
                Value<String> windowStart = const Value.absent(),
                Value<String> windowEnd = const Value.absent(),
                Value<int> weighIns = const Value.absent(),
                Value<int> completeDays = const Value.absent(),
                Value<double?> avgIntakeKcal = const Value.absent(),
                Value<double?> trendKgPerWeek = const Value.absent(),
                Value<double?> trendWeightKg = const Value.absent(),
                Value<double?> measuredBurnKcal = const Value.absent(),
                Value<double?> previousBurnKcal = const Value.absent(),
                Value<double?> burnKcal = const Value.absent(),
                Value<double?> formulaBurnKcal = const Value.absent(),
                Value<int> oldKcal = const Value.absent(),
                Value<int> oldProteinG = const Value.absent(),
                Value<int> oldCarbG = const Value.absent(),
                Value<int> oldFatG = const Value.absent(),
                Value<int> kcalTarget = const Value.absent(),
                Value<int> proteinG = const Value.absent(),
                Value<int> carbG = const Value.absent(),
                Value<int> fatG = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TargetAdjustmentsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                goalId: goalId,
                date: date,
                outcome: outcome,
                reason: reason,
                windowStart: windowStart,
                windowEnd: windowEnd,
                weighIns: weighIns,
                completeDays: completeDays,
                avgIntakeKcal: avgIntakeKcal,
                trendKgPerWeek: trendKgPerWeek,
                trendWeightKg: trendWeightKg,
                measuredBurnKcal: measuredBurnKcal,
                previousBurnKcal: previousBurnKcal,
                burnKcal: burnKcal,
                formulaBurnKcal: formulaBurnKcal,
                oldKcal: oldKcal,
                oldProteinG: oldProteinG,
                oldCarbG: oldCarbG,
                oldFatG: oldFatG,
                kcalTarget: kcalTarget,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String goalId,
                required String date,
                required CheckInOutcome outcome,
                Value<CheckInReason?> reason = const Value.absent(),
                required String windowStart,
                required String windowEnd,
                required int weighIns,
                required int completeDays,
                Value<double?> avgIntakeKcal = const Value.absent(),
                Value<double?> trendKgPerWeek = const Value.absent(),
                Value<double?> trendWeightKg = const Value.absent(),
                Value<double?> measuredBurnKcal = const Value.absent(),
                Value<double?> previousBurnKcal = const Value.absent(),
                Value<double?> burnKcal = const Value.absent(),
                Value<double?> formulaBurnKcal = const Value.absent(),
                required int oldKcal,
                required int oldProteinG,
                required int oldCarbG,
                required int oldFatG,
                required int kcalTarget,
                required int proteinG,
                required int carbG,
                required int fatG,
                Value<int> rowid = const Value.absent(),
              }) => TargetAdjustmentsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                goalId: goalId,
                date: date,
                outcome: outcome,
                reason: reason,
                windowStart: windowStart,
                windowEnd: windowEnd,
                weighIns: weighIns,
                completeDays: completeDays,
                avgIntakeKcal: avgIntakeKcal,
                trendKgPerWeek: trendKgPerWeek,
                trendWeightKg: trendWeightKg,
                measuredBurnKcal: measuredBurnKcal,
                previousBurnKcal: previousBurnKcal,
                burnKcal: burnKcal,
                formulaBurnKcal: formulaBurnKcal,
                oldKcal: oldKcal,
                oldProteinG: oldProteinG,
                oldCarbG: oldCarbG,
                oldFatG: oldFatG,
                kcalTarget: kcalTarget,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TargetAdjustmentsTable, TargetAdjustment>(table),
                  $$TargetAdjustmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({goalId = false}) {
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
                    if (goalId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.goalId,
                        referencedTable: $$TargetAdjustmentsTableReferences
                            ._goalIdTable(db),
                        referencedColumn: $$TargetAdjustmentsTableReferences
                            ._goalIdTable(db)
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

typedef $$TargetAdjustmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TargetAdjustmentsTable,
      TargetAdjustment,
      $$TargetAdjustmentsTableFilterComposer,
      $$TargetAdjustmentsTableOrderingComposer,
      $$TargetAdjustmentsTableAnnotationComposer,
      $$TargetAdjustmentsTableCreateCompanionBuilder,
      $$TargetAdjustmentsTableUpdateCompanionBuilder,
      (TargetAdjustment, $$TargetAdjustmentsTableReferences),
      TargetAdjustment,
      PrefetchHooks Function({bool goalId})
    >;
typedef $$AdaptivePausesTableCreateCompanionBuilder =
    AdaptivePausesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String startDate,
      Value<String?> endDate,
      required PauseReason reason,
      Value<int> rowid,
    });
typedef $$AdaptivePausesTableUpdateCompanionBuilder =
    AdaptivePausesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> startDate,
      Value<String?> endDate,
      Value<PauseReason> reason,
      Value<int> rowid,
    });

class $$AdaptivePausesTableFilterComposer
    extends Composer<_$AppDatabase, $AdaptivePausesTable> {
  $$AdaptivePausesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PauseReason, PauseReason, String> get reason =>
      $composableBuilder(
        column: $table.reason,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$AdaptivePausesTableOrderingComposer
    extends Composer<_$AppDatabase, $AdaptivePausesTable> {
  $$AdaptivePausesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AdaptivePausesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AdaptivePausesTable> {
  $$AdaptivePausesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PauseReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);
}

class $$AdaptivePausesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdaptivePausesTable,
          AdaptivePause,
          $$AdaptivePausesTableFilterComposer,
          $$AdaptivePausesTableOrderingComposer,
          $$AdaptivePausesTableAnnotationComposer,
          $$AdaptivePausesTableCreateCompanionBuilder,
          $$AdaptivePausesTableUpdateCompanionBuilder,
          (
            AdaptivePause,
            BaseReferences<_$AppDatabase, $AdaptivePausesTable, AdaptivePause>,
          ),
          AdaptivePause,
          PrefetchHooks Function()
        > {
  $$AdaptivePausesTableTableManager(
    _$AppDatabase db,
    $AdaptivePausesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AdaptivePausesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AdaptivePausesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AdaptivePausesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> startDate = const Value.absent(),
                Value<String?> endDate = const Value.absent(),
                Value<PauseReason> reason = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdaptivePausesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                startDate: startDate,
                endDate: endDate,
                reason: reason,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String startDate,
                Value<String?> endDate = const Value.absent(),
                required PauseReason reason,
                Value<int> rowid = const Value.absent(),
              }) => AdaptivePausesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                startDate: startDate,
                endDate: endDate,
                reason: reason,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdaptivePausesTable, AdaptivePause>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AdaptivePausesTable,
                    AdaptivePause
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdaptivePausesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdaptivePausesTable,
      AdaptivePause,
      $$AdaptivePausesTableFilterComposer,
      $$AdaptivePausesTableOrderingComposer,
      $$AdaptivePausesTableAnnotationComposer,
      $$AdaptivePausesTableCreateCompanionBuilder,
      $$AdaptivePausesTableUpdateCompanionBuilder,
      (
        AdaptivePause,
        BaseReferences<_$AppDatabase, $AdaptivePausesTable, AdaptivePause>,
      ),
      AdaptivePause,
      PrefetchHooks Function()
    >;
typedef $$DayMarksTableCreateCompanionBuilder = DayMarksCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  required String date,
  Value<bool> skippedBreakfast,
  Value<bool> skippedLunch,
  Value<bool> skippedDinner,
  Value<bool> partlyLogged,
  Value<int> rowid,
});
typedef $$DayMarksTableUpdateCompanionBuilder = DayMarksCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> date,
  Value<bool> skippedBreakfast,
  Value<bool> skippedLunch,
  Value<bool> skippedDinner,
  Value<bool> partlyLogged,
  Value<int> rowid,
});

class $$DayMarksTableFilterComposer
    extends Composer<_$AppDatabase, $DayMarksTable> {
  $$DayMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skippedBreakfast => $composableBuilder(
    column: $table.skippedBreakfast,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skippedLunch => $composableBuilder(
    column: $table.skippedLunch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skippedDinner => $composableBuilder(
    column: $table.skippedDinner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get partlyLogged => $composableBuilder(
    column: $table.partlyLogged,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DayMarksTableOrderingComposer
    extends Composer<_$AppDatabase, $DayMarksTable> {
  $$DayMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skippedBreakfast => $composableBuilder(
    column: $table.skippedBreakfast,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skippedLunch => $composableBuilder(
    column: $table.skippedLunch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skippedDinner => $composableBuilder(
    column: $table.skippedDinner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get partlyLogged => $composableBuilder(
    column: $table.partlyLogged,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DayMarksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayMarksTable> {
  $$DayMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get skippedBreakfast => $composableBuilder(
    column: $table.skippedBreakfast,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get skippedLunch => $composableBuilder(
    column: $table.skippedLunch,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get skippedDinner => $composableBuilder(
    column: $table.skippedDinner,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get partlyLogged => $composableBuilder(
    column: $table.partlyLogged,
    builder: (column) => column,
  );
}

class $$DayMarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayMarksTable,
          DayMark,
          $$DayMarksTableFilterComposer,
          $$DayMarksTableOrderingComposer,
          $$DayMarksTableAnnotationComposer,
          $$DayMarksTableCreateCompanionBuilder,
          $$DayMarksTableUpdateCompanionBuilder,
          (DayMark, BaseReferences<_$AppDatabase, $DayMarksTable, DayMark>),
          DayMark,
          PrefetchHooks Function()
        > {
  $$DayMarksTableTableManager(_$AppDatabase db, $DayMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<bool> skippedBreakfast = const Value.absent(),
                Value<bool> skippedLunch = const Value.absent(),
                Value<bool> skippedDinner = const Value.absent(),
                Value<bool> partlyLogged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayMarksCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                date: date,
                skippedBreakfast: skippedBreakfast,
                skippedLunch: skippedLunch,
                skippedDinner: skippedDinner,
                partlyLogged: partlyLogged,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String date,
                Value<bool> skippedBreakfast = const Value.absent(),
                Value<bool> skippedLunch = const Value.absent(),
                Value<bool> skippedDinner = const Value.absent(),
                Value<bool> partlyLogged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayMarksCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                date: date,
                skippedBreakfast: skippedBreakfast,
                skippedLunch: skippedLunch,
                skippedDinner: skippedDinner,
                partlyLogged: partlyLogged,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayMarksTable, DayMark>(table),
                  BaseReferences<_$AppDatabase, $DayMarksTable, DayMark>(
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

typedef $$DayMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayMarksTable,
      DayMark,
      $$DayMarksTableFilterComposer,
      $$DayMarksTableOrderingComposer,
      $$DayMarksTableAnnotationComposer,
      $$DayMarksTableCreateCompanionBuilder,
      $$DayMarksTableUpdateCompanionBuilder,
      (DayMark, BaseReferences<_$AppDatabase, $DayMarksTable, DayMark>),
      DayMark,
      PrefetchHooks Function()
    >;
typedef $$FoodsTableCreateCompanionBuilder = FoodsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  Value<String?> brand,
  required FoodSource source,
  required FoodKind kind,
  Value<FoodGroup?> foodGroup,
  required double kcal100g,
  required double protein100g,
  required double carb100g,
  required double fat100g,
  Value<double?> sugar100g,
  Value<double?> fibre100g,
  Value<double?> sodiumMg100g,
  Value<double> ediblePortionPct,
  Value<double?> cookedYieldFactor,
  Value<double?> densityGPerMl,
  Value<bool> macrosEstimated,
  Value<String?> searchNames,
  Value<int> rowid,
});
typedef $$FoodsTableUpdateCompanionBuilder = FoodsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<String?> brand,
  Value<FoodSource> source,
  Value<FoodKind> kind,
  Value<FoodGroup?> foodGroup,
  Value<double> kcal100g,
  Value<double> protein100g,
  Value<double> carb100g,
  Value<double> fat100g,
  Value<double?> sugar100g,
  Value<double?> fibre100g,
  Value<double?> sodiumMg100g,
  Value<double> ediblePortionPct,
  Value<double?> cookedYieldFactor,
  Value<double?> densityGPerMl,
  Value<bool> macrosEstimated,
  Value<String?> searchNames,
  Value<int> rowid,
});

final class $$FoodsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodsTable, Food> {
  $$FoodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FoodServingsTable, List<FoodServing>>
  _foodServingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodServings,
    aliasName: 'foods__id__food_servings__food_id',
  );

  $$FoodServingsTableProcessedTableManager get foodServingsRefs {
    final manager = $$FoodServingsTableTableManager(
      $_db,
      $_db.foodServings,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodServingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipeItemsTable, List<RecipeItem>>
  _recipeItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recipeItems,
    aliasName: 'foods__id__recipe_items__food_id',
  );

  $$RecipeItemsTableProcessedTableManager get recipeItemsRefs {
    final manager = $$RecipeItemsTableTableManager(
      $_db,
      $_db.recipeItems,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipeItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItem>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'foods__id__saved_meal_items__food_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealEntriesTable, List<MealEntry>>
  _mealEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealEntries,
    aliasName: 'foods__id__meal_entries__food_id',
  );

  $$MealEntriesTableProcessedTableManager get mealEntriesRefs {
    final manager = $$MealEntriesTableTableManager(
      $_db,
      $_db.mealEntries,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodPriceMapsTable, List<FoodPriceMap>>
  _foodPriceMapsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodPriceMaps,
    aliasName: 'foods__id__food_price_maps__food_id',
  );

  $$FoodPriceMapsTableProcessedTableManager get foodPriceMapsRefs {
    final manager = $$FoodPriceMapsTableTableManager(
      $_db,
      $_db.foodPriceMaps,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodPriceMapsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PriceOverridesTable, List<PriceOverride>>
  _priceOverridesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.priceOverrides,
    aliasName: 'foods__id__price_overrides__food_id',
  );

  $$PriceOverridesTableProcessedTableManager get priceOverridesRefs {
    final manager = $$PriceOverridesTableTableManager(
      $_db,
      $_db.priceOverrides,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_priceOverridesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReceiptLinesTable, List<ReceiptLine>>
  _receiptLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.receiptLines,
    aliasName: 'foods__id__receipt_lines__food_id',
  );

  $$ReceiptLinesTableProcessedTableManager get receiptLinesRefs {
    final manager = $$ReceiptLinesTableTableManager(
      $_db,
      $_db.receiptLines,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealPlanItemsTable, List<MealPlanItem>>
  _mealPlanItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlanItems,
    aliasName: 'foods__id__meal_plan_items__food_id',
  );

  $$MealPlanItemsTableProcessedTableManager get mealPlanItemsRefs {
    final manager = $$MealPlanItemsTableTableManager(
      $_db,
      $_db.mealPlanItems,
    ).filter((f) => f.foodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlanItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoodsTableFilterComposer extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FoodSource, FoodSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FoodKind, FoodKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<FoodGroup?, FoodGroup, String> get foodGroup =>
      $composableBuilder(
        column: $table.foodGroup,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get kcal100g => $composableBuilder(
    column: $table.kcal100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carb100g => $composableBuilder(
    column: $table.carb100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fat100g => $composableBuilder(
    column: $table.fat100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sugar100g => $composableBuilder(
    column: $table.sugar100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fibre100g => $composableBuilder(
    column: $table.fibre100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg100g => $composableBuilder(
    column: $table.sodiumMg100g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ediblePortionPct => $composableBuilder(
    column: $table.ediblePortionPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cookedYieldFactor => $composableBuilder(
    column: $table.cookedYieldFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get macrosEstimated => $composableBuilder(
    column: $table.macrosEstimated,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get searchNames => $composableBuilder(
    column: $table.searchNames,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> foodServingsRefs(
    Expression<bool> Function($$FoodServingsTableFilterComposer f) f,
  ) {
    final $$FoodServingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodServings,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodServingsTableFilterComposer(
            $db: $db,
            $table: $db.foodServings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipeItemsRefs(
    Expression<bool> Function($$RecipeItemsTableFilterComposer f) f,
  ) {
    final $$RecipeItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeItemsTableFilterComposer(
            $db: $db,
            $table: $db.recipeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealEntriesRefs(
    Expression<bool> Function($$MealEntriesTableFilterComposer f) f,
  ) {
    final $$MealEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableFilterComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> foodPriceMapsRefs(
    Expression<bool> Function($$FoodPriceMapsTableFilterComposer f) f,
  ) {
    final $$FoodPriceMapsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodPriceMaps,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodPriceMapsTableFilterComposer(
            $db: $db,
            $table: $db.foodPriceMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> priceOverridesRefs(
    Expression<bool> Function($$PriceOverridesTableFilterComposer f) f,
  ) {
    final $$PriceOverridesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceOverrides,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceOverridesTableFilterComposer(
            $db: $db,
            $table: $db.priceOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> receiptLinesRefs(
    Expression<bool> Function($$ReceiptLinesTableFilterComposer f) f,
  ) {
    final $$ReceiptLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptLines,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptLinesTableFilterComposer(
            $db: $db,
            $table: $db.receiptLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealPlanItemsRefs(
    Expression<bool> Function($$MealPlanItemsTableFilterComposer f) f,
  ) {
    final $$MealPlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brand => $composableBuilder(
    column: $table.brand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foodGroup => $composableBuilder(
    column: $table.foodGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal100g => $composableBuilder(
    column: $table.kcal100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carb100g => $composableBuilder(
    column: $table.carb100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fat100g => $composableBuilder(
    column: $table.fat100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sugar100g => $composableBuilder(
    column: $table.sugar100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fibre100g => $composableBuilder(
    column: $table.fibre100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg100g => $composableBuilder(
    column: $table.sodiumMg100g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ediblePortionPct => $composableBuilder(
    column: $table.ediblePortionPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cookedYieldFactor => $composableBuilder(
    column: $table.cookedYieldFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get macrosEstimated => $composableBuilder(
    column: $table.macrosEstimated,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get searchNames => $composableBuilder(
    column: $table.searchNames,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodsTable> {
  $$FoodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<FoodGroup?, String> get foodGroup =>
      $composableBuilder(column: $table.foodGroup, builder: (column) => column);

  GeneratedColumn<double> get kcal100g =>
      $composableBuilder(column: $table.kcal100g, builder: (column) => column);

  GeneratedColumn<double> get protein100g => $composableBuilder(
    column: $table.protein100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get carb100g =>
      $composableBuilder(column: $table.carb100g, builder: (column) => column);

  GeneratedColumn<double> get fat100g =>
      $composableBuilder(column: $table.fat100g, builder: (column) => column);

  GeneratedColumn<double> get sugar100g =>
      $composableBuilder(column: $table.sugar100g, builder: (column) => column);

  GeneratedColumn<double> get fibre100g =>
      $composableBuilder(column: $table.fibre100g, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg100g => $composableBuilder(
    column: $table.sodiumMg100g,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ediblePortionPct => $composableBuilder(
    column: $table.ediblePortionPct,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cookedYieldFactor => $composableBuilder(
    column: $table.cookedYieldFactor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get densityGPerMl => $composableBuilder(
    column: $table.densityGPerMl,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get macrosEstimated => $composableBuilder(
    column: $table.macrosEstimated,
    builder: (column) => column,
  );

  GeneratedColumn<String> get searchNames => $composableBuilder(
    column: $table.searchNames,
    builder: (column) => column,
  );

  Expression<T> foodServingsRefs<T extends Object>(
    Expression<T> Function($$FoodServingsTableAnnotationComposer a) f,
  ) {
    final $$FoodServingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodServings,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodServingsTableAnnotationComposer(
            $db: $db,
            $table: $db.foodServings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recipeItemsRefs<T extends Object>(
    Expression<T> Function($$RecipeItemsTableAnnotationComposer a) f,
  ) {
    final $$RecipeItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealEntriesRefs<T extends Object>(
    Expression<T> Function($$MealEntriesTableAnnotationComposer a) f,
  ) {
    final $$MealEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> foodPriceMapsRefs<T extends Object>(
    Expression<T> Function($$FoodPriceMapsTableAnnotationComposer a) f,
  ) {
    final $$FoodPriceMapsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodPriceMaps,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodPriceMapsTableAnnotationComposer(
            $db: $db,
            $table: $db.foodPriceMaps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> priceOverridesRefs<T extends Object>(
    Expression<T> Function($$PriceOverridesTableAnnotationComposer a) f,
  ) {
    final $$PriceOverridesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.priceOverrides,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PriceOverridesTableAnnotationComposer(
            $db: $db,
            $table: $db.priceOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> receiptLinesRefs<T extends Object>(
    Expression<T> Function($$ReceiptLinesTableAnnotationComposer a) f,
  ) {
    final $$ReceiptLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptLines,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.receiptLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealPlanItemsRefs<T extends Object>(
    Expression<T> Function($$MealPlanItemsTableAnnotationComposer a) f,
  ) {
    final $$MealPlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.foodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FoodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodsTable,
          Food,
          $$FoodsTableFilterComposer,
          $$FoodsTableOrderingComposer,
          $$FoodsTableAnnotationComposer,
          $$FoodsTableCreateCompanionBuilder,
          $$FoodsTableUpdateCompanionBuilder,
          (Food, $$FoodsTableReferences),
          Food,
          PrefetchHooks Function({
            bool foodServingsRefs,
            bool recipeItemsRefs,
            bool savedMealItemsRefs,
            bool mealEntriesRefs,
            bool foodPriceMapsRefs,
            bool priceOverridesRefs,
            bool receiptLinesRefs,
            bool mealPlanItemsRefs,
          })
        > {
  $$FoodsTableTableManager(_$AppDatabase db, $FoodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> brand = const Value.absent(),
                Value<FoodSource> source = const Value.absent(),
                Value<FoodKind> kind = const Value.absent(),
                Value<FoodGroup?> foodGroup = const Value.absent(),
                Value<double> kcal100g = const Value.absent(),
                Value<double> protein100g = const Value.absent(),
                Value<double> carb100g = const Value.absent(),
                Value<double> fat100g = const Value.absent(),
                Value<double?> sugar100g = const Value.absent(),
                Value<double?> fibre100g = const Value.absent(),
                Value<double?> sodiumMg100g = const Value.absent(),
                Value<double> ediblePortionPct = const Value.absent(),
                Value<double?> cookedYieldFactor = const Value.absent(),
                Value<double?> densityGPerMl = const Value.absent(),
                Value<bool> macrosEstimated = const Value.absent(),
                Value<String?> searchNames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                brand: brand,
                source: source,
                kind: kind,
                foodGroup: foodGroup,
                kcal100g: kcal100g,
                protein100g: protein100g,
                carb100g: carb100g,
                fat100g: fat100g,
                sugar100g: sugar100g,
                fibre100g: fibre100g,
                sodiumMg100g: sodiumMg100g,
                ediblePortionPct: ediblePortionPct,
                cookedYieldFactor: cookedYieldFactor,
                densityGPerMl: densityGPerMl,
                macrosEstimated: macrosEstimated,
                searchNames: searchNames,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> brand = const Value.absent(),
                required FoodSource source,
                required FoodKind kind,
                Value<FoodGroup?> foodGroup = const Value.absent(),
                required double kcal100g,
                required double protein100g,
                required double carb100g,
                required double fat100g,
                Value<double?> sugar100g = const Value.absent(),
                Value<double?> fibre100g = const Value.absent(),
                Value<double?> sodiumMg100g = const Value.absent(),
                Value<double> ediblePortionPct = const Value.absent(),
                Value<double?> cookedYieldFactor = const Value.absent(),
                Value<double?> densityGPerMl = const Value.absent(),
                Value<bool> macrosEstimated = const Value.absent(),
                Value<String?> searchNames = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                brand: brand,
                source: source,
                kind: kind,
                foodGroup: foodGroup,
                kcal100g: kcal100g,
                protein100g: protein100g,
                carb100g: carb100g,
                fat100g: fat100g,
                sugar100g: sugar100g,
                fibre100g: fibre100g,
                sodiumMg100g: sodiumMg100g,
                ediblePortionPct: ediblePortionPct,
                cookedYieldFactor: cookedYieldFactor,
                densityGPerMl: densityGPerMl,
                macrosEstimated: macrosEstimated,
                searchNames: searchNames,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodsTable, Food>(table),
                  $$FoodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                foodServingsRefs = false,
                recipeItemsRefs = false,
                savedMealItemsRefs = false,
                mealEntriesRefs = false,
                foodPriceMapsRefs = false,
                priceOverridesRefs = false,
                receiptLinesRefs = false,
                mealPlanItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (foodServingsRefs) db.foodServings,
                    if (recipeItemsRefs) db.recipeItems,
                    if (savedMealItemsRefs) db.savedMealItems,
                    if (mealEntriesRefs) db.mealEntries,
                    if (foodPriceMapsRefs) db.foodPriceMaps,
                    if (priceOverridesRefs) db.priceOverrides,
                    if (receiptLinesRefs) db.receiptLines,
                    if (mealPlanItemsRefs) db.mealPlanItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (foodServingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          FoodServing,
                          $FoodServingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._foodServingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).foodServingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (recipeItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          RecipeItem,
                          $RecipeItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._recipeItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (savedMealItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          SavedMealItem,
                          $SavedMealItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._savedMealItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMealItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (mealEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          MealEntry,
                          $MealEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._mealEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).mealEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (foodPriceMapsRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          FoodPriceMap,
                          $FoodPriceMapsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._foodPriceMapsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).foodPriceMapsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (priceOverridesRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          PriceOverride,
                          $PriceOverridesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._priceOverridesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).priceOverridesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (receiptLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          ReceiptLine,
                          $ReceiptLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._receiptLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).receiptLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                      if (mealPlanItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Food,
                          $FoodsTable,
                          MealPlanItem,
                          $MealPlanItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoodsTableReferences
                              ._mealPlanItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoodsTableReferences(
                                db,
                                table,
                                p0,
                              ).mealPlanItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'food_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodsTable,
      Food,
      $$FoodsTableFilterComposer,
      $$FoodsTableOrderingComposer,
      $$FoodsTableAnnotationComposer,
      $$FoodsTableCreateCompanionBuilder,
      $$FoodsTableUpdateCompanionBuilder,
      (Food, $$FoodsTableReferences),
      Food,
      PrefetchHooks Function({
        bool foodServingsRefs,
        bool recipeItemsRefs,
        bool savedMealItemsRefs,
        bool mealEntriesRefs,
        bool foodPriceMapsRefs,
        bool priceOverridesRefs,
        bool receiptLinesRefs,
        bool mealPlanItemsRefs,
      })
    >;
typedef $$FoodServingsTableCreateCompanionBuilder =
    FoodServingsCompanion Function({
      Value<int> id,
      required String foodId,
      required String name,
      required double grams,
    });
typedef $$FoodServingsTableUpdateCompanionBuilder =
    FoodServingsCompanion Function({
      Value<int> id,
      Value<String> foodId,
      Value<String> name,
      Value<double> grams,
    });

final class $$FoodServingsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodServingsTable, FoodServing> {
  $$FoodServingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('food_servings__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<String>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodServingsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodServingsTable> {
  $$FoodServingsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodServingsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodServingsTable> {
  $$FoodServingsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodServingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodServingsTable> {
  $$FoodServingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodServingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodServingsTable,
          FoodServing,
          $$FoodServingsTableFilterComposer,
          $$FoodServingsTableOrderingComposer,
          $$FoodServingsTableAnnotationComposer,
          $$FoodServingsTableCreateCompanionBuilder,
          $$FoodServingsTableUpdateCompanionBuilder,
          (FoodServing, $$FoodServingsTableReferences),
          FoodServing,
          PrefetchHooks Function({bool foodId})
        > {
  $$FoodServingsTableTableManager(_$AppDatabase db, $FoodServingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodServingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodServingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodServingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> foodId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> grams = const Value.absent(),
              }) => FoodServingsCompanion(
                id: id,
                foodId: foodId,
                name: name,
                grams: grams,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String foodId,
                required String name,
                required double grams,
              }) => FoodServingsCompanion.insert(
                id: id,
                foodId: foodId,
                name: name,
                grams: grams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodServingsTable, FoodServing>(table),
                  $$FoodServingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodId = false}) {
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
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$FoodServingsTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$FoodServingsTableReferences
                            ._foodIdTable(db)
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

typedef $$FoodServingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodServingsTable,
      FoodServing,
      $$FoodServingsTableFilterComposer,
      $$FoodServingsTableOrderingComposer,
      $$FoodServingsTableAnnotationComposer,
      $$FoodServingsTableCreateCompanionBuilder,
      $$FoodServingsTableUpdateCompanionBuilder,
      (FoodServing, $$FoodServingsTableReferences),
      FoodServing,
      PrefetchHooks Function({bool foodId})
    >;
typedef $$RecipesTableCreateCompanionBuilder = RecipesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  required double cookedWeightG,
  required int servings,
  Value<int> rowid,
});
typedef $$RecipesTableUpdateCompanionBuilder = RecipesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<double> cookedWeightG,
  Value<int> servings,
  Value<int> rowid,
});

final class $$RecipesTableReferences
    extends BaseReferences<_$AppDatabase, $RecipesTable, Recipe> {
  $$RecipesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecipeItemsTable, List<RecipeItem>>
  _recipeItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recipeItems,
    aliasName: 'recipes__id__recipe_items__recipe_id',
  );

  $$RecipeItemsTableProcessedTableManager get recipeItemsRefs {
    final manager = $$RecipeItemsTableTableManager(
      $_db,
      $_db.recipeItems,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipeItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItem>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'recipes__id__saved_meal_items__recipe_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealEntriesTable, List<MealEntry>>
  _mealEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealEntries,
    aliasName: 'recipes__id__meal_entries__recipe_id',
  );

  $$MealEntriesTableProcessedTableManager get mealEntriesRefs {
    final manager = $$MealEntriesTableTableManager(
      $_db,
      $_db.mealEntries,
    ).filter((f) => f.recipeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cookedWeightG => $composableBuilder(
    column: $table.cookedWeightG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recipeItemsRefs(
    Expression<bool> Function($$RecipeItemsTableFilterComposer f) f,
  ) {
    final $$RecipeItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeItems,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeItemsTableFilterComposer(
            $db: $db,
            $table: $db.recipeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealEntriesRefs(
    Expression<bool> Function($$MealEntriesTableFilterComposer f) f,
  ) {
    final $$MealEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableFilterComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cookedWeightG => $composableBuilder(
    column: $table.cookedWeightG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get cookedWeightG => $composableBuilder(
    column: $table.cookedWeightG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get servings =>
      $composableBuilder(column: $table.servings, builder: (column) => column);

  Expression<T> recipeItemsRefs<T extends Object>(
    Expression<T> Function($$RecipeItemsTableAnnotationComposer a) f,
  ) {
    final $$RecipeItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipeItems,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipeItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.recipeItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealEntriesRefs<T extends Object>(
    Expression<T> Function($$MealEntriesTableAnnotationComposer a) f,
  ) {
    final $$MealEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.recipeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          Recipe,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (Recipe, $$RecipesTableReferences),
          Recipe,
          PrefetchHooks Function({
            bool recipeItemsRefs,
            bool savedMealItemsRefs,
            bool mealEntriesRefs,
          })
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> cookedWeightG = const Value.absent(),
                Value<int> servings = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                cookedWeightG: cookedWeightG,
                servings: servings,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                required double cookedWeightG,
                required int servings,
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                cookedWeightG: cookedWeightG,
                servings: servings,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTable, Recipe>(table),
                  $$RecipesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recipeItemsRefs = false,
                savedMealItemsRefs = false,
                mealEntriesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recipeItemsRefs) db.recipeItems,
                    if (savedMealItemsRefs) db.savedMealItems,
                    if (mealEntriesRefs) db.mealEntries,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recipeItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Recipe,
                          $RecipesTable,
                          RecipeItem,
                          $RecipeItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableReferences
                              ._recipeItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableReferences(
                                db,
                                table,
                                p0,
                              ).recipeItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                      if (savedMealItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Recipe,
                          $RecipesTable,
                          SavedMealItem,
                          $SavedMealItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableReferences
                              ._savedMealItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableReferences(
                                db,
                                table,
                                p0,
                              ).savedMealItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                      if (mealEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Recipe,
                          $RecipesTable,
                          MealEntry,
                          $MealEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecipesTableReferences
                              ._mealEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecipesTableReferences(
                                db,
                                table,
                                p0,
                              ).mealEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'recipe_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      Recipe,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (Recipe, $$RecipesTableReferences),
      Recipe,
      PrefetchHooks Function({
        bool recipeItemsRefs,
        bool savedMealItemsRefs,
        bool mealEntriesRefs,
      })
    >;
typedef $$RecipeItemsTableCreateCompanionBuilder =
    RecipeItemsCompanion Function({
      Value<int> id,
      required String recipeId,
      required String foodId,
      required double grams,
    });
typedef $$RecipeItemsTableUpdateCompanionBuilder =
    RecipeItemsCompanion Function({
      Value<int> id,
      Value<String> recipeId,
      Value<String> foodId,
      Value<double> grams,
    });

final class $$RecipeItemsTableReferences
    extends BaseReferences<_$AppDatabase, $RecipeItemsTable, RecipeItem> {
  $$RecipeItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RecipesTable _recipeIdTable(_$AppDatabase db) =>
      db.recipes.createAlias('recipe_items__recipe_id__recipes__id');

  $$RecipesTableProcessedTableManager get recipeId {
    final $_column = $_itemColumn<String>('recipe_id')!;

    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('recipe_items__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<String>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipeItemsTableFilterComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableFilterComposer({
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

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  $$RecipesTableFilterComposer get recipeId {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableOrderingComposer({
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

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecipesTableOrderingComposer get recipeId {
    final $$RecipesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableOrderingComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipeItemsTable> {
  $$RecipeItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  $$RecipesTableAnnotationComposer get recipeId {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipeItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipeItemsTable,
          RecipeItem,
          $$RecipeItemsTableFilterComposer,
          $$RecipeItemsTableOrderingComposer,
          $$RecipeItemsTableAnnotationComposer,
          $$RecipeItemsTableCreateCompanionBuilder,
          $$RecipeItemsTableUpdateCompanionBuilder,
          (RecipeItem, $$RecipeItemsTableReferences),
          RecipeItem,
          PrefetchHooks Function({bool recipeId, bool foodId})
        > {
  $$RecipeItemsTableTableManager(_$AppDatabase db, $RecipeItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipeItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipeItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipeItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> recipeId = const Value.absent(),
                Value<String> foodId = const Value.absent(),
                Value<double> grams = const Value.absent(),
              }) => RecipeItemsCompanion(
                id: id,
                recipeId: recipeId,
                foodId: foodId,
                grams: grams,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String recipeId,
                required String foodId,
                required double grams,
              }) => RecipeItemsCompanion.insert(
                id: id,
                recipeId: recipeId,
                foodId: foodId,
                grams: grams,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipeItemsTable, RecipeItem>(table),
                  $$RecipeItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recipeId = false, foodId = false}) {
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
                    if (recipeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.recipeId,
                        referencedTable: $$RecipeItemsTableReferences
                            ._recipeIdTable(db),
                        referencedColumn: $$RecipeItemsTableReferences
                            ._recipeIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$RecipeItemsTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$RecipeItemsTableReferences
                            ._foodIdTable(db)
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

typedef $$RecipeItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipeItemsTable,
      RecipeItem,
      $$RecipeItemsTableFilterComposer,
      $$RecipeItemsTableOrderingComposer,
      $$RecipeItemsTableAnnotationComposer,
      $$RecipeItemsTableCreateCompanionBuilder,
      $$RecipeItemsTableUpdateCompanionBuilder,
      (RecipeItem, $$RecipeItemsTableReferences),
      RecipeItem,
      PrefetchHooks Function({bool recipeId, bool foodId})
    >;
typedef $$SavedMealsTableCreateCompanionBuilder = SavedMealsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  Value<int> rowid,
});
typedef $$SavedMealsTableUpdateCompanionBuilder = SavedMealsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<int> rowid,
});

final class $$SavedMealsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMealsTable, SavedMeal> {
  $$SavedMealsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItem>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'saved_meals__id__saved_meal_items__saved_meal_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.savedMealId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavedMealsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.savedMealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedMealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.savedMealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealsTable,
          SavedMeal,
          $$SavedMealsTableFilterComposer,
          $$SavedMealsTableOrderingComposer,
          $$SavedMealsTableAnnotationComposer,
          $$SavedMealsTableCreateCompanionBuilder,
          $$SavedMealsTableUpdateCompanionBuilder,
          (SavedMeal, $$SavedMealsTableReferences),
          SavedMeal,
          PrefetchHooks Function({bool savedMealItemsRefs})
        > {
  $$SavedMealsTableTableManager(_$AppDatabase db, $SavedMealsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMealsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => SavedMealsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealsTable, SavedMeal>(table),
                  $$SavedMealsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({savedMealItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (savedMealItemsRefs) db.savedMealItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (savedMealItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      SavedMeal,
                      $SavedMealsTable,
                      SavedMealItem,
                      $SavedMealItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SavedMealsTableReferences
                          ._savedMealItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SavedMealsTableReferences(
                            db,
                            table,
                            p0,
                          ).savedMealItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'saved_meal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SavedMealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealsTable,
      SavedMeal,
      $$SavedMealsTableFilterComposer,
      $$SavedMealsTableOrderingComposer,
      $$SavedMealsTableAnnotationComposer,
      $$SavedMealsTableCreateCompanionBuilder,
      $$SavedMealsTableUpdateCompanionBuilder,
      (SavedMeal, $$SavedMealsTableReferences),
      SavedMeal,
      PrefetchHooks Function({bool savedMealItemsRefs})
    >;
typedef $$SavedMealItemsTableCreateCompanionBuilder =
    SavedMealItemsCompanion Function({
      Value<int> id,
      required String savedMealId,
      Value<String?> foodId,
      Value<String?> recipeId,
      required double grams,
      Value<bool> isCooked,
    });
typedef $$SavedMealItemsTableUpdateCompanionBuilder =
    SavedMealItemsCompanion Function({
      Value<int> id,
      Value<String> savedMealId,
      Value<String?> foodId,
      Value<String?> recipeId,
      Value<double> grams,
      Value<bool> isCooked,
    });

final class $$SavedMealItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMealItemsTable, SavedMealItem> {
  $$SavedMealItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavedMealsTable _savedMealIdTable(_$AppDatabase db) => db.savedMeals
      .createAlias('saved_meal_items__saved_meal_id__saved_meals__id');

  $$SavedMealsTableProcessedTableManager get savedMealId {
    final $_column = $_itemColumn<String>('saved_meal_id')!;

    final manager = $$SavedMealsTableTableManager(
      $_db,
      $_db.savedMeals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_savedMealIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('saved_meal_items__food_id__foods__id');

  $$FoodsTableProcessedTableManager? get foodId {
    final $_column = $_itemColumn<String>('food_id');
    if ($_column == null) return null;
    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecipesTable _recipeIdTable(_$AppDatabase db) =>
      db.recipes.createAlias('saved_meal_items__recipe_id__recipes__id');

  $$RecipesTableProcessedTableManager? get recipeId {
    final $_column = $_itemColumn<String>('recipe_id');
    if ($_column == null) return null;
    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedMealItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableFilterComposer({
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

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCooked => $composableBuilder(
    column: $table.isCooked,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedMealsTableFilterComposer get savedMealId {
    final $$SavedMealsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableFilterComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableFilterComposer get recipeId {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableOrderingComposer({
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

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCooked => $composableBuilder(
    column: $table.isCooked,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedMealsTableOrderingComposer get savedMealId {
    final $$SavedMealsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableOrderingComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableOrderingComposer get recipeId {
    final $$RecipesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableOrderingComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<bool> get isCooked =>
      $composableBuilder(column: $table.isCooked, builder: (column) => column);

  $$SavedMealsTableAnnotationComposer get savedMealId {
    final $$SavedMealsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableAnnotationComposer get recipeId {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealItemsTable,
          SavedMealItem,
          $$SavedMealItemsTableFilterComposer,
          $$SavedMealItemsTableOrderingComposer,
          $$SavedMealItemsTableAnnotationComposer,
          $$SavedMealItemsTableCreateCompanionBuilder,
          $$SavedMealItemsTableUpdateCompanionBuilder,
          (SavedMealItem, $$SavedMealItemsTableReferences),
          SavedMealItem,
          PrefetchHooks Function({bool savedMealId, bool foodId, bool recipeId})
        > {
  $$SavedMealItemsTableTableManager(
    _$AppDatabase db,
    $SavedMealItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> savedMealId = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<bool> isCooked = const Value.absent(),
              }) => SavedMealItemsCompanion(
                id: id,
                savedMealId: savedMealId,
                foodId: foodId,
                recipeId: recipeId,
                grams: grams,
                isCooked: isCooked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String savedMealId,
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                required double grams,
                Value<bool> isCooked = const Value.absent(),
              }) => SavedMealItemsCompanion.insert(
                id: id,
                savedMealId: savedMealId,
                foodId: foodId,
                recipeId: recipeId,
                grams: grams,
                isCooked: isCooked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealItemsTable, SavedMealItem>(table),
                  $$SavedMealItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({savedMealId = false, foodId = false, recipeId = false}) {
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
                        if (savedMealId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.savedMealId,
                            referencedTable: $$SavedMealItemsTableReferences
                                ._savedMealIdTable(db),
                            referencedColumn: $$SavedMealItemsTableReferences
                                ._savedMealIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (foodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.foodId,
                            referencedTable: $$SavedMealItemsTableReferences
                                ._foodIdTable(db),
                            referencedColumn: $$SavedMealItemsTableReferences
                                ._foodIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recipeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recipeId,
                            referencedTable: $$SavedMealItemsTableReferences
                                ._recipeIdTable(db),
                            referencedColumn: $$SavedMealItemsTableReferences
                                ._recipeIdTable(db)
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

typedef $$SavedMealItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealItemsTable,
      SavedMealItem,
      $$SavedMealItemsTableFilterComposer,
      $$SavedMealItemsTableOrderingComposer,
      $$SavedMealItemsTableAnnotationComposer,
      $$SavedMealItemsTableCreateCompanionBuilder,
      $$SavedMealItemsTableUpdateCompanionBuilder,
      (SavedMealItem, $$SavedMealItemsTableReferences),
      SavedMealItem,
      PrefetchHooks Function({bool savedMealId, bool foodId, bool recipeId})
    >;
typedef $$MealPaymentsTableCreateCompanionBuilder =
    MealPaymentsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String date,
      required MealSlot slot,
      required double priceRm,
      Value<int> rowid,
    });
typedef $$MealPaymentsTableUpdateCompanionBuilder =
    MealPaymentsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> date,
      Value<MealSlot> slot,
      Value<double> priceRm,
      Value<int> rowid,
    });

final class $$MealPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $MealPaymentsTable, MealPayment> {
  $$MealPaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealEntriesTable, List<MealEntry>>
  _mealEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealEntries,
    aliasName: 'meal_payments__id__meal_entries__meal_payment_id',
  );

  $$MealEntriesTableProcessedTableManager get mealEntriesRefs {
    final manager = $$MealEntriesTableTableManager(
      $_db,
      $_db.mealEntries,
    ).filter((f) => f.mealPaymentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MealPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $MealPaymentsTable> {
  $$MealPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealSlot, MealSlot, String> get slot =>
      $composableBuilder(
        column: $table.slot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get priceRm => $composableBuilder(
    column: $table.priceRm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mealEntriesRefs(
    Expression<bool> Function($$MealEntriesTableFilterComposer f) f,
  ) {
    final $$MealEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.mealPaymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableFilterComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPaymentsTable> {
  $$MealPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceRm => $composableBuilder(
    column: $table.priceRm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPaymentsTable> {
  $$MealPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealSlot, String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<double> get priceRm =>
      $composableBuilder(column: $table.priceRm, builder: (column) => column);

  Expression<T> mealEntriesRefs<T extends Object>(
    Expression<T> Function($$MealEntriesTableAnnotationComposer a) f,
  ) {
    final $$MealEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealEntries,
      getReferencedColumn: (t) => t.mealPaymentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.mealEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPaymentsTable,
          MealPayment,
          $$MealPaymentsTableFilterComposer,
          $$MealPaymentsTableOrderingComposer,
          $$MealPaymentsTableAnnotationComposer,
          $$MealPaymentsTableCreateCompanionBuilder,
          $$MealPaymentsTableUpdateCompanionBuilder,
          (MealPayment, $$MealPaymentsTableReferences),
          MealPayment,
          PrefetchHooks Function({bool mealEntriesRefs})
        > {
  $$MealPaymentsTableTableManager(_$AppDatabase db, $MealPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<MealSlot> slot = const Value.absent(),
                Value<double> priceRm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealPaymentsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                slot: slot,
                priceRm: priceRm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String date,
                required MealSlot slot,
                required double priceRm,
                Value<int> rowid = const Value.absent(),
              }) => MealPaymentsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                slot: slot,
                priceRm: priceRm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPaymentsTable, MealPayment>(table),
                  $$MealPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mealEntriesRefs) db.mealEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mealEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      MealPayment,
                      $MealPaymentsTable,
                      MealEntry,
                      $MealEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MealPaymentsTableReferences
                          ._mealEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MealPaymentsTableReferences(
                            db,
                            table,
                            p0,
                          ).mealEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'meal_payment_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MealPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPaymentsTable,
      MealPayment,
      $$MealPaymentsTableFilterComposer,
      $$MealPaymentsTableOrderingComposer,
      $$MealPaymentsTableAnnotationComposer,
      $$MealPaymentsTableCreateCompanionBuilder,
      $$MealPaymentsTableUpdateCompanionBuilder,
      (MealPayment, $$MealPaymentsTableReferences),
      MealPayment,
      PrefetchHooks Function({bool mealEntriesRefs})
    >;
typedef $$MealEntriesTableCreateCompanionBuilder =
    MealEntriesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String date,
      required MealSlot slot,
      Value<String?> foodId,
      Value<String?> recipeId,
      required String name,
      required double grams,
      Value<bool> isCooked,
      required double kcal,
      required double proteinG,
      required double carbG,
      required double fatG,
      Value<double?> costRm,
      Value<PriceLevel?> priceLevel,
      Value<String?> priceDate,
      Value<CostMethod> costMethod,
      Value<String?> mealPaymentId,
      Value<InputMethod> inputMethod,
      Value<String?> photo,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$MealEntriesTableUpdateCompanionBuilder =
    MealEntriesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> date,
      Value<MealSlot> slot,
      Value<String?> foodId,
      Value<String?> recipeId,
      Value<String> name,
      Value<double> grams,
      Value<bool> isCooked,
      Value<double> kcal,
      Value<double> proteinG,
      Value<double> carbG,
      Value<double> fatG,
      Value<double?> costRm,
      Value<PriceLevel?> priceLevel,
      Value<String?> priceDate,
      Value<CostMethod> costMethod,
      Value<String?> mealPaymentId,
      Value<InputMethod> inputMethod,
      Value<String?> photo,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$MealEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $MealEntriesTable, MealEntry> {
  $$MealEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('meal_entries__food_id__foods__id');

  $$FoodsTableProcessedTableManager? get foodId {
    final $_column = $_itemColumn<String>('food_id');
    if ($_column == null) return null;
    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecipesTable _recipeIdTable(_$AppDatabase db) =>
      db.recipes.createAlias('meal_entries__recipe_id__recipes__id');

  $$RecipesTableProcessedTableManager? get recipeId {
    final $_column = $_itemColumn<String>('recipe_id');
    if ($_column == null) return null;
    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recipeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MealPaymentsTable _mealPaymentIdTable(_$AppDatabase db) => db
      .mealPayments
      .createAlias('meal_entries__meal_payment_id__meal_payments__id');

  $$MealPaymentsTableProcessedTableManager? get mealPaymentId {
    final $_column = $_itemColumn<String>('meal_payment_id');
    if ($_column == null) return null;
    final manager = $$MealPaymentsTableTableManager(
      $_db,
      $_db.mealPayments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealPaymentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealSlot, MealSlot, String> get slot =>
      $composableBuilder(
        column: $table.slot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCooked => $composableBuilder(
    column: $table.isCooked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get costRm => $composableBuilder(
    column: $table.costRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PriceLevel?, PriceLevel, String>
  get priceLevel => $composableBuilder(
    column: $table.priceLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get priceDate => $composableBuilder(
    column: $table.priceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CostMethod, CostMethod, String>
  get costMethod => $composableBuilder(
    column: $table.costMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<InputMethod, InputMethod, String>
  get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableFilterComposer get recipeId {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealPaymentsTableFilterComposer get mealPaymentId {
    final $$MealPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealPaymentId,
      referencedTable: $db.mealPayments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.mealPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCooked => $composableBuilder(
    column: $table.isCooked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbG => $composableBuilder(
    column: $table.carbG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get costRm => $composableBuilder(
    column: $table.costRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceLevel => $composableBuilder(
    column: $table.priceLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceDate => $composableBuilder(
    column: $table.priceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get costMethod => $composableBuilder(
    column: $table.costMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get inputMethod => $composableBuilder(
    column: $table.inputMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photo => $composableBuilder(
    column: $table.photo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableOrderingComposer get recipeId {
    final $$RecipesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableOrderingComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealPaymentsTableOrderingComposer get mealPaymentId {
    final $$MealPaymentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealPaymentId,
      referencedTable: $db.mealPayments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPaymentsTableOrderingComposer(
            $db: $db,
            $table: $db.mealPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealEntriesTable> {
  $$MealEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealSlot, String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<bool> get isCooked =>
      $composableBuilder(column: $table.isCooked, builder: (column) => column);

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbG =>
      $composableBuilder(column: $table.carbG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get costRm =>
      $composableBuilder(column: $table.costRm, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PriceLevel?, String> get priceLevel =>
      $composableBuilder(
        column: $table.priceLevel,
        builder: (column) => column,
      );

  GeneratedColumn<String> get priceDate =>
      $composableBuilder(column: $table.priceDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CostMethod, String> get costMethod =>
      $composableBuilder(
        column: $table.costMethod,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<InputMethod, String> get inputMethod =>
      $composableBuilder(
        column: $table.inputMethod,
        builder: (column) => column,
      );

  GeneratedColumn<String> get photo =>
      $composableBuilder(column: $table.photo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecipesTableAnnotationComposer get recipeId {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recipeId,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MealPaymentsTableAnnotationComposer get mealPaymentId {
    final $$MealPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealPaymentId,
      referencedTable: $db.mealPayments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealEntriesTable,
          MealEntry,
          $$MealEntriesTableFilterComposer,
          $$MealEntriesTableOrderingComposer,
          $$MealEntriesTableAnnotationComposer,
          $$MealEntriesTableCreateCompanionBuilder,
          $$MealEntriesTableUpdateCompanionBuilder,
          (MealEntry, $$MealEntriesTableReferences),
          MealEntry,
          PrefetchHooks Function({
            bool foodId,
            bool recipeId,
            bool mealPaymentId,
          })
        > {
  $$MealEntriesTableTableManager(_$AppDatabase db, $MealEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<MealSlot> slot = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<bool> isCooked = const Value.absent(),
                Value<double> kcal = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double?> costRm = const Value.absent(),
                Value<PriceLevel?> priceLevel = const Value.absent(),
                Value<String?> priceDate = const Value.absent(),
                Value<CostMethod> costMethod = const Value.absent(),
                Value<String?> mealPaymentId = const Value.absent(),
                Value<InputMethod> inputMethod = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealEntriesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                slot: slot,
                foodId: foodId,
                recipeId: recipeId,
                name: name,
                grams: grams,
                isCooked: isCooked,
                kcal: kcal,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                costRm: costRm,
                priceLevel: priceLevel,
                priceDate: priceDate,
                costMethod: costMethod,
                mealPaymentId: mealPaymentId,
                inputMethod: inputMethod,
                photo: photo,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String date,
                required MealSlot slot,
                Value<String?> foodId = const Value.absent(),
                Value<String?> recipeId = const Value.absent(),
                required String name,
                required double grams,
                Value<bool> isCooked = const Value.absent(),
                required double kcal,
                required double proteinG,
                required double carbG,
                required double fatG,
                Value<double?> costRm = const Value.absent(),
                Value<PriceLevel?> priceLevel = const Value.absent(),
                Value<String?> priceDate = const Value.absent(),
                Value<CostMethod> costMethod = const Value.absent(),
                Value<String?> mealPaymentId = const Value.absent(),
                Value<InputMethod> inputMethod = const Value.absent(),
                Value<String?> photo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealEntriesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                slot: slot,
                foodId: foodId,
                recipeId: recipeId,
                name: name,
                grams: grams,
                isCooked: isCooked,
                kcal: kcal,
                proteinG: proteinG,
                carbG: carbG,
                fatG: fatG,
                costRm: costRm,
                priceLevel: priceLevel,
                priceDate: priceDate,
                costMethod: costMethod,
                mealPaymentId: mealPaymentId,
                inputMethod: inputMethod,
                photo: photo,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealEntriesTable, MealEntry>(table),
                  $$MealEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({foodId = false, recipeId = false, mealPaymentId = false}) {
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
                        if (foodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.foodId,
                            referencedTable: $$MealEntriesTableReferences
                                ._foodIdTable(db),
                            referencedColumn: $$MealEntriesTableReferences
                                ._foodIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (recipeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recipeId,
                            referencedTable: $$MealEntriesTableReferences
                                ._recipeIdTable(db),
                            referencedColumn: $$MealEntriesTableReferences
                                ._recipeIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (mealPaymentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.mealPaymentId,
                            referencedTable: $$MealEntriesTableReferences
                                ._mealPaymentIdTable(db),
                            referencedColumn: $$MealEntriesTableReferences
                                ._mealPaymentIdTable(db)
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

typedef $$MealEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealEntriesTable,
      MealEntry,
      $$MealEntriesTableFilterComposer,
      $$MealEntriesTableOrderingComposer,
      $$MealEntriesTableAnnotationComposer,
      $$MealEntriesTableCreateCompanionBuilder,
      $$MealEntriesTableUpdateCompanionBuilder,
      (MealEntry, $$MealEntriesTableReferences),
      MealEntry,
      PrefetchHooks Function({bool foodId, bool recipeId, bool mealPaymentId})
    >;
typedef $$PcItemsTableCreateCompanionBuilder = PcItemsCompanion Function({
  Value<int> itemCode,
  required String item,
  required String unit,
  required String itemGroup,
  required String itemCategory,
});
typedef $$PcItemsTableUpdateCompanionBuilder = PcItemsCompanion Function({
  Value<int> itemCode,
  Value<String> item,
  Value<String> unit,
  Value<String> itemGroup,
  Value<String> itemCategory,
});

class $$PcItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PcItemsTable> {
  $$PcItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemGroup => $composableBuilder(
    column: $table.itemGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemCategory => $composableBuilder(
    column: $table.itemCategory,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PcItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PcItemsTable> {
  $$PcItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get item => $composableBuilder(
    column: $table.item,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemGroup => $composableBuilder(
    column: $table.itemGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemCategory => $composableBuilder(
    column: $table.itemCategory,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PcItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PcItemsTable> {
  $$PcItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get itemCode =>
      $composableBuilder(column: $table.itemCode, builder: (column) => column);

  GeneratedColumn<String> get item =>
      $composableBuilder(column: $table.item, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get itemGroup =>
      $composableBuilder(column: $table.itemGroup, builder: (column) => column);

  GeneratedColumn<String> get itemCategory => $composableBuilder(
    column: $table.itemCategory,
    builder: (column) => column,
  );
}

class $$PcItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PcItemsTable,
          PcItem,
          $$PcItemsTableFilterComposer,
          $$PcItemsTableOrderingComposer,
          $$PcItemsTableAnnotationComposer,
          $$PcItemsTableCreateCompanionBuilder,
          $$PcItemsTableUpdateCompanionBuilder,
          (PcItem, BaseReferences<_$AppDatabase, $PcItemsTable, PcItem>),
          PcItem,
          PrefetchHooks Function()
        > {
  $$PcItemsTableTableManager(_$AppDatabase db, $PcItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PcItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PcItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PcItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> itemCode = const Value.absent(),
                Value<String> item = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<String> itemGroup = const Value.absent(),
                Value<String> itemCategory = const Value.absent(),
              }) => PcItemsCompanion(
                itemCode: itemCode,
                item: item,
                unit: unit,
                itemGroup: itemGroup,
                itemCategory: itemCategory,
              ),
          createCompanionCallback:
              ({
                Value<int> itemCode = const Value.absent(),
                required String item,
                required String unit,
                required String itemGroup,
                required String itemCategory,
              }) => PcItemsCompanion.insert(
                itemCode: itemCode,
                item: item,
                unit: unit,
                itemGroup: itemGroup,
                itemCategory: itemCategory,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PcItemsTable, PcItem>(table),
                  BaseReferences<_$AppDatabase, $PcItemsTable, PcItem>(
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

typedef $$PcItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PcItemsTable,
      PcItem,
      $$PcItemsTableFilterComposer,
      $$PcItemsTableOrderingComposer,
      $$PcItemsTableAnnotationComposer,
      $$PcItemsTableCreateCompanionBuilder,
      $$PcItemsTableUpdateCompanionBuilder,
      (PcItem, BaseReferences<_$AppDatabase, $PcItemsTable, PcItem>),
      PcItem,
      PrefetchHooks Function()
    >;
typedef $$PcPremisesTableCreateCompanionBuilder = PcPremisesCompanion Function({
  Value<int> premiseCode,
  required String premise,
  Value<String?> premiseType,
  required String district,
  required String state,
});
typedef $$PcPremisesTableUpdateCompanionBuilder = PcPremisesCompanion Function({
  Value<int> premiseCode,
  Value<String> premise,
  Value<String?> premiseType,
  Value<String> district,
  Value<String> state,
});

class $$PcPremisesTableFilterComposer
    extends Composer<_$AppDatabase, $PcPremisesTable> {
  $$PcPremisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get premiseCode => $composableBuilder(
    column: $table.premiseCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get premise => $composableBuilder(
    column: $table.premise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get premiseType => $composableBuilder(
    column: $table.premiseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PcPremisesTableOrderingComposer
    extends Composer<_$AppDatabase, $PcPremisesTable> {
  $$PcPremisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get premiseCode => $composableBuilder(
    column: $table.premiseCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get premise => $composableBuilder(
    column: $table.premise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get premiseType => $composableBuilder(
    column: $table.premiseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PcPremisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PcPremisesTable> {
  $$PcPremisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get premiseCode => $composableBuilder(
    column: $table.premiseCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get premise =>
      $composableBuilder(column: $table.premise, builder: (column) => column);

  GeneratedColumn<String> get premiseType => $composableBuilder(
    column: $table.premiseType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);
}

class $$PcPremisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PcPremisesTable,
          PcPremise,
          $$PcPremisesTableFilterComposer,
          $$PcPremisesTableOrderingComposer,
          $$PcPremisesTableAnnotationComposer,
          $$PcPremisesTableCreateCompanionBuilder,
          $$PcPremisesTableUpdateCompanionBuilder,
          (
            PcPremise,
            BaseReferences<_$AppDatabase, $PcPremisesTable, PcPremise>,
          ),
          PcPremise,
          PrefetchHooks Function()
        > {
  $$PcPremisesTableTableManager(_$AppDatabase db, $PcPremisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PcPremisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PcPremisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PcPremisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> premiseCode = const Value.absent(),
                Value<String> premise = const Value.absent(),
                Value<String?> premiseType = const Value.absent(),
                Value<String> district = const Value.absent(),
                Value<String> state = const Value.absent(),
              }) => PcPremisesCompanion(
                premiseCode: premiseCode,
                premise: premise,
                premiseType: premiseType,
                district: district,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> premiseCode = const Value.absent(),
                required String premise,
                Value<String?> premiseType = const Value.absent(),
                required String district,
                required String state,
              }) => PcPremisesCompanion.insert(
                premiseCode: premiseCode,
                premise: premise,
                premiseType: premiseType,
                district: district,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PcPremisesTable, PcPremise>(table),
                  BaseReferences<_$AppDatabase, $PcPremisesTable, PcPremise>(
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

typedef $$PcPremisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PcPremisesTable,
      PcPremise,
      $$PcPremisesTableFilterComposer,
      $$PcPremisesTableOrderingComposer,
      $$PcPremisesTableAnnotationComposer,
      $$PcPremisesTableCreateCompanionBuilder,
      $$PcPremisesTableUpdateCompanionBuilder,
      (PcPremise, BaseReferences<_$AppDatabase, $PcPremisesTable, PcPremise>),
      PcPremise,
      PrefetchHooks Function()
    >;
typedef $$FoodPriceMapsTableCreateCompanionBuilder =
    FoodPriceMapsCompanion Function({
      required String foodId,
      required int itemCode,
      required double gramsPerUnit,
      Value<double> mappingConfidence,
      Value<int> rowid,
    });
typedef $$FoodPriceMapsTableUpdateCompanionBuilder =
    FoodPriceMapsCompanion Function({
      Value<String> foodId,
      Value<int> itemCode,
      Value<double> gramsPerUnit,
      Value<double> mappingConfidence,
      Value<int> rowid,
    });

final class $$FoodPriceMapsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodPriceMapsTable, FoodPriceMap> {
  $$FoodPriceMapsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('food_price_maps__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<String>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodPriceMapsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodPriceMapsTable> {
  $$FoodPriceMapsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get gramsPerUnit => $composableBuilder(
    column: $table.gramsPerUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mappingConfidence => $composableBuilder(
    column: $table.mappingConfidence,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodPriceMapsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodPriceMapsTable> {
  $$FoodPriceMapsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get gramsPerUnit => $composableBuilder(
    column: $table.gramsPerUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mappingConfidence => $composableBuilder(
    column: $table.mappingConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodPriceMapsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodPriceMapsTable> {
  $$FoodPriceMapsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get itemCode =>
      $composableBuilder(column: $table.itemCode, builder: (column) => column);

  GeneratedColumn<double> get gramsPerUnit => $composableBuilder(
    column: $table.gramsPerUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mappingConfidence => $composableBuilder(
    column: $table.mappingConfidence,
    builder: (column) => column,
  );

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodPriceMapsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodPriceMapsTable,
          FoodPriceMap,
          $$FoodPriceMapsTableFilterComposer,
          $$FoodPriceMapsTableOrderingComposer,
          $$FoodPriceMapsTableAnnotationComposer,
          $$FoodPriceMapsTableCreateCompanionBuilder,
          $$FoodPriceMapsTableUpdateCompanionBuilder,
          (FoodPriceMap, $$FoodPriceMapsTableReferences),
          FoodPriceMap,
          PrefetchHooks Function({bool foodId})
        > {
  $$FoodPriceMapsTableTableManager(_$AppDatabase db, $FoodPriceMapsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodPriceMapsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodPriceMapsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodPriceMapsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> foodId = const Value.absent(),
                Value<int> itemCode = const Value.absent(),
                Value<double> gramsPerUnit = const Value.absent(),
                Value<double> mappingConfidence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodPriceMapsCompanion(
                foodId: foodId,
                itemCode: itemCode,
                gramsPerUnit: gramsPerUnit,
                mappingConfidence: mappingConfidence,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String foodId,
                required int itemCode,
                required double gramsPerUnit,
                Value<double> mappingConfidence = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoodPriceMapsCompanion.insert(
                foodId: foodId,
                itemCode: itemCode,
                gramsPerUnit: gramsPerUnit,
                mappingConfidence: mappingConfidence,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodPriceMapsTable, FoodPriceMap>(table),
                  $$FoodPriceMapsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodId = false}) {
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
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$FoodPriceMapsTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$FoodPriceMapsTableReferences
                            ._foodIdTable(db)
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

typedef $$FoodPriceMapsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodPriceMapsTable,
      FoodPriceMap,
      $$FoodPriceMapsTableFilterComposer,
      $$FoodPriceMapsTableOrderingComposer,
      $$FoodPriceMapsTableAnnotationComposer,
      $$FoodPriceMapsTableCreateCompanionBuilder,
      $$FoodPriceMapsTableUpdateCompanionBuilder,
      (FoodPriceMap, $$FoodPriceMapsTableReferences),
      FoodPriceMap,
      PrefetchHooks Function({bool foodId})
    >;
typedef $$PriceSnapshotsTableCreateCompanionBuilder =
    PriceSnapshotsCompanion Function({
      required int itemCode,
      required SnapshotLevel level,
      required String areaKey,
      required double medianRm,
      required double minRm,
      required double maxRm,
      required int nObs,
      required String asOfDate,
      Value<int> rowid,
    });
typedef $$PriceSnapshotsTableUpdateCompanionBuilder =
    PriceSnapshotsCompanion Function({
      Value<int> itemCode,
      Value<SnapshotLevel> level,
      Value<String> areaKey,
      Value<double> medianRm,
      Value<double> minRm,
      Value<double> maxRm,
      Value<int> nObs,
      Value<String> asOfDate,
      Value<int> rowid,
    });

class $$PriceSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $PriceSnapshotsTable> {
  $$PriceSnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SnapshotLevel, SnapshotLevel, String>
  get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get areaKey => $composableBuilder(
    column: $table.areaKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get medianRm => $composableBuilder(
    column: $table.medianRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get minRm => $composableBuilder(
    column: $table.minRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxRm => $composableBuilder(
    column: $table.maxRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nObs => $composableBuilder(
    column: $table.nObs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get asOfDate => $composableBuilder(
    column: $table.asOfDate,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PriceSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceSnapshotsTable> {
  $$PriceSnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get areaKey => $composableBuilder(
    column: $table.areaKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get medianRm => $composableBuilder(
    column: $table.medianRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get minRm => $composableBuilder(
    column: $table.minRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxRm => $composableBuilder(
    column: $table.maxRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nObs => $composableBuilder(
    column: $table.nObs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get asOfDate => $composableBuilder(
    column: $table.asOfDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PriceSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceSnapshotsTable> {
  $$PriceSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get itemCode =>
      $composableBuilder(column: $table.itemCode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SnapshotLevel, String> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get areaKey =>
      $composableBuilder(column: $table.areaKey, builder: (column) => column);

  GeneratedColumn<double> get medianRm =>
      $composableBuilder(column: $table.medianRm, builder: (column) => column);

  GeneratedColumn<double> get minRm =>
      $composableBuilder(column: $table.minRm, builder: (column) => column);

  GeneratedColumn<double> get maxRm =>
      $composableBuilder(column: $table.maxRm, builder: (column) => column);

  GeneratedColumn<int> get nObs =>
      $composableBuilder(column: $table.nObs, builder: (column) => column);

  GeneratedColumn<String> get asOfDate =>
      $composableBuilder(column: $table.asOfDate, builder: (column) => column);
}

class $$PriceSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceSnapshotsTable,
          PriceSnapshot,
          $$PriceSnapshotsTableFilterComposer,
          $$PriceSnapshotsTableOrderingComposer,
          $$PriceSnapshotsTableAnnotationComposer,
          $$PriceSnapshotsTableCreateCompanionBuilder,
          $$PriceSnapshotsTableUpdateCompanionBuilder,
          (
            PriceSnapshot,
            BaseReferences<_$AppDatabase, $PriceSnapshotsTable, PriceSnapshot>,
          ),
          PriceSnapshot,
          PrefetchHooks Function()
        > {
  $$PriceSnapshotsTableTableManager(
    _$AppDatabase db,
    $PriceSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> itemCode = const Value.absent(),
                Value<SnapshotLevel> level = const Value.absent(),
                Value<String> areaKey = const Value.absent(),
                Value<double> medianRm = const Value.absent(),
                Value<double> minRm = const Value.absent(),
                Value<double> maxRm = const Value.absent(),
                Value<int> nObs = const Value.absent(),
                Value<String> asOfDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceSnapshotsCompanion(
                itemCode: itemCode,
                level: level,
                areaKey: areaKey,
                medianRm: medianRm,
                minRm: minRm,
                maxRm: maxRm,
                nObs: nObs,
                asOfDate: asOfDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int itemCode,
                required SnapshotLevel level,
                required String areaKey,
                required double medianRm,
                required double minRm,
                required double maxRm,
                required int nObs,
                required String asOfDate,
                Value<int> rowid = const Value.absent(),
              }) => PriceSnapshotsCompanion.insert(
                itemCode: itemCode,
                level: level,
                areaKey: areaKey,
                medianRm: medianRm,
                minRm: minRm,
                maxRm: maxRm,
                nObs: nObs,
                asOfDate: asOfDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceSnapshotsTable, PriceSnapshot>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PriceSnapshotsTable,
                    PriceSnapshot
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PriceSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceSnapshotsTable,
      PriceSnapshot,
      $$PriceSnapshotsTableFilterComposer,
      $$PriceSnapshotsTableOrderingComposer,
      $$PriceSnapshotsTableAnnotationComposer,
      $$PriceSnapshotsTableCreateCompanionBuilder,
      $$PriceSnapshotsTableUpdateCompanionBuilder,
      (
        PriceSnapshot,
        BaseReferences<_$AppDatabase, $PriceSnapshotsTable, PriceSnapshot>,
      ),
      PriceSnapshot,
      PrefetchHooks Function()
    >;
typedef $$PriceOverridesTableCreateCompanionBuilder =
    PriceOverridesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      required String foodId,
      required double priceRm,
      required double unitGrams,
      Value<int> rowid,
    });
typedef $$PriceOverridesTableUpdateCompanionBuilder =
    PriceOverridesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> foodId,
      Value<double> priceRm,
      Value<double> unitGrams,
      Value<int> rowid,
    });

final class $$PriceOverridesTableReferences
    extends BaseReferences<_$AppDatabase, $PriceOverridesTable, PriceOverride> {
  $$PriceOverridesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('price_overrides__food_id__foods__id');

  $$FoodsTableProcessedTableManager get foodId {
    final $_column = $_itemColumn<String>('food_id')!;

    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PriceOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceOverridesTable> {
  $$PriceOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get priceRm => $composableBuilder(
    column: $table.priceRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitGrams => $composableBuilder(
    column: $table.unitGrams,
    builder: (column) => ColumnFilters(column),
  );

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceOverridesTable> {
  $$PriceOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get priceRm => $composableBuilder(
    column: $table.priceRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitGrams => $composableBuilder(
    column: $table.unitGrams,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceOverridesTable> {
  $$PriceOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<double> get priceRm =>
      $composableBuilder(column: $table.priceRm, builder: (column) => column);

  GeneratedColumn<double> get unitGrams =>
      $composableBuilder(column: $table.unitGrams, builder: (column) => column);

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PriceOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceOverridesTable,
          PriceOverride,
          $$PriceOverridesTableFilterComposer,
          $$PriceOverridesTableOrderingComposer,
          $$PriceOverridesTableAnnotationComposer,
          $$PriceOverridesTableCreateCompanionBuilder,
          $$PriceOverridesTableUpdateCompanionBuilder,
          (PriceOverride, $$PriceOverridesTableReferences),
          PriceOverride,
          PrefetchHooks Function({bool foodId})
        > {
  $$PriceOverridesTableTableManager(
    _$AppDatabase db,
    $PriceOverridesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceOverridesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceOverridesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceOverridesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> foodId = const Value.absent(),
                Value<double> priceRm = const Value.absent(),
                Value<double> unitGrams = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PriceOverridesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                foodId: foodId,
                priceRm: priceRm,
                unitGrams: unitGrams,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required String foodId,
                required double priceRm,
                required double unitGrams,
                Value<int> rowid = const Value.absent(),
              }) => PriceOverridesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                foodId: foodId,
                priceRm: priceRm,
                unitGrams: unitGrams,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceOverridesTable, PriceOverride>(table),
                  $$PriceOverridesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({foodId = false}) {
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
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$PriceOverridesTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$PriceOverridesTableReferences
                            ._foodIdTable(db)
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

typedef $$PriceOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceOverridesTable,
      PriceOverride,
      $$PriceOverridesTableFilterComposer,
      $$PriceOverridesTableOrderingComposer,
      $$PriceOverridesTableAnnotationComposer,
      $$PriceOverridesTableCreateCompanionBuilder,
      $$PriceOverridesTableUpdateCompanionBuilder,
      (PriceOverride, $$PriceOverridesTableReferences),
      PriceOverride,
      PrefetchHooks Function({bool foodId})
    >;
typedef $$ReceiptsTableCreateCompanionBuilder = ReceiptsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String storeName,
  required String date,
  required double totalRm,
  Value<String?> imagePath,
  Value<ReceiptStatus> status,
  Value<int> rowid,
});
typedef $$ReceiptsTableUpdateCompanionBuilder = ReceiptsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> storeName,
  Value<String> date,
  Value<double> totalRm,
  Value<String?> imagePath,
  Value<ReceiptStatus> status,
  Value<int> rowid,
});

final class $$ReceiptsTableReferences
    extends BaseReferences<_$AppDatabase, $ReceiptsTable, Receipt> {
  $$ReceiptsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ReceiptLinesTable, List<ReceiptLine>>
  _receiptLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.receiptLines,
    aliasName: 'receipts__id__receipt_lines__receipt_id',
  );

  $$ReceiptLinesTableProcessedTableManager get receiptLinesRefs {
    final manager = $$ReceiptLinesTableTableManager(
      $_db,
      $_db.receiptLines,
    ).filter((f) => f.receiptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_receiptLinesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ReceiptsTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalRm => $composableBuilder(
    column: $table.totalRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ReceiptStatus, ReceiptStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> receiptLinesRefs(
    Expression<bool> Function($$ReceiptLinesTableFilterComposer f) f,
  ) {
    final $$ReceiptLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptLines,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptLinesTableFilterComposer(
            $db: $db,
            $table: $db.receiptLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReceiptsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storeName => $composableBuilder(
    column: $table.storeName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalRm => $composableBuilder(
    column: $table.totalRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReceiptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptsTable> {
  $$ReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get storeName =>
      $composableBuilder(column: $table.storeName, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get totalRm =>
      $composableBuilder(column: $table.totalRm, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReceiptStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  Expression<T> receiptLinesRefs<T extends Object>(
    Expression<T> Function($$ReceiptLinesTableAnnotationComposer a) f,
  ) {
    final $$ReceiptLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.receiptLines,
      getReferencedColumn: (t) => t.receiptId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.receiptLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ReceiptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptsTable,
          Receipt,
          $$ReceiptsTableFilterComposer,
          $$ReceiptsTableOrderingComposer,
          $$ReceiptsTableAnnotationComposer,
          $$ReceiptsTableCreateCompanionBuilder,
          $$ReceiptsTableUpdateCompanionBuilder,
          (Receipt, $$ReceiptsTableReferences),
          Receipt,
          PrefetchHooks Function({bool receiptLinesRefs})
        > {
  $$ReceiptsTableTableManager(_$AppDatabase db, $ReceiptsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> storeName = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double> totalRm = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<ReceiptStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                storeName: storeName,
                date: date,
                totalRm: totalRm,
                imagePath: imagePath,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String storeName,
                required String date,
                required double totalRm,
                Value<String?> imagePath = const Value.absent(),
                Value<ReceiptStatus> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                storeName: storeName,
                date: date,
                totalRm: totalRm,
                imagePath: imagePath,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptsTable, Receipt>(table),
                  $$ReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptLinesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (receiptLinesRefs) db.receiptLines],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (receiptLinesRefs)
                    await $_getPrefetchedDataByColumns<
                      Receipt,
                      $ReceiptsTable,
                      ReceiptLine,
                      $ReceiptLinesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ReceiptsTableReferences
                          ._receiptLinesRefsTable(db),
                      managerFromTypedResult: (p0) => $$ReceiptsTableReferences(
                        db,
                        table,
                        p0,
                      ).receiptLinesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'receipt_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptsTable,
      Receipt,
      $$ReceiptsTableFilterComposer,
      $$ReceiptsTableOrderingComposer,
      $$ReceiptsTableAnnotationComposer,
      $$ReceiptsTableCreateCompanionBuilder,
      $$ReceiptsTableUpdateCompanionBuilder,
      (Receipt, $$ReceiptsTableReferences),
      Receipt,
      PrefetchHooks Function({bool receiptLinesRefs})
    >;
typedef $$ReceiptLinesTableCreateCompanionBuilder =
    ReceiptLinesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String receiptId,
      required String rawText,
      Value<String?> foodId,
      Value<int?> itemCode,
      Value<double> quantity,
      Value<double?> packGrams,
      required double lineTotalRm,
      Value<double?> pricePerG,
      Value<bool> confirmed,
      Value<int> rowid,
    });
typedef $$ReceiptLinesTableUpdateCompanionBuilder =
    ReceiptLinesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> receiptId,
      Value<String> rawText,
      Value<String?> foodId,
      Value<int?> itemCode,
      Value<double> quantity,
      Value<double?> packGrams,
      Value<double> lineTotalRm,
      Value<double?> pricePerG,
      Value<bool> confirmed,
      Value<int> rowid,
    });

final class $$ReceiptLinesTableReferences
    extends BaseReferences<_$AppDatabase, $ReceiptLinesTable, ReceiptLine> {
  $$ReceiptLinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ReceiptsTable _receiptIdTable(_$AppDatabase db) =>
      db.receipts.createAlias('receipt_lines__receipt_id__receipts__id');

  $$ReceiptsTableProcessedTableManager get receiptId {
    final $_column = $_itemColumn<String>('receipt_id')!;

    final manager = $$ReceiptsTableTableManager(
      $_db,
      $_db.receipts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receiptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('receipt_lines__food_id__foods__id');

  $$FoodsTableProcessedTableManager? get foodId {
    final $_column = $_itemColumn<String>('food_id');
    if ($_column == null) return null;
    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReceiptLinesTableFilterComposer
    extends Composer<_$AppDatabase, $ReceiptLinesTable> {
  $$ReceiptLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get packGrams => $composableBuilder(
    column: $table.packGrams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lineTotalRm => $composableBuilder(
    column: $table.lineTotalRm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pricePerG => $composableBuilder(
    column: $table.pricePerG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get confirmed => $composableBuilder(
    column: $table.confirmed,
    builder: (column) => ColumnFilters(column),
  );

  $$ReceiptsTableFilterComposer get receiptId {
    final $$ReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ReceiptLinesTable> {
  $$ReceiptLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rawText => $composableBuilder(
    column: $table.rawText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get itemCode => $composableBuilder(
    column: $table.itemCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get packGrams => $composableBuilder(
    column: $table.packGrams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lineTotalRm => $composableBuilder(
    column: $table.lineTotalRm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pricePerG => $composableBuilder(
    column: $table.pricePerG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get confirmed => $composableBuilder(
    column: $table.confirmed,
    builder: (column) => ColumnOrderings(column),
  );

  $$ReceiptsTableOrderingComposer get receiptId {
    final $$ReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReceiptLinesTable> {
  $$ReceiptLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rawText =>
      $composableBuilder(column: $table.rawText, builder: (column) => column);

  GeneratedColumn<int> get itemCode =>
      $composableBuilder(column: $table.itemCode, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get packGrams =>
      $composableBuilder(column: $table.packGrams, builder: (column) => column);

  GeneratedColumn<double> get lineTotalRm => $composableBuilder(
    column: $table.lineTotalRm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get pricePerG =>
      $composableBuilder(column: $table.pricePerG, builder: (column) => column);

  GeneratedColumn<bool> get confirmed =>
      $composableBuilder(column: $table.confirmed, builder: (column) => column);

  $$ReceiptsTableAnnotationComposer get receiptId {
    final $$ReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receiptId,
      referencedTable: $db.receipts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.receipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReceiptLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReceiptLinesTable,
          ReceiptLine,
          $$ReceiptLinesTableFilterComposer,
          $$ReceiptLinesTableOrderingComposer,
          $$ReceiptLinesTableAnnotationComposer,
          $$ReceiptLinesTableCreateCompanionBuilder,
          $$ReceiptLinesTableUpdateCompanionBuilder,
          (ReceiptLine, $$ReceiptLinesTableReferences),
          ReceiptLine,
          PrefetchHooks Function({bool receiptId, bool foodId})
        > {
  $$ReceiptLinesTableTableManager(_$AppDatabase db, $ReceiptLinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReceiptLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReceiptLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReceiptLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> receiptId = const Value.absent(),
                Value<String> rawText = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                Value<int?> itemCode = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double?> packGrams = const Value.absent(),
                Value<double> lineTotalRm = const Value.absent(),
                Value<double?> pricePerG = const Value.absent(),
                Value<bool> confirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptLinesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                receiptId: receiptId,
                rawText: rawText,
                foodId: foodId,
                itemCode: itemCode,
                quantity: quantity,
                packGrams: packGrams,
                lineTotalRm: lineTotalRm,
                pricePerG: pricePerG,
                confirmed: confirmed,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String receiptId,
                required String rawText,
                Value<String?> foodId = const Value.absent(),
                Value<int?> itemCode = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<double?> packGrams = const Value.absent(),
                required double lineTotalRm,
                Value<double?> pricePerG = const Value.absent(),
                Value<bool> confirmed = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReceiptLinesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                receiptId: receiptId,
                rawText: rawText,
                foodId: foodId,
                itemCode: itemCode,
                quantity: quantity,
                packGrams: packGrams,
                lineTotalRm: lineTotalRm,
                pricePerG: pricePerG,
                confirmed: confirmed,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReceiptLinesTable, ReceiptLine>(table),
                  $$ReceiptLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({receiptId = false, foodId = false}) {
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
                    if (receiptId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receiptId,
                        referencedTable: $$ReceiptLinesTableReferences
                            ._receiptIdTable(db),
                        referencedColumn: $$ReceiptLinesTableReferences
                            ._receiptIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$ReceiptLinesTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$ReceiptLinesTableReferences
                            ._foodIdTable(db)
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

typedef $$ReceiptLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReceiptLinesTable,
      ReceiptLine,
      $$ReceiptLinesTableFilterComposer,
      $$ReceiptLinesTableOrderingComposer,
      $$ReceiptLinesTableAnnotationComposer,
      $$ReceiptLinesTableCreateCompanionBuilder,
      $$ReceiptLinesTableUpdateCompanionBuilder,
      (ReceiptLine, $$ReceiptLinesTableReferences),
      ReceiptLine,
      PrefetchHooks Function({bool receiptId, bool foodId})
    >;
typedef $$ExercisesTableCreateCompanionBuilder = ExercisesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  required Muscle primaryMuscle,
  Value<List<Muscle>> secondaryMuscles,
  required Equipment equipment,
  Value<bool> isCustom,
  Value<int> rowid,
});
typedef $$ExercisesTableUpdateCompanionBuilder = ExercisesCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<Muscle> primaryMuscle,
  Value<List<Muscle>> secondaryMuscles,
  Value<Equipment> equipment,
  Value<bool> isCustom,
  Value<int> rowid,
});

final class $$ExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $ExercisesTable, Exercise> {
  $$ExercisesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SplitExercisesTable, List<SplitExercise>>
  _splitExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitExercises,
    aliasName: 'exercises__id__split_exercises__exercise_id',
  );

  $$SplitExercisesTableProcessedTableManager get splitExercisesRefs {
    final manager = $$SplitExercisesTableTableManager(
      $_db,
      $_db.splitExercises,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitExercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SetLogsTable, List<SetLog>> _setLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.setLogs,
    aliasName: 'exercises__id__set_logs__exercise_id',
  );

  $$SetLogsTableProcessedTableManager get setLogsRefs {
    final manager = $$SetLogsTableTableManager(
      $_db,
      $_db.setLogs,
    ).filter((f) => f.exerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_setLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Muscle, Muscle, String> get primaryMuscle =>
      $composableBuilder(
        column: $table.primaryMuscle,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<List<Muscle>, List<Muscle>, String>
  get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<Equipment, Equipment, String> get equipment =>
      $composableBuilder(
        column: $table.equipment,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> splitExercisesRefs(
    Expression<bool> Function($$SplitExercisesTableFilterComposer f) f,
  ) {
    final $$SplitExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExercisesTableFilterComposer(
            $db: $db,
            $table: $db.splitExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> setLogsRefs(
    Expression<bool> Function($$SetLogsTableFilterComposer f) f,
  ) {
    final $$SetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableFilterComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMuscle => $composableBuilder(
    column: $table.primaryMuscle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryMuscles => $composableBuilder(
    column: $table.secondaryMuscles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExercisesTable> {
  $$ExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Muscle, String> get primaryMuscle =>
      $composableBuilder(
        column: $table.primaryMuscle,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<List<Muscle>, String> get secondaryMuscles =>
      $composableBuilder(
        column: $table.secondaryMuscles,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<Equipment, String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  Expression<T> splitExercisesRefs<T extends Object>(
    Expression<T> Function($$SplitExercisesTableAnnotationComposer a) f,
  ) {
    final $$SplitExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExercises,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.splitExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> setLogsRefs<T extends Object>(
    Expression<T> Function($$SetLogsTableAnnotationComposer a) f,
  ) {
    final $$SetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.exerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExercisesTable,
          Exercise,
          $$ExercisesTableFilterComposer,
          $$ExercisesTableOrderingComposer,
          $$ExercisesTableAnnotationComposer,
          $$ExercisesTableCreateCompanionBuilder,
          $$ExercisesTableUpdateCompanionBuilder,
          (Exercise, $$ExercisesTableReferences),
          Exercise,
          PrefetchHooks Function({bool splitExercisesRefs, bool setLogsRefs})
        > {
  $$ExercisesTableTableManager(_$AppDatabase db, $ExercisesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Muscle> primaryMuscle = const Value.absent(),
                Value<List<Muscle>> secondaryMuscles = const Value.absent(),
                Value<Equipment> equipment = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                primaryMuscle: primaryMuscle,
                secondaryMuscles: secondaryMuscles,
                equipment: equipment,
                isCustom: isCustom,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                required Muscle primaryMuscle,
                Value<List<Muscle>> secondaryMuscles = const Value.absent(),
                required Equipment equipment,
                Value<bool> isCustom = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExercisesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                primaryMuscle: primaryMuscle,
                secondaryMuscles: secondaryMuscles,
                equipment: equipment,
                isCustom: isCustom,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExercisesTable, Exercise>(table),
                  $$ExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({splitExercisesRefs = false, setLogsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (splitExercisesRefs) db.splitExercises,
                    if (setLogsRefs) db.setLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (splitExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          SplitExercise,
                          $SplitExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._splitExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).splitExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                      if (setLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Exercise,
                          $ExercisesTable,
                          SetLog,
                          $SetLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExercisesTableReferences
                              ._setLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).setLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'exercise_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExercisesTable,
      Exercise,
      $$ExercisesTableFilterComposer,
      $$ExercisesTableOrderingComposer,
      $$ExercisesTableAnnotationComposer,
      $$ExercisesTableCreateCompanionBuilder,
      $$ExercisesTableUpdateCompanionBuilder,
      (Exercise, $$ExercisesTableReferences),
      Exercise,
      PrefetchHooks Function({bool splitExercisesRefs, bool setLogsRefs})
    >;
typedef $$SplitsTableCreateCompanionBuilder = SplitsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  Value<int?> weeks,
  Value<int?> deloadWeek,
  Value<bool> isActive,
  Value<String?> startDate,
  Value<bool> rollMissedDays,
  Value<String?> queueStart,
  Value<int> rowid,
});
typedef $$SplitsTableUpdateCompanionBuilder = SplitsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<int?> weeks,
  Value<int?> deloadWeek,
  Value<bool> isActive,
  Value<String?> startDate,
  Value<bool> rollMissedDays,
  Value<String?> queueStart,
  Value<int> rowid,
});

final class $$SplitsTableReferences
    extends BaseReferences<_$AppDatabase, $SplitsTable, Split> {
  $$SplitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SplitDaysTable, List<SplitDay>>
  _splitDaysRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitDays,
    aliasName: 'splits__id__split_days__split_id',
  );

  $$SplitDaysTableProcessedTableManager get splitDaysRefs {
    final manager = $$SplitDaysTableTableManager(
      $_db,
      $_db.splitDays,
    ).filter((f) => f.splitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitDaysRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SplitsTableFilterComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deloadWeek => $composableBuilder(
    column: $table.deloadWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get rollMissedDays => $composableBuilder(
    column: $table.rollMissedDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get queueStart => $composableBuilder(
    column: $table.queueStart,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> splitDaysRefs(
    Expression<bool> Function($$SplitDaysTableFilterComposer f) f,
  ) {
    final $$SplitDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.splitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableFilterComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitsTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeks => $composableBuilder(
    column: $table.weeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deloadWeek => $composableBuilder(
    column: $table.deloadWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get rollMissedDays => $composableBuilder(
    column: $table.rollMissedDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get queueStart => $composableBuilder(
    column: $table.queueStart,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SplitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitsTable> {
  $$SplitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get weeks =>
      $composableBuilder(column: $table.weeks, builder: (column) => column);

  GeneratedColumn<int> get deloadWeek => $composableBuilder(
    column: $table.deloadWeek,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<bool> get rollMissedDays => $composableBuilder(
    column: $table.rollMissedDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get queueStart => $composableBuilder(
    column: $table.queueStart,
    builder: (column) => column,
  );

  Expression<T> splitDaysRefs<T extends Object>(
    Expression<T> Function($$SplitDaysTableAnnotationComposer a) f,
  ) {
    final $$SplitDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.splitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitsTable,
          Split,
          $$SplitsTableFilterComposer,
          $$SplitsTableOrderingComposer,
          $$SplitsTableAnnotationComposer,
          $$SplitsTableCreateCompanionBuilder,
          $$SplitsTableUpdateCompanionBuilder,
          (Split, $$SplitsTableReferences),
          Split,
          PrefetchHooks Function({bool splitDaysRefs})
        > {
  $$SplitsTableTableManager(_$AppDatabase db, $SplitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> weeks = const Value.absent(),
                Value<int?> deloadWeek = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<bool> rollMissedDays = const Value.absent(),
                Value<String?> queueStart = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                weeks: weeks,
                deloadWeek: deloadWeek,
                isActive: isActive,
                startDate: startDate,
                rollMissedDays: rollMissedDays,
                queueStart: queueStart,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<int?> weeks = const Value.absent(),
                Value<int?> deloadWeek = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<bool> rollMissedDays = const Value.absent(),
                Value<String?> queueStart = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                weeks: weeks,
                deloadWeek: deloadWeek,
                isActive: isActive,
                startDate: startDate,
                rollMissedDays: rollMissedDays,
                queueStart: queueStart,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitsTable, Split>(table),
                  $$SplitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({splitDaysRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (splitDaysRefs) db.splitDays],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (splitDaysRefs)
                    await $_getPrefetchedDataByColumns<
                      Split,
                      $SplitsTable,
                      SplitDay,
                      $SplitDaysTable
                    >(
                      currentTable: table,
                      referencedTable: $$SplitsTableReferences
                          ._splitDaysRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SplitsTableReferences(db, table, p0).splitDaysRefs,
                      currentColumn: 'id',
                      referencedColumn: 'split_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SplitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitsTable,
      Split,
      $$SplitsTableFilterComposer,
      $$SplitsTableOrderingComposer,
      $$SplitsTableAnnotationComposer,
      $$SplitsTableCreateCompanionBuilder,
      $$SplitsTableUpdateCompanionBuilder,
      (Split, $$SplitsTableReferences),
      Split,
      PrefetchHooks Function({bool splitDaysRefs})
    >;
typedef $$SplitDaysTableCreateCompanionBuilder = SplitDaysCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String splitId,
  required int position,
  required String name,
  Value<int?> weekday,
  Value<bool> isRest,
  Value<int> rowid,
});
typedef $$SplitDaysTableUpdateCompanionBuilder = SplitDaysCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> splitId,
  Value<int> position,
  Value<String> name,
  Value<int?> weekday,
  Value<bool> isRest,
  Value<int> rowid,
});

final class $$SplitDaysTableReferences
    extends BaseReferences<_$AppDatabase, $SplitDaysTable, SplitDay> {
  $$SplitDaysTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SplitsTable _splitIdTable(_$AppDatabase db) =>
      db.splits.createAlias('split_days__split_id__splits__id');

  $$SplitsTableProcessedTableManager get splitId {
    final $_column = $_itemColumn<String>('split_id')!;

    final manager = $$SplitsTableTableManager(
      $_db,
      $_db.splits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_splitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SplitExercisesTable, List<SplitExercise>>
  _splitExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitExercises,
    aliasName: 'split_days__id__split_exercises__split_day_id',
  );

  $$SplitExercisesTableProcessedTableManager get splitExercisesRefs {
    final manager = $$SplitExercisesTableTableManager(
      $_db,
      $_db.splitExercises,
    ).filter((f) => f.splitDayId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitExercisesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutSessionsTable, List<WorkoutSession>>
  _workoutSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSessions,
    aliasName: 'split_days__id__workout_sessions__split_day_id',
  );

  $$WorkoutSessionsTableProcessedTableManager get workoutSessionsRefs {
    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.splitDayId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SplitDaysTableFilterComposer
    extends Composer<_$AppDatabase, $SplitDaysTable> {
  $$SplitDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnFilters(column),
  );

  $$SplitsTableFilterComposer get splitId {
    final $$SplitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitId,
      referencedTable: $db.splits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitsTableFilterComposer(
            $db: $db,
            $table: $db.splits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> splitExercisesRefs(
    Expression<bool> Function($$SplitExercisesTableFilterComposer f) f,
  ) {
    final $$SplitExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExercises,
      getReferencedColumn: (t) => t.splitDayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExercisesTableFilterComposer(
            $db: $db,
            $table: $db.splitExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutSessionsRefs(
    Expression<bool> Function($$WorkoutSessionsTableFilterComposer f) f,
  ) {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.splitDayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitDaysTable> {
  $$SplitDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRest => $composableBuilder(
    column: $table.isRest,
    builder: (column) => ColumnOrderings(column),
  );

  $$SplitsTableOrderingComposer get splitId {
    final $$SplitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitId,
      referencedTable: $db.splits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitsTableOrderingComposer(
            $db: $db,
            $table: $db.splits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitDaysTable> {
  $$SplitDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumn<bool> get isRest =>
      $composableBuilder(column: $table.isRest, builder: (column) => column);

  $$SplitsTableAnnotationComposer get splitId {
    final $$SplitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitId,
      referencedTable: $db.splits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitsTableAnnotationComposer(
            $db: $db,
            $table: $db.splits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> splitExercisesRefs<T extends Object>(
    Expression<T> Function($$SplitExercisesTableAnnotationComposer a) f,
  ) {
    final $$SplitExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExercises,
      getReferencedColumn: (t) => t.splitDayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.splitExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workoutSessionsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSessionsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.splitDayId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitDaysTable,
          SplitDay,
          $$SplitDaysTableFilterComposer,
          $$SplitDaysTableOrderingComposer,
          $$SplitDaysTableAnnotationComposer,
          $$SplitDaysTableCreateCompanionBuilder,
          $$SplitDaysTableUpdateCompanionBuilder,
          (SplitDay, $$SplitDaysTableReferences),
          SplitDay,
          PrefetchHooks Function({
            bool splitId,
            bool splitExercisesRefs,
            bool workoutSessionsRefs,
          })
        > {
  $$SplitDaysTableTableManager(_$AppDatabase db, $SplitDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> splitId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> weekday = const Value.absent(),
                Value<bool> isRest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitDaysCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                splitId: splitId,
                position: position,
                name: name,
                weekday: weekday,
                isRest: isRest,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String splitId,
                required int position,
                required String name,
                Value<int?> weekday = const Value.absent(),
                Value<bool> isRest = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitDaysCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                splitId: splitId,
                position: position,
                name: name,
                weekday: weekday,
                isRest: isRest,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitDaysTable, SplitDay>(table),
                  $$SplitDaysTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                splitId = false,
                splitExercisesRefs = false,
                workoutSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (splitExercisesRefs) db.splitExercises,
                    if (workoutSessionsRefs) db.workoutSessions,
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
                        if (splitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.splitId,
                            referencedTable: $$SplitDaysTableReferences
                                ._splitIdTable(db),
                            referencedColumn: $$SplitDaysTableReferences
                                ._splitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (splitExercisesRefs)
                        await $_getPrefetchedDataByColumns<
                          SplitDay,
                          $SplitDaysTable,
                          SplitExercise,
                          $SplitExercisesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SplitDaysTableReferences
                              ._splitExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SplitDaysTableReferences(
                                db,
                                table,
                                p0,
                              ).splitExercisesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'split_day_id',
                          typedResults: items,
                        ),
                      if (workoutSessionsRefs)
                        await $_getPrefetchedDataByColumns<
                          SplitDay,
                          $SplitDaysTable,
                          WorkoutSession,
                          $WorkoutSessionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SplitDaysTableReferences
                              ._workoutSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SplitDaysTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSessionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'split_day_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SplitDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitDaysTable,
      SplitDay,
      $$SplitDaysTableFilterComposer,
      $$SplitDaysTableOrderingComposer,
      $$SplitDaysTableAnnotationComposer,
      $$SplitDaysTableCreateCompanionBuilder,
      $$SplitDaysTableUpdateCompanionBuilder,
      (SplitDay, $$SplitDaysTableReferences),
      SplitDay,
      PrefetchHooks Function({
        bool splitId,
        bool splitExercisesRefs,
        bool workoutSessionsRefs,
      })
    >;
typedef $$SplitExercisesTableCreateCompanionBuilder =
    SplitExercisesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String splitDayId,
      required String exerciseId,
      required int position,
      required int sets,
      required int repMin,
      required int repMax,
      Value<double?> loadKg,
      Value<double?> rpe,
      Value<int> restS,
      Value<int> rowid,
    });
typedef $$SplitExercisesTableUpdateCompanionBuilder =
    SplitExercisesCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> splitDayId,
      Value<String> exerciseId,
      Value<int> position,
      Value<int> sets,
      Value<int> repMin,
      Value<int> repMax,
      Value<double?> loadKg,
      Value<double?> rpe,
      Value<int> restS,
      Value<int> rowid,
    });

final class $$SplitExercisesTableReferences
    extends BaseReferences<_$AppDatabase, $SplitExercisesTable, SplitExercise> {
  $$SplitExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SplitDaysTable _splitDayIdTable(_$AppDatabase db) =>
      db.splitDays.createAlias('split_exercises__split_day_id__split_days__id');

  $$SplitDaysTableProcessedTableManager get splitDayId {
    final $_column = $_itemColumn<String>('split_day_id')!;

    final manager = $$SplitDaysTableTableManager(
      $_db,
      $_db.splitDays,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_splitDayIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('split_exercises__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SplitExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $SplitExercisesTable> {
  $$SplitExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repMin => $composableBuilder(
    column: $table.repMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repMax => $composableBuilder(
    column: $table.repMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get loadKg => $composableBuilder(
    column: $table.loadKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restS => $composableBuilder(
    column: $table.restS,
    builder: (column) => ColumnFilters(column),
  );

  $$SplitDaysTableFilterComposer get splitDayId {
    final $$SplitDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableFilterComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitExercisesTable> {
  $$SplitExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sets => $composableBuilder(
    column: $table.sets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repMin => $composableBuilder(
    column: $table.repMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repMax => $composableBuilder(
    column: $table.repMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get loadKg => $composableBuilder(
    column: $table.loadKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restS => $composableBuilder(
    column: $table.restS,
    builder: (column) => ColumnOrderings(column),
  );

  $$SplitDaysTableOrderingComposer get splitDayId {
    final $$SplitDaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableOrderingComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitExercisesTable> {
  $$SplitExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get sets =>
      $composableBuilder(column: $table.sets, builder: (column) => column);

  GeneratedColumn<int> get repMin =>
      $composableBuilder(column: $table.repMin, builder: (column) => column);

  GeneratedColumn<int> get repMax =>
      $composableBuilder(column: $table.repMax, builder: (column) => column);

  GeneratedColumn<double> get loadKg =>
      $composableBuilder(column: $table.loadKg, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<int> get restS =>
      $composableBuilder(column: $table.restS, builder: (column) => column);

  $$SplitDaysTableAnnotationComposer get splitDayId {
    final $$SplitDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitExercisesTable,
          SplitExercise,
          $$SplitExercisesTableFilterComposer,
          $$SplitExercisesTableOrderingComposer,
          $$SplitExercisesTableAnnotationComposer,
          $$SplitExercisesTableCreateCompanionBuilder,
          $$SplitExercisesTableUpdateCompanionBuilder,
          (SplitExercise, $$SplitExercisesTableReferences),
          SplitExercise,
          PrefetchHooks Function({bool splitDayId, bool exerciseId})
        > {
  $$SplitExercisesTableTableManager(
    _$AppDatabase db,
    $SplitExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> splitDayId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> sets = const Value.absent(),
                Value<int> repMin = const Value.absent(),
                Value<int> repMax = const Value.absent(),
                Value<double?> loadKg = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<int> restS = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitExercisesCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                splitDayId: splitDayId,
                exerciseId: exerciseId,
                position: position,
                sets: sets,
                repMin: repMin,
                repMax: repMax,
                loadKg: loadKg,
                rpe: rpe,
                restS: restS,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String splitDayId,
                required String exerciseId,
                required int position,
                required int sets,
                required int repMin,
                required int repMax,
                Value<double?> loadKg = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<int> restS = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitExercisesCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                splitDayId: splitDayId,
                exerciseId: exerciseId,
                position: position,
                sets: sets,
                repMin: repMin,
                repMax: repMax,
                loadKg: loadKg,
                rpe: rpe,
                restS: restS,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitExercisesTable, SplitExercise>(table),
                  $$SplitExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({splitDayId = false, exerciseId = false}) {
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
                    if (splitDayId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.splitDayId,
                        referencedTable: $$SplitExercisesTableReferences
                            ._splitDayIdTable(db),
                        referencedColumn: $$SplitExercisesTableReferences
                            ._splitDayIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$SplitExercisesTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$SplitExercisesTableReferences
                            ._exerciseIdTable(db)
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

typedef $$SplitExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitExercisesTable,
      SplitExercise,
      $$SplitExercisesTableFilterComposer,
      $$SplitExercisesTableOrderingComposer,
      $$SplitExercisesTableAnnotationComposer,
      $$SplitExercisesTableCreateCompanionBuilder,
      $$SplitExercisesTableUpdateCompanionBuilder,
      (SplitExercise, $$SplitExercisesTableReferences),
      SplitExercise,
      PrefetchHooks Function({bool splitDayId, bool exerciseId})
    >;
typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      required String date,
      Value<String?> splitDayId,
      required DateTime startedAt,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<DateTime> updatedAt,
      Value<bool> deleted,
      Value<String> id,
      Value<String> date,
      Value<String?> splitDayId,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutSessionsTable, WorkoutSession> {
  $$WorkoutSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SplitDaysTable _splitDayIdTable(_$AppDatabase db) => db.splitDays
      .createAlias('workout_sessions__split_day_id__split_days__id');

  $$SplitDaysTableProcessedTableManager? get splitDayId {
    final $_column = $_itemColumn<String>('split_day_id');
    if ($_column == null) return null;
    final manager = $$SplitDaysTableTableManager(
      $_db,
      $_db.splitDays,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_splitDayIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SetLogsTable, List<SetLog>> _setLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.setLogs,
    aliasName: 'workout_sessions__id__set_logs__session_id',
  );

  $$SetLogsTableProcessedTableManager get setLogsRefs {
    final manager = $$SetLogsTableTableManager(
      $_db,
      $_db.setLogs,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_setLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SplitDaysTableFilterComposer get splitDayId {
    final $$SplitDaysTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableFilterComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> setLogsRefs(
    Expression<bool> Function($$SetLogsTableFilterComposer f) f,
  ) {
    final $$SetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableFilterComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SplitDaysTableOrderingComposer get splitDayId {
    final $$SplitDaysTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableOrderingComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  $$SplitDaysTableAnnotationComposer get splitDayId {
    final $$SplitDaysTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.splitDayId,
      referencedTable: $db.splitDays,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitDaysTableAnnotationComposer(
            $db: $db,
            $table: $db.splitDays,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> setLogsRefs<T extends Object>(
    Expression<T> Function($$SetLogsTableAnnotationComposer a) f,
  ) {
    final $$SetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.setLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.setLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSession, $$WorkoutSessionsTableReferences),
          WorkoutSession,
          PrefetchHooks Function({bool splitDayId, bool setLogsRefs})
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String?> splitDayId = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                splitDayId: splitDayId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String date,
                Value<String?> splitDayId = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                date: date,
                splitDayId: splitDayId,
                startedAt: startedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  $$WorkoutSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({splitDayId = false, setLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (setLogsRefs) db.setLogs],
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
                    if (splitDayId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.splitDayId,
                        referencedTable: $$WorkoutSessionsTableReferences
                            ._splitDayIdTable(db),
                        referencedColumn: $$WorkoutSessionsTableReferences
                            ._splitDayIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (setLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      WorkoutSession,
                      $WorkoutSessionsTable,
                      SetLog,
                      $SetLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutSessionsTableReferences
                          ._setLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutSessionsTableReferences(
                            db,
                            table,
                            p0,
                          ).setLogsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'session_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSession, $$WorkoutSessionsTableReferences),
      WorkoutSession,
      PrefetchHooks Function({bool splitDayId, bool setLogsRefs})
    >;
typedef $$SetLogsTableCreateCompanionBuilder = SetLogsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String sessionId,
  required String exerciseId,
  required int setNo,
  required int reps,
  required double loadKg,
  Value<double?> rpe,
  Value<DateTime> loggedAt,
  Value<int> rowid,
});
typedef $$SetLogsTableUpdateCompanionBuilder = SetLogsCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> sessionId,
  Value<String> exerciseId,
  Value<int> setNo,
  Value<int> reps,
  Value<double> loadKg,
  Value<double?> rpe,
  Value<DateTime> loggedAt,
  Value<int> rowid,
});

final class $$SetLogsTableReferences
    extends BaseReferences<_$AppDatabase, $SetLogsTable, SetLog> {
  $$SetLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('set_logs__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExercisesTable _exerciseIdTable(_$AppDatabase db) =>
      db.exercises.createAlias('set_logs__exercise_id__exercises__id');

  $$ExercisesTableProcessedTableManager get exerciseId {
    final $_column = $_itemColumn<String>('exercise_id')!;

    final manager = $$ExercisesTableTableManager(
      $_db,
      $_db.exercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SetLogsTableFilterComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get loadKg => $composableBuilder(
    column: $table.loadKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableFilterComposer get exerciseId {
    final $$ExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableFilterComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNo => $composableBuilder(
    column: $table.setNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get loadKg => $composableBuilder(
    column: $table.loadKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableOrderingComposer get exerciseId {
    final $$ExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SetLogsTable> {
  $$SetLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setNo =>
      $composableBuilder(column: $table.setNo, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get loadKg =>
      $composableBuilder(column: $table.loadKg, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExercisesTableAnnotationComposer get exerciseId {
    final $$ExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseId,
      referencedTable: $db.exercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.exercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SetLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SetLogsTable,
          SetLog,
          $$SetLogsTableFilterComposer,
          $$SetLogsTableOrderingComposer,
          $$SetLogsTableAnnotationComposer,
          $$SetLogsTableCreateCompanionBuilder,
          $$SetLogsTableUpdateCompanionBuilder,
          (SetLog, $$SetLogsTableReferences),
          SetLog,
          PrefetchHooks Function({bool sessionId, bool exerciseId})
        > {
  $$SetLogsTableTableManager(_$AppDatabase db, $SetLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SetLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SetLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SetLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> setNo = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double> loadKg = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SetLogsCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNo: setNo,
                reps: reps,
                loadKg: loadKg,
                rpe: rpe,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String sessionId,
                required String exerciseId,
                required int setNo,
                required int reps,
                required double loadKg,
                Value<double?> rpe = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SetLogsCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                sessionId: sessionId,
                exerciseId: exerciseId,
                setNo: setNo,
                reps: reps,
                loadKg: loadKg,
                rpe: rpe,
                loggedAt: loggedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SetLogsTable, SetLog>(table),
                  $$SetLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false, exerciseId = false}) {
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
                    if (sessionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sessionId,
                        referencedTable: $$SetLogsTableReferences
                            ._sessionIdTable(db),
                        referencedColumn: $$SetLogsTableReferences
                            ._sessionIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (exerciseId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.exerciseId,
                        referencedTable: $$SetLogsTableReferences
                            ._exerciseIdTable(db),
                        referencedColumn: $$SetLogsTableReferences
                            ._exerciseIdTable(db)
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

typedef $$SetLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SetLogsTable,
      SetLog,
      $$SetLogsTableFilterComposer,
      $$SetLogsTableOrderingComposer,
      $$SetLogsTableAnnotationComposer,
      $$SetLogsTableCreateCompanionBuilder,
      $$SetLogsTableUpdateCompanionBuilder,
      (SetLog, $$SetLogsTableReferences),
      SetLog,
      PrefetchHooks Function({bool sessionId, bool exerciseId})
    >;
typedef $$MealPlansTableCreateCompanionBuilder = MealPlansCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  required String name,
  Value<bool> followed,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$MealPlansTableUpdateCompanionBuilder = MealPlansCompanion Function({
  Value<DateTime> updatedAt,
  Value<bool> deleted,
  Value<String> id,
  Value<String> name,
  Value<bool> followed,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$MealPlansTableReferences
    extends BaseReferences<_$AppDatabase, $MealPlansTable, MealPlan> {
  $$MealPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealPlanItemsTable, List<MealPlanItem>>
  _mealPlanItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlanItems,
    aliasName: 'meal_plans__id__meal_plan_items__plan_id',
  );

  $$MealPlanItemsTableProcessedTableManager get mealPlanItemsRefs {
    final manager = $$MealPlanItemsTableTableManager(
      $_db,
      $_db.mealPlanItems,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlanItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MealPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get followed => $composableBuilder(
    column: $table.followed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mealPlanItemsRefs(
    Expression<bool> Function($$MealPlanItemsTableFilterComposer f) f,
  ) {
    final $$MealPlanItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get followed => $composableBuilder(
    column: $table.followed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get followed =>
      $composableBuilder(column: $table.followed, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> mealPlanItemsRefs<T extends Object>(
    Expression<T> Function($$MealPlanItemsTableAnnotationComposer a) f,
  ) {
    final $$MealPlanItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlanItems,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlanItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlanItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPlansTable,
          MealPlan,
          $$MealPlansTableFilterComposer,
          $$MealPlansTableOrderingComposer,
          $$MealPlansTableAnnotationComposer,
          $$MealPlansTableCreateCompanionBuilder,
          $$MealPlansTableUpdateCompanionBuilder,
          (MealPlan, $$MealPlansTableReferences),
          MealPlan,
          PrefetchHooks Function({bool mealPlanItemsRefs})
        > {
  $$MealPlansTableTableManager(_$AppDatabase db, $MealPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> followed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealPlansCompanion(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                followed: followed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<bool> followed = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealPlansCompanion.insert(
                updatedAt: updatedAt,
                deleted: deleted,
                id: id,
                name: name,
                followed: followed,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPlansTable, MealPlan>(table),
                  $$MealPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealPlanItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (mealPlanItemsRefs) db.mealPlanItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mealPlanItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      MealPlan,
                      $MealPlansTable,
                      MealPlanItem,
                      $MealPlanItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MealPlansTableReferences
                          ._mealPlanItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MealPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).mealPlanItemsRefs,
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

typedef $$MealPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPlansTable,
      MealPlan,
      $$MealPlansTableFilterComposer,
      $$MealPlansTableOrderingComposer,
      $$MealPlansTableAnnotationComposer,
      $$MealPlansTableCreateCompanionBuilder,
      $$MealPlansTableUpdateCompanionBuilder,
      (MealPlan, $$MealPlansTableReferences),
      MealPlan,
      PrefetchHooks Function({bool mealPlanItemsRefs})
    >;
typedef $$MealPlanItemsTableCreateCompanionBuilder =
    MealPlanItemsCompanion Function({
      Value<int> id,
      required String planId,
      required int weekday,
      required MealSlot slot,
      Value<int> position,
      Value<String?> foodId,
      required double grams,
      Value<double?> eatingOutKcal,
      Value<double?> eatingOutProteinG,
      Value<double?> eatingOutPriceRm,
    });
typedef $$MealPlanItemsTableUpdateCompanionBuilder =
    MealPlanItemsCompanion Function({
      Value<int> id,
      Value<String> planId,
      Value<int> weekday,
      Value<MealSlot> slot,
      Value<int> position,
      Value<String?> foodId,
      Value<double> grams,
      Value<double?> eatingOutKcal,
      Value<double?> eatingOutProteinG,
      Value<double?> eatingOutPriceRm,
    });

final class $$MealPlanItemsTableReferences
    extends BaseReferences<_$AppDatabase, $MealPlanItemsTable, MealPlanItem> {
  $$MealPlanItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MealPlansTable _planIdTable(_$AppDatabase db) =>
      db.mealPlans.createAlias('meal_plan_items__plan_id__meal_plans__id');

  $$MealPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$MealPlansTableTableManager(
      $_db,
      $_db.mealPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FoodsTable _foodIdTable(_$AppDatabase db) =>
      db.foods.createAlias('meal_plan_items__food_id__foods__id');

  $$FoodsTableProcessedTableManager? get foodId {
    final $_column = $_itemColumn<String>('food_id');
    if ($_column == null) return null;
    final manager = $$FoodsTableTableManager(
      $_db,
      $_db.foods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealPlanItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableFilterComposer({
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

  ColumnFilters<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MealSlot, MealSlot, String> get slot =>
      $composableBuilder(
        column: $table.slot,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get eatingOutKcal => $composableBuilder(
    column: $table.eatingOutKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get eatingOutProteinG => $composableBuilder(
    column: $table.eatingOutProteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get eatingOutPriceRm => $composableBuilder(
    column: $table.eatingOutPriceRm,
    builder: (column) => ColumnFilters(column),
  );

  $$MealPlansTableFilterComposer get planId {
    final $$MealPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableFilterComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableFilterComposer get foodId {
    final $$FoodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableFilterComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableOrderingComposer({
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

  ColumnOrderings<int> get weekday => $composableBuilder(
    column: $table.weekday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grams => $composableBuilder(
    column: $table.grams,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eatingOutKcal => $composableBuilder(
    column: $table.eatingOutKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eatingOutProteinG => $composableBuilder(
    column: $table.eatingOutProteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get eatingOutPriceRm => $composableBuilder(
    column: $table.eatingOutPriceRm,
    builder: (column) => ColumnOrderings(column),
  );

  $$MealPlansTableOrderingComposer get planId {
    final $$MealPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableOrderingComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableOrderingComposer get foodId {
    final $$FoodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableOrderingComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPlanItemsTable> {
  $$MealPlanItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get weekday =>
      $composableBuilder(column: $table.weekday, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MealSlot, String> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<double> get grams =>
      $composableBuilder(column: $table.grams, builder: (column) => column);

  GeneratedColumn<double> get eatingOutKcal => $composableBuilder(
    column: $table.eatingOutKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get eatingOutProteinG => $composableBuilder(
    column: $table.eatingOutProteinG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get eatingOutPriceRm => $composableBuilder(
    column: $table.eatingOutPriceRm,
    builder: (column) => column,
  );

  $$MealPlansTableAnnotationComposer get planId {
    final $$MealPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FoodsTableAnnotationComposer get foodId {
    final $$FoodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.foodId,
      referencedTable: $db.foods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodsTableAnnotationComposer(
            $db: $db,
            $table: $db.foods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlanItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPlanItemsTable,
          MealPlanItem,
          $$MealPlanItemsTableFilterComposer,
          $$MealPlanItemsTableOrderingComposer,
          $$MealPlanItemsTableAnnotationComposer,
          $$MealPlanItemsTableCreateCompanionBuilder,
          $$MealPlanItemsTableUpdateCompanionBuilder,
          (MealPlanItem, $$MealPlanItemsTableReferences),
          MealPlanItem,
          PrefetchHooks Function({bool planId, bool foodId})
        > {
  $$MealPlanItemsTableTableManager(_$AppDatabase db, $MealPlanItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlanItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlanItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlanItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<int> weekday = const Value.absent(),
                Value<MealSlot> slot = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                Value<double> grams = const Value.absent(),
                Value<double?> eatingOutKcal = const Value.absent(),
                Value<double?> eatingOutProteinG = const Value.absent(),
                Value<double?> eatingOutPriceRm = const Value.absent(),
              }) => MealPlanItemsCompanion(
                id: id,
                planId: planId,
                weekday: weekday,
                slot: slot,
                position: position,
                foodId: foodId,
                grams: grams,
                eatingOutKcal: eatingOutKcal,
                eatingOutProteinG: eatingOutProteinG,
                eatingOutPriceRm: eatingOutPriceRm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String planId,
                required int weekday,
                required MealSlot slot,
                Value<int> position = const Value.absent(),
                Value<String?> foodId = const Value.absent(),
                required double grams,
                Value<double?> eatingOutKcal = const Value.absent(),
                Value<double?> eatingOutProteinG = const Value.absent(),
                Value<double?> eatingOutPriceRm = const Value.absent(),
              }) => MealPlanItemsCompanion.insert(
                id: id,
                planId: planId,
                weekday: weekday,
                slot: slot,
                position: position,
                foodId: foodId,
                grams: grams,
                eatingOutKcal: eatingOutKcal,
                eatingOutProteinG: eatingOutProteinG,
                eatingOutPriceRm: eatingOutPriceRm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPlanItemsTable, MealPlanItem>(table),
                  $$MealPlanItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({planId = false, foodId = false}) {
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
                    if (planId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.planId,
                        referencedTable: $$MealPlanItemsTableReferences
                            ._planIdTable(db),
                        referencedColumn: $$MealPlanItemsTableReferences
                            ._planIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (foodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.foodId,
                        referencedTable: $$MealPlanItemsTableReferences
                            ._foodIdTable(db),
                        referencedColumn: $$MealPlanItemsTableReferences
                            ._foodIdTable(db)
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

typedef $$MealPlanItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPlanItemsTable,
      MealPlanItem,
      $$MealPlanItemsTableFilterComposer,
      $$MealPlanItemsTableOrderingComposer,
      $$MealPlanItemsTableAnnotationComposer,
      $$MealPlanItemsTableCreateCompanionBuilder,
      $$MealPlanItemsTableUpdateCompanionBuilder,
      (MealPlanItem, $$MealPlanItemsTableReferences),
      MealPlanItem,
      PrefetchHooks Function({bool planId, bool foodId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$BodyMetricsTableTableManager get bodyMetrics =>
      $$BodyMetricsTableTableManager(_db, _db.bodyMetrics);
  $$RemindersTableTableManager get reminders =>
      $$RemindersTableTableManager(_db, _db.reminders);
  $$AppMetaTableTableManager get appMeta =>
      $$AppMetaTableTableManager(_db, _db.appMeta);
  $$TargetAdjustmentsTableTableManager get targetAdjustments =>
      $$TargetAdjustmentsTableTableManager(_db, _db.targetAdjustments);
  $$AdaptivePausesTableTableManager get adaptivePauses =>
      $$AdaptivePausesTableTableManager(_db, _db.adaptivePauses);
  $$DayMarksTableTableManager get dayMarks =>
      $$DayMarksTableTableManager(_db, _db.dayMarks);
  $$FoodsTableTableManager get foods =>
      $$FoodsTableTableManager(_db, _db.foods);
  $$FoodServingsTableTableManager get foodServings =>
      $$FoodServingsTableTableManager(_db, _db.foodServings);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$RecipeItemsTableTableManager get recipeItems =>
      $$RecipeItemsTableTableManager(_db, _db.recipeItems);
  $$SavedMealsTableTableManager get savedMeals =>
      $$SavedMealsTableTableManager(_db, _db.savedMeals);
  $$SavedMealItemsTableTableManager get savedMealItems =>
      $$SavedMealItemsTableTableManager(_db, _db.savedMealItems);
  $$MealPaymentsTableTableManager get mealPayments =>
      $$MealPaymentsTableTableManager(_db, _db.mealPayments);
  $$MealEntriesTableTableManager get mealEntries =>
      $$MealEntriesTableTableManager(_db, _db.mealEntries);
  $$PcItemsTableTableManager get pcItems =>
      $$PcItemsTableTableManager(_db, _db.pcItems);
  $$PcPremisesTableTableManager get pcPremises =>
      $$PcPremisesTableTableManager(_db, _db.pcPremises);
  $$FoodPriceMapsTableTableManager get foodPriceMaps =>
      $$FoodPriceMapsTableTableManager(_db, _db.foodPriceMaps);
  $$PriceSnapshotsTableTableManager get priceSnapshots =>
      $$PriceSnapshotsTableTableManager(_db, _db.priceSnapshots);
  $$PriceOverridesTableTableManager get priceOverrides =>
      $$PriceOverridesTableTableManager(_db, _db.priceOverrides);
  $$ReceiptsTableTableManager get receipts =>
      $$ReceiptsTableTableManager(_db, _db.receipts);
  $$ReceiptLinesTableTableManager get receiptLines =>
      $$ReceiptLinesTableTableManager(_db, _db.receiptLines);
  $$ExercisesTableTableManager get exercises =>
      $$ExercisesTableTableManager(_db, _db.exercises);
  $$SplitsTableTableManager get splits =>
      $$SplitsTableTableManager(_db, _db.splits);
  $$SplitDaysTableTableManager get splitDays =>
      $$SplitDaysTableTableManager(_db, _db.splitDays);
  $$SplitExercisesTableTableManager get splitExercises =>
      $$SplitExercisesTableTableManager(_db, _db.splitExercises);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$SetLogsTableTableManager get setLogs =>
      $$SetLogsTableTableManager(_db, _db.setLogs);
  $$MealPlansTableTableManager get mealPlans =>
      $$MealPlansTableTableManager(_db, _db.mealPlans);
  $$MealPlanItemsTableTableManager get mealPlanItems =>
      $$MealPlanItemsTableTableManager(_db, _db.mealPlanItems);
}
