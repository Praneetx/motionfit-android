// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DailyStepsTableTable extends DailyStepsTable
    with TableInfo<$DailyStepsTableTable, DailyStepsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStepsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _activityDateMeta = const VerificationMeta(
    'activityDate',
  );
  @override
  late final GeneratedColumn<String> activityDate = GeneratedColumn<String>(
    'activity_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsMeta = const VerificationMeta('steps');
  @override
  late final GeneratedColumn<int> steps = GeneratedColumn<int>(
    'steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('manual'),
  );
  static const VerificationMeta _lastRawSensorMeta = const VerificationMeta(
    'lastRawSensor',
  );
  @override
  late final GeneratedColumn<int> lastRawSensor = GeneratedColumn<int>(
    'last_raw_sensor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityDate,
    steps,
    source,
    lastRawSensor,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStepsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_date')) {
      context.handle(
        _activityDateMeta,
        activityDate.isAcceptableOrUnknown(
          data['activity_date']!,
          _activityDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityDateMeta);
    }
    if (data.containsKey('steps')) {
      context.handle(
        _stepsMeta,
        steps.isAcceptableOrUnknown(data['steps']!, _stepsMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('last_raw_sensor')) {
      context.handle(
        _lastRawSensorMeta,
        lastRawSensor.isAcceptableOrUnknown(
          data['last_raw_sensor']!,
          _lastRawSensorMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyStepsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStepsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_date'],
      )!,
      steps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      lastRawSensor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_raw_sensor'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailyStepsTableTable createAlias(String alias) {
    return $DailyStepsTableTable(attachedDatabase, alias);
  }
}

class DailyStepsRow extends DataClass implements Insertable<DailyStepsRow> {
  final int id;
  final String activityDate;
  final int steps;
  final String source;
  final int? lastRawSensor;
  final String createdAt;
  final String updatedAt;
  const DailyStepsRow({
    required this.id,
    required this.activityDate,
    required this.steps,
    required this.source,
    this.lastRawSensor,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_date'] = Variable<String>(activityDate);
    map['steps'] = Variable<int>(steps);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || lastRawSensor != null) {
      map['last_raw_sensor'] = Variable<int>(lastRawSensor);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  DailyStepsTableCompanion toCompanion(bool nullToAbsent) {
    return DailyStepsTableCompanion(
      id: Value(id),
      activityDate: Value(activityDate),
      steps: Value(steps),
      source: Value(source),
      lastRawSensor: lastRawSensor == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRawSensor),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyStepsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStepsRow(
      id: serializer.fromJson<int>(json['id']),
      activityDate: serializer.fromJson<String>(json['activityDate']),
      steps: serializer.fromJson<int>(json['steps']),
      source: serializer.fromJson<String>(json['source']),
      lastRawSensor: serializer.fromJson<int?>(json['lastRawSensor']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityDate': serializer.toJson<String>(activityDate),
      'steps': serializer.toJson<int>(steps),
      'source': serializer.toJson<String>(source),
      'lastRawSensor': serializer.toJson<int?>(lastRawSensor),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  DailyStepsRow copyWith({
    int? id,
    String? activityDate,
    int? steps,
    String? source,
    Value<int?> lastRawSensor = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => DailyStepsRow(
    id: id ?? this.id,
    activityDate: activityDate ?? this.activityDate,
    steps: steps ?? this.steps,
    source: source ?? this.source,
    lastRawSensor: lastRawSensor.present
        ? lastRawSensor.value
        : this.lastRawSensor,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyStepsRow copyWithCompanion(DailyStepsTableCompanion data) {
    return DailyStepsRow(
      id: data.id.present ? data.id.value : this.id,
      activityDate: data.activityDate.present
          ? data.activityDate.value
          : this.activityDate,
      steps: data.steps.present ? data.steps.value : this.steps,
      source: data.source.present ? data.source.value : this.source,
      lastRawSensor: data.lastRawSensor.present
          ? data.lastRawSensor.value
          : this.lastRawSensor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStepsRow(')
          ..write('id: $id, ')
          ..write('activityDate: $activityDate, ')
          ..write('steps: $steps, ')
          ..write('source: $source, ')
          ..write('lastRawSensor: $lastRawSensor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activityDate,
    steps,
    source,
    lastRawSensor,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStepsRow &&
          other.id == this.id &&
          other.activityDate == this.activityDate &&
          other.steps == this.steps &&
          other.source == this.source &&
          other.lastRawSensor == this.lastRawSensor &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DailyStepsTableCompanion extends UpdateCompanion<DailyStepsRow> {
  final Value<int> id;
  final Value<String> activityDate;
  final Value<int> steps;
  final Value<String> source;
  final Value<int?> lastRawSensor;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const DailyStepsTableCompanion({
    this.id = const Value.absent(),
    this.activityDate = const Value.absent(),
    this.steps = const Value.absent(),
    this.source = const Value.absent(),
    this.lastRawSensor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DailyStepsTableCompanion.insert({
    this.id = const Value.absent(),
    required String activityDate,
    this.steps = const Value.absent(),
    this.source = const Value.absent(),
    this.lastRawSensor = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : activityDate = Value(activityDate),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DailyStepsRow> custom({
    Expression<int>? id,
    Expression<String>? activityDate,
    Expression<int>? steps,
    Expression<String>? source,
    Expression<int>? lastRawSensor,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityDate != null) 'activity_date': activityDate,
      if (steps != null) 'steps': steps,
      if (source != null) 'source': source,
      if (lastRawSensor != null) 'last_raw_sensor': lastRawSensor,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DailyStepsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? activityDate,
    Value<int>? steps,
    Value<String>? source,
    Value<int?>? lastRawSensor,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return DailyStepsTableCompanion(
      id: id ?? this.id,
      activityDate: activityDate ?? this.activityDate,
      steps: steps ?? this.steps,
      source: source ?? this.source,
      lastRawSensor: lastRawSensor ?? this.lastRawSensor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityDate.present) {
      map['activity_date'] = Variable<String>(activityDate.value);
    }
    if (steps.present) {
      map['steps'] = Variable<int>(steps.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (lastRawSensor.present) {
      map['last_raw_sensor'] = Variable<int>(lastRawSensor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStepsTableCompanion(')
          ..write('id: $id, ')
          ..write('activityDate: $activityDate, ')
          ..write('steps: $steps, ')
          ..write('source: $source, ')
          ..write('lastRawSensor: $lastRawSensor, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $WorkoutsTableTable extends WorkoutsTable
    with TableInfo<$WorkoutsTableTable, WorkoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _workoutTypeMeta = const VerificationMeta(
    'workoutType',
  );
  @override
  late final GeneratedColumn<String> workoutType = GeneratedColumn<String>(
    'workout_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutDateMeta = const VerificationMeta(
    'workoutDate',
  );
  @override
  late final GeneratedColumn<String> workoutDate = GeneratedColumn<String>(
    'workout_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepCountMeta = const VerificationMeta(
    'stepCount',
  );
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
    'step_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutType,
    workoutDate,
    durationMinutes,
    durationSeconds,
    stepCount,
    notes,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('workout_type')) {
      context.handle(
        _workoutTypeMeta,
        workoutType.isAcceptableOrUnknown(
          data['workout_type']!,
          _workoutTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutTypeMeta);
    }
    if (data.containsKey('workout_date')) {
      context.handle(
        _workoutDateMeta,
        workoutDate.isAcceptableOrUnknown(
          data['workout_date']!,
          _workoutDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutDateMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('step_count')) {
      context.handle(
        _stepCountMeta,
        stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      workoutType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_type'],
      )!,
      workoutDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_date'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      stepCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_count'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WorkoutsTableTable createAlias(String alias) {
    return $WorkoutsTableTable(attachedDatabase, alias);
  }
}

class WorkoutRow extends DataClass implements Insertable<WorkoutRow> {
  final int id;
  final String workoutType;
  final String workoutDate;
  final int durationMinutes;
  final int? durationSeconds;
  final int? stepCount;
  final String? notes;
  final String createdAt;
  final String updatedAt;
  const WorkoutRow({
    required this.id,
    required this.workoutType,
    required this.workoutDate,
    required this.durationMinutes,
    this.durationSeconds,
    this.stepCount,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['workout_type'] = Variable<String>(workoutType);
    map['workout_date'] = Variable<String>(workoutDate);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || stepCount != null) {
      map['step_count'] = Variable<int>(stepCount);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  WorkoutsTableCompanion toCompanion(bool nullToAbsent) {
    return WorkoutsTableCompanion(
      id: Value(id),
      workoutType: Value(workoutType),
      workoutDate: Value(workoutDate),
      durationMinutes: Value(durationMinutes),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      stepCount: stepCount == null && nullToAbsent
          ? const Value.absent()
          : Value(stepCount),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WorkoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutRow(
      id: serializer.fromJson<int>(json['id']),
      workoutType: serializer.fromJson<String>(json['workoutType']),
      workoutDate: serializer.fromJson<String>(json['workoutDate']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      stepCount: serializer.fromJson<int?>(json['stepCount']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'workoutType': serializer.toJson<String>(workoutType),
      'workoutDate': serializer.toJson<String>(workoutDate),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'stepCount': serializer.toJson<int?>(stepCount),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  WorkoutRow copyWith({
    int? id,
    String? workoutType,
    String? workoutDate,
    int? durationMinutes,
    Value<int?> durationSeconds = const Value.absent(),
    Value<int?> stepCount = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    String? createdAt,
    String? updatedAt,
  }) => WorkoutRow(
    id: id ?? this.id,
    workoutType: workoutType ?? this.workoutType,
    workoutDate: workoutDate ?? this.workoutDate,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    stepCount: stepCount.present ? stepCount.value : this.stepCount,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WorkoutRow copyWithCompanion(WorkoutsTableCompanion data) {
    return WorkoutRow(
      id: data.id.present ? data.id.value : this.id,
      workoutType: data.workoutType.present
          ? data.workoutType.value
          : this.workoutType,
      workoutDate: data.workoutDate.present
          ? data.workoutDate.value
          : this.workoutDate,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutRow(')
          ..write('id: $id, ')
          ..write('workoutType: $workoutType, ')
          ..write('workoutDate: $workoutDate, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('stepCount: $stepCount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutType,
    workoutDate,
    durationMinutes,
    durationSeconds,
    stepCount,
    notes,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutRow &&
          other.id == this.id &&
          other.workoutType == this.workoutType &&
          other.workoutDate == this.workoutDate &&
          other.durationMinutes == this.durationMinutes &&
          other.durationSeconds == this.durationSeconds &&
          other.stepCount == this.stepCount &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WorkoutsTableCompanion extends UpdateCompanion<WorkoutRow> {
  final Value<int> id;
  final Value<String> workoutType;
  final Value<String> workoutDate;
  final Value<int> durationMinutes;
  final Value<int?> durationSeconds;
  final Value<int?> stepCount;
  final Value<String?> notes;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const WorkoutsTableCompanion({
    this.id = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.workoutDate = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  WorkoutsTableCompanion.insert({
    this.id = const Value.absent(),
    required String workoutType,
    required String workoutDate,
    required int durationMinutes,
    this.durationSeconds = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.notes = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : workoutType = Value(workoutType),
       workoutDate = Value(workoutDate),
       durationMinutes = Value(durationMinutes),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WorkoutRow> custom({
    Expression<int>? id,
    Expression<String>? workoutType,
    Expression<String>? workoutDate,
    Expression<int>? durationMinutes,
    Expression<int>? durationSeconds,
    Expression<int>? stepCount,
    Expression<String>? notes,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutType != null) 'workout_type': workoutType,
      if (workoutDate != null) 'workout_date': workoutDate,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (stepCount != null) 'step_count': stepCount,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  WorkoutsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? workoutType,
    Value<String>? workoutDate,
    Value<int>? durationMinutes,
    Value<int?>? durationSeconds,
    Value<int?>? stepCount,
    Value<String?>? notes,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return WorkoutsTableCompanion(
      id: id ?? this.id,
      workoutType: workoutType ?? this.workoutType,
      workoutDate: workoutDate ?? this.workoutDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      stepCount: stepCount ?? this.stepCount,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (workoutType.present) {
      map['workout_type'] = Variable<String>(workoutType.value);
    }
    if (workoutDate.present) {
      map['workout_date'] = Variable<String>(workoutDate.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutsTableCompanion(')
          ..write('id: $id, ')
          ..write('workoutType: $workoutType, ')
          ..write('workoutDate: $workoutDate, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('stepCount: $stepCount, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FitnessGoalsTableTable extends FitnessGoalsTable
    with TableInfo<$FitnessGoalsTableTable, FitnessGoalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FitnessGoalsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyStepGoalMeta = const VerificationMeta(
    'dailyStepGoal',
  );
  @override
  late final GeneratedColumn<int> dailyStepGoal = GeneratedColumn<int>(
    'daily_step_goal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyWorkoutMinutesGoalMeta =
      const VerificationMeta('dailyWorkoutMinutesGoal');
  @override
  late final GeneratedColumn<int> dailyWorkoutMinutesGoal =
      GeneratedColumn<int>(
        'daily_workout_minutes_goal',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyStepGoal,
    dailyWorkoutMinutesGoal,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fitness_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<FitnessGoalRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('daily_step_goal')) {
      context.handle(
        _dailyStepGoalMeta,
        dailyStepGoal.isAcceptableOrUnknown(
          data['daily_step_goal']!,
          _dailyStepGoalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyStepGoalMeta);
    }
    if (data.containsKey('daily_workout_minutes_goal')) {
      context.handle(
        _dailyWorkoutMinutesGoalMeta,
        dailyWorkoutMinutesGoal.isAcceptableOrUnknown(
          data['daily_workout_minutes_goal']!,
          _dailyWorkoutMinutesGoalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyWorkoutMinutesGoalMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FitnessGoalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FitnessGoalRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dailyStepGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_step_goal'],
      )!,
      dailyWorkoutMinutesGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_workout_minutes_goal'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FitnessGoalsTableTable createAlias(String alias) {
    return $FitnessGoalsTableTable(attachedDatabase, alias);
  }
}

class FitnessGoalRow extends DataClass implements Insertable<FitnessGoalRow> {
  final int id;
  final int dailyStepGoal;
  final int dailyWorkoutMinutesGoal;
  final String updatedAt;
  const FitnessGoalRow({
    required this.id,
    required this.dailyStepGoal,
    required this.dailyWorkoutMinutesGoal,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['daily_step_goal'] = Variable<int>(dailyStepGoal);
    map['daily_workout_minutes_goal'] = Variable<int>(dailyWorkoutMinutesGoal);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  FitnessGoalsTableCompanion toCompanion(bool nullToAbsent) {
    return FitnessGoalsTableCompanion(
      id: Value(id),
      dailyStepGoal: Value(dailyStepGoal),
      dailyWorkoutMinutesGoal: Value(dailyWorkoutMinutesGoal),
      updatedAt: Value(updatedAt),
    );
  }

  factory FitnessGoalRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FitnessGoalRow(
      id: serializer.fromJson<int>(json['id']),
      dailyStepGoal: serializer.fromJson<int>(json['dailyStepGoal']),
      dailyWorkoutMinutesGoal: serializer.fromJson<int>(
        json['dailyWorkoutMinutesGoal'],
      ),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dailyStepGoal': serializer.toJson<int>(dailyStepGoal),
      'dailyWorkoutMinutesGoal': serializer.toJson<int>(
        dailyWorkoutMinutesGoal,
      ),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  FitnessGoalRow copyWith({
    int? id,
    int? dailyStepGoal,
    int? dailyWorkoutMinutesGoal,
    String? updatedAt,
  }) => FitnessGoalRow(
    id: id ?? this.id,
    dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
    dailyWorkoutMinutesGoal:
        dailyWorkoutMinutesGoal ?? this.dailyWorkoutMinutesGoal,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FitnessGoalRow copyWithCompanion(FitnessGoalsTableCompanion data) {
    return FitnessGoalRow(
      id: data.id.present ? data.id.value : this.id,
      dailyStepGoal: data.dailyStepGoal.present
          ? data.dailyStepGoal.value
          : this.dailyStepGoal,
      dailyWorkoutMinutesGoal: data.dailyWorkoutMinutesGoal.present
          ? data.dailyWorkoutMinutesGoal.value
          : this.dailyWorkoutMinutesGoal,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FitnessGoalRow(')
          ..write('id: $id, ')
          ..write('dailyStepGoal: $dailyStepGoal, ')
          ..write('dailyWorkoutMinutesGoal: $dailyWorkoutMinutesGoal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dailyStepGoal, dailyWorkoutMinutesGoal, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FitnessGoalRow &&
          other.id == this.id &&
          other.dailyStepGoal == this.dailyStepGoal &&
          other.dailyWorkoutMinutesGoal == this.dailyWorkoutMinutesGoal &&
          other.updatedAt == this.updatedAt);
}

class FitnessGoalsTableCompanion extends UpdateCompanion<FitnessGoalRow> {
  final Value<int> id;
  final Value<int> dailyStepGoal;
  final Value<int> dailyWorkoutMinutesGoal;
  final Value<String> updatedAt;
  const FitnessGoalsTableCompanion({
    this.id = const Value.absent(),
    this.dailyStepGoal = const Value.absent(),
    this.dailyWorkoutMinutesGoal = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  FitnessGoalsTableCompanion.insert({
    this.id = const Value.absent(),
    required int dailyStepGoal,
    required int dailyWorkoutMinutesGoal,
    required String updatedAt,
  }) : dailyStepGoal = Value(dailyStepGoal),
       dailyWorkoutMinutesGoal = Value(dailyWorkoutMinutesGoal),
       updatedAt = Value(updatedAt);
  static Insertable<FitnessGoalRow> custom({
    Expression<int>? id,
    Expression<int>? dailyStepGoal,
    Expression<int>? dailyWorkoutMinutesGoal,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyStepGoal != null) 'daily_step_goal': dailyStepGoal,
      if (dailyWorkoutMinutesGoal != null)
        'daily_workout_minutes_goal': dailyWorkoutMinutesGoal,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  FitnessGoalsTableCompanion copyWith({
    Value<int>? id,
    Value<int>? dailyStepGoal,
    Value<int>? dailyWorkoutMinutesGoal,
    Value<String>? updatedAt,
  }) {
    return FitnessGoalsTableCompanion(
      id: id ?? this.id,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      dailyWorkoutMinutesGoal:
          dailyWorkoutMinutesGoal ?? this.dailyWorkoutMinutesGoal,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dailyStepGoal.present) {
      map['daily_step_goal'] = Variable<int>(dailyStepGoal.value);
    }
    if (dailyWorkoutMinutesGoal.present) {
      map['daily_workout_minutes_goal'] = Variable<int>(
        dailyWorkoutMinutesGoal.value,
      );
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FitnessGoalsTableCompanion(')
          ..write('id: $id, ')
          ..write('dailyStepGoal: $dailyStepGoal, ')
          ..write('dailyWorkoutMinutesGoal: $dailyWorkoutMinutesGoal, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingKeyMeta = const VerificationMeta(
    'settingKey',
  );
  @override
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
    'setting_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingValueMeta = const VerificationMeta(
    'settingValue',
  );
  @override
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
    'setting_value',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_key')) {
      context.handle(
        _settingKeyMeta,
        settingKey.isAcceptableOrUnknown(data['setting_key']!, _settingKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('setting_value')) {
      context.handle(
        _settingValueMeta,
        settingValue.isAcceptableOrUnknown(
          data['setting_value']!,
          _settingValueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      settingKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_key'],
      )!,
      settingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_value'],
      ),
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String settingKey;
  final String? settingValue;
  const AppSettingRow({required this.settingKey, this.settingValue});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_key'] = Variable<String>(settingKey);
    if (!nullToAbsent || settingValue != null) {
      map['setting_value'] = Variable<String>(settingValue);
    }
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      settingKey: Value(settingKey),
      settingValue: settingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(settingValue),
    );
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      settingKey: serializer.fromJson<String>(json['settingKey']),
      settingValue: serializer.fromJson<String?>(json['settingValue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingKey': serializer.toJson<String>(settingKey),
      'settingValue': serializer.toJson<String?>(settingValue),
    };
  }

  AppSettingRow copyWith({
    String? settingKey,
    Value<String?> settingValue = const Value.absent(),
  }) => AppSettingRow(
    settingKey: settingKey ?? this.settingKey,
    settingValue: settingValue.present ? settingValue.value : this.settingValue,
  );
  AppSettingRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingRow(
      settingKey: data.settingKey.present
          ? data.settingKey.value
          : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> settingKey;
  final Value<String?> settingValue;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String settingKey,
    this.settingValue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : settingKey = Value(settingKey);
  static Insertable<AppSettingRow> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'setting_key': settingKey,
      if (settingValue != null) 'setting_value': settingValue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? settingKey,
    Value<String?>? settingValue,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (settingValue.present) {
      map['setting_value'] = Variable<String>(settingValue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RunningSessionsTableTable extends RunningSessionsTable
    with TableInfo<$RunningSessionsTableTable, RunningSessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RunningSessionsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<String> startedAt = GeneratedColumn<String>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedElapsedMsMeta = const VerificationMeta(
    'startedElapsedMs',
  );
  @override
  late final GeneratedColumn<int> startedElapsedMs = GeneratedColumn<int>(
    'started_elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accumulatedMsMeta = const VerificationMeta(
    'accumulatedMs',
  );
  @override
  late final GeneratedColumn<int> accumulatedMs = GeneratedColumn<int>(
    'accumulated_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _lastResumedElapsedMsMeta =
      const VerificationMeta('lastResumedElapsedMs');
  @override
  late final GeneratedColumn<int> lastResumedElapsedMs = GeneratedColumn<int>(
    'last_resumed_elapsed_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepCountMeta = const VerificationMeta(
    'stepCount',
  );
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
    'step_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(0),
  );
  static const VerificationMeta _startRawStepsMeta = const VerificationMeta(
    'startRawSteps',
  );
  @override
  late final GeneratedColumn<int> startRawSteps = GeneratedColumn<int>(
    'start_raw_steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastRawStepsMeta = const VerificationMeta(
    'lastRawSteps',
  );
  @override
  late final GeneratedColumn<int> lastRawSteps = GeneratedColumn<int>(
    'last_raw_steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bootCountMeta = const VerificationMeta(
    'bootCount',
  );
  @override
  late final GeneratedColumn<int> bootCount = GeneratedColumn<int>(
    'boot_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant<int>(-1),
  );
  static const VerificationMeta _interruptedMeta = const VerificationMeta(
    'interrupted',
  );
  @override
  late final GeneratedColumn<bool> interrupted = GeneratedColumn<bool>(
    'interrupted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("interrupted" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<String> createdAt = GeneratedColumn<String>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    status,
    startedAt,
    startedElapsedMs,
    accumulatedMs,
    durationMs,
    lastResumedElapsedMs,
    stepCount,
    startRawSteps,
    lastRawSteps,
    bootCount,
    interrupted,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'running_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RunningSessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('started_elapsed_ms')) {
      context.handle(
        _startedElapsedMsMeta,
        startedElapsedMs.isAcceptableOrUnknown(
          data['started_elapsed_ms']!,
          _startedElapsedMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startedElapsedMsMeta);
    }
    if (data.containsKey('accumulated_ms')) {
      context.handle(
        _accumulatedMsMeta,
        accumulatedMs.isAcceptableOrUnknown(
          data['accumulated_ms']!,
          _accumulatedMsMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('last_resumed_elapsed_ms')) {
      context.handle(
        _lastResumedElapsedMsMeta,
        lastResumedElapsedMs.isAcceptableOrUnknown(
          data['last_resumed_elapsed_ms']!,
          _lastResumedElapsedMsMeta,
        ),
      );
    }
    if (data.containsKey('step_count')) {
      context.handle(
        _stepCountMeta,
        stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta),
      );
    }
    if (data.containsKey('start_raw_steps')) {
      context.handle(
        _startRawStepsMeta,
        startRawSteps.isAcceptableOrUnknown(
          data['start_raw_steps']!,
          _startRawStepsMeta,
        ),
      );
    }
    if (data.containsKey('last_raw_steps')) {
      context.handle(
        _lastRawStepsMeta,
        lastRawSteps.isAcceptableOrUnknown(
          data['last_raw_steps']!,
          _lastRawStepsMeta,
        ),
      );
    }
    if (data.containsKey('boot_count')) {
      context.handle(
        _bootCountMeta,
        bootCount.isAcceptableOrUnknown(data['boot_count']!, _bootCountMeta),
      );
    }
    if (data.containsKey('interrupted')) {
      context.handle(
        _interruptedMeta,
        interrupted.isAcceptableOrUnknown(
          data['interrupted']!,
          _interruptedMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RunningSessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RunningSessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}started_at'],
      )!,
      startedElapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}started_elapsed_ms'],
      )!,
      accumulatedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}accumulated_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      lastResumedElapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_resumed_elapsed_ms'],
      ),
      stepCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_count'],
      )!,
      startRawSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_raw_steps'],
      ),
      lastRawSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_raw_steps'],
      ),
      bootCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}boot_count'],
      )!,
      interrupted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}interrupted'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $RunningSessionsTableTable createAlias(String alias) {
    return $RunningSessionsTableTable(attachedDatabase, alias);
  }
}

class RunningSessionRow extends DataClass
    implements Insertable<RunningSessionRow> {
  final int id;
  final String status;
  final String startedAt;
  final int startedElapsedMs;
  final int accumulatedMs;
  final int durationMs;
  final int? lastResumedElapsedMs;
  final int stepCount;
  final int? startRawSteps;
  final int? lastRawSteps;
  final int bootCount;
  final bool interrupted;
  final String createdAt;
  final String updatedAt;
  const RunningSessionRow({
    required this.id,
    required this.status,
    required this.startedAt,
    required this.startedElapsedMs,
    required this.accumulatedMs,
    required this.durationMs,
    this.lastResumedElapsedMs,
    required this.stepCount,
    this.startRawSteps,
    this.lastRawSteps,
    required this.bootCount,
    required this.interrupted,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<String>(startedAt);
    map['started_elapsed_ms'] = Variable<int>(startedElapsedMs);
    map['accumulated_ms'] = Variable<int>(accumulatedMs);
    map['duration_ms'] = Variable<int>(durationMs);
    if (!nullToAbsent || lastResumedElapsedMs != null) {
      map['last_resumed_elapsed_ms'] = Variable<int>(lastResumedElapsedMs);
    }
    map['step_count'] = Variable<int>(stepCount);
    if (!nullToAbsent || startRawSteps != null) {
      map['start_raw_steps'] = Variable<int>(startRawSteps);
    }
    if (!nullToAbsent || lastRawSteps != null) {
      map['last_raw_steps'] = Variable<int>(lastRawSteps);
    }
    map['boot_count'] = Variable<int>(bootCount);
    map['interrupted'] = Variable<bool>(interrupted);
    map['created_at'] = Variable<String>(createdAt);
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  RunningSessionsTableCompanion toCompanion(bool nullToAbsent) {
    return RunningSessionsTableCompanion(
      id: Value(id),
      status: Value(status),
      startedAt: Value(startedAt),
      startedElapsedMs: Value(startedElapsedMs),
      accumulatedMs: Value(accumulatedMs),
      durationMs: Value(durationMs),
      lastResumedElapsedMs: lastResumedElapsedMs == null && nullToAbsent
          ? const Value.absent()
          : Value(lastResumedElapsedMs),
      stepCount: Value(stepCount),
      startRawSteps: startRawSteps == null && nullToAbsent
          ? const Value.absent()
          : Value(startRawSteps),
      lastRawSteps: lastRawSteps == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRawSteps),
      bootCount: Value(bootCount),
      interrupted: Value(interrupted),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory RunningSessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RunningSessionRow(
      id: serializer.fromJson<int>(json['id']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<String>(json['startedAt']),
      startedElapsedMs: serializer.fromJson<int>(json['startedElapsedMs']),
      accumulatedMs: serializer.fromJson<int>(json['accumulatedMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      lastResumedElapsedMs: serializer.fromJson<int?>(
        json['lastResumedElapsedMs'],
      ),
      stepCount: serializer.fromJson<int>(json['stepCount']),
      startRawSteps: serializer.fromJson<int?>(json['startRawSteps']),
      lastRawSteps: serializer.fromJson<int?>(json['lastRawSteps']),
      bootCount: serializer.fromJson<int>(json['bootCount']),
      interrupted: serializer.fromJson<bool>(json['interrupted']),
      createdAt: serializer.fromJson<String>(json['createdAt']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<String>(startedAt),
      'startedElapsedMs': serializer.toJson<int>(startedElapsedMs),
      'accumulatedMs': serializer.toJson<int>(accumulatedMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'lastResumedElapsedMs': serializer.toJson<int?>(lastResumedElapsedMs),
      'stepCount': serializer.toJson<int>(stepCount),
      'startRawSteps': serializer.toJson<int?>(startRawSteps),
      'lastRawSteps': serializer.toJson<int?>(lastRawSteps),
      'bootCount': serializer.toJson<int>(bootCount),
      'interrupted': serializer.toJson<bool>(interrupted),
      'createdAt': serializer.toJson<String>(createdAt),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  RunningSessionRow copyWith({
    int? id,
    String? status,
    String? startedAt,
    int? startedElapsedMs,
    int? accumulatedMs,
    int? durationMs,
    Value<int?> lastResumedElapsedMs = const Value.absent(),
    int? stepCount,
    Value<int?> startRawSteps = const Value.absent(),
    Value<int?> lastRawSteps = const Value.absent(),
    int? bootCount,
    bool? interrupted,
    String? createdAt,
    String? updatedAt,
  }) => RunningSessionRow(
    id: id ?? this.id,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    startedElapsedMs: startedElapsedMs ?? this.startedElapsedMs,
    accumulatedMs: accumulatedMs ?? this.accumulatedMs,
    durationMs: durationMs ?? this.durationMs,
    lastResumedElapsedMs: lastResumedElapsedMs.present
        ? lastResumedElapsedMs.value
        : this.lastResumedElapsedMs,
    stepCount: stepCount ?? this.stepCount,
    startRawSteps: startRawSteps.present
        ? startRawSteps.value
        : this.startRawSteps,
    lastRawSteps: lastRawSteps.present ? lastRawSteps.value : this.lastRawSteps,
    bootCount: bootCount ?? this.bootCount,
    interrupted: interrupted ?? this.interrupted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RunningSessionRow copyWithCompanion(RunningSessionsTableCompanion data) {
    return RunningSessionRow(
      id: data.id.present ? data.id.value : this.id,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      startedElapsedMs: data.startedElapsedMs.present
          ? data.startedElapsedMs.value
          : this.startedElapsedMs,
      accumulatedMs: data.accumulatedMs.present
          ? data.accumulatedMs.value
          : this.accumulatedMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      lastResumedElapsedMs: data.lastResumedElapsedMs.present
          ? data.lastResumedElapsedMs.value
          : this.lastResumedElapsedMs,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      startRawSteps: data.startRawSteps.present
          ? data.startRawSteps.value
          : this.startRawSteps,
      lastRawSteps: data.lastRawSteps.present
          ? data.lastRawSteps.value
          : this.lastRawSteps,
      bootCount: data.bootCount.present ? data.bootCount.value : this.bootCount,
      interrupted: data.interrupted.present
          ? data.interrupted.value
          : this.interrupted,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RunningSessionRow(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('startedElapsedMs: $startedElapsedMs, ')
          ..write('accumulatedMs: $accumulatedMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastResumedElapsedMs: $lastResumedElapsedMs, ')
          ..write('stepCount: $stepCount, ')
          ..write('startRawSteps: $startRawSteps, ')
          ..write('lastRawSteps: $lastRawSteps, ')
          ..write('bootCount: $bootCount, ')
          ..write('interrupted: $interrupted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    status,
    startedAt,
    startedElapsedMs,
    accumulatedMs,
    durationMs,
    lastResumedElapsedMs,
    stepCount,
    startRawSteps,
    lastRawSteps,
    bootCount,
    interrupted,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RunningSessionRow &&
          other.id == this.id &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.startedElapsedMs == this.startedElapsedMs &&
          other.accumulatedMs == this.accumulatedMs &&
          other.durationMs == this.durationMs &&
          other.lastResumedElapsedMs == this.lastResumedElapsedMs &&
          other.stepCount == this.stepCount &&
          other.startRawSteps == this.startRawSteps &&
          other.lastRawSteps == this.lastRawSteps &&
          other.bootCount == this.bootCount &&
          other.interrupted == this.interrupted &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class RunningSessionsTableCompanion extends UpdateCompanion<RunningSessionRow> {
  final Value<int> id;
  final Value<String> status;
  final Value<String> startedAt;
  final Value<int> startedElapsedMs;
  final Value<int> accumulatedMs;
  final Value<int> durationMs;
  final Value<int?> lastResumedElapsedMs;
  final Value<int> stepCount;
  final Value<int?> startRawSteps;
  final Value<int?> lastRawSteps;
  final Value<int> bootCount;
  final Value<bool> interrupted;
  final Value<String> createdAt;
  final Value<String> updatedAt;
  const RunningSessionsTableCompanion({
    this.id = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.startedElapsedMs = const Value.absent(),
    this.accumulatedMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastResumedElapsedMs = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.startRawSteps = const Value.absent(),
    this.lastRawSteps = const Value.absent(),
    this.bootCount = const Value.absent(),
    this.interrupted = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  RunningSessionsTableCompanion.insert({
    this.id = const Value.absent(),
    required String status,
    required String startedAt,
    required int startedElapsedMs,
    this.accumulatedMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.lastResumedElapsedMs = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.startRawSteps = const Value.absent(),
    this.lastRawSteps = const Value.absent(),
    this.bootCount = const Value.absent(),
    this.interrupted = const Value.absent(),
    required String createdAt,
    required String updatedAt,
  }) : status = Value(status),
       startedAt = Value(startedAt),
       startedElapsedMs = Value(startedElapsedMs),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<RunningSessionRow> custom({
    Expression<int>? id,
    Expression<String>? status,
    Expression<String>? startedAt,
    Expression<int>? startedElapsedMs,
    Expression<int>? accumulatedMs,
    Expression<int>? durationMs,
    Expression<int>? lastResumedElapsedMs,
    Expression<int>? stepCount,
    Expression<int>? startRawSteps,
    Expression<int>? lastRawSteps,
    Expression<int>? bootCount,
    Expression<bool>? interrupted,
    Expression<String>? createdAt,
    Expression<String>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (startedElapsedMs != null) 'started_elapsed_ms': startedElapsedMs,
      if (accumulatedMs != null) 'accumulated_ms': accumulatedMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (lastResumedElapsedMs != null)
        'last_resumed_elapsed_ms': lastResumedElapsedMs,
      if (stepCount != null) 'step_count': stepCount,
      if (startRawSteps != null) 'start_raw_steps': startRawSteps,
      if (lastRawSteps != null) 'last_raw_steps': lastRawSteps,
      if (bootCount != null) 'boot_count': bootCount,
      if (interrupted != null) 'interrupted': interrupted,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  RunningSessionsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? status,
    Value<String>? startedAt,
    Value<int>? startedElapsedMs,
    Value<int>? accumulatedMs,
    Value<int>? durationMs,
    Value<int?>? lastResumedElapsedMs,
    Value<int>? stepCount,
    Value<int?>? startRawSteps,
    Value<int?>? lastRawSteps,
    Value<int>? bootCount,
    Value<bool>? interrupted,
    Value<String>? createdAt,
    Value<String>? updatedAt,
  }) {
    return RunningSessionsTableCompanion(
      id: id ?? this.id,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      startedElapsedMs: startedElapsedMs ?? this.startedElapsedMs,
      accumulatedMs: accumulatedMs ?? this.accumulatedMs,
      durationMs: durationMs ?? this.durationMs,
      lastResumedElapsedMs: lastResumedElapsedMs ?? this.lastResumedElapsedMs,
      stepCount: stepCount ?? this.stepCount,
      startRawSteps: startRawSteps ?? this.startRawSteps,
      lastRawSteps: lastRawSteps ?? this.lastRawSteps,
      bootCount: bootCount ?? this.bootCount,
      interrupted: interrupted ?? this.interrupted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<String>(startedAt.value);
    }
    if (startedElapsedMs.present) {
      map['started_elapsed_ms'] = Variable<int>(startedElapsedMs.value);
    }
    if (accumulatedMs.present) {
      map['accumulated_ms'] = Variable<int>(accumulatedMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (lastResumedElapsedMs.present) {
      map['last_resumed_elapsed_ms'] = Variable<int>(
        lastResumedElapsedMs.value,
      );
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (startRawSteps.present) {
      map['start_raw_steps'] = Variable<int>(startRawSteps.value);
    }
    if (lastRawSteps.present) {
      map['last_raw_steps'] = Variable<int>(lastRawSteps.value);
    }
    if (bootCount.present) {
      map['boot_count'] = Variable<int>(bootCount.value);
    }
    if (interrupted.present) {
      map['interrupted'] = Variable<bool>(interrupted.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<String>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RunningSessionsTableCompanion(')
          ..write('id: $id, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('startedElapsedMs: $startedElapsedMs, ')
          ..write('accumulatedMs: $accumulatedMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('lastResumedElapsedMs: $lastResumedElapsedMs, ')
          ..write('stepCount: $stepCount, ')
          ..write('startRawSteps: $startRawSteps, ')
          ..write('lastRawSteps: $lastRawSteps, ')
          ..write('bootCount: $bootCount, ')
          ..write('interrupted: $interrupted, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$MotionfitDatabase extends GeneratedDatabase {
  _$MotionfitDatabase(QueryExecutor e) : super(e);
  $MotionfitDatabaseManager get managers => $MotionfitDatabaseManager(this);
  late final $DailyStepsTableTable dailyStepsTable = $DailyStepsTableTable(
    this,
  );
  late final $WorkoutsTableTable workoutsTable = $WorkoutsTableTable(this);
  late final $FitnessGoalsTableTable fitnessGoalsTable =
      $FitnessGoalsTableTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $RunningSessionsTableTable runningSessionsTable =
      $RunningSessionsTableTable(this);
  late final Index indexDailyStepsActivityDate = Index(
    'index_daily_steps_activity_date',
    'CREATE UNIQUE INDEX index_daily_steps_activity_date ON daily_steps (activity_date)',
  );
  late final Index indexWorkoutsWorkoutDate = Index(
    'index_workouts_workout_date',
    'CREATE INDEX index_workouts_workout_date ON workouts (workout_date)',
  );
  late final Index indexWorkoutsWorkoutType = Index(
    'index_workouts_workout_type',
    'CREATE INDEX index_workouts_workout_type ON workouts (workout_type)',
  );
  late final DailyStepsDao dailyStepsDao = DailyStepsDao(
    this as MotionfitDatabase,
  );
  late final WorkoutDao workoutDao = WorkoutDao(this as MotionfitDatabase);
  late final FitnessGoalDao fitnessGoalDao = FitnessGoalDao(
    this as MotionfitDatabase,
  );
  late final AppSettingsDao appSettingsDao = AppSettingsDao(
    this as MotionfitDatabase,
  );
  late final RunningSessionDao runningSessionDao = RunningSessionDao(
    this as MotionfitDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dailyStepsTable,
    workoutsTable,
    fitnessGoalsTable,
    appSettingsTable,
    runningSessionsTable,
    indexDailyStepsActivityDate,
    indexWorkoutsWorkoutDate,
    indexWorkoutsWorkoutType,
  ];
}

typedef $$DailyStepsTableTableCreateCompanionBuilder =
    DailyStepsTableCompanion Function({
      Value<int> id,
      required String activityDate,
      Value<int> steps,
      Value<String> source,
      Value<int?> lastRawSensor,
      required String createdAt,
      required String updatedAt,
    });
typedef $$DailyStepsTableTableUpdateCompanionBuilder =
    DailyStepsTableCompanion Function({
      Value<int> id,
      Value<String> activityDate,
      Value<int> steps,
      Value<String> source,
      Value<int?> lastRawSensor,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$DailyStepsTableTableFilterComposer
    extends Composer<_$MotionfitDatabase, $DailyStepsTableTable> {
  $$DailyStepsTableTableFilterComposer({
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

  ColumnFilters<String> get activityDate => $composableBuilder(
    column: $table.activityDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRawSensor => $composableBuilder(
    column: $table.lastRawSensor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStepsTableTableOrderingComposer
    extends Composer<_$MotionfitDatabase, $DailyStepsTableTable> {
  $$DailyStepsTableTableOrderingComposer({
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

  ColumnOrderings<String> get activityDate => $composableBuilder(
    column: $table.activityDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get steps => $composableBuilder(
    column: $table.steps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRawSensor => $composableBuilder(
    column: $table.lastRawSensor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStepsTableTableAnnotationComposer
    extends Composer<_$MotionfitDatabase, $DailyStepsTableTable> {
  $$DailyStepsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activityDate => $composableBuilder(
    column: $table.activityDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get steps =>
      $composableBuilder(column: $table.steps, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get lastRawSensor => $composableBuilder(
    column: $table.lastRawSensor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyStepsTableTableTableManager
    extends
        RootTableManager<
          _$MotionfitDatabase,
          $DailyStepsTableTable,
          DailyStepsRow,
          $$DailyStepsTableTableFilterComposer,
          $$DailyStepsTableTableOrderingComposer,
          $$DailyStepsTableTableAnnotationComposer,
          $$DailyStepsTableTableCreateCompanionBuilder,
          $$DailyStepsTableTableUpdateCompanionBuilder,
          (
            DailyStepsRow,
            BaseReferences<
              _$MotionfitDatabase,
              $DailyStepsTableTable,
              DailyStepsRow
            >,
          ),
          DailyStepsRow,
          PrefetchHooks Function()
        > {
  $$DailyStepsTableTableTableManager(
    _$MotionfitDatabase db,
    $DailyStepsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStepsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStepsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStepsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityDate = const Value.absent(),
                Value<int> steps = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> lastRawSensor = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => DailyStepsTableCompanion(
                id: id,
                activityDate: activityDate,
                steps: steps,
                source: source,
                lastRawSensor: lastRawSensor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String activityDate,
                Value<int> steps = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> lastRawSensor = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => DailyStepsTableCompanion.insert(
                id: id,
                activityDate: activityDate,
                steps: steps,
                source: source,
                lastRawSensor: lastRawSensor,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyStepsTableTable, DailyStepsRow>(table),
                  BaseReferences<
                    _$MotionfitDatabase,
                    $DailyStepsTableTable,
                    DailyStepsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStepsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MotionfitDatabase,
      $DailyStepsTableTable,
      DailyStepsRow,
      $$DailyStepsTableTableFilterComposer,
      $$DailyStepsTableTableOrderingComposer,
      $$DailyStepsTableTableAnnotationComposer,
      $$DailyStepsTableTableCreateCompanionBuilder,
      $$DailyStepsTableTableUpdateCompanionBuilder,
      (
        DailyStepsRow,
        BaseReferences<
          _$MotionfitDatabase,
          $DailyStepsTableTable,
          DailyStepsRow
        >,
      ),
      DailyStepsRow,
      PrefetchHooks Function()
    >;
typedef $$WorkoutsTableTableCreateCompanionBuilder =
    WorkoutsTableCompanion Function({
      Value<int> id,
      required String workoutType,
      required String workoutDate,
      required int durationMinutes,
      Value<int?> durationSeconds,
      Value<int?> stepCount,
      Value<String?> notes,
      required String createdAt,
      required String updatedAt,
    });
typedef $$WorkoutsTableTableUpdateCompanionBuilder =
    WorkoutsTableCompanion Function({
      Value<int> id,
      Value<String> workoutType,
      Value<String> workoutDate,
      Value<int> durationMinutes,
      Value<int?> durationSeconds,
      Value<int?> stepCount,
      Value<String?> notes,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$WorkoutsTableTableFilterComposer
    extends Composer<_$MotionfitDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableFilterComposer({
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

  ColumnFilters<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutDate => $composableBuilder(
    column: $table.workoutDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutsTableTableOrderingComposer
    extends Composer<_$MotionfitDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableOrderingComposer({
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

  ColumnOrderings<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutDate => $composableBuilder(
    column: $table.workoutDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutsTableTableAnnotationComposer
    extends Composer<_$MotionfitDatabase, $WorkoutsTableTable> {
  $$WorkoutsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get workoutDate => $composableBuilder(
    column: $table.workoutDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WorkoutsTableTableTableManager
    extends
        RootTableManager<
          _$MotionfitDatabase,
          $WorkoutsTableTable,
          WorkoutRow,
          $$WorkoutsTableTableFilterComposer,
          $$WorkoutsTableTableOrderingComposer,
          $$WorkoutsTableTableAnnotationComposer,
          $$WorkoutsTableTableCreateCompanionBuilder,
          $$WorkoutsTableTableUpdateCompanionBuilder,
          (
            WorkoutRow,
            BaseReferences<
              _$MotionfitDatabase,
              $WorkoutsTableTable,
              WorkoutRow
            >,
          ),
          WorkoutRow,
          PrefetchHooks Function()
        > {
  $$WorkoutsTableTableTableManager(
    _$MotionfitDatabase db,
    $WorkoutsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> workoutType = const Value.absent(),
                Value<String> workoutDate = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<int?> stepCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => WorkoutsTableCompanion(
                id: id,
                workoutType: workoutType,
                workoutDate: workoutDate,
                durationMinutes: durationMinutes,
                durationSeconds: durationSeconds,
                stepCount: stepCount,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String workoutType,
                required String workoutDate,
                required int durationMinutes,
                Value<int?> durationSeconds = const Value.absent(),
                Value<int?> stepCount = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => WorkoutsTableCompanion.insert(
                id: id,
                workoutType: workoutType,
                workoutDate: workoutDate,
                durationMinutes: durationMinutes,
                durationSeconds: durationSeconds,
                stepCount: stepCount,
                notes: notes,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutsTableTable, WorkoutRow>(table),
                  BaseReferences<
                    _$MotionfitDatabase,
                    $WorkoutsTableTable,
                    WorkoutRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MotionfitDatabase,
      $WorkoutsTableTable,
      WorkoutRow,
      $$WorkoutsTableTableFilterComposer,
      $$WorkoutsTableTableOrderingComposer,
      $$WorkoutsTableTableAnnotationComposer,
      $$WorkoutsTableTableCreateCompanionBuilder,
      $$WorkoutsTableTableUpdateCompanionBuilder,
      (
        WorkoutRow,
        BaseReferences<_$MotionfitDatabase, $WorkoutsTableTable, WorkoutRow>,
      ),
      WorkoutRow,
      PrefetchHooks Function()
    >;
typedef $$FitnessGoalsTableTableCreateCompanionBuilder =
    FitnessGoalsTableCompanion Function({
      Value<int> id,
      required int dailyStepGoal,
      required int dailyWorkoutMinutesGoal,
      required String updatedAt,
    });
typedef $$FitnessGoalsTableTableUpdateCompanionBuilder =
    FitnessGoalsTableCompanion Function({
      Value<int> id,
      Value<int> dailyStepGoal,
      Value<int> dailyWorkoutMinutesGoal,
      Value<String> updatedAt,
    });

class $$FitnessGoalsTableTableFilterComposer
    extends Composer<_$MotionfitDatabase, $FitnessGoalsTableTable> {
  $$FitnessGoalsTableTableFilterComposer({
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

  ColumnFilters<int> get dailyStepGoal => $composableBuilder(
    column: $table.dailyStepGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyWorkoutMinutesGoal => $composableBuilder(
    column: $table.dailyWorkoutMinutesGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FitnessGoalsTableTableOrderingComposer
    extends Composer<_$MotionfitDatabase, $FitnessGoalsTableTable> {
  $$FitnessGoalsTableTableOrderingComposer({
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

  ColumnOrderings<int> get dailyStepGoal => $composableBuilder(
    column: $table.dailyStepGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyWorkoutMinutesGoal => $composableBuilder(
    column: $table.dailyWorkoutMinutesGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FitnessGoalsTableTableAnnotationComposer
    extends Composer<_$MotionfitDatabase, $FitnessGoalsTableTable> {
  $$FitnessGoalsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyStepGoal => $composableBuilder(
    column: $table.dailyStepGoal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyWorkoutMinutesGoal => $composableBuilder(
    column: $table.dailyWorkoutMinutesGoal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FitnessGoalsTableTableTableManager
    extends
        RootTableManager<
          _$MotionfitDatabase,
          $FitnessGoalsTableTable,
          FitnessGoalRow,
          $$FitnessGoalsTableTableFilterComposer,
          $$FitnessGoalsTableTableOrderingComposer,
          $$FitnessGoalsTableTableAnnotationComposer,
          $$FitnessGoalsTableTableCreateCompanionBuilder,
          $$FitnessGoalsTableTableUpdateCompanionBuilder,
          (
            FitnessGoalRow,
            BaseReferences<
              _$MotionfitDatabase,
              $FitnessGoalsTableTable,
              FitnessGoalRow
            >,
          ),
          FitnessGoalRow,
          PrefetchHooks Function()
        > {
  $$FitnessGoalsTableTableTableManager(
    _$MotionfitDatabase db,
    $FitnessGoalsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FitnessGoalsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FitnessGoalsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FitnessGoalsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dailyStepGoal = const Value.absent(),
                Value<int> dailyWorkoutMinutesGoal = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => FitnessGoalsTableCompanion(
                id: id,
                dailyStepGoal: dailyStepGoal,
                dailyWorkoutMinutesGoal: dailyWorkoutMinutesGoal,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dailyStepGoal,
                required int dailyWorkoutMinutesGoal,
                required String updatedAt,
              }) => FitnessGoalsTableCompanion.insert(
                id: id,
                dailyStepGoal: dailyStepGoal,
                dailyWorkoutMinutesGoal: dailyWorkoutMinutesGoal,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FitnessGoalsTableTable, FitnessGoalRow>(table),
                  BaseReferences<
                    _$MotionfitDatabase,
                    $FitnessGoalsTableTable,
                    FitnessGoalRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FitnessGoalsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MotionfitDatabase,
      $FitnessGoalsTableTable,
      FitnessGoalRow,
      $$FitnessGoalsTableTableFilterComposer,
      $$FitnessGoalsTableTableOrderingComposer,
      $$FitnessGoalsTableTableAnnotationComposer,
      $$FitnessGoalsTableTableCreateCompanionBuilder,
      $$FitnessGoalsTableTableUpdateCompanionBuilder,
      (
        FitnessGoalRow,
        BaseReferences<
          _$MotionfitDatabase,
          $FitnessGoalsTableTable,
          FitnessGoalRow
        >,
      ),
      FitnessGoalRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String settingKey,
      Value<String?> settingValue,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> settingKey,
      Value<String?> settingValue,
      Value<int> rowid,
    });

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$MotionfitDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$MotionfitDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$MotionfitDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$MotionfitDatabase,
          $AppSettingsTableTable,
          AppSettingRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<
              _$MotionfitDatabase,
              $AppSettingsTableTable,
              AppSettingRow
            >,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableTableManager(
    _$MotionfitDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> settingKey = const Value.absent(),
                Value<String?> settingValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String settingKey,
                Value<String?> settingValue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                settingKey: settingKey,
                settingValue: settingValue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingRow>(table),
                  BaseReferences<
                    _$MotionfitDatabase,
                    $AppSettingsTableTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MotionfitDatabase,
      $AppSettingsTableTable,
      AppSettingRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<
          _$MotionfitDatabase,
          $AppSettingsTableTable,
          AppSettingRow
        >,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$RunningSessionsTableTableCreateCompanionBuilder =
    RunningSessionsTableCompanion Function({
      Value<int> id,
      required String status,
      required String startedAt,
      required int startedElapsedMs,
      Value<int> accumulatedMs,
      Value<int> durationMs,
      Value<int?> lastResumedElapsedMs,
      Value<int> stepCount,
      Value<int?> startRawSteps,
      Value<int?> lastRawSteps,
      Value<int> bootCount,
      Value<bool> interrupted,
      required String createdAt,
      required String updatedAt,
    });
typedef $$RunningSessionsTableTableUpdateCompanionBuilder =
    RunningSessionsTableCompanion Function({
      Value<int> id,
      Value<String> status,
      Value<String> startedAt,
      Value<int> startedElapsedMs,
      Value<int> accumulatedMs,
      Value<int> durationMs,
      Value<int?> lastResumedElapsedMs,
      Value<int> stepCount,
      Value<int?> startRawSteps,
      Value<int?> lastRawSteps,
      Value<int> bootCount,
      Value<bool> interrupted,
      Value<String> createdAt,
      Value<String> updatedAt,
    });

class $$RunningSessionsTableTableFilterComposer
    extends Composer<_$MotionfitDatabase, $RunningSessionsTableTable> {
  $$RunningSessionsTableTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startedElapsedMs => $composableBuilder(
    column: $table.startedElapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastResumedElapsedMs => $composableBuilder(
    column: $table.lastResumedElapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startRawSteps => $composableBuilder(
    column: $table.startRawSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastRawSteps => $composableBuilder(
    column: $table.lastRawSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bootCount => $composableBuilder(
    column: $table.bootCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RunningSessionsTableTableOrderingComposer
    extends Composer<_$MotionfitDatabase, $RunningSessionsTableTable> {
  $$RunningSessionsTableTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startedElapsedMs => $composableBuilder(
    column: $table.startedElapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastResumedElapsedMs => $composableBuilder(
    column: $table.lastResumedElapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startRawSteps => $composableBuilder(
    column: $table.startRawSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastRawSteps => $composableBuilder(
    column: $table.lastRawSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bootCount => $composableBuilder(
    column: $table.bootCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RunningSessionsTableTableAnnotationComposer
    extends Composer<_$MotionfitDatabase, $RunningSessionsTableTable> {
  $$RunningSessionsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get startedElapsedMs => $composableBuilder(
    column: $table.startedElapsedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get accumulatedMs => $composableBuilder(
    column: $table.accumulatedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastResumedElapsedMs => $composableBuilder(
    column: $table.lastResumedElapsedMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<int> get startRawSteps => $composableBuilder(
    column: $table.startRawSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastRawSteps => $composableBuilder(
    column: $table.lastRawSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bootCount =>
      $composableBuilder(column: $table.bootCount, builder: (column) => column);

  GeneratedColumn<bool> get interrupted => $composableBuilder(
    column: $table.interrupted,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RunningSessionsTableTableTableManager
    extends
        RootTableManager<
          _$MotionfitDatabase,
          $RunningSessionsTableTable,
          RunningSessionRow,
          $$RunningSessionsTableTableFilterComposer,
          $$RunningSessionsTableTableOrderingComposer,
          $$RunningSessionsTableTableAnnotationComposer,
          $$RunningSessionsTableTableCreateCompanionBuilder,
          $$RunningSessionsTableTableUpdateCompanionBuilder,
          (
            RunningSessionRow,
            BaseReferences<
              _$MotionfitDatabase,
              $RunningSessionsTableTable,
              RunningSessionRow
            >,
          ),
          RunningSessionRow,
          PrefetchHooks Function()
        > {
  $$RunningSessionsTableTableTableManager(
    _$MotionfitDatabase db,
    $RunningSessionsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RunningSessionsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RunningSessionsTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RunningSessionsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> startedAt = const Value.absent(),
                Value<int> startedElapsedMs = const Value.absent(),
                Value<int> accumulatedMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> lastResumedElapsedMs = const Value.absent(),
                Value<int> stepCount = const Value.absent(),
                Value<int?> startRawSteps = const Value.absent(),
                Value<int?> lastRawSteps = const Value.absent(),
                Value<int> bootCount = const Value.absent(),
                Value<bool> interrupted = const Value.absent(),
                Value<String> createdAt = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
              }) => RunningSessionsTableCompanion(
                id: id,
                status: status,
                startedAt: startedAt,
                startedElapsedMs: startedElapsedMs,
                accumulatedMs: accumulatedMs,
                durationMs: durationMs,
                lastResumedElapsedMs: lastResumedElapsedMs,
                stepCount: stepCount,
                startRawSteps: startRawSteps,
                lastRawSteps: lastRawSteps,
                bootCount: bootCount,
                interrupted: interrupted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String status,
                required String startedAt,
                required int startedElapsedMs,
                Value<int> accumulatedMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int?> lastResumedElapsedMs = const Value.absent(),
                Value<int> stepCount = const Value.absent(),
                Value<int?> startRawSteps = const Value.absent(),
                Value<int?> lastRawSteps = const Value.absent(),
                Value<int> bootCount = const Value.absent(),
                Value<bool> interrupted = const Value.absent(),
                required String createdAt,
                required String updatedAt,
              }) => RunningSessionsTableCompanion.insert(
                id: id,
                status: status,
                startedAt: startedAt,
                startedElapsedMs: startedElapsedMs,
                accumulatedMs: accumulatedMs,
                durationMs: durationMs,
                lastResumedElapsedMs: lastResumedElapsedMs,
                stepCount: stepCount,
                startRawSteps: startRawSteps,
                lastRawSteps: lastRawSteps,
                bootCount: bootCount,
                interrupted: interrupted,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RunningSessionsTableTable, RunningSessionRow>(
                    table,
                  ),
                  BaseReferences<
                    _$MotionfitDatabase,
                    $RunningSessionsTableTable,
                    RunningSessionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RunningSessionsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$MotionfitDatabase,
      $RunningSessionsTableTable,
      RunningSessionRow,
      $$RunningSessionsTableTableFilterComposer,
      $$RunningSessionsTableTableOrderingComposer,
      $$RunningSessionsTableTableAnnotationComposer,
      $$RunningSessionsTableTableCreateCompanionBuilder,
      $$RunningSessionsTableTableUpdateCompanionBuilder,
      (
        RunningSessionRow,
        BaseReferences<
          _$MotionfitDatabase,
          $RunningSessionsTableTable,
          RunningSessionRow
        >,
      ),
      RunningSessionRow,
      PrefetchHooks Function()
    >;

class $MotionfitDatabaseManager {
  final _$MotionfitDatabase _db;
  $MotionfitDatabaseManager(this._db);
  $$DailyStepsTableTableTableManager get dailyStepsTable =>
      $$DailyStepsTableTableTableManager(_db, _db.dailyStepsTable);
  $$WorkoutsTableTableTableManager get workoutsTable =>
      $$WorkoutsTableTableTableManager(_db, _db.workoutsTable);
  $$FitnessGoalsTableTableTableManager get fitnessGoalsTable =>
      $$FitnessGoalsTableTableTableManager(_db, _db.fitnessGoalsTable);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$RunningSessionsTableTableTableManager get runningSessionsTable =>
      $$RunningSessionsTableTableTableManager(_db, _db.runningSessionsTable);
}
