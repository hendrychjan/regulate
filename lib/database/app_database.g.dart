// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _useNetworkTimeMeta = const VerificationMeta(
    'useNetworkTime',
  );
  @override
  late final GeneratedColumn<bool> useNetworkTime = GeneratedColumn<bool>(
    'use_network_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("use_network_time" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, useNetworkTime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('use_network_time')) {
      context.handle(
        _useNetworkTimeMeta,
        useNetworkTime.isAcceptableOrUnknown(
          data['use_network_time']!,
          _useNetworkTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_useNetworkTimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      useNetworkTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}use_network_time'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;

  /// Whether to fetch network time or use the system time instead (can be )
  final bool useNetworkTime;
  const AppSetting({required this.id, required this.useNetworkTime});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['use_network_time'] = Variable<bool>(useNetworkTime);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      useNetworkTime: Value(useNetworkTime),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      useNetworkTime: serializer.fromJson<bool>(json['useNetworkTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'useNetworkTime': serializer.toJson<bool>(useNetworkTime),
    };
  }

  AppSetting copyWith({int? id, bool? useNetworkTime}) => AppSetting(
    id: id ?? this.id,
    useNetworkTime: useNetworkTime ?? this.useNetworkTime,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      useNetworkTime: data.useNetworkTime.present
          ? data.useNetworkTime.value
          : this.useNetworkTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('useNetworkTime: $useNetworkTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, useNetworkTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.useNetworkTime == this.useNetworkTime);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<bool> useNetworkTime;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.useNetworkTime = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    required bool useNetworkTime,
  }) : useNetworkTime = Value(useNetworkTime);
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<bool>? useNetworkTime,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (useNetworkTime != null) 'use_network_time': useNetworkTime,
    });
  }

  AppSettingsCompanion copyWith({Value<int>? id, Value<bool>? useNetworkTime}) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      useNetworkTime: useNetworkTime ?? this.useNetworkTime,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (useNetworkTime.present) {
      map['use_network_time'] = Variable<bool>(useNetworkTime.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('useNetworkTime: $useNetworkTime')
          ..write(')'))
        .toString();
  }
}

class $WatchesTable extends Watches with TableInfo<$WatchesTable, Watch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchesTable(this.attachedDatabase, [this._alias]);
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
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watches';
  @override
  VerificationContext validateIntegrity(
    Insertable<Watch> instance, {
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Watch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Watch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $WatchesTable createAlias(String alias) {
    return $WatchesTable(attachedDatabase, alias);
  }
}

class Watch extends DataClass implements Insertable<Watch> {
  final int id;

  /// Name of the watch
  final String name;
  const Watch({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  WatchesCompanion toCompanion(bool nullToAbsent) {
    return WatchesCompanion(id: Value(id), name: Value(name));
  }

  factory Watch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Watch(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Watch copyWith({int? id, String? name}) =>
      Watch(id: id ?? this.id, name: name ?? this.name);
  Watch copyWithCompanion(WatchesCompanion data) {
    return Watch(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Watch(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Watch && other.id == this.id && other.name == this.name);
}

class WatchesCompanion extends UpdateCompanion<Watch> {
  final Value<int> id;
  final Value<String> name;
  const WatchesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  WatchesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<Watch> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  WatchesCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return WatchesCompanion(id: id ?? this.id, name: name ?? this.name);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $PositionsTable extends Positions
    with TableInfo<$PositionsTable, Position> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PositionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchMeta = const VerificationMeta('watch');
  @override
  late final GeneratedColumn<int> watch = GeneratedColumn<int>(
    'watch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, description, watch];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Position> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('watch')) {
      context.handle(
        _watchMeta,
        watch.isAcceptableOrUnknown(data['watch']!, _watchMeta),
      );
    } else if (isInserting) {
      context.missing(_watchMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Position map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Position(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      watch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watch'],
      )!,
    );
  }

  @override
  $PositionsTable createAlias(String alias) {
    return $PositionsTable(attachedDatabase, alias);
  }
}

class Position extends DataClass implements Insertable<Position> {
  final int id;

  /// Description of the position
  final String description;

  /// The watch that this offset measurement belongs to
  final int watch;
  const Position({
    required this.id,
    required this.description,
    required this.watch,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['description'] = Variable<String>(description);
    map['watch'] = Variable<int>(watch);
    return map;
  }

  PositionsCompanion toCompanion(bool nullToAbsent) {
    return PositionsCompanion(
      id: Value(id),
      description: Value(description),
      watch: Value(watch),
    );
  }

  factory Position.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Position(
      id: serializer.fromJson<int>(json['id']),
      description: serializer.fromJson<String>(json['description']),
      watch: serializer.fromJson<int>(json['watch']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'description': serializer.toJson<String>(description),
      'watch': serializer.toJson<int>(watch),
    };
  }

  Position copyWith({int? id, String? description, int? watch}) => Position(
    id: id ?? this.id,
    description: description ?? this.description,
    watch: watch ?? this.watch,
  );
  Position copyWithCompanion(PositionsCompanion data) {
    return Position(
      id: data.id.present ? data.id.value : this.id,
      description: data.description.present
          ? data.description.value
          : this.description,
      watch: data.watch.present ? data.watch.value : this.watch,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Position(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('watch: $watch')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, description, watch);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Position &&
          other.id == this.id &&
          other.description == this.description &&
          other.watch == this.watch);
}

class PositionsCompanion extends UpdateCompanion<Position> {
  final Value<int> id;
  final Value<String> description;
  final Value<int> watch;
  const PositionsCompanion({
    this.id = const Value.absent(),
    this.description = const Value.absent(),
    this.watch = const Value.absent(),
  });
  PositionsCompanion.insert({
    this.id = const Value.absent(),
    required String description,
    required int watch,
  }) : description = Value(description),
       watch = Value(watch);
  static Insertable<Position> custom({
    Expression<int>? id,
    Expression<String>? description,
    Expression<int>? watch,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (description != null) 'description': description,
      if (watch != null) 'watch': watch,
    });
  }

  PositionsCompanion copyWith({
    Value<int>? id,
    Value<String>? description,
    Value<int>? watch,
  }) {
    return PositionsCompanion(
      id: id ?? this.id,
      description: description ?? this.description,
      watch: watch ?? this.watch,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (watch.present) {
      map['watch'] = Variable<int>(watch.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PositionsCompanion(')
          ..write('id: $id, ')
          ..write('description: $description, ')
          ..write('watch: $watch')
          ..write(')'))
        .toString();
  }
}

class $OffsetRatesTable extends OffsetRates
    with TableInfo<$OffsetRatesTable, OffsetRate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OffsetRatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _offsetRateMeta = const VerificationMeta(
    'offsetRate',
  );
  @override
  late final GeneratedColumn<double> offsetRate = GeneratedColumn<double>(
    'offset_rate',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _measuredPositionMeta = const VerificationMeta(
    'measuredPosition',
  );
  @override
  late final GeneratedColumn<int> measuredPosition = GeneratedColumn<int>(
    'measured_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES positions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _watchMeta = const VerificationMeta('watch');
  @override
  late final GeneratedColumn<int> watch = GeneratedColumn<int>(
    'watch',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES watches (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _preciseTimeStartMeta = const VerificationMeta(
    'preciseTimeStart',
  );
  @override
  late final GeneratedColumn<DateTime> preciseTimeStart =
      GeneratedColumn<DateTime>(
        'precise_time_start',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _watchTimeStartMeta = const VerificationMeta(
    'watchTimeStart',
  );
  @override
  late final GeneratedColumn<DateTime> watchTimeStart =
      GeneratedColumn<DateTime>(
        'watch_time_start',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _preciseTimeEndMeta = const VerificationMeta(
    'preciseTimeEnd',
  );
  @override
  late final GeneratedColumn<DateTime> preciseTimeEnd =
      GeneratedColumn<DateTime>(
        'precise_time_end',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _watchTimeEndMeta = const VerificationMeta(
    'watchTimeEnd',
  );
  @override
  late final GeneratedColumn<DateTime> watchTimeEnd = GeneratedColumn<DateTime>(
    'watch_time_end',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    offsetRate,
    measuredPosition,
    watch,
    preciseTimeStart,
    watchTimeStart,
    preciseTimeEnd,
    watchTimeEnd,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'offset_rates';
  @override
  VerificationContext validateIntegrity(
    Insertable<OffsetRate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('offset_rate')) {
      context.handle(
        _offsetRateMeta,
        offsetRate.isAcceptableOrUnknown(data['offset_rate']!, _offsetRateMeta),
      );
    }
    if (data.containsKey('measured_position')) {
      context.handle(
        _measuredPositionMeta,
        measuredPosition.isAcceptableOrUnknown(
          data['measured_position']!,
          _measuredPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_measuredPositionMeta);
    }
    if (data.containsKey('watch')) {
      context.handle(
        _watchMeta,
        watch.isAcceptableOrUnknown(data['watch']!, _watchMeta),
      );
    } else if (isInserting) {
      context.missing(_watchMeta);
    }
    if (data.containsKey('precise_time_start')) {
      context.handle(
        _preciseTimeStartMeta,
        preciseTimeStart.isAcceptableOrUnknown(
          data['precise_time_start']!,
          _preciseTimeStartMeta,
        ),
      );
    }
    if (data.containsKey('watch_time_start')) {
      context.handle(
        _watchTimeStartMeta,
        watchTimeStart.isAcceptableOrUnknown(
          data['watch_time_start']!,
          _watchTimeStartMeta,
        ),
      );
    }
    if (data.containsKey('precise_time_end')) {
      context.handle(
        _preciseTimeEndMeta,
        preciseTimeEnd.isAcceptableOrUnknown(
          data['precise_time_end']!,
          _preciseTimeEndMeta,
        ),
      );
    }
    if (data.containsKey('watch_time_end')) {
      context.handle(
        _watchTimeEndMeta,
        watchTimeEnd.isAcceptableOrUnknown(
          data['watch_time_end']!,
          _watchTimeEndMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OffsetRate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OffsetRate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      offsetRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_rate'],
      ),
      measuredPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}measured_position'],
      )!,
      watch: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watch'],
      )!,
      preciseTimeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}precise_time_start'],
      ),
      watchTimeStart: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watch_time_start'],
      ),
      preciseTimeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}precise_time_end'],
      ),
      watchTimeEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watch_time_end'],
      ),
    );
  }

  @override
  $OffsetRatesTable createAlias(String alias) {
    return $OffsetRatesTable(attachedDatabase, alias);
  }
}

class OffsetRate extends DataClass implements Insertable<OffsetRate> {
  final int id;

  /// Offset rate in a given position (in seconds per day)
  final double? offsetRate;

  /// The watch position that the offset was measured for
  final int measuredPosition;

  /// The watch that this offset measurement belongs to
  final int watch;

  /// Precise time when the measurement has begun
  final DateTime? preciseTimeStart;

  /// Time observed on the watch when the measurement has begun
  final DateTime? watchTimeStart;

  /// Precise time when the measurement has ended
  final DateTime? preciseTimeEnd;

  /// Time observed on the watch when the measurement has ended
  final DateTime? watchTimeEnd;
  const OffsetRate({
    required this.id,
    this.offsetRate,
    required this.measuredPosition,
    required this.watch,
    this.preciseTimeStart,
    this.watchTimeStart,
    this.preciseTimeEnd,
    this.watchTimeEnd,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || offsetRate != null) {
      map['offset_rate'] = Variable<double>(offsetRate);
    }
    map['measured_position'] = Variable<int>(measuredPosition);
    map['watch'] = Variable<int>(watch);
    if (!nullToAbsent || preciseTimeStart != null) {
      map['precise_time_start'] = Variable<DateTime>(preciseTimeStart);
    }
    if (!nullToAbsent || watchTimeStart != null) {
      map['watch_time_start'] = Variable<DateTime>(watchTimeStart);
    }
    if (!nullToAbsent || preciseTimeEnd != null) {
      map['precise_time_end'] = Variable<DateTime>(preciseTimeEnd);
    }
    if (!nullToAbsent || watchTimeEnd != null) {
      map['watch_time_end'] = Variable<DateTime>(watchTimeEnd);
    }
    return map;
  }

  OffsetRatesCompanion toCompanion(bool nullToAbsent) {
    return OffsetRatesCompanion(
      id: Value(id),
      offsetRate: offsetRate == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetRate),
      measuredPosition: Value(measuredPosition),
      watch: Value(watch),
      preciseTimeStart: preciseTimeStart == null && nullToAbsent
          ? const Value.absent()
          : Value(preciseTimeStart),
      watchTimeStart: watchTimeStart == null && nullToAbsent
          ? const Value.absent()
          : Value(watchTimeStart),
      preciseTimeEnd: preciseTimeEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(preciseTimeEnd),
      watchTimeEnd: watchTimeEnd == null && nullToAbsent
          ? const Value.absent()
          : Value(watchTimeEnd),
    );
  }

  factory OffsetRate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OffsetRate(
      id: serializer.fromJson<int>(json['id']),
      offsetRate: serializer.fromJson<double?>(json['offsetRate']),
      measuredPosition: serializer.fromJson<int>(json['measuredPosition']),
      watch: serializer.fromJson<int>(json['watch']),
      preciseTimeStart: serializer.fromJson<DateTime?>(
        json['preciseTimeStart'],
      ),
      watchTimeStart: serializer.fromJson<DateTime?>(json['watchTimeStart']),
      preciseTimeEnd: serializer.fromJson<DateTime?>(json['preciseTimeEnd']),
      watchTimeEnd: serializer.fromJson<DateTime?>(json['watchTimeEnd']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'offsetRate': serializer.toJson<double?>(offsetRate),
      'measuredPosition': serializer.toJson<int>(measuredPosition),
      'watch': serializer.toJson<int>(watch),
      'preciseTimeStart': serializer.toJson<DateTime?>(preciseTimeStart),
      'watchTimeStart': serializer.toJson<DateTime?>(watchTimeStart),
      'preciseTimeEnd': serializer.toJson<DateTime?>(preciseTimeEnd),
      'watchTimeEnd': serializer.toJson<DateTime?>(watchTimeEnd),
    };
  }

  OffsetRate copyWith({
    int? id,
    Value<double?> offsetRate = const Value.absent(),
    int? measuredPosition,
    int? watch,
    Value<DateTime?> preciseTimeStart = const Value.absent(),
    Value<DateTime?> watchTimeStart = const Value.absent(),
    Value<DateTime?> preciseTimeEnd = const Value.absent(),
    Value<DateTime?> watchTimeEnd = const Value.absent(),
  }) => OffsetRate(
    id: id ?? this.id,
    offsetRate: offsetRate.present ? offsetRate.value : this.offsetRate,
    measuredPosition: measuredPosition ?? this.measuredPosition,
    watch: watch ?? this.watch,
    preciseTimeStart: preciseTimeStart.present
        ? preciseTimeStart.value
        : this.preciseTimeStart,
    watchTimeStart: watchTimeStart.present
        ? watchTimeStart.value
        : this.watchTimeStart,
    preciseTimeEnd: preciseTimeEnd.present
        ? preciseTimeEnd.value
        : this.preciseTimeEnd,
    watchTimeEnd: watchTimeEnd.present ? watchTimeEnd.value : this.watchTimeEnd,
  );
  OffsetRate copyWithCompanion(OffsetRatesCompanion data) {
    return OffsetRate(
      id: data.id.present ? data.id.value : this.id,
      offsetRate: data.offsetRate.present
          ? data.offsetRate.value
          : this.offsetRate,
      measuredPosition: data.measuredPosition.present
          ? data.measuredPosition.value
          : this.measuredPosition,
      watch: data.watch.present ? data.watch.value : this.watch,
      preciseTimeStart: data.preciseTimeStart.present
          ? data.preciseTimeStart.value
          : this.preciseTimeStart,
      watchTimeStart: data.watchTimeStart.present
          ? data.watchTimeStart.value
          : this.watchTimeStart,
      preciseTimeEnd: data.preciseTimeEnd.present
          ? data.preciseTimeEnd.value
          : this.preciseTimeEnd,
      watchTimeEnd: data.watchTimeEnd.present
          ? data.watchTimeEnd.value
          : this.watchTimeEnd,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OffsetRate(')
          ..write('id: $id, ')
          ..write('offsetRate: $offsetRate, ')
          ..write('measuredPosition: $measuredPosition, ')
          ..write('watch: $watch, ')
          ..write('preciseTimeStart: $preciseTimeStart, ')
          ..write('watchTimeStart: $watchTimeStart, ')
          ..write('preciseTimeEnd: $preciseTimeEnd, ')
          ..write('watchTimeEnd: $watchTimeEnd')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    offsetRate,
    measuredPosition,
    watch,
    preciseTimeStart,
    watchTimeStart,
    preciseTimeEnd,
    watchTimeEnd,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OffsetRate &&
          other.id == this.id &&
          other.offsetRate == this.offsetRate &&
          other.measuredPosition == this.measuredPosition &&
          other.watch == this.watch &&
          other.preciseTimeStart == this.preciseTimeStart &&
          other.watchTimeStart == this.watchTimeStart &&
          other.preciseTimeEnd == this.preciseTimeEnd &&
          other.watchTimeEnd == this.watchTimeEnd);
}

class OffsetRatesCompanion extends UpdateCompanion<OffsetRate> {
  final Value<int> id;
  final Value<double?> offsetRate;
  final Value<int> measuredPosition;
  final Value<int> watch;
  final Value<DateTime?> preciseTimeStart;
  final Value<DateTime?> watchTimeStart;
  final Value<DateTime?> preciseTimeEnd;
  final Value<DateTime?> watchTimeEnd;
  const OffsetRatesCompanion({
    this.id = const Value.absent(),
    this.offsetRate = const Value.absent(),
    this.measuredPosition = const Value.absent(),
    this.watch = const Value.absent(),
    this.preciseTimeStart = const Value.absent(),
    this.watchTimeStart = const Value.absent(),
    this.preciseTimeEnd = const Value.absent(),
    this.watchTimeEnd = const Value.absent(),
  });
  OffsetRatesCompanion.insert({
    this.id = const Value.absent(),
    this.offsetRate = const Value.absent(),
    required int measuredPosition,
    required int watch,
    this.preciseTimeStart = const Value.absent(),
    this.watchTimeStart = const Value.absent(),
    this.preciseTimeEnd = const Value.absent(),
    this.watchTimeEnd = const Value.absent(),
  }) : measuredPosition = Value(measuredPosition),
       watch = Value(watch);
  static Insertable<OffsetRate> custom({
    Expression<int>? id,
    Expression<double>? offsetRate,
    Expression<int>? measuredPosition,
    Expression<int>? watch,
    Expression<DateTime>? preciseTimeStart,
    Expression<DateTime>? watchTimeStart,
    Expression<DateTime>? preciseTimeEnd,
    Expression<DateTime>? watchTimeEnd,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (offsetRate != null) 'offset_rate': offsetRate,
      if (measuredPosition != null) 'measured_position': measuredPosition,
      if (watch != null) 'watch': watch,
      if (preciseTimeStart != null) 'precise_time_start': preciseTimeStart,
      if (watchTimeStart != null) 'watch_time_start': watchTimeStart,
      if (preciseTimeEnd != null) 'precise_time_end': preciseTimeEnd,
      if (watchTimeEnd != null) 'watch_time_end': watchTimeEnd,
    });
  }

  OffsetRatesCompanion copyWith({
    Value<int>? id,
    Value<double?>? offsetRate,
    Value<int>? measuredPosition,
    Value<int>? watch,
    Value<DateTime?>? preciseTimeStart,
    Value<DateTime?>? watchTimeStart,
    Value<DateTime?>? preciseTimeEnd,
    Value<DateTime?>? watchTimeEnd,
  }) {
    return OffsetRatesCompanion(
      id: id ?? this.id,
      offsetRate: offsetRate ?? this.offsetRate,
      measuredPosition: measuredPosition ?? this.measuredPosition,
      watch: watch ?? this.watch,
      preciseTimeStart: preciseTimeStart ?? this.preciseTimeStart,
      watchTimeStart: watchTimeStart ?? this.watchTimeStart,
      preciseTimeEnd: preciseTimeEnd ?? this.preciseTimeEnd,
      watchTimeEnd: watchTimeEnd ?? this.watchTimeEnd,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (offsetRate.present) {
      map['offset_rate'] = Variable<double>(offsetRate.value);
    }
    if (measuredPosition.present) {
      map['measured_position'] = Variable<int>(measuredPosition.value);
    }
    if (watch.present) {
      map['watch'] = Variable<int>(watch.value);
    }
    if (preciseTimeStart.present) {
      map['precise_time_start'] = Variable<DateTime>(preciseTimeStart.value);
    }
    if (watchTimeStart.present) {
      map['watch_time_start'] = Variable<DateTime>(watchTimeStart.value);
    }
    if (preciseTimeEnd.present) {
      map['precise_time_end'] = Variable<DateTime>(preciseTimeEnd.value);
    }
    if (watchTimeEnd.present) {
      map['watch_time_end'] = Variable<DateTime>(watchTimeEnd.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OffsetRatesCompanion(')
          ..write('id: $id, ')
          ..write('offsetRate: $offsetRate, ')
          ..write('measuredPosition: $measuredPosition, ')
          ..write('watch: $watch, ')
          ..write('preciseTimeStart: $preciseTimeStart, ')
          ..write('watchTimeStart: $watchTimeStart, ')
          ..write('preciseTimeEnd: $preciseTimeEnd, ')
          ..write('watchTimeEnd: $watchTimeEnd')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $WatchesTable watches = $WatchesTable(this);
  late final $PositionsTable positions = $PositionsTable(this);
  late final $OffsetRatesTable offsetRates = $OffsetRatesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appSettings,
    watches,
    positions,
    offsetRates,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('positions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'positions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('offset_rates', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'watches',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('offset_rates', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      required bool useNetworkTime,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({Value<int> id, Value<bool> useNetworkTime});

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

  ColumnFilters<bool> get useNetworkTime => $composableBuilder(
    column: $table.useNetworkTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

  ColumnOrderings<bool> get useNetworkTime => $composableBuilder(
    column: $table.useNetworkTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get useNetworkTime => $composableBuilder(
    column: $table.useNetworkTime,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<bool> useNetworkTime = const Value.absent(),
          }) => AppSettingsCompanion(id: id, useNetworkTime: useNetworkTime),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool useNetworkTime,
              }) => AppSettingsCompanion.insert(
                id: id,
                useNetworkTime: useNetworkTime,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$WatchesTableCreateCompanionBuilder = WatchesCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$WatchesTableUpdateCompanionBuilder = WatchesCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$WatchesTableReferences
    extends BaseReferences<_$AppDatabase, $WatchesTable, Watch> {
  $$WatchesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PositionsTable, List<Position>>
  _positionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.positions,
    aliasName: 'watches__id__positions__watch',
  );

  $$PositionsTableProcessedTableManager get positionsRefs {
    final manager = $$PositionsTableTableManager(
      $_db,
      $_db.positions,
    ).filter((f) => f.watch.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_positionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OffsetRatesTable, List<OffsetRate>>
  _offsetRatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.offsetRates,
    aliasName: 'watches__id__offset_rates__watch',
  );

  $$OffsetRatesTableProcessedTableManager get offsetRatesRefs {
    final manager = $$OffsetRatesTableTableManager(
      $_db,
      $_db.offsetRates,
    ).filter((f) => f.watch.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_offsetRatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WatchesTableFilterComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableFilterComposer({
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

  Expression<bool> positionsRefs(
    Expression<bool> Function($$PositionsTableFilterComposer f) f,
  ) {
    final $$PositionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positions,
      getReferencedColumn: (t) => t.watch,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionsTableFilterComposer(
            $db: $db,
            $table: $db.positions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> offsetRatesRefs(
    Expression<bool> Function($$OffsetRatesTableFilterComposer f) f,
  ) {
    final $$OffsetRatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.offsetRates,
      getReferencedColumn: (t) => t.watch,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OffsetRatesTableFilterComposer(
            $db: $db,
            $table: $db.offsetRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableOrderingComposer({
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
}

class $$WatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchesTable> {
  $$WatchesTableAnnotationComposer({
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

  Expression<T> positionsRefs<T extends Object>(
    Expression<T> Function($$PositionsTableAnnotationComposer a) f,
  ) {
    final $$PositionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.positions,
      getReferencedColumn: (t) => t.watch,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionsTableAnnotationComposer(
            $db: $db,
            $table: $db.positions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> offsetRatesRefs<T extends Object>(
    Expression<T> Function($$OffsetRatesTableAnnotationComposer a) f,
  ) {
    final $$OffsetRatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.offsetRates,
      getReferencedColumn: (t) => t.watch,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OffsetRatesTableAnnotationComposer(
            $db: $db,
            $table: $db.offsetRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchesTable,
          Watch,
          $$WatchesTableFilterComposer,
          $$WatchesTableOrderingComposer,
          $$WatchesTableAnnotationComposer,
          $$WatchesTableCreateCompanionBuilder,
          $$WatchesTableUpdateCompanionBuilder,
          (Watch, $$WatchesTableReferences),
          Watch,
          PrefetchHooks Function({bool positionsRefs, bool offsetRatesRefs})
        > {
  $$WatchesTableTableManager(_$AppDatabase db, $WatchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => WatchesCompanion(id: id, name: name),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) => WatchesCompanion.insert(id: id, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchesTable, Watch>(table),
                  $$WatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({positionsRefs = false, offsetRatesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (positionsRefs) db.positions,
                    if (offsetRatesRefs) db.offsetRates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (positionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Watch,
                          $WatchesTable,
                          Position,
                          $PositionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._positionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).positionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch',
                          typedResults: items,
                        ),
                      if (offsetRatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Watch,
                          $WatchesTable,
                          OffsetRate,
                          $OffsetRatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$WatchesTableReferences
                              ._offsetRatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WatchesTableReferences(
                                db,
                                table,
                                p0,
                              ).offsetRatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'watch',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchesTable,
      Watch,
      $$WatchesTableFilterComposer,
      $$WatchesTableOrderingComposer,
      $$WatchesTableAnnotationComposer,
      $$WatchesTableCreateCompanionBuilder,
      $$WatchesTableUpdateCompanionBuilder,
      (Watch, $$WatchesTableReferences),
      Watch,
      PrefetchHooks Function({bool positionsRefs, bool offsetRatesRefs})
    >;
typedef $$PositionsTableCreateCompanionBuilder = PositionsCompanion Function({
  Value<int> id,
  required String description,
  required int watch,
});
typedef $$PositionsTableUpdateCompanionBuilder = PositionsCompanion Function({
  Value<int> id,
  Value<String> description,
  Value<int> watch,
});

final class $$PositionsTableReferences
    extends BaseReferences<_$AppDatabase, $PositionsTable, Position> {
  $$PositionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $WatchesTable _watchTable(_$AppDatabase db) =>
      db.watches.createAlias('positions__watch__watches__id');

  $$WatchesTableProcessedTableManager get watch {
    final $_column = $_itemColumn<int>('watch')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OffsetRatesTable, List<OffsetRate>>
  _offsetRatesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.offsetRates,
    aliasName: 'positions__id__offset_rates__measured_position',
  );

  $$OffsetRatesTableProcessedTableManager get offsetRatesRefs {
    final manager = $$OffsetRatesTableTableManager(
      $_db,
      $_db.offsetRates,
    ).filter((f) => f.measuredPosition.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_offsetRatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PositionsTableFilterComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  $$WatchesTableFilterComposer get watch {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> offsetRatesRefs(
    Expression<bool> Function($$OffsetRatesTableFilterComposer f) f,
  ) {
    final $$OffsetRatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.offsetRates,
      getReferencedColumn: (t) => t.measuredPosition,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OffsetRatesTableFilterComposer(
            $db: $db,
            $table: $db.offsetRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PositionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  $$WatchesTableOrderingComposer get watch {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PositionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PositionsTable> {
  $$PositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  $$WatchesTableAnnotationComposer get watch {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> offsetRatesRefs<T extends Object>(
    Expression<T> Function($$OffsetRatesTableAnnotationComposer a) f,
  ) {
    final $$OffsetRatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.offsetRates,
      getReferencedColumn: (t) => t.measuredPosition,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OffsetRatesTableAnnotationComposer(
            $db: $db,
            $table: $db.offsetRates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PositionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PositionsTable,
          Position,
          $$PositionsTableFilterComposer,
          $$PositionsTableOrderingComposer,
          $$PositionsTableAnnotationComposer,
          $$PositionsTableCreateCompanionBuilder,
          $$PositionsTableUpdateCompanionBuilder,
          (Position, $$PositionsTableReferences),
          Position,
          PrefetchHooks Function({bool watch, bool offsetRatesRefs})
        > {
  $$PositionsTableTableManager(_$AppDatabase db, $PositionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> watch = const Value.absent(),
              }) => PositionsCompanion(
                id: id,
                description: description,
                watch: watch,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String description,
                required int watch,
              }) => PositionsCompanion.insert(
                id: id,
                description: description,
                watch: watch,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PositionsTable, Position>(table),
                  $$PositionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({watch = false, offsetRatesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (offsetRatesRefs) db.offsetRates],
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
                    if (watch) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.watch,
                        referencedTable: $$PositionsTableReferences._watchTable(
                          db,
                        ),
                        referencedColumn: $$PositionsTableReferences
                            ._watchTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (offsetRatesRefs)
                    await $_getPrefetchedDataByColumns<
                      Position,
                      $PositionsTable,
                      OffsetRate,
                      $OffsetRatesTable
                    >(
                      currentTable: table,
                      referencedTable: $$PositionsTableReferences
                          ._offsetRatesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PositionsTableReferences(
                            db,
                            table,
                            p0,
                          ).offsetRatesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'measured_position',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PositionsTable,
      Position,
      $$PositionsTableFilterComposer,
      $$PositionsTableOrderingComposer,
      $$PositionsTableAnnotationComposer,
      $$PositionsTableCreateCompanionBuilder,
      $$PositionsTableUpdateCompanionBuilder,
      (Position, $$PositionsTableReferences),
      Position,
      PrefetchHooks Function({bool watch, bool offsetRatesRefs})
    >;
typedef $$OffsetRatesTableCreateCompanionBuilder =
    OffsetRatesCompanion Function({
      Value<int> id,
      Value<double?> offsetRate,
      required int measuredPosition,
      required int watch,
      Value<DateTime?> preciseTimeStart,
      Value<DateTime?> watchTimeStart,
      Value<DateTime?> preciseTimeEnd,
      Value<DateTime?> watchTimeEnd,
    });
typedef $$OffsetRatesTableUpdateCompanionBuilder =
    OffsetRatesCompanion Function({
      Value<int> id,
      Value<double?> offsetRate,
      Value<int> measuredPosition,
      Value<int> watch,
      Value<DateTime?> preciseTimeStart,
      Value<DateTime?> watchTimeStart,
      Value<DateTime?> preciseTimeEnd,
      Value<DateTime?> watchTimeEnd,
    });

final class $$OffsetRatesTableReferences
    extends BaseReferences<_$AppDatabase, $OffsetRatesTable, OffsetRate> {
  $$OffsetRatesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PositionsTable _measuredPositionTable(_$AppDatabase db) => db
      .positions
      .createAlias('offset_rates__measured_position__positions__id');

  $$PositionsTableProcessedTableManager get measuredPosition {
    final $_column = $_itemColumn<int>('measured_position')!;

    final manager = $$PositionsTableTableManager(
      $_db,
      $_db.positions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_measuredPositionTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WatchesTable _watchTable(_$AppDatabase db) =>
      db.watches.createAlias('offset_rates__watch__watches__id');

  $$WatchesTableProcessedTableManager get watch {
    final $_column = $_itemColumn<int>('watch')!;

    final manager = $$WatchesTableTableManager(
      $_db,
      $_db.watches,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_watchTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OffsetRatesTableFilterComposer
    extends Composer<_$AppDatabase, $OffsetRatesTable> {
  $$OffsetRatesTableFilterComposer({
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

  ColumnFilters<double> get offsetRate => $composableBuilder(
    column: $table.offsetRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get preciseTimeStart => $composableBuilder(
    column: $table.preciseTimeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchTimeStart => $composableBuilder(
    column: $table.watchTimeStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get preciseTimeEnd => $composableBuilder(
    column: $table.preciseTimeEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchTimeEnd => $composableBuilder(
    column: $table.watchTimeEnd,
    builder: (column) => ColumnFilters(column),
  );

  $$PositionsTableFilterComposer get measuredPosition {
    final $$PositionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measuredPosition,
      referencedTable: $db.positions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionsTableFilterComposer(
            $db: $db,
            $table: $db.positions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableFilterComposer get watch {
    final $$WatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableFilterComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OffsetRatesTableOrderingComposer
    extends Composer<_$AppDatabase, $OffsetRatesTable> {
  $$OffsetRatesTableOrderingComposer({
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

  ColumnOrderings<double> get offsetRate => $composableBuilder(
    column: $table.offsetRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get preciseTimeStart => $composableBuilder(
    column: $table.preciseTimeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchTimeStart => $composableBuilder(
    column: $table.watchTimeStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get preciseTimeEnd => $composableBuilder(
    column: $table.preciseTimeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchTimeEnd => $composableBuilder(
    column: $table.watchTimeEnd,
    builder: (column) => ColumnOrderings(column),
  );

  $$PositionsTableOrderingComposer get measuredPosition {
    final $$PositionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measuredPosition,
      referencedTable: $db.positions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionsTableOrderingComposer(
            $db: $db,
            $table: $db.positions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableOrderingComposer get watch {
    final $$WatchesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableOrderingComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OffsetRatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OffsetRatesTable> {
  $$OffsetRatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get offsetRate => $composableBuilder(
    column: $table.offsetRate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get preciseTimeStart => $composableBuilder(
    column: $table.preciseTimeStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get watchTimeStart => $composableBuilder(
    column: $table.watchTimeStart,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get preciseTimeEnd => $composableBuilder(
    column: $table.preciseTimeEnd,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get watchTimeEnd => $composableBuilder(
    column: $table.watchTimeEnd,
    builder: (column) => column,
  );

  $$PositionsTableAnnotationComposer get measuredPosition {
    final $$PositionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.measuredPosition,
      referencedTable: $db.positions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PositionsTableAnnotationComposer(
            $db: $db,
            $table: $db.positions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WatchesTableAnnotationComposer get watch {
    final $$WatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.watch,
      referencedTable: $db.watches,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.watches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OffsetRatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OffsetRatesTable,
          OffsetRate,
          $$OffsetRatesTableFilterComposer,
          $$OffsetRatesTableOrderingComposer,
          $$OffsetRatesTableAnnotationComposer,
          $$OffsetRatesTableCreateCompanionBuilder,
          $$OffsetRatesTableUpdateCompanionBuilder,
          (OffsetRate, $$OffsetRatesTableReferences),
          OffsetRate,
          PrefetchHooks Function({bool measuredPosition, bool watch})
        > {
  $$OffsetRatesTableTableManager(_$AppDatabase db, $OffsetRatesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OffsetRatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OffsetRatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OffsetRatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> offsetRate = const Value.absent(),
                Value<int> measuredPosition = const Value.absent(),
                Value<int> watch = const Value.absent(),
                Value<DateTime?> preciseTimeStart = const Value.absent(),
                Value<DateTime?> watchTimeStart = const Value.absent(),
                Value<DateTime?> preciseTimeEnd = const Value.absent(),
                Value<DateTime?> watchTimeEnd = const Value.absent(),
              }) => OffsetRatesCompanion(
                id: id,
                offsetRate: offsetRate,
                measuredPosition: measuredPosition,
                watch: watch,
                preciseTimeStart: preciseTimeStart,
                watchTimeStart: watchTimeStart,
                preciseTimeEnd: preciseTimeEnd,
                watchTimeEnd: watchTimeEnd,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double?> offsetRate = const Value.absent(),
                required int measuredPosition,
                required int watch,
                Value<DateTime?> preciseTimeStart = const Value.absent(),
                Value<DateTime?> watchTimeStart = const Value.absent(),
                Value<DateTime?> preciseTimeEnd = const Value.absent(),
                Value<DateTime?> watchTimeEnd = const Value.absent(),
              }) => OffsetRatesCompanion.insert(
                id: id,
                offsetRate: offsetRate,
                measuredPosition: measuredPosition,
                watch: watch,
                preciseTimeStart: preciseTimeStart,
                watchTimeStart: watchTimeStart,
                preciseTimeEnd: preciseTimeEnd,
                watchTimeEnd: watchTimeEnd,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OffsetRatesTable, OffsetRate>(table),
                  $$OffsetRatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({measuredPosition = false, watch = false}) {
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
                    if (measuredPosition) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.measuredPosition,
                        referencedTable: $$OffsetRatesTableReferences
                            ._measuredPositionTable(db),
                        referencedColumn: $$OffsetRatesTableReferences
                            ._measuredPositionTable(db)
                            .id,
                      ) as T;
                    }
                    if (watch) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.watch,
                        referencedTable: $$OffsetRatesTableReferences
                            ._watchTable(db),
                        referencedColumn: $$OffsetRatesTableReferences
                            ._watchTable(db)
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

typedef $$OffsetRatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OffsetRatesTable,
      OffsetRate,
      $$OffsetRatesTableFilterComposer,
      $$OffsetRatesTableOrderingComposer,
      $$OffsetRatesTableAnnotationComposer,
      $$OffsetRatesTableCreateCompanionBuilder,
      $$OffsetRatesTableUpdateCompanionBuilder,
      (OffsetRate, $$OffsetRatesTableReferences),
      OffsetRate,
      PrefetchHooks Function({bool measuredPosition, bool watch})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$WatchesTableTableManager get watches =>
      $$WatchesTableTableManager(_db, _db.watches);
  $$PositionsTableTableManager get positions =>
      $$PositionsTableTableManager(_db, _db.positions);
  $$OffsetRatesTableTableManager get offsetRates =>
      $$OffsetRatesTableTableManager(_db, _db.offsetRates);
}
