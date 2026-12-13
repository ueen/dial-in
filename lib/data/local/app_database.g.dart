// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $BeansTable extends Beans with TableInfo<$BeansTable, BeanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoastLevel, String> roastLevel =
      GeneratedColumn<String>(
        'roast_level',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RoastLevel>($BeansTable.$converterroastLevel);
  static const VerificationMeta _roastDateMeta = const VerificationMeta(
    'roastDate',
  );
  @override
  late final GeneratedColumn<DateTime> roastDate = GeneratedColumn<DateTime>(
    'roast_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoAtMeta = const VerificationMeta(
    'photoAt',
  );
  @override
  late final GeneratedColumn<DateTime> photoAt = GeneratedColumn<DateTime>(
    'photo_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emptyMeta = const VerificationMeta('empty');
  @override
  late final GeneratedColumn<bool> empty = GeneratedColumn<bool>(
    'empty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("empty" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    roastLevel,
    roastDate,
    photoAt,
    createdAt,
    empty,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'beans';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('roast_date')) {
      context.handle(
        _roastDateMeta,
        roastDate.isAcceptableOrUnknown(data['roast_date']!, _roastDateMeta),
      );
    }
    if (data.containsKey('photo_at')) {
      context.handle(
        _photoAtMeta,
        photoAt.isAcceptableOrUnknown(data['photo_at']!, _photoAtMeta),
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
    if (data.containsKey('empty')) {
      context.handle(
        _emptyMeta,
        empty.isAcceptableOrUnknown(data['empty']!, _emptyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BeanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      roastLevel: $BeansTable.$converterroastLevel.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}roast_level'],
        )!,
      ),
      roastDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}roast_date'],
      ),
      photoAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}photo_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      empty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}empty'],
      )!,
    );
  }

  @override
  $BeansTable createAlias(String alias) {
    return $BeansTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RoastLevel, String, String> $converterroastLevel =
      const EnumNameConverter<RoastLevel>(RoastLevel.values);
}

class BeanRow extends DataClass implements Insertable<BeanRow> {
  final int id;
  final String? title;
  final RoastLevel roastLevel;
  final DateTime? roastDate;
  final DateTime? photoAt;
  final DateTime createdAt;

  /// The bag is used up (v11).
  final bool empty;
  const BeanRow({
    required this.id,
    this.title,
    required this.roastLevel,
    this.roastDate,
    this.photoAt,
    required this.createdAt,
    required this.empty,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    {
      map['roast_level'] = Variable<String>(
        $BeansTable.$converterroastLevel.toSql(roastLevel),
      );
    }
    if (!nullToAbsent || roastDate != null) {
      map['roast_date'] = Variable<DateTime>(roastDate);
    }
    if (!nullToAbsent || photoAt != null) {
      map['photo_at'] = Variable<DateTime>(photoAt);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['empty'] = Variable<bool>(empty);
    return map;
  }

  BeansCompanion toCompanion(bool nullToAbsent) {
    return BeansCompanion(
      id: Value(id),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      roastLevel: Value(roastLevel),
      roastDate: roastDate == null && nullToAbsent
          ? const Value.absent()
          : Value(roastDate),
      photoAt: photoAt == null && nullToAbsent
          ? const Value.absent()
          : Value(photoAt),
      createdAt: Value(createdAt),
      empty: Value(empty),
    );
  }

  factory BeanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanRow(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String?>(json['title']),
      roastLevel: $BeansTable.$converterroastLevel.fromJson(
        serializer.fromJson<String>(json['roastLevel']),
      ),
      roastDate: serializer.fromJson<DateTime?>(json['roastDate']),
      photoAt: serializer.fromJson<DateTime?>(json['photoAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      empty: serializer.fromJson<bool>(json['empty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String?>(title),
      'roastLevel': serializer.toJson<String>(
        $BeansTable.$converterroastLevel.toJson(roastLevel),
      ),
      'roastDate': serializer.toJson<DateTime?>(roastDate),
      'photoAt': serializer.toJson<DateTime?>(photoAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'empty': serializer.toJson<bool>(empty),
    };
  }

  BeanRow copyWith({
    int? id,
    Value<String?> title = const Value.absent(),
    RoastLevel? roastLevel,
    Value<DateTime?> roastDate = const Value.absent(),
    Value<DateTime?> photoAt = const Value.absent(),
    DateTime? createdAt,
    bool? empty,
  }) => BeanRow(
    id: id ?? this.id,
    title: title.present ? title.value : this.title,
    roastLevel: roastLevel ?? this.roastLevel,
    roastDate: roastDate.present ? roastDate.value : this.roastDate,
    photoAt: photoAt.present ? photoAt.value : this.photoAt,
    createdAt: createdAt ?? this.createdAt,
    empty: empty ?? this.empty,
  );
  BeanRow copyWithCompanion(BeansCompanion data) {
    return BeanRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      roastLevel: data.roastLevel.present
          ? data.roastLevel.value
          : this.roastLevel,
      roastDate: data.roastDate.present ? data.roastDate.value : this.roastDate,
      photoAt: data.photoAt.present ? data.photoAt.value : this.photoAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      empty: data.empty.present ? data.empty.value : this.empty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('roastLevel: $roastLevel, ')
          ..write('roastDate: $roastDate, ')
          ..write('photoAt: $photoAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('empty: $empty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, roastLevel, roastDate, photoAt, createdAt, empty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.roastLevel == this.roastLevel &&
          other.roastDate == this.roastDate &&
          other.photoAt == this.photoAt &&
          other.createdAt == this.createdAt &&
          other.empty == this.empty);
}

class BeansCompanion extends UpdateCompanion<BeanRow> {
  final Value<int> id;
  final Value<String?> title;
  final Value<RoastLevel> roastLevel;
  final Value<DateTime?> roastDate;
  final Value<DateTime?> photoAt;
  final Value<DateTime> createdAt;
  final Value<bool> empty;
  const BeansCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.roastLevel = const Value.absent(),
    this.roastDate = const Value.absent(),
    this.photoAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.empty = const Value.absent(),
  });
  BeansCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    required RoastLevel roastLevel,
    this.roastDate = const Value.absent(),
    this.photoAt = const Value.absent(),
    required DateTime createdAt,
    this.empty = const Value.absent(),
  }) : roastLevel = Value(roastLevel),
       createdAt = Value(createdAt);
  static Insertable<BeanRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? roastLevel,
    Expression<DateTime>? roastDate,
    Expression<DateTime>? photoAt,
    Expression<DateTime>? createdAt,
    Expression<bool>? empty,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (roastLevel != null) 'roast_level': roastLevel,
      if (roastDate != null) 'roast_date': roastDate,
      if (photoAt != null) 'photo_at': photoAt,
      if (createdAt != null) 'created_at': createdAt,
      if (empty != null) 'empty': empty,
    });
  }

  BeansCompanion copyWith({
    Value<int>? id,
    Value<String?>? title,
    Value<RoastLevel>? roastLevel,
    Value<DateTime?>? roastDate,
    Value<DateTime?>? photoAt,
    Value<DateTime>? createdAt,
    Value<bool>? empty,
  }) {
    return BeansCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      roastLevel: roastLevel ?? this.roastLevel,
      roastDate: roastDate ?? this.roastDate,
      photoAt: photoAt ?? this.photoAt,
      createdAt: createdAt ?? this.createdAt,
      empty: empty ?? this.empty,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (roastLevel.present) {
      map['roast_level'] = Variable<String>(
        $BeansTable.$converterroastLevel.toSql(roastLevel.value),
      );
    }
    if (roastDate.present) {
      map['roast_date'] = Variable<DateTime>(roastDate.value);
    }
    if (photoAt.present) {
      map['photo_at'] = Variable<DateTime>(photoAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (empty.present) {
      map['empty'] = Variable<bool>(empty.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeansCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('roastLevel: $roastLevel, ')
          ..write('roastDate: $roastDate, ')
          ..write('photoAt: $photoAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('empty: $empty')
          ..write(')'))
        .toString();
  }
}

class $BeanPhotosTable extends BeanPhotos
    with TableInfo<$BeanPhotosTable, BeanPhotoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeanPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<int> beanId = GeneratedColumn<int>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _jpegMeta = const VerificationMeta('jpeg');
  @override
  late final GeneratedColumn<Uint8List> jpeg = GeneratedColumn<Uint8List>(
    'jpeg',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [beanId, jpeg];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bean_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanPhotoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('jpeg')) {
      context.handle(
        _jpegMeta,
        jpeg.isAcceptableOrUnknown(data['jpeg']!, _jpegMeta),
      );
    } else if (isInserting) {
      context.missing(_jpegMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {beanId};
  @override
  BeanPhotoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanPhotoRow(
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bean_id'],
      )!,
      jpeg: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}jpeg'],
      )!,
    );
  }

  @override
  $BeanPhotosTable createAlias(String alias) {
    return $BeanPhotosTable(attachedDatabase, alias);
  }
}

class BeanPhotoRow extends DataClass implements Insertable<BeanPhotoRow> {
  final int beanId;
  final Uint8List jpeg;
  const BeanPhotoRow({required this.beanId, required this.jpeg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bean_id'] = Variable<int>(beanId);
    map['jpeg'] = Variable<Uint8List>(jpeg);
    return map;
  }

  BeanPhotosCompanion toCompanion(bool nullToAbsent) {
    return BeanPhotosCompanion(beanId: Value(beanId), jpeg: Value(jpeg));
  }

  factory BeanPhotoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanPhotoRow(
      beanId: serializer.fromJson<int>(json['beanId']),
      jpeg: serializer.fromJson<Uint8List>(json['jpeg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'beanId': serializer.toJson<int>(beanId),
      'jpeg': serializer.toJson<Uint8List>(jpeg),
    };
  }

  BeanPhotoRow copyWith({int? beanId, Uint8List? jpeg}) =>
      BeanPhotoRow(beanId: beanId ?? this.beanId, jpeg: jpeg ?? this.jpeg);
  BeanPhotoRow copyWithCompanion(BeanPhotosCompanion data) {
    return BeanPhotoRow(
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      jpeg: data.jpeg.present ? data.jpeg.value : this.jpeg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanPhotoRow(')
          ..write('beanId: $beanId, ')
          ..write('jpeg: $jpeg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(beanId, $driftBlobEquality.hash(jpeg));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanPhotoRow &&
          other.beanId == this.beanId &&
          $driftBlobEquality.equals(other.jpeg, this.jpeg));
}

class BeanPhotosCompanion extends UpdateCompanion<BeanPhotoRow> {
  final Value<int> beanId;
  final Value<Uint8List> jpeg;
  const BeanPhotosCompanion({
    this.beanId = const Value.absent(),
    this.jpeg = const Value.absent(),
  });
  BeanPhotosCompanion.insert({
    this.beanId = const Value.absent(),
    required Uint8List jpeg,
  }) : jpeg = Value(jpeg);
  static Insertable<BeanPhotoRow> custom({
    Expression<int>? beanId,
    Expression<Uint8List>? jpeg,
  }) {
    return RawValuesInsertable({
      if (beanId != null) 'bean_id': beanId,
      if (jpeg != null) 'jpeg': jpeg,
    });
  }

  BeanPhotosCompanion copyWith({Value<int>? beanId, Value<Uint8List>? jpeg}) {
    return BeanPhotosCompanion(
      beanId: beanId ?? this.beanId,
      jpeg: jpeg ?? this.jpeg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (beanId.present) {
      map['bean_id'] = Variable<int>(beanId.value);
    }
    if (jpeg.present) {
      map['jpeg'] = Variable<Uint8List>(jpeg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeanPhotosCompanion(')
          ..write('beanId: $beanId, ')
          ..write('jpeg: $jpeg')
          ..write(')'))
        .toString();
  }
}

class $GrindersTable extends Grinders
    with TableInfo<$GrindersTable, GrinderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstNumberMeta = const VerificationMeta(
    'firstNumber',
  );
  @override
  late final GeneratedColumn<int> firstNumber = GeneratedColumn<int>(
    'first_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastNumberMeta = const VerificationMeta(
    'lastNumber',
  );
  @override
  late final GeneratedColumn<int> lastNumber = GeneratedColumn<int>(
    'last_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepsPerNumberMeta = const VerificationMeta(
    'stepsPerNumber',
  );
  @override
  late final GeneratedColumn<int> stepsPerNumber = GeneratedColumn<int>(
    'steps_per_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _higherIsFinerMeta = const VerificationMeta(
    'higherIsFiner',
  );
  @override
  late final GeneratedColumn<bool> higherIsFiner = GeneratedColumn<bool>(
    'higher_is_finer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("higher_is_finer" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _continuousMeta = const VerificationMeta(
    'continuous',
  );
  @override
  late final GeneratedColumn<bool> continuous = GeneratedColumn<bool>(
    'continuous',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("continuous" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _fixStepClicksMeta = const VerificationMeta(
    'fixStepClicks',
  );
  @override
  late final GeneratedColumn<int> fixStepClicks = GeneratedColumn<int>(
    'fix_step_clicks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    firstNumber,
    lastNumber,
    stepsPerNumber,
    higherIsFiner,
    continuous,
    fixStepClicks,
    position,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grinders';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrinderRow> instance, {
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
    if (data.containsKey('first_number')) {
      context.handle(
        _firstNumberMeta,
        firstNumber.isAcceptableOrUnknown(
          data['first_number']!,
          _firstNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstNumberMeta);
    }
    if (data.containsKey('last_number')) {
      context.handle(
        _lastNumberMeta,
        lastNumber.isAcceptableOrUnknown(data['last_number']!, _lastNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNumberMeta);
    }
    if (data.containsKey('steps_per_number')) {
      context.handle(
        _stepsPerNumberMeta,
        stepsPerNumber.isAcceptableOrUnknown(
          data['steps_per_number']!,
          _stepsPerNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stepsPerNumberMeta);
    }
    if (data.containsKey('higher_is_finer')) {
      context.handle(
        _higherIsFinerMeta,
        higherIsFiner.isAcceptableOrUnknown(
          data['higher_is_finer']!,
          _higherIsFinerMeta,
        ),
      );
    }
    if (data.containsKey('continuous')) {
      context.handle(
        _continuousMeta,
        continuous.isAcceptableOrUnknown(data['continuous']!, _continuousMeta),
      );
    }
    if (data.containsKey('fix_step_clicks')) {
      context.handle(
        _fixStepClicksMeta,
        fixStepClicks.isAcceptableOrUnknown(
          data['fix_step_clicks']!,
          _fixStepClicksMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrinderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrinderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      firstNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_number'],
      )!,
      lastNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_number'],
      )!,
      stepsPerNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}steps_per_number'],
      )!,
      higherIsFiner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}higher_is_finer'],
      )!,
      continuous: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}continuous'],
      )!,
      fixStepClicks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fix_step_clicks'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GrindersTable createAlias(String alias) {
    return $GrindersTable(attachedDatabase, alias);
  }
}

class GrinderRow extends DataClass implements Insertable<GrinderRow> {
  final int id;
  final String name;
  final int firstNumber;
  final int lastNumber;
  final int stepsPerNumber;
  final bool higherIsFiner;
  final bool continuous;
  final int fixStepClicks;

  /// In ticks (4 per click since v6, 10 in v5).
  final int position;
  final DateTime createdAt;
  const GrinderRow({
    required this.id,
    required this.name,
    required this.firstNumber,
    required this.lastNumber,
    required this.stepsPerNumber,
    required this.higherIsFiner,
    required this.continuous,
    required this.fixStepClicks,
    required this.position,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['first_number'] = Variable<int>(firstNumber);
    map['last_number'] = Variable<int>(lastNumber);
    map['steps_per_number'] = Variable<int>(stepsPerNumber);
    map['higher_is_finer'] = Variable<bool>(higherIsFiner);
    map['continuous'] = Variable<bool>(continuous);
    map['fix_step_clicks'] = Variable<int>(fixStepClicks);
    map['position'] = Variable<int>(position);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GrindersCompanion toCompanion(bool nullToAbsent) {
    return GrindersCompanion(
      id: Value(id),
      name: Value(name),
      firstNumber: Value(firstNumber),
      lastNumber: Value(lastNumber),
      stepsPerNumber: Value(stepsPerNumber),
      higherIsFiner: Value(higherIsFiner),
      continuous: Value(continuous),
      fixStepClicks: Value(fixStepClicks),
      position: Value(position),
      createdAt: Value(createdAt),
    );
  }

  factory GrinderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrinderRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      firstNumber: serializer.fromJson<int>(json['firstNumber']),
      lastNumber: serializer.fromJson<int>(json['lastNumber']),
      stepsPerNumber: serializer.fromJson<int>(json['stepsPerNumber']),
      higherIsFiner: serializer.fromJson<bool>(json['higherIsFiner']),
      continuous: serializer.fromJson<bool>(json['continuous']),
      fixStepClicks: serializer.fromJson<int>(json['fixStepClicks']),
      position: serializer.fromJson<int>(json['position']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'firstNumber': serializer.toJson<int>(firstNumber),
      'lastNumber': serializer.toJson<int>(lastNumber),
      'stepsPerNumber': serializer.toJson<int>(stepsPerNumber),
      'higherIsFiner': serializer.toJson<bool>(higherIsFiner),
      'continuous': serializer.toJson<bool>(continuous),
      'fixStepClicks': serializer.toJson<int>(fixStepClicks),
      'position': serializer.toJson<int>(position),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GrinderRow copyWith({
    int? id,
    String? name,
    int? firstNumber,
    int? lastNumber,
    int? stepsPerNumber,
    bool? higherIsFiner,
    bool? continuous,
    int? fixStepClicks,
    int? position,
    DateTime? createdAt,
  }) => GrinderRow(
    id: id ?? this.id,
    name: name ?? this.name,
    firstNumber: firstNumber ?? this.firstNumber,
    lastNumber: lastNumber ?? this.lastNumber,
    stepsPerNumber: stepsPerNumber ?? this.stepsPerNumber,
    higherIsFiner: higherIsFiner ?? this.higherIsFiner,
    continuous: continuous ?? this.continuous,
    fixStepClicks: fixStepClicks ?? this.fixStepClicks,
    position: position ?? this.position,
    createdAt: createdAt ?? this.createdAt,
  );
  GrinderRow copyWithCompanion(GrindersCompanion data) {
    return GrinderRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      firstNumber: data.firstNumber.present
          ? data.firstNumber.value
          : this.firstNumber,
      lastNumber: data.lastNumber.present
          ? data.lastNumber.value
          : this.lastNumber,
      stepsPerNumber: data.stepsPerNumber.present
          ? data.stepsPerNumber.value
          : this.stepsPerNumber,
      higherIsFiner: data.higherIsFiner.present
          ? data.higherIsFiner.value
          : this.higherIsFiner,
      continuous: data.continuous.present
          ? data.continuous.value
          : this.continuous,
      fixStepClicks: data.fixStepClicks.present
          ? data.fixStepClicks.value
          : this.fixStepClicks,
      position: data.position.present ? data.position.value : this.position,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrinderRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('firstNumber: $firstNumber, ')
          ..write('lastNumber: $lastNumber, ')
          ..write('stepsPerNumber: $stepsPerNumber, ')
          ..write('higherIsFiner: $higherIsFiner, ')
          ..write('continuous: $continuous, ')
          ..write('fixStepClicks: $fixStepClicks, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    firstNumber,
    lastNumber,
    stepsPerNumber,
    higherIsFiner,
    continuous,
    fixStepClicks,
    position,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrinderRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.firstNumber == this.firstNumber &&
          other.lastNumber == this.lastNumber &&
          other.stepsPerNumber == this.stepsPerNumber &&
          other.higherIsFiner == this.higherIsFiner &&
          other.continuous == this.continuous &&
          other.fixStepClicks == this.fixStepClicks &&
          other.position == this.position &&
          other.createdAt == this.createdAt);
}

class GrindersCompanion extends UpdateCompanion<GrinderRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> firstNumber;
  final Value<int> lastNumber;
  final Value<int> stepsPerNumber;
  final Value<bool> higherIsFiner;
  final Value<bool> continuous;
  final Value<int> fixStepClicks;
  final Value<int> position;
  final Value<DateTime> createdAt;
  const GrindersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.firstNumber = const Value.absent(),
    this.lastNumber = const Value.absent(),
    this.stepsPerNumber = const Value.absent(),
    this.higherIsFiner = const Value.absent(),
    this.continuous = const Value.absent(),
    this.fixStepClicks = const Value.absent(),
    this.position = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GrindersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int firstNumber,
    required int lastNumber,
    required int stepsPerNumber,
    this.higherIsFiner = const Value.absent(),
    this.continuous = const Value.absent(),
    this.fixStepClicks = const Value.absent(),
    this.position = const Value.absent(),
    required DateTime createdAt,
  }) : name = Value(name),
       firstNumber = Value(firstNumber),
       lastNumber = Value(lastNumber),
       stepsPerNumber = Value(stepsPerNumber),
       createdAt = Value(createdAt);
  static Insertable<GrinderRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? firstNumber,
    Expression<int>? lastNumber,
    Expression<int>? stepsPerNumber,
    Expression<bool>? higherIsFiner,
    Expression<bool>? continuous,
    Expression<int>? fixStepClicks,
    Expression<int>? position,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (firstNumber != null) 'first_number': firstNumber,
      if (lastNumber != null) 'last_number': lastNumber,
      if (stepsPerNumber != null) 'steps_per_number': stepsPerNumber,
      if (higherIsFiner != null) 'higher_is_finer': higherIsFiner,
      if (continuous != null) 'continuous': continuous,
      if (fixStepClicks != null) 'fix_step_clicks': fixStepClicks,
      if (position != null) 'position': position,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GrindersCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? firstNumber,
    Value<int>? lastNumber,
    Value<int>? stepsPerNumber,
    Value<bool>? higherIsFiner,
    Value<bool>? continuous,
    Value<int>? fixStepClicks,
    Value<int>? position,
    Value<DateTime>? createdAt,
  }) {
    return GrindersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      firstNumber: firstNumber ?? this.firstNumber,
      lastNumber: lastNumber ?? this.lastNumber,
      stepsPerNumber: stepsPerNumber ?? this.stepsPerNumber,
      higherIsFiner: higherIsFiner ?? this.higherIsFiner,
      continuous: continuous ?? this.continuous,
      fixStepClicks: fixStepClicks ?? this.fixStepClicks,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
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
    if (firstNumber.present) {
      map['first_number'] = Variable<int>(firstNumber.value);
    }
    if (lastNumber.present) {
      map['last_number'] = Variable<int>(lastNumber.value);
    }
    if (stepsPerNumber.present) {
      map['steps_per_number'] = Variable<int>(stepsPerNumber.value);
    }
    if (higherIsFiner.present) {
      map['higher_is_finer'] = Variable<bool>(higherIsFiner.value);
    }
    if (continuous.present) {
      map['continuous'] = Variable<bool>(continuous.value);
    }
    if (fixStepClicks.present) {
      map['fix_step_clicks'] = Variable<int>(fixStepClicks.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrindersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('firstNumber: $firstNumber, ')
          ..write('lastNumber: $lastNumber, ')
          ..write('stepsPerNumber: $stepsPerNumber, ')
          ..write('higherIsFiner: $higherIsFiner, ')
          ..write('continuous: $continuous, ')
          ..write('fixStepClicks: $fixStepClicks, ')
          ..write('position: $position, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GrindSettingsTable extends GrindSettings
    with TableInfo<$GrindSettingsTable, GrindSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GrindSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<int> beanId = GeneratedColumn<int>(
    'bean_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _grinderIdMeta = const VerificationMeta(
    'grinderId',
  );
  @override
  late final GeneratedColumn<int> grinderId = GeneratedColumn<int>(
    'grinder_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grinders (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ticksMeta = const VerificationMeta('ticks');
  @override
  late final GeneratedColumn<int> ticks = GeneratedColumn<int>(
    'ticks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goodMeta = const VerificationMeta('good');
  @override
  late final GeneratedColumn<bool> good = GeneratedColumn<bool>(
    'good',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("good" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _plannedMeta = const VerificationMeta(
    'planned',
  );
  @override
  late final GeneratedColumn<bool> planned = GeneratedColumn<bool>(
    'planned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("planned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    beanId,
    grinderId,
    method,
    ticks,
    good,
    planned,
    confirmed,
    savedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'grind_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<GrindSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('grinder_id')) {
      context.handle(
        _grinderIdMeta,
        grinderId.isAcceptableOrUnknown(data['grinder_id']!, _grinderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_grinderIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('ticks')) {
      context.handle(
        _ticksMeta,
        ticks.isAcceptableOrUnknown(data['ticks']!, _ticksMeta),
      );
    } else if (isInserting) {
      context.missing(_ticksMeta);
    }
    if (data.containsKey('good')) {
      context.handle(
        _goodMeta,
        good.isAcceptableOrUnknown(data['good']!, _goodMeta),
      );
    }
    if (data.containsKey('planned')) {
      context.handle(
        _plannedMeta,
        planned.isAcceptableOrUnknown(data['planned']!, _plannedMeta),
      );
    }
    if (data.containsKey('confirmed')) {
      context.handle(
        _confirmedMeta,
        confirmed.isAcceptableOrUnknown(data['confirmed']!, _confirmedMeta),
      );
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GrindSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GrindSettingRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bean_id'],
      ),
      grinderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grinder_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      ticks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ticks'],
      )!,
      good: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}good'],
      )!,
      planned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}planned'],
      )!,
      confirmed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}confirmed'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $GrindSettingsTable createAlias(String alias) {
    return $GrindSettingsTable(attachedDatabase, alias);
  }
}

class GrindSettingRow extends DataClass implements Insertable<GrindSettingRow> {
  final int id;
  final int? beanId;
  final int grinderId;
  final String method;

  /// Ticks, 4 per click since v6 (10 in v5; was `clicks`).
  final int ticks;
  final bool good;

  /// Where Taste & Fix says to go next time; wins over older good ones.
  final bool planned;

  /// Good and tasted: a sweet spot in Taste & Fix, not just Finish.
  final bool confirmed;
  final DateTime savedAt;
  const GrindSettingRow({
    required this.id,
    this.beanId,
    required this.grinderId,
    required this.method,
    required this.ticks,
    required this.good,
    required this.planned,
    required this.confirmed,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || beanId != null) {
      map['bean_id'] = Variable<int>(beanId);
    }
    map['grinder_id'] = Variable<int>(grinderId);
    map['method'] = Variable<String>(method);
    map['ticks'] = Variable<int>(ticks);
    map['good'] = Variable<bool>(good);
    map['planned'] = Variable<bool>(planned);
    map['confirmed'] = Variable<bool>(confirmed);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  GrindSettingsCompanion toCompanion(bool nullToAbsent) {
    return GrindSettingsCompanion(
      id: Value(id),
      beanId: beanId == null && nullToAbsent
          ? const Value.absent()
          : Value(beanId),
      grinderId: Value(grinderId),
      method: Value(method),
      ticks: Value(ticks),
      good: Value(good),
      planned: Value(planned),
      confirmed: Value(confirmed),
      savedAt: Value(savedAt),
    );
  }

  factory GrindSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GrindSettingRow(
      id: serializer.fromJson<int>(json['id']),
      beanId: serializer.fromJson<int?>(json['beanId']),
      grinderId: serializer.fromJson<int>(json['grinderId']),
      method: serializer.fromJson<String>(json['method']),
      ticks: serializer.fromJson<int>(json['ticks']),
      good: serializer.fromJson<bool>(json['good']),
      planned: serializer.fromJson<bool>(json['planned']),
      confirmed: serializer.fromJson<bool>(json['confirmed']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'beanId': serializer.toJson<int?>(beanId),
      'grinderId': serializer.toJson<int>(grinderId),
      'method': serializer.toJson<String>(method),
      'ticks': serializer.toJson<int>(ticks),
      'good': serializer.toJson<bool>(good),
      'planned': serializer.toJson<bool>(planned),
      'confirmed': serializer.toJson<bool>(confirmed),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  GrindSettingRow copyWith({
    int? id,
    Value<int?> beanId = const Value.absent(),
    int? grinderId,
    String? method,
    int? ticks,
    bool? good,
    bool? planned,
    bool? confirmed,
    DateTime? savedAt,
  }) => GrindSettingRow(
    id: id ?? this.id,
    beanId: beanId.present ? beanId.value : this.beanId,
    grinderId: grinderId ?? this.grinderId,
    method: method ?? this.method,
    ticks: ticks ?? this.ticks,
    good: good ?? this.good,
    planned: planned ?? this.planned,
    confirmed: confirmed ?? this.confirmed,
    savedAt: savedAt ?? this.savedAt,
  );
  GrindSettingRow copyWithCompanion(GrindSettingsCompanion data) {
    return GrindSettingRow(
      id: data.id.present ? data.id.value : this.id,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      grinderId: data.grinderId.present ? data.grinderId.value : this.grinderId,
      method: data.method.present ? data.method.value : this.method,
      ticks: data.ticks.present ? data.ticks.value : this.ticks,
      good: data.good.present ? data.good.value : this.good,
      planned: data.planned.present ? data.planned.value : this.planned,
      confirmed: data.confirmed.present ? data.confirmed.value : this.confirmed,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GrindSettingRow(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('ticks: $ticks, ')
          ..write('good: $good, ')
          ..write('planned: $planned, ')
          ..write('confirmed: $confirmed, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    beanId,
    grinderId,
    method,
    ticks,
    good,
    planned,
    confirmed,
    savedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrindSettingRow &&
          other.id == this.id &&
          other.beanId == this.beanId &&
          other.grinderId == this.grinderId &&
          other.method == this.method &&
          other.ticks == this.ticks &&
          other.good == this.good &&
          other.planned == this.planned &&
          other.confirmed == this.confirmed &&
          other.savedAt == this.savedAt);
}

class GrindSettingsCompanion extends UpdateCompanion<GrindSettingRow> {
  final Value<int> id;
  final Value<int?> beanId;
  final Value<int> grinderId;
  final Value<String> method;
  final Value<int> ticks;
  final Value<bool> good;
  final Value<bool> planned;
  final Value<bool> confirmed;
  final Value<DateTime> savedAt;
  const GrindSettingsCompanion({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.method = const Value.absent(),
    this.ticks = const Value.absent(),
    this.good = const Value.absent(),
    this.planned = const Value.absent(),
    this.confirmed = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  GrindSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    required int grinderId,
    required String method,
    required int ticks,
    this.good = const Value.absent(),
    this.planned = const Value.absent(),
    this.confirmed = const Value.absent(),
    required DateTime savedAt,
  }) : grinderId = Value(grinderId),
       method = Value(method),
       ticks = Value(ticks),
       savedAt = Value(savedAt);
  static Insertable<GrindSettingRow> custom({
    Expression<int>? id,
    Expression<int>? beanId,
    Expression<int>? grinderId,
    Expression<String>? method,
    Expression<int>? ticks,
    Expression<bool>? good,
    Expression<bool>? planned,
    Expression<bool>? confirmed,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beanId != null) 'bean_id': beanId,
      if (grinderId != null) 'grinder_id': grinderId,
      if (method != null) 'method': method,
      if (ticks != null) 'ticks': ticks,
      if (good != null) 'good': good,
      if (planned != null) 'planned': planned,
      if (confirmed != null) 'confirmed': confirmed,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  GrindSettingsCompanion copyWith({
    Value<int>? id,
    Value<int?>? beanId,
    Value<int>? grinderId,
    Value<String>? method,
    Value<int>? ticks,
    Value<bool>? good,
    Value<bool>? planned,
    Value<bool>? confirmed,
    Value<DateTime>? savedAt,
  }) {
    return GrindSettingsCompanion(
      id: id ?? this.id,
      beanId: beanId ?? this.beanId,
      grinderId: grinderId ?? this.grinderId,
      method: method ?? this.method,
      ticks: ticks ?? this.ticks,
      good: good ?? this.good,
      planned: planned ?? this.planned,
      confirmed: confirmed ?? this.confirmed,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<int>(beanId.value);
    }
    if (grinderId.present) {
      map['grinder_id'] = Variable<int>(grinderId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (ticks.present) {
      map['ticks'] = Variable<int>(ticks.value);
    }
    if (good.present) {
      map['good'] = Variable<bool>(good.value);
    }
    if (planned.present) {
      map['planned'] = Variable<bool>(planned.value);
    }
    if (confirmed.present) {
      map['confirmed'] = Variable<bool>(confirmed.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GrindSettingsCompanion(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('ticks: $ticks, ')
          ..write('good: $good, ')
          ..write('planned: $planned, ')
          ..write('confirmed: $confirmed, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }
}

class $BrewsTable extends Brews with TableInfo<$BrewsTable, BrewRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrewsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<int> beanId = GeneratedColumn<int>(
    'bean_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _grinderIdMeta = const VerificationMeta(
    'grinderId',
  );
  @override
  late final GeneratedColumn<int> grinderId = GeneratedColumn<int>(
    'grinder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grinders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grindTicksMeta = const VerificationMeta(
    'grindTicks',
  );
  @override
  late final GeneratedColumn<int> grindTicks = GeneratedColumn<int>(
    'grind_ticks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseDgMeta = const VerificationMeta('doseDg');
  @override
  late final GeneratedColumn<int> doseDg = GeneratedColumn<int>(
    'dose_dg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratioX10Meta = const VerificationMeta(
    'ratioX10',
  );
  @override
  late final GeneratedColumn<int> ratioX10 = GeneratedColumn<int>(
    'ratio_x10',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _yieldDgMeta = const VerificationMeta(
    'yieldDg',
  );
  @override
  late final GeneratedColumn<int> yieldDg = GeneratedColumn<int>(
    'yield_dg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _shotMillisMeta = const VerificationMeta(
    'shotMillis',
  );
  @override
  late final GeneratedColumn<int> shotMillis = GeneratedColumn<int>(
    'shot_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BrewOutcome?, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<BrewOutcome?>($BrewsTable.$converteroutcomen);
  static const VerificationMeta _brewedAtMeta = const VerificationMeta(
    'brewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> brewedAt = GeneratedColumn<DateTime>(
    'brewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recipeCodeMeta = const VerificationMeta(
    'recipeCode',
  );
  @override
  late final GeneratedColumn<String> recipeCode = GeneratedColumn<String>(
    'recipe_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    beanId,
    grinderId,
    method,
    grindTicks,
    doseDg,
    ratioX10,
    yieldDg,
    shotMillis,
    outcome,
    brewedAt,
    recipeCode,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'brews';
  @override
  VerificationContext validateIntegrity(
    Insertable<BrewRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('grinder_id')) {
      context.handle(
        _grinderIdMeta,
        grinderId.isAcceptableOrUnknown(data['grinder_id']!, _grinderIdMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('grind_ticks')) {
      context.handle(
        _grindTicksMeta,
        grindTicks.isAcceptableOrUnknown(data['grind_ticks']!, _grindTicksMeta),
      );
    }
    if (data.containsKey('dose_dg')) {
      context.handle(
        _doseDgMeta,
        doseDg.isAcceptableOrUnknown(data['dose_dg']!, _doseDgMeta),
      );
    } else if (isInserting) {
      context.missing(_doseDgMeta);
    }
    if (data.containsKey('ratio_x10')) {
      context.handle(
        _ratioX10Meta,
        ratioX10.isAcceptableOrUnknown(data['ratio_x10']!, _ratioX10Meta),
      );
    } else if (isInserting) {
      context.missing(_ratioX10Meta);
    }
    if (data.containsKey('yield_dg')) {
      context.handle(
        _yieldDgMeta,
        yieldDg.isAcceptableOrUnknown(data['yield_dg']!, _yieldDgMeta),
      );
    } else if (isInserting) {
      context.missing(_yieldDgMeta);
    }
    if (data.containsKey('shot_millis')) {
      context.handle(
        _shotMillisMeta,
        shotMillis.isAcceptableOrUnknown(data['shot_millis']!, _shotMillisMeta),
      );
    }
    if (data.containsKey('brewed_at')) {
      context.handle(
        _brewedAtMeta,
        brewedAt.isAcceptableOrUnknown(data['brewed_at']!, _brewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_brewedAtMeta);
    }
    if (data.containsKey('recipe_code')) {
      context.handle(
        _recipeCodeMeta,
        recipeCode.isAcceptableOrUnknown(data['recipe_code']!, _recipeCodeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrewRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrewRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bean_id'],
      ),
      grinderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grinder_id'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      grindTicks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grind_ticks'],
      ),
      doseDg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dose_dg'],
      )!,
      ratioX10: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ratio_x10'],
      )!,
      yieldDg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yield_dg'],
      )!,
      shotMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}shot_millis'],
      ),
      outcome: $BrewsTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        ),
      ),
      brewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}brewed_at'],
      )!,
      recipeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recipe_code'],
      ),
    );
  }

  @override
  $BrewsTable createAlias(String alias) {
    return $BrewsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BrewOutcome, String, String> $converteroutcome =
      const EnumNameConverter<BrewOutcome>(BrewOutcome.values);
  static JsonTypeConverter2<BrewOutcome?, String?, String?> $converteroutcomen =
      JsonTypeConverter2.asNullable($converteroutcome);
}

class BrewRow extends DataClass implements Insertable<BrewRow> {
  final int id;
  final int? beanId;
  final int? grinderId;
  final String method;
  final int? grindTicks;
  final int doseDg;
  final int ratioX10;
  final int yieldDg;
  final int? shotMillis;
  final BrewOutcome? outcome;
  final DateTime brewedAt;

  /// The whole filter recipe (pours included) as a `RecipeCodec` payload;
  /// `null` for espresso, whose recipe is the three numbers above.
  final String? recipeCode;
  const BrewRow({
    required this.id,
    this.beanId,
    this.grinderId,
    required this.method,
    this.grindTicks,
    required this.doseDg,
    required this.ratioX10,
    required this.yieldDg,
    this.shotMillis,
    this.outcome,
    required this.brewedAt,
    this.recipeCode,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || beanId != null) {
      map['bean_id'] = Variable<int>(beanId);
    }
    if (!nullToAbsent || grinderId != null) {
      map['grinder_id'] = Variable<int>(grinderId);
    }
    map['method'] = Variable<String>(method);
    if (!nullToAbsent || grindTicks != null) {
      map['grind_ticks'] = Variable<int>(grindTicks);
    }
    map['dose_dg'] = Variable<int>(doseDg);
    map['ratio_x10'] = Variable<int>(ratioX10);
    map['yield_dg'] = Variable<int>(yieldDg);
    if (!nullToAbsent || shotMillis != null) {
      map['shot_millis'] = Variable<int>(shotMillis);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(
        $BrewsTable.$converteroutcomen.toSql(outcome),
      );
    }
    map['brewed_at'] = Variable<DateTime>(brewedAt);
    if (!nullToAbsent || recipeCode != null) {
      map['recipe_code'] = Variable<String>(recipeCode);
    }
    return map;
  }

  BrewsCompanion toCompanion(bool nullToAbsent) {
    return BrewsCompanion(
      id: Value(id),
      beanId: beanId == null && nullToAbsent
          ? const Value.absent()
          : Value(beanId),
      grinderId: grinderId == null && nullToAbsent
          ? const Value.absent()
          : Value(grinderId),
      method: Value(method),
      grindTicks: grindTicks == null && nullToAbsent
          ? const Value.absent()
          : Value(grindTicks),
      doseDg: Value(doseDg),
      ratioX10: Value(ratioX10),
      yieldDg: Value(yieldDg),
      shotMillis: shotMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(shotMillis),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      brewedAt: Value(brewedAt),
      recipeCode: recipeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeCode),
    );
  }

  factory BrewRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrewRow(
      id: serializer.fromJson<int>(json['id']),
      beanId: serializer.fromJson<int?>(json['beanId']),
      grinderId: serializer.fromJson<int?>(json['grinderId']),
      method: serializer.fromJson<String>(json['method']),
      grindTicks: serializer.fromJson<int?>(json['grindTicks']),
      doseDg: serializer.fromJson<int>(json['doseDg']),
      ratioX10: serializer.fromJson<int>(json['ratioX10']),
      yieldDg: serializer.fromJson<int>(json['yieldDg']),
      shotMillis: serializer.fromJson<int?>(json['shotMillis']),
      outcome: $BrewsTable.$converteroutcomen.fromJson(
        serializer.fromJson<String?>(json['outcome']),
      ),
      brewedAt: serializer.fromJson<DateTime>(json['brewedAt']),
      recipeCode: serializer.fromJson<String?>(json['recipeCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'beanId': serializer.toJson<int?>(beanId),
      'grinderId': serializer.toJson<int?>(grinderId),
      'method': serializer.toJson<String>(method),
      'grindTicks': serializer.toJson<int?>(grindTicks),
      'doseDg': serializer.toJson<int>(doseDg),
      'ratioX10': serializer.toJson<int>(ratioX10),
      'yieldDg': serializer.toJson<int>(yieldDg),
      'shotMillis': serializer.toJson<int?>(shotMillis),
      'outcome': serializer.toJson<String?>(
        $BrewsTable.$converteroutcomen.toJson(outcome),
      ),
      'brewedAt': serializer.toJson<DateTime>(brewedAt),
      'recipeCode': serializer.toJson<String?>(recipeCode),
    };
  }

  BrewRow copyWith({
    int? id,
    Value<int?> beanId = const Value.absent(),
    Value<int?> grinderId = const Value.absent(),
    String? method,
    Value<int?> grindTicks = const Value.absent(),
    int? doseDg,
    int? ratioX10,
    int? yieldDg,
    Value<int?> shotMillis = const Value.absent(),
    Value<BrewOutcome?> outcome = const Value.absent(),
    DateTime? brewedAt,
    Value<String?> recipeCode = const Value.absent(),
  }) => BrewRow(
    id: id ?? this.id,
    beanId: beanId.present ? beanId.value : this.beanId,
    grinderId: grinderId.present ? grinderId.value : this.grinderId,
    method: method ?? this.method,
    grindTicks: grindTicks.present ? grindTicks.value : this.grindTicks,
    doseDg: doseDg ?? this.doseDg,
    ratioX10: ratioX10 ?? this.ratioX10,
    yieldDg: yieldDg ?? this.yieldDg,
    shotMillis: shotMillis.present ? shotMillis.value : this.shotMillis,
    outcome: outcome.present ? outcome.value : this.outcome,
    brewedAt: brewedAt ?? this.brewedAt,
    recipeCode: recipeCode.present ? recipeCode.value : this.recipeCode,
  );
  BrewRow copyWithCompanion(BrewsCompanion data) {
    return BrewRow(
      id: data.id.present ? data.id.value : this.id,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      grinderId: data.grinderId.present ? data.grinderId.value : this.grinderId,
      method: data.method.present ? data.method.value : this.method,
      grindTicks: data.grindTicks.present
          ? data.grindTicks.value
          : this.grindTicks,
      doseDg: data.doseDg.present ? data.doseDg.value : this.doseDg,
      ratioX10: data.ratioX10.present ? data.ratioX10.value : this.ratioX10,
      yieldDg: data.yieldDg.present ? data.yieldDg.value : this.yieldDg,
      shotMillis: data.shotMillis.present
          ? data.shotMillis.value
          : this.shotMillis,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      brewedAt: data.brewedAt.present ? data.brewedAt.value : this.brewedAt,
      recipeCode: data.recipeCode.present
          ? data.recipeCode.value
          : this.recipeCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrewRow(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('grindTicks: $grindTicks, ')
          ..write('doseDg: $doseDg, ')
          ..write('ratioX10: $ratioX10, ')
          ..write('yieldDg: $yieldDg, ')
          ..write('shotMillis: $shotMillis, ')
          ..write('outcome: $outcome, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('recipeCode: $recipeCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    beanId,
    grinderId,
    method,
    grindTicks,
    doseDg,
    ratioX10,
    yieldDg,
    shotMillis,
    outcome,
    brewedAt,
    recipeCode,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrewRow &&
          other.id == this.id &&
          other.beanId == this.beanId &&
          other.grinderId == this.grinderId &&
          other.method == this.method &&
          other.grindTicks == this.grindTicks &&
          other.doseDg == this.doseDg &&
          other.ratioX10 == this.ratioX10 &&
          other.yieldDg == this.yieldDg &&
          other.shotMillis == this.shotMillis &&
          other.outcome == this.outcome &&
          other.brewedAt == this.brewedAt &&
          other.recipeCode == this.recipeCode);
}

class BrewsCompanion extends UpdateCompanion<BrewRow> {
  final Value<int> id;
  final Value<int?> beanId;
  final Value<int?> grinderId;
  final Value<String> method;
  final Value<int?> grindTicks;
  final Value<int> doseDg;
  final Value<int> ratioX10;
  final Value<int> yieldDg;
  final Value<int?> shotMillis;
  final Value<BrewOutcome?> outcome;
  final Value<DateTime> brewedAt;
  final Value<String?> recipeCode;
  const BrewsCompanion({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.method = const Value.absent(),
    this.grindTicks = const Value.absent(),
    this.doseDg = const Value.absent(),
    this.ratioX10 = const Value.absent(),
    this.yieldDg = const Value.absent(),
    this.shotMillis = const Value.absent(),
    this.outcome = const Value.absent(),
    this.brewedAt = const Value.absent(),
    this.recipeCode = const Value.absent(),
  });
  BrewsCompanion.insert({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    required String method,
    this.grindTicks = const Value.absent(),
    required int doseDg,
    required int ratioX10,
    required int yieldDg,
    this.shotMillis = const Value.absent(),
    this.outcome = const Value.absent(),
    required DateTime brewedAt,
    this.recipeCode = const Value.absent(),
  }) : method = Value(method),
       doseDg = Value(doseDg),
       ratioX10 = Value(ratioX10),
       yieldDg = Value(yieldDg),
       brewedAt = Value(brewedAt);
  static Insertable<BrewRow> custom({
    Expression<int>? id,
    Expression<int>? beanId,
    Expression<int>? grinderId,
    Expression<String>? method,
    Expression<int>? grindTicks,
    Expression<int>? doseDg,
    Expression<int>? ratioX10,
    Expression<int>? yieldDg,
    Expression<int>? shotMillis,
    Expression<String>? outcome,
    Expression<DateTime>? brewedAt,
    Expression<String>? recipeCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beanId != null) 'bean_id': beanId,
      if (grinderId != null) 'grinder_id': grinderId,
      if (method != null) 'method': method,
      if (grindTicks != null) 'grind_ticks': grindTicks,
      if (doseDg != null) 'dose_dg': doseDg,
      if (ratioX10 != null) 'ratio_x10': ratioX10,
      if (yieldDg != null) 'yield_dg': yieldDg,
      if (shotMillis != null) 'shot_millis': shotMillis,
      if (outcome != null) 'outcome': outcome,
      if (brewedAt != null) 'brewed_at': brewedAt,
      if (recipeCode != null) 'recipe_code': recipeCode,
    });
  }

  BrewsCompanion copyWith({
    Value<int>? id,
    Value<int?>? beanId,
    Value<int?>? grinderId,
    Value<String>? method,
    Value<int?>? grindTicks,
    Value<int>? doseDg,
    Value<int>? ratioX10,
    Value<int>? yieldDg,
    Value<int?>? shotMillis,
    Value<BrewOutcome?>? outcome,
    Value<DateTime>? brewedAt,
    Value<String?>? recipeCode,
  }) {
    return BrewsCompanion(
      id: id ?? this.id,
      beanId: beanId ?? this.beanId,
      grinderId: grinderId ?? this.grinderId,
      method: method ?? this.method,
      grindTicks: grindTicks ?? this.grindTicks,
      doseDg: doseDg ?? this.doseDg,
      ratioX10: ratioX10 ?? this.ratioX10,
      yieldDg: yieldDg ?? this.yieldDg,
      shotMillis: shotMillis ?? this.shotMillis,
      outcome: outcome ?? this.outcome,
      brewedAt: brewedAt ?? this.brewedAt,
      recipeCode: recipeCode ?? this.recipeCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<int>(beanId.value);
    }
    if (grinderId.present) {
      map['grinder_id'] = Variable<int>(grinderId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (grindTicks.present) {
      map['grind_ticks'] = Variable<int>(grindTicks.value);
    }
    if (doseDg.present) {
      map['dose_dg'] = Variable<int>(doseDg.value);
    }
    if (ratioX10.present) {
      map['ratio_x10'] = Variable<int>(ratioX10.value);
    }
    if (yieldDg.present) {
      map['yield_dg'] = Variable<int>(yieldDg.value);
    }
    if (shotMillis.present) {
      map['shot_millis'] = Variable<int>(shotMillis.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $BrewsTable.$converteroutcomen.toSql(outcome.value),
      );
    }
    if (brewedAt.present) {
      map['brewed_at'] = Variable<DateTime>(brewedAt.value);
    }
    if (recipeCode.present) {
      map['recipe_code'] = Variable<String>(recipeCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrewsCompanion(')
          ..write('id: $id, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('grindTicks: $grindTicks, ')
          ..write('doseDg: $doseDg, ')
          ..write('ratioX10: $ratioX10, ')
          ..write('yieldDg: $yieldDg, ')
          ..write('shotMillis: $shotMillis, ')
          ..write('outcome: $outcome, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('recipeCode: $recipeCode')
          ..write(')'))
        .toString();
  }
}

class $TasteNotesTable extends TasteNotes
    with TableInfo<$TasteNotesTable, TasteNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasteNotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _brewIdMeta = const VerificationMeta('brewId');
  @override
  late final GeneratedColumn<int> brewId = GeneratedColumn<int>(
    'brew_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES brews (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<int> beanId = GeneratedColumn<int>(
    'bean_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _grinderIdMeta = const VerificationMeta(
    'grinderId',
  );
  @override
  late final GeneratedColumn<int> grinderId = GeneratedColumn<int>(
    'grinder_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES grinders (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tasteMeta = const VerificationMeta('taste');
  @override
  late final GeneratedColumn<String> taste = GeneratedColumn<String>(
    'taste',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromTicksMeta = const VerificationMeta(
    'fromTicks',
  );
  @override
  late final GeneratedColumn<int> fromTicks = GeneratedColumn<int>(
    'from_ticks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toTicksMeta = const VerificationMeta(
    'toTicks',
  );
  @override
  late final GeneratedColumn<int> toTicks = GeneratedColumn<int>(
    'to_ticks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tastedAtMeta = const VerificationMeta(
    'tastedAt',
  );
  @override
  late final GeneratedColumn<DateTime> tastedAt = GeneratedColumn<DateTime>(
    'tasted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    brewId,
    beanId,
    grinderId,
    method,
    taste,
    action,
    fromTicks,
    toTicks,
    tastedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taste_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<TasteNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('brew_id')) {
      context.handle(
        _brewIdMeta,
        brewId.isAcceptableOrUnknown(data['brew_id']!, _brewIdMeta),
      );
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('grinder_id')) {
      context.handle(
        _grinderIdMeta,
        grinderId.isAcceptableOrUnknown(data['grinder_id']!, _grinderIdMeta),
      );
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('taste')) {
      context.handle(
        _tasteMeta,
        taste.isAcceptableOrUnknown(data['taste']!, _tasteMeta),
      );
    } else if (isInserting) {
      context.missing(_tasteMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('from_ticks')) {
      context.handle(
        _fromTicksMeta,
        fromTicks.isAcceptableOrUnknown(data['from_ticks']!, _fromTicksMeta),
      );
    }
    if (data.containsKey('to_ticks')) {
      context.handle(
        _toTicksMeta,
        toTicks.isAcceptableOrUnknown(data['to_ticks']!, _toTicksMeta),
      );
    }
    if (data.containsKey('tasted_at')) {
      context.handle(
        _tastedAtMeta,
        tastedAt.isAcceptableOrUnknown(data['tasted_at']!, _tastedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_tastedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TasteNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasteNoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      brewId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}brew_id'],
      ),
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bean_id'],
      ),
      grinderId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grinder_id'],
      ),
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      taste: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taste'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      fromTicks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_ticks'],
      ),
      toTicks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_ticks'],
      ),
      tastedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tasted_at'],
      )!,
    );
  }

  @override
  $TasteNotesTable createAlias(String alias) {
    return $TasteNotesTable(attachedDatabase, alias);
  }
}

class TasteNoteRow extends DataClass implements Insertable<TasteNoteRow> {
  final int id;
  final int? brewId;
  final int? beanId;
  final int? grinderId;
  final String method;
  final String taste;
  final String action;
  final int? fromTicks;
  final int? toTicks;
  final DateTime tastedAt;
  const TasteNoteRow({
    required this.id,
    this.brewId,
    this.beanId,
    this.grinderId,
    required this.method,
    required this.taste,
    required this.action,
    this.fromTicks,
    this.toTicks,
    required this.tastedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || brewId != null) {
      map['brew_id'] = Variable<int>(brewId);
    }
    if (!nullToAbsent || beanId != null) {
      map['bean_id'] = Variable<int>(beanId);
    }
    if (!nullToAbsent || grinderId != null) {
      map['grinder_id'] = Variable<int>(grinderId);
    }
    map['method'] = Variable<String>(method);
    map['taste'] = Variable<String>(taste);
    map['action'] = Variable<String>(action);
    if (!nullToAbsent || fromTicks != null) {
      map['from_ticks'] = Variable<int>(fromTicks);
    }
    if (!nullToAbsent || toTicks != null) {
      map['to_ticks'] = Variable<int>(toTicks);
    }
    map['tasted_at'] = Variable<DateTime>(tastedAt);
    return map;
  }

  TasteNotesCompanion toCompanion(bool nullToAbsent) {
    return TasteNotesCompanion(
      id: Value(id),
      brewId: brewId == null && nullToAbsent
          ? const Value.absent()
          : Value(brewId),
      beanId: beanId == null && nullToAbsent
          ? const Value.absent()
          : Value(beanId),
      grinderId: grinderId == null && nullToAbsent
          ? const Value.absent()
          : Value(grinderId),
      method: Value(method),
      taste: Value(taste),
      action: Value(action),
      fromTicks: fromTicks == null && nullToAbsent
          ? const Value.absent()
          : Value(fromTicks),
      toTicks: toTicks == null && nullToAbsent
          ? const Value.absent()
          : Value(toTicks),
      tastedAt: Value(tastedAt),
    );
  }

  factory TasteNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasteNoteRow(
      id: serializer.fromJson<int>(json['id']),
      brewId: serializer.fromJson<int?>(json['brewId']),
      beanId: serializer.fromJson<int?>(json['beanId']),
      grinderId: serializer.fromJson<int?>(json['grinderId']),
      method: serializer.fromJson<String>(json['method']),
      taste: serializer.fromJson<String>(json['taste']),
      action: serializer.fromJson<String>(json['action']),
      fromTicks: serializer.fromJson<int?>(json['fromTicks']),
      toTicks: serializer.fromJson<int?>(json['toTicks']),
      tastedAt: serializer.fromJson<DateTime>(json['tastedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'brewId': serializer.toJson<int?>(brewId),
      'beanId': serializer.toJson<int?>(beanId),
      'grinderId': serializer.toJson<int?>(grinderId),
      'method': serializer.toJson<String>(method),
      'taste': serializer.toJson<String>(taste),
      'action': serializer.toJson<String>(action),
      'fromTicks': serializer.toJson<int?>(fromTicks),
      'toTicks': serializer.toJson<int?>(toTicks),
      'tastedAt': serializer.toJson<DateTime>(tastedAt),
    };
  }

  TasteNoteRow copyWith({
    int? id,
    Value<int?> brewId = const Value.absent(),
    Value<int?> beanId = const Value.absent(),
    Value<int?> grinderId = const Value.absent(),
    String? method,
    String? taste,
    String? action,
    Value<int?> fromTicks = const Value.absent(),
    Value<int?> toTicks = const Value.absent(),
    DateTime? tastedAt,
  }) => TasteNoteRow(
    id: id ?? this.id,
    brewId: brewId.present ? brewId.value : this.brewId,
    beanId: beanId.present ? beanId.value : this.beanId,
    grinderId: grinderId.present ? grinderId.value : this.grinderId,
    method: method ?? this.method,
    taste: taste ?? this.taste,
    action: action ?? this.action,
    fromTicks: fromTicks.present ? fromTicks.value : this.fromTicks,
    toTicks: toTicks.present ? toTicks.value : this.toTicks,
    tastedAt: tastedAt ?? this.tastedAt,
  );
  TasteNoteRow copyWithCompanion(TasteNotesCompanion data) {
    return TasteNoteRow(
      id: data.id.present ? data.id.value : this.id,
      brewId: data.brewId.present ? data.brewId.value : this.brewId,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      grinderId: data.grinderId.present ? data.grinderId.value : this.grinderId,
      method: data.method.present ? data.method.value : this.method,
      taste: data.taste.present ? data.taste.value : this.taste,
      action: data.action.present ? data.action.value : this.action,
      fromTicks: data.fromTicks.present ? data.fromTicks.value : this.fromTicks,
      toTicks: data.toTicks.present ? data.toTicks.value : this.toTicks,
      tastedAt: data.tastedAt.present ? data.tastedAt.value : this.tastedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasteNoteRow(')
          ..write('id: $id, ')
          ..write('brewId: $brewId, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('taste: $taste, ')
          ..write('action: $action, ')
          ..write('fromTicks: $fromTicks, ')
          ..write('toTicks: $toTicks, ')
          ..write('tastedAt: $tastedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    brewId,
    beanId,
    grinderId,
    method,
    taste,
    action,
    fromTicks,
    toTicks,
    tastedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasteNoteRow &&
          other.id == this.id &&
          other.brewId == this.brewId &&
          other.beanId == this.beanId &&
          other.grinderId == this.grinderId &&
          other.method == this.method &&
          other.taste == this.taste &&
          other.action == this.action &&
          other.fromTicks == this.fromTicks &&
          other.toTicks == this.toTicks &&
          other.tastedAt == this.tastedAt);
}

class TasteNotesCompanion extends UpdateCompanion<TasteNoteRow> {
  final Value<int> id;
  final Value<int?> brewId;
  final Value<int?> beanId;
  final Value<int?> grinderId;
  final Value<String> method;
  final Value<String> taste;
  final Value<String> action;
  final Value<int?> fromTicks;
  final Value<int?> toTicks;
  final Value<DateTime> tastedAt;
  const TasteNotesCompanion({
    this.id = const Value.absent(),
    this.brewId = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.method = const Value.absent(),
    this.taste = const Value.absent(),
    this.action = const Value.absent(),
    this.fromTicks = const Value.absent(),
    this.toTicks = const Value.absent(),
    this.tastedAt = const Value.absent(),
  });
  TasteNotesCompanion.insert({
    this.id = const Value.absent(),
    this.brewId = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    required String method,
    required String taste,
    required String action,
    this.fromTicks = const Value.absent(),
    this.toTicks = const Value.absent(),
    required DateTime tastedAt,
  }) : method = Value(method),
       taste = Value(taste),
       action = Value(action),
       tastedAt = Value(tastedAt);
  static Insertable<TasteNoteRow> custom({
    Expression<int>? id,
    Expression<int>? brewId,
    Expression<int>? beanId,
    Expression<int>? grinderId,
    Expression<String>? method,
    Expression<String>? taste,
    Expression<String>? action,
    Expression<int>? fromTicks,
    Expression<int>? toTicks,
    Expression<DateTime>? tastedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (brewId != null) 'brew_id': brewId,
      if (beanId != null) 'bean_id': beanId,
      if (grinderId != null) 'grinder_id': grinderId,
      if (method != null) 'method': method,
      if (taste != null) 'taste': taste,
      if (action != null) 'action': action,
      if (fromTicks != null) 'from_ticks': fromTicks,
      if (toTicks != null) 'to_ticks': toTicks,
      if (tastedAt != null) 'tasted_at': tastedAt,
    });
  }

  TasteNotesCompanion copyWith({
    Value<int>? id,
    Value<int?>? brewId,
    Value<int?>? beanId,
    Value<int?>? grinderId,
    Value<String>? method,
    Value<String>? taste,
    Value<String>? action,
    Value<int?>? fromTicks,
    Value<int?>? toTicks,
    Value<DateTime>? tastedAt,
  }) {
    return TasteNotesCompanion(
      id: id ?? this.id,
      brewId: brewId ?? this.brewId,
      beanId: beanId ?? this.beanId,
      grinderId: grinderId ?? this.grinderId,
      method: method ?? this.method,
      taste: taste ?? this.taste,
      action: action ?? this.action,
      fromTicks: fromTicks ?? this.fromTicks,
      toTicks: toTicks ?? this.toTicks,
      tastedAt: tastedAt ?? this.tastedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (brewId.present) {
      map['brew_id'] = Variable<int>(brewId.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<int>(beanId.value);
    }
    if (grinderId.present) {
      map['grinder_id'] = Variable<int>(grinderId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (taste.present) {
      map['taste'] = Variable<String>(taste.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (fromTicks.present) {
      map['from_ticks'] = Variable<int>(fromTicks.value);
    }
    if (toTicks.present) {
      map['to_ticks'] = Variable<int>(toTicks.value);
    }
    if (tastedAt.present) {
      map['tasted_at'] = Variable<DateTime>(tastedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TasteNotesCompanion(')
          ..write('id: $id, ')
          ..write('brewId: $brewId, ')
          ..write('beanId: $beanId, ')
          ..write('grinderId: $grinderId, ')
          ..write('method: $method, ')
          ..write('taste: $taste, ')
          ..write('action: $action, ')
          ..write('fromTicks: $fromTicks, ')
          ..write('toTicks: $toTicks, ')
          ..write('tastedAt: $tastedAt')
          ..write(')'))
        .toString();
  }
}

class $FilterRecipesTable extends FilterRecipes
    with TableInfo<$FilterRecipesTable, FilterRecipeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FilterRecipesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usesMeta = const VerificationMeta('uses');
  @override
  late final GeneratedColumn<int> uses = GeneratedColumn<int>(
    'uses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUsedAtMeta = const VerificationMeta(
    'lastUsedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
    'last_used_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, code, updatedAt, uses, lastUsedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'filter_recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<FilterRecipeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('uses')) {
      context.handle(
        _usesMeta,
        uses.isAcceptableOrUnknown(data['uses']!, _usesMeta),
      );
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
        _lastUsedAtMeta,
        lastUsedAt.isAcceptableOrUnknown(
          data['last_used_at']!,
          _lastUsedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FilterRecipeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FilterRecipeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      uses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uses'],
      )!,
      lastUsedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_used_at'],
      ),
    );
  }

  @override
  $FilterRecipesTable createAlias(String alias) {
    return $FilterRecipesTable(attachedDatabase, alias);
  }
}

class FilterRecipeRow extends DataClass implements Insertable<FilterRecipeRow> {
  final int id;
  final String code;
  final DateTime updatedAt;

  /// Brews started with it, and the last one: the most used come first.
  final int uses;
  final DateTime? lastUsedAt;
  const FilterRecipeRow({
    required this.id,
    required this.code,
    required this.updatedAt,
    required this.uses,
    this.lastUsedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['code'] = Variable<String>(code);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['uses'] = Variable<int>(uses);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    return map;
  }

  FilterRecipesCompanion toCompanion(bool nullToAbsent) {
    return FilterRecipesCompanion(
      id: Value(id),
      code: Value(code),
      updatedAt: Value(updatedAt),
      uses: Value(uses),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
    );
  }

  factory FilterRecipeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FilterRecipeRow(
      id: serializer.fromJson<int>(json['id']),
      code: serializer.fromJson<String>(json['code']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      uses: serializer.fromJson<int>(json['uses']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'code': serializer.toJson<String>(code),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'uses': serializer.toJson<int>(uses),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
    };
  }

  FilterRecipeRow copyWith({
    int? id,
    String? code,
    DateTime? updatedAt,
    int? uses,
    Value<DateTime?> lastUsedAt = const Value.absent(),
  }) => FilterRecipeRow(
    id: id ?? this.id,
    code: code ?? this.code,
    updatedAt: updatedAt ?? this.updatedAt,
    uses: uses ?? this.uses,
    lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
  );
  FilterRecipeRow copyWithCompanion(FilterRecipesCompanion data) {
    return FilterRecipeRow(
      id: data.id.present ? data.id.value : this.id,
      code: data.code.present ? data.code.value : this.code,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      uses: data.uses.present ? data.uses.value : this.uses,
      lastUsedAt: data.lastUsedAt.present
          ? data.lastUsedAt.value
          : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FilterRecipeRow(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('uses: $uses, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, code, updatedAt, uses, lastUsedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FilterRecipeRow &&
          other.id == this.id &&
          other.code == this.code &&
          other.updatedAt == this.updatedAt &&
          other.uses == this.uses &&
          other.lastUsedAt == this.lastUsedAt);
}

class FilterRecipesCompanion extends UpdateCompanion<FilterRecipeRow> {
  final Value<int> id;
  final Value<String> code;
  final Value<DateTime> updatedAt;
  final Value<int> uses;
  final Value<DateTime?> lastUsedAt;
  const FilterRecipesCompanion({
    this.id = const Value.absent(),
    this.code = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.uses = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  });
  FilterRecipesCompanion.insert({
    this.id = const Value.absent(),
    required String code,
    required DateTime updatedAt,
    this.uses = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  }) : code = Value(code),
       updatedAt = Value(updatedAt);
  static Insertable<FilterRecipeRow> custom({
    Expression<int>? id,
    Expression<String>? code,
    Expression<DateTime>? updatedAt,
    Expression<int>? uses,
    Expression<DateTime>? lastUsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (code != null) 'code': code,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (uses != null) 'uses': uses,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
    });
  }

  FilterRecipesCompanion copyWith({
    Value<int>? id,
    Value<String>? code,
    Value<DateTime>? updatedAt,
    Value<int>? uses,
    Value<DateTime?>? lastUsedAt,
  }) {
    return FilterRecipesCompanion(
      id: id ?? this.id,
      code: code ?? this.code,
      updatedAt: updatedAt ?? this.updatedAt,
      uses: uses ?? this.uses,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (uses.present) {
      map['uses'] = Variable<int>(uses.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FilterRecipesCompanion(')
          ..write('id: $id, ')
          ..write('code: $code, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('uses: $uses, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }
}

class $BrewNotesTable extends BrewNotes
    with TableInfo<$BrewNotesTable, BrewNoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrewNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<int> beanId = GeneratedColumn<int>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _methodMeta = const VerificationMeta('method');
  @override
  late final GeneratedColumn<String> method = GeneratedColumn<String>(
    'method',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [beanId, method, note, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'brew_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<BrewNoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('method')) {
      context.handle(
        _methodMeta,
        method.isAcceptableOrUnknown(data['method']!, _methodMeta),
      );
    } else if (isInserting) {
      context.missing(_methodMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    } else if (isInserting) {
      context.missing(_noteMeta);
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
  Set<GeneratedColumn> get $primaryKey => {beanId, method};
  @override
  BrewNoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrewNoteRow(
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bean_id'],
      )!,
      method: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BrewNotesTable createAlias(String alias) {
    return $BrewNotesTable(attachedDatabase, alias);
  }
}

class BrewNoteRow extends DataClass implements Insertable<BrewNoteRow> {
  final int beanId;
  final String method;
  final String note;
  final DateTime updatedAt;
  const BrewNoteRow({
    required this.beanId,
    required this.method,
    required this.note,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bean_id'] = Variable<int>(beanId);
    map['method'] = Variable<String>(method);
    map['note'] = Variable<String>(note);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BrewNotesCompanion toCompanion(bool nullToAbsent) {
    return BrewNotesCompanion(
      beanId: Value(beanId),
      method: Value(method),
      note: Value(note),
      updatedAt: Value(updatedAt),
    );
  }

  factory BrewNoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrewNoteRow(
      beanId: serializer.fromJson<int>(json['beanId']),
      method: serializer.fromJson<String>(json['method']),
      note: serializer.fromJson<String>(json['note']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'beanId': serializer.toJson<int>(beanId),
      'method': serializer.toJson<String>(method),
      'note': serializer.toJson<String>(note),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BrewNoteRow copyWith({
    int? beanId,
    String? method,
    String? note,
    DateTime? updatedAt,
  }) => BrewNoteRow(
    beanId: beanId ?? this.beanId,
    method: method ?? this.method,
    note: note ?? this.note,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BrewNoteRow copyWithCompanion(BrewNotesCompanion data) {
    return BrewNoteRow(
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      method: data.method.present ? data.method.value : this.method,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrewNoteRow(')
          ..write('beanId: $beanId, ')
          ..write('method: $method, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(beanId, method, note, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrewNoteRow &&
          other.beanId == this.beanId &&
          other.method == this.method &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class BrewNotesCompanion extends UpdateCompanion<BrewNoteRow> {
  final Value<int> beanId;
  final Value<String> method;
  final Value<String> note;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const BrewNotesCompanion({
    this.beanId = const Value.absent(),
    this.method = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BrewNotesCompanion.insert({
    required int beanId,
    required String method,
    required String note,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : beanId = Value(beanId),
       method = Value(method),
       note = Value(note),
       updatedAt = Value(updatedAt);
  static Insertable<BrewNoteRow> custom({
    Expression<int>? beanId,
    Expression<String>? method,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (beanId != null) 'bean_id': beanId,
      if (method != null) 'method': method,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BrewNotesCompanion copyWith({
    Value<int>? beanId,
    Value<String>? method,
    Value<String>? note,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return BrewNotesCompanion(
      beanId: beanId ?? this.beanId,
      method: method ?? this.method,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (beanId.present) {
      map['bean_id'] = Variable<int>(beanId.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(method.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrewNotesCompanion(')
          ..write('beanId: $beanId, ')
          ..write('method: $method, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, SettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<SettingRow> instance, {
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
  SettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SettingRow(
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
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class SettingRow extends DataClass implements Insertable<SettingRow> {
  final String key;
  final String value;
  const SettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory SettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SettingRow(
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

  SettingRow copyWith({String? key, String? value}) =>
      SettingRow(key: key ?? this.key, value: value ?? this.value);
  SettingRow copyWithCompanion(AppSettingsCompanion data) {
    return SettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SettingRow(')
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
      (other is SettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<SettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<SettingRow> custom({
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $BeansTable beans = $BeansTable(this);
  late final $BeanPhotosTable beanPhotos = $BeanPhotosTable(this);
  late final $GrindersTable grinders = $GrindersTable(this);
  late final $GrindSettingsTable grindSettings = $GrindSettingsTable(this);
  late final $BrewsTable brews = $BrewsTable(this);
  late final $TasteNotesTable tasteNotes = $TasteNotesTable(this);
  late final $FilterRecipesTable filterRecipes = $FilterRecipesTable(this);
  late final $BrewNotesTable brewNotes = $BrewNotesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    beans,
    beanPhotos,
    grinders,
    grindSettings,
    brews,
    tasteNotes,
    filterRecipes,
    brewNotes,
    appSettings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bean_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grind_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grinders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('grind_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('brews', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grinders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('brews', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'brews',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('taste_notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('taste_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'grinders',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('taste_notes', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('brew_notes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$BeansTableCreateCompanionBuilder =
    BeansCompanion Function({
      Value<int> id,
      Value<String?> title,
      required RoastLevel roastLevel,
      Value<DateTime?> roastDate,
      Value<DateTime?> photoAt,
      required DateTime createdAt,
      Value<bool> empty,
    });
typedef $$BeansTableUpdateCompanionBuilder =
    BeansCompanion Function({
      Value<int> id,
      Value<String?> title,
      Value<RoastLevel> roastLevel,
      Value<DateTime?> roastDate,
      Value<DateTime?> photoAt,
      Value<DateTime> createdAt,
      Value<bool> empty,
    });

final class $$BeansTableReferences
    extends BaseReferences<_$AppDatabase, $BeansTable, BeanRow> {
  $$BeansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BeanPhotosTable, List<BeanPhotoRow>>
  _beanPhotosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.beanPhotos,
    aliasName: $_aliasNameGenerator(db.beans.id, db.beanPhotos.beanId),
  );

  $$BeanPhotosTableProcessedTableManager get beanPhotosRefs {
    final manager = $$BeanPhotosTableTableManager(
      $_db,
      $_db.beanPhotos,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_beanPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GrindSettingsTable, List<GrindSettingRow>>
  _grindSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grindSettings,
    aliasName: $_aliasNameGenerator(db.beans.id, db.grindSettings.beanId),
  );

  $$GrindSettingsTableProcessedTableManager get grindSettingsRefs {
    final manager = $$GrindSettingsTableTableManager(
      $_db,
      $_db.grindSettings,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_grindSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BrewsTable, List<BrewRow>> _brewsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.brews,
    aliasName: $_aliasNameGenerator(db.beans.id, db.brews.beanId),
  );

  $$BrewsTableProcessedTableManager get brewsRefs {
    final manager = $$BrewsTableTableManager(
      $_db,
      $_db.brews,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_brewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TasteNotesTable, List<TasteNoteRow>>
  _tasteNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tasteNotes,
    aliasName: $_aliasNameGenerator(db.beans.id, db.tasteNotes.beanId),
  );

  $$TasteNotesTableProcessedTableManager get tasteNotesRefs {
    final manager = $$TasteNotesTableTableManager(
      $_db,
      $_db.tasteNotes,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasteNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BrewNotesTable, List<BrewNoteRow>>
  _brewNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.brewNotes,
    aliasName: $_aliasNameGenerator(db.beans.id, db.brewNotes.beanId),
  );

  $$BrewNotesTableProcessedTableManager get brewNotesRefs {
    final manager = $$BrewNotesTableTableManager(
      $_db,
      $_db.brewNotes,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_brewNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BeansTableFilterComposer extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoastLevel, RoastLevel, String>
  get roastLevel => $composableBuilder(
    column: $table.roastLevel,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get photoAt => $composableBuilder(
    column: $table.photoAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get empty => $composableBuilder(
    column: $table.empty,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> beanPhotosRefs(
    Expression<bool> Function($$BeanPhotosTableFilterComposer f) f,
  ) {
    final $$BeanPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanPhotos,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanPhotosTableFilterComposer(
            $db: $db,
            $table: $db.beanPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> grindSettingsRefs(
    Expression<bool> Function($$GrindSettingsTableFilterComposer f) f,
  ) {
    final $$GrindSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grindSettings,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindSettingsTableFilterComposer(
            $db: $db,
            $table: $db.grindSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> brewsRefs(
    Expression<bool> Function($$BrewsTableFilterComposer f) f,
  ) {
    final $$BrewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableFilterComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tasteNotesRefs(
    Expression<bool> Function($$TasteNotesTableFilterComposer f) f,
  ) {
    final $$TasteNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableFilterComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> brewNotesRefs(
    Expression<bool> Function($$BrewNotesTableFilterComposer f) f,
  ) {
    final $$BrewNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brewNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewNotesTableFilterComposer(
            $db: $db,
            $table: $db.brewNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BeansTableOrderingComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roastLevel => $composableBuilder(
    column: $table.roastLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get photoAt => $composableBuilder(
    column: $table.photoAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get empty => $composableBuilder(
    column: $table.empty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BeansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoastLevel, String> get roastLevel =>
      $composableBuilder(
        column: $table.roastLevel,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get roastDate =>
      $composableBuilder(column: $table.roastDate, builder: (column) => column);

  GeneratedColumn<DateTime> get photoAt =>
      $composableBuilder(column: $table.photoAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get empty =>
      $composableBuilder(column: $table.empty, builder: (column) => column);

  Expression<T> beanPhotosRefs<T extends Object>(
    Expression<T> Function($$BeanPhotosTableAnnotationComposer a) f,
  ) {
    final $$BeanPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanPhotos,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.beanPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> grindSettingsRefs<T extends Object>(
    Expression<T> Function($$GrindSettingsTableAnnotationComposer a) f,
  ) {
    final $$GrindSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grindSettings,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.grindSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> brewsRefs<T extends Object>(
    Expression<T> Function($$BrewsTableAnnotationComposer a) f,
  ) {
    final $$BrewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableAnnotationComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tasteNotesRefs<T extends Object>(
    Expression<T> Function($$TasteNotesTableAnnotationComposer a) f,
  ) {
    final $$TasteNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> brewNotesRefs<T extends Object>(
    Expression<T> Function($$BrewNotesTableAnnotationComposer a) f,
  ) {
    final $$BrewNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brewNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.brewNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BeansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeansTable,
          BeanRow,
          $$BeansTableFilterComposer,
          $$BeansTableOrderingComposer,
          $$BeansTableAnnotationComposer,
          $$BeansTableCreateCompanionBuilder,
          $$BeansTableUpdateCompanionBuilder,
          (BeanRow, $$BeansTableReferences),
          BeanRow,
          PrefetchHooks Function({
            bool beanPhotosRefs,
            bool grindSettingsRefs,
            bool brewsRefs,
            bool tasteNotesRefs,
            bool brewNotesRefs,
          })
        > {
  $$BeansTableTableManager(_$AppDatabase db, $BeansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<RoastLevel> roastLevel = const Value.absent(),
                Value<DateTime?> roastDate = const Value.absent(),
                Value<DateTime?> photoAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> empty = const Value.absent(),
              }) => BeansCompanion(
                id: id,
                title: title,
                roastLevel: roastLevel,
                roastDate: roastDate,
                photoAt: photoAt,
                createdAt: createdAt,
                empty: empty,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required RoastLevel roastLevel,
                Value<DateTime?> roastDate = const Value.absent(),
                Value<DateTime?> photoAt = const Value.absent(),
                required DateTime createdAt,
                Value<bool> empty = const Value.absent(),
              }) => BeansCompanion.insert(
                id: id,
                title: title,
                roastLevel: roastLevel,
                roastDate: roastDate,
                photoAt: photoAt,
                createdAt: createdAt,
                empty: empty,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BeansTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                beanPhotosRefs = false,
                grindSettingsRefs = false,
                brewsRefs = false,
                tasteNotesRefs = false,
                brewNotesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (beanPhotosRefs) db.beanPhotos,
                    if (grindSettingsRefs) db.grindSettings,
                    if (brewsRefs) db.brews,
                    if (tasteNotesRefs) db.tasteNotes,
                    if (brewNotesRefs) db.brewNotes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (beanPhotosRefs)
                        await $_getPrefetchedData<
                          BeanRow,
                          $BeansTable,
                          BeanPhotoRow
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._beanPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).beanPhotosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.beanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (grindSettingsRefs)
                        await $_getPrefetchedData<
                          BeanRow,
                          $BeansTable,
                          GrindSettingRow
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._grindSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).grindSettingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.beanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (brewsRefs)
                        await $_getPrefetchedData<
                          BeanRow,
                          $BeansTable,
                          BrewRow
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._brewsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(db, table, p0).brewsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.beanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (tasteNotesRefs)
                        await $_getPrefetchedData<
                          BeanRow,
                          $BeansTable,
                          TasteNoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._tasteNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).tasteNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.beanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (brewNotesRefs)
                        await $_getPrefetchedData<
                          BeanRow,
                          $BeansTable,
                          BrewNoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._brewNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).brewNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.beanId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BeansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeansTable,
      BeanRow,
      $$BeansTableFilterComposer,
      $$BeansTableOrderingComposer,
      $$BeansTableAnnotationComposer,
      $$BeansTableCreateCompanionBuilder,
      $$BeansTableUpdateCompanionBuilder,
      (BeanRow, $$BeansTableReferences),
      BeanRow,
      PrefetchHooks Function({
        bool beanPhotosRefs,
        bool grindSettingsRefs,
        bool brewsRefs,
        bool tasteNotesRefs,
        bool brewNotesRefs,
      })
    >;
typedef $$BeanPhotosTableCreateCompanionBuilder =
    BeanPhotosCompanion Function({Value<int> beanId, required Uint8List jpeg});
typedef $$BeanPhotosTableUpdateCompanionBuilder =
    BeanPhotosCompanion Function({Value<int> beanId, Value<Uint8List> jpeg});

final class $$BeanPhotosTableReferences
    extends BaseReferences<_$AppDatabase, $BeanPhotosTable, BeanPhotoRow> {
  $$BeanPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BeansTable _beanIdTable(_$AppDatabase db) => db.beans.createAlias(
    $_aliasNameGenerator(db.beanPhotos.beanId, db.beans.id),
  );

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<int>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BeanPhotosTableFilterComposer
    extends Composer<_$AppDatabase, $BeanPhotosTable> {
  $$BeanPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanPhotosTableOrderingComposer
    extends Composer<_$AppDatabase, $BeanPhotosTable> {
  $$BeanPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get jpeg => $composableBuilder(
    column: $table.jpeg,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanPhotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeanPhotosTable> {
  $$BeanPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get jpeg =>
      $composableBuilder(column: $table.jpeg, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanPhotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeanPhotosTable,
          BeanPhotoRow,
          $$BeanPhotosTableFilterComposer,
          $$BeanPhotosTableOrderingComposer,
          $$BeanPhotosTableAnnotationComposer,
          $$BeanPhotosTableCreateCompanionBuilder,
          $$BeanPhotosTableUpdateCompanionBuilder,
          (BeanPhotoRow, $$BeanPhotosTableReferences),
          BeanPhotoRow,
          PrefetchHooks Function({bool beanId})
        > {
  $$BeanPhotosTableTableManager(_$AppDatabase db, $BeanPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeanPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeanPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeanPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> beanId = const Value.absent(),
                Value<Uint8List> jpeg = const Value.absent(),
              }) => BeanPhotosCompanion(beanId: beanId, jpeg: jpeg),
          createCompanionCallback:
              ({
                Value<int> beanId = const Value.absent(),
                required Uint8List jpeg,
              }) => BeanPhotosCompanion.insert(beanId: beanId, jpeg: jpeg),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BeanPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false}) {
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
                    if (beanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.beanId,
                                referencedTable: $$BeanPhotosTableReferences
                                    ._beanIdTable(db),
                                referencedColumn: $$BeanPhotosTableReferences
                                    ._beanIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$BeanPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeanPhotosTable,
      BeanPhotoRow,
      $$BeanPhotosTableFilterComposer,
      $$BeanPhotosTableOrderingComposer,
      $$BeanPhotosTableAnnotationComposer,
      $$BeanPhotosTableCreateCompanionBuilder,
      $$BeanPhotosTableUpdateCompanionBuilder,
      (BeanPhotoRow, $$BeanPhotosTableReferences),
      BeanPhotoRow,
      PrefetchHooks Function({bool beanId})
    >;
typedef $$GrindersTableCreateCompanionBuilder =
    GrindersCompanion Function({
      Value<int> id,
      required String name,
      required int firstNumber,
      required int lastNumber,
      required int stepsPerNumber,
      Value<bool> higherIsFiner,
      Value<bool> continuous,
      Value<int> fixStepClicks,
      Value<int> position,
      required DateTime createdAt,
    });
typedef $$GrindersTableUpdateCompanionBuilder =
    GrindersCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> firstNumber,
      Value<int> lastNumber,
      Value<int> stepsPerNumber,
      Value<bool> higherIsFiner,
      Value<bool> continuous,
      Value<int> fixStepClicks,
      Value<int> position,
      Value<DateTime> createdAt,
    });

final class $$GrindersTableReferences
    extends BaseReferences<_$AppDatabase, $GrindersTable, GrinderRow> {
  $$GrindersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GrindSettingsTable, List<GrindSettingRow>>
  _grindSettingsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.grindSettings,
    aliasName: $_aliasNameGenerator(db.grinders.id, db.grindSettings.grinderId),
  );

  $$GrindSettingsTableProcessedTableManager get grindSettingsRefs {
    final manager = $$GrindSettingsTableTableManager(
      $_db,
      $_db.grindSettings,
    ).filter((f) => f.grinderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_grindSettingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BrewsTable, List<BrewRow>> _brewsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.brews,
    aliasName: $_aliasNameGenerator(db.grinders.id, db.brews.grinderId),
  );

  $$BrewsTableProcessedTableManager get brewsRefs {
    final manager = $$BrewsTableTableManager(
      $_db,
      $_db.brews,
    ).filter((f) => f.grinderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_brewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TasteNotesTable, List<TasteNoteRow>>
  _tasteNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tasteNotes,
    aliasName: $_aliasNameGenerator(db.grinders.id, db.tasteNotes.grinderId),
  );

  $$TasteNotesTableProcessedTableManager get tasteNotesRefs {
    final manager = $$TasteNotesTableTableManager(
      $_db,
      $_db.tasteNotes,
    ).filter((f) => f.grinderId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasteNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GrindersTableFilterComposer
    extends Composer<_$AppDatabase, $GrindersTable> {
  $$GrindersTableFilterComposer({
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

  ColumnFilters<int> get firstNumber => $composableBuilder(
    column: $table.firstNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepsPerNumber => $composableBuilder(
    column: $table.stepsPerNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get higherIsFiner => $composableBuilder(
    column: $table.higherIsFiner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get continuous => $composableBuilder(
    column: $table.continuous,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fixStepClicks => $composableBuilder(
    column: $table.fixStepClicks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> grindSettingsRefs(
    Expression<bool> Function($$GrindSettingsTableFilterComposer f) f,
  ) {
    final $$GrindSettingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grindSettings,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindSettingsTableFilterComposer(
            $db: $db,
            $table: $db.grindSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> brewsRefs(
    Expression<bool> Function($$BrewsTableFilterComposer f) f,
  ) {
    final $$BrewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableFilterComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tasteNotesRefs(
    Expression<bool> Function($$TasteNotesTableFilterComposer f) f,
  ) {
    final $$TasteNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableFilterComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GrindersTableOrderingComposer
    extends Composer<_$AppDatabase, $GrindersTable> {
  $$GrindersTableOrderingComposer({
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

  ColumnOrderings<int> get firstNumber => $composableBuilder(
    column: $table.firstNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepsPerNumber => $composableBuilder(
    column: $table.stepsPerNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get higherIsFiner => $composableBuilder(
    column: $table.higherIsFiner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get continuous => $composableBuilder(
    column: $table.continuous,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fixStepClicks => $composableBuilder(
    column: $table.fixStepClicks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GrindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrindersTable> {
  $$GrindersTableAnnotationComposer({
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

  GeneratedColumn<int> get firstNumber => $composableBuilder(
    column: $table.firstNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastNumber => $composableBuilder(
    column: $table.lastNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stepsPerNumber => $composableBuilder(
    column: $table.stepsPerNumber,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get higherIsFiner => $composableBuilder(
    column: $table.higherIsFiner,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get continuous => $composableBuilder(
    column: $table.continuous,
    builder: (column) => column,
  );

  GeneratedColumn<int> get fixStepClicks => $composableBuilder(
    column: $table.fixStepClicks,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> grindSettingsRefs<T extends Object>(
    Expression<T> Function($$GrindSettingsTableAnnotationComposer a) f,
  ) {
    final $$GrindSettingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.grindSettings,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindSettingsTableAnnotationComposer(
            $db: $db,
            $table: $db.grindSettings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> brewsRefs<T extends Object>(
    Expression<T> Function($$BrewsTableAnnotationComposer a) f,
  ) {
    final $$BrewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableAnnotationComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tasteNotesRefs<T extends Object>(
    Expression<T> Function($$TasteNotesTableAnnotationComposer a) f,
  ) {
    final $$TasteNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GrindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrindersTable,
          GrinderRow,
          $$GrindersTableFilterComposer,
          $$GrindersTableOrderingComposer,
          $$GrindersTableAnnotationComposer,
          $$GrindersTableCreateCompanionBuilder,
          $$GrindersTableUpdateCompanionBuilder,
          (GrinderRow, $$GrindersTableReferences),
          GrinderRow,
          PrefetchHooks Function({
            bool grindSettingsRefs,
            bool brewsRefs,
            bool tasteNotesRefs,
          })
        > {
  $$GrindersTableTableManager(_$AppDatabase db, $GrindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> firstNumber = const Value.absent(),
                Value<int> lastNumber = const Value.absent(),
                Value<int> stepsPerNumber = const Value.absent(),
                Value<bool> higherIsFiner = const Value.absent(),
                Value<bool> continuous = const Value.absent(),
                Value<int> fixStepClicks = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GrindersCompanion(
                id: id,
                name: name,
                firstNumber: firstNumber,
                lastNumber: lastNumber,
                stepsPerNumber: stepsPerNumber,
                higherIsFiner: higherIsFiner,
                continuous: continuous,
                fixStepClicks: fixStepClicks,
                position: position,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int firstNumber,
                required int lastNumber,
                required int stepsPerNumber,
                Value<bool> higherIsFiner = const Value.absent(),
                Value<bool> continuous = const Value.absent(),
                Value<int> fixStepClicks = const Value.absent(),
                Value<int> position = const Value.absent(),
                required DateTime createdAt,
              }) => GrindersCompanion.insert(
                id: id,
                name: name,
                firstNumber: firstNumber,
                lastNumber: lastNumber,
                stepsPerNumber: stepsPerNumber,
                higherIsFiner: higherIsFiner,
                continuous: continuous,
                fixStepClicks: fixStepClicks,
                position: position,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GrindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                grindSettingsRefs = false,
                brewsRefs = false,
                tasteNotesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (grindSettingsRefs) db.grindSettings,
                    if (brewsRefs) db.brews,
                    if (tasteNotesRefs) db.tasteNotes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (grindSettingsRefs)
                        await $_getPrefetchedData<
                          GrinderRow,
                          $GrindersTable,
                          GrindSettingRow
                        >(
                          currentTable: table,
                          referencedTable: $$GrindersTableReferences
                              ._grindSettingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GrindersTableReferences(
                                db,
                                table,
                                p0,
                              ).grindSettingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.grinderId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (brewsRefs)
                        await $_getPrefetchedData<
                          GrinderRow,
                          $GrindersTable,
                          BrewRow
                        >(
                          currentTable: table,
                          referencedTable: $$GrindersTableReferences
                              ._brewsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GrindersTableReferences(
                                db,
                                table,
                                p0,
                              ).brewsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.grinderId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (tasteNotesRefs)
                        await $_getPrefetchedData<
                          GrinderRow,
                          $GrindersTable,
                          TasteNoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$GrindersTableReferences
                              ._tasteNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GrindersTableReferences(
                                db,
                                table,
                                p0,
                              ).tasteNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.grinderId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GrindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrindersTable,
      GrinderRow,
      $$GrindersTableFilterComposer,
      $$GrindersTableOrderingComposer,
      $$GrindersTableAnnotationComposer,
      $$GrindersTableCreateCompanionBuilder,
      $$GrindersTableUpdateCompanionBuilder,
      (GrinderRow, $$GrindersTableReferences),
      GrinderRow,
      PrefetchHooks Function({
        bool grindSettingsRefs,
        bool brewsRefs,
        bool tasteNotesRefs,
      })
    >;
typedef $$GrindSettingsTableCreateCompanionBuilder =
    GrindSettingsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      required int grinderId,
      required String method,
      required int ticks,
      Value<bool> good,
      Value<bool> planned,
      Value<bool> confirmed,
      required DateTime savedAt,
    });
typedef $$GrindSettingsTableUpdateCompanionBuilder =
    GrindSettingsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      Value<int> grinderId,
      Value<String> method,
      Value<int> ticks,
      Value<bool> good,
      Value<bool> planned,
      Value<bool> confirmed,
      Value<DateTime> savedAt,
    });

final class $$GrindSettingsTableReferences
    extends
        BaseReferences<_$AppDatabase, $GrindSettingsTable, GrindSettingRow> {
  $$GrindSettingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BeansTable _beanIdTable(_$AppDatabase db) => db.beans.createAlias(
    $_aliasNameGenerator(db.grindSettings.beanId, db.beans.id),
  );

  $$BeansTableProcessedTableManager? get beanId {
    final $_column = $_itemColumn<int>('bean_id');
    if ($_column == null) return null;
    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GrindersTable _grinderIdTable(_$AppDatabase db) =>
      db.grinders.createAlias(
        $_aliasNameGenerator(db.grindSettings.grinderId, db.grinders.id),
      );

  $$GrindersTableProcessedTableManager get grinderId {
    final $_column = $_itemColumn<int>('grinder_id')!;

    final manager = $$GrindersTableTableManager(
      $_db,
      $_db.grinders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grinderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GrindSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $GrindSettingsTable> {
  $$GrindSettingsTableFilterComposer({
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

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ticks => $composableBuilder(
    column: $table.ticks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get good => $composableBuilder(
    column: $table.good,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get confirmed => $composableBuilder(
    column: $table.confirmed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableFilterComposer get grinderId {
    final $$GrindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableFilterComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrindSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $GrindSettingsTable> {
  $$GrindSettingsTableOrderingComposer({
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

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ticks => $composableBuilder(
    column: $table.ticks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get good => $composableBuilder(
    column: $table.good,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planned => $composableBuilder(
    column: $table.planned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get confirmed => $composableBuilder(
    column: $table.confirmed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableOrderingComposer get grinderId {
    final $$GrindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableOrderingComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrindSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GrindSettingsTable> {
  $$GrindSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get ticks =>
      $composableBuilder(column: $table.ticks, builder: (column) => column);

  GeneratedColumn<bool> get good =>
      $composableBuilder(column: $table.good, builder: (column) => column);

  GeneratedColumn<bool> get planned =>
      $composableBuilder(column: $table.planned, builder: (column) => column);

  GeneratedColumn<bool> get confirmed =>
      $composableBuilder(column: $table.confirmed, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableAnnotationComposer get grinderId {
    final $$GrindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableAnnotationComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GrindSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GrindSettingsTable,
          GrindSettingRow,
          $$GrindSettingsTableFilterComposer,
          $$GrindSettingsTableOrderingComposer,
          $$GrindSettingsTableAnnotationComposer,
          $$GrindSettingsTableCreateCompanionBuilder,
          $$GrindSettingsTableUpdateCompanionBuilder,
          (GrindSettingRow, $$GrindSettingsTableReferences),
          GrindSettingRow,
          PrefetchHooks Function({bool beanId, bool grinderId})
        > {
  $$GrindSettingsTableTableManager(_$AppDatabase db, $GrindSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GrindSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GrindSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GrindSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                Value<int> grinderId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int> ticks = const Value.absent(),
                Value<bool> good = const Value.absent(),
                Value<bool> planned = const Value.absent(),
                Value<bool> confirmed = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
              }) => GrindSettingsCompanion(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                ticks: ticks,
                good: good,
                planned: planned,
                confirmed: confirmed,
                savedAt: savedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                required int grinderId,
                required String method,
                required int ticks,
                Value<bool> good = const Value.absent(),
                Value<bool> planned = const Value.absent(),
                Value<bool> confirmed = const Value.absent(),
                required DateTime savedAt,
              }) => GrindSettingsCompanion.insert(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                ticks: ticks,
                good: good,
                planned: planned,
                confirmed: confirmed,
                savedAt: savedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GrindSettingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false, grinderId = false}) {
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
                    if (beanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.beanId,
                                referencedTable: $$GrindSettingsTableReferences
                                    ._beanIdTable(db),
                                referencedColumn: $$GrindSettingsTableReferences
                                    ._beanIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (grinderId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.grinderId,
                                referencedTable: $$GrindSettingsTableReferences
                                    ._grinderIdTable(db),
                                referencedColumn: $$GrindSettingsTableReferences
                                    ._grinderIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$GrindSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GrindSettingsTable,
      GrindSettingRow,
      $$GrindSettingsTableFilterComposer,
      $$GrindSettingsTableOrderingComposer,
      $$GrindSettingsTableAnnotationComposer,
      $$GrindSettingsTableCreateCompanionBuilder,
      $$GrindSettingsTableUpdateCompanionBuilder,
      (GrindSettingRow, $$GrindSettingsTableReferences),
      GrindSettingRow,
      PrefetchHooks Function({bool beanId, bool grinderId})
    >;
typedef $$BrewsTableCreateCompanionBuilder =
    BrewsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      Value<int?> grinderId,
      required String method,
      Value<int?> grindTicks,
      required int doseDg,
      required int ratioX10,
      required int yieldDg,
      Value<int?> shotMillis,
      Value<BrewOutcome?> outcome,
      required DateTime brewedAt,
      Value<String?> recipeCode,
    });
typedef $$BrewsTableUpdateCompanionBuilder =
    BrewsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      Value<int?> grinderId,
      Value<String> method,
      Value<int?> grindTicks,
      Value<int> doseDg,
      Value<int> ratioX10,
      Value<int> yieldDg,
      Value<int?> shotMillis,
      Value<BrewOutcome?> outcome,
      Value<DateTime> brewedAt,
      Value<String?> recipeCode,
    });

final class $$BrewsTableReferences
    extends BaseReferences<_$AppDatabase, $BrewsTable, BrewRow> {
  $$BrewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias($_aliasNameGenerator(db.brews.beanId, db.beans.id));

  $$BeansTableProcessedTableManager? get beanId {
    final $_column = $_itemColumn<int>('bean_id');
    if ($_column == null) return null;
    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GrindersTable _grinderIdTable(_$AppDatabase db) => db.grinders
      .createAlias($_aliasNameGenerator(db.brews.grinderId, db.grinders.id));

  $$GrindersTableProcessedTableManager? get grinderId {
    final $_column = $_itemColumn<int>('grinder_id');
    if ($_column == null) return null;
    final manager = $$GrindersTableTableManager(
      $_db,
      $_db.grinders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grinderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TasteNotesTable, List<TasteNoteRow>>
  _tasteNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.tasteNotes,
    aliasName: $_aliasNameGenerator(db.brews.id, db.tasteNotes.brewId),
  );

  $$TasteNotesTableProcessedTableManager get tasteNotesRefs {
    final manager = $$TasteNotesTableTableManager(
      $_db,
      $_db.tasteNotes,
    ).filter((f) => f.brewId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tasteNotesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BrewsTableFilterComposer extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableFilterComposer({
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

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grindTicks => $composableBuilder(
    column: $table.grindTicks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get doseDg => $composableBuilder(
    column: $table.doseDg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratioX10 => $composableBuilder(
    column: $table.ratioX10,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yieldDg => $composableBuilder(
    column: $table.yieldDg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get shotMillis => $composableBuilder(
    column: $table.shotMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BrewOutcome?, BrewOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recipeCode => $composableBuilder(
    column: $table.recipeCode,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableFilterComposer get grinderId {
    final $$GrindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableFilterComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> tasteNotesRefs(
    Expression<bool> Function($$TasteNotesTableFilterComposer f) f,
  ) {
    final $$TasteNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.brewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableFilterComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BrewsTableOrderingComposer
    extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableOrderingComposer({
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

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grindTicks => $composableBuilder(
    column: $table.grindTicks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get doseDg => $composableBuilder(
    column: $table.doseDg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratioX10 => $composableBuilder(
    column: $table.ratioX10,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yieldDg => $composableBuilder(
    column: $table.yieldDg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get shotMillis => $composableBuilder(
    column: $table.shotMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recipeCode => $composableBuilder(
    column: $table.recipeCode,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableOrderingComposer get grinderId {
    final $$GrindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableOrderingComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BrewsTable> {
  $$BrewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<int> get grindTicks => $composableBuilder(
    column: $table.grindTicks,
    builder: (column) => column,
  );

  GeneratedColumn<int> get doseDg =>
      $composableBuilder(column: $table.doseDg, builder: (column) => column);

  GeneratedColumn<int> get ratioX10 =>
      $composableBuilder(column: $table.ratioX10, builder: (column) => column);

  GeneratedColumn<int> get yieldDg =>
      $composableBuilder(column: $table.yieldDg, builder: (column) => column);

  GeneratedColumn<int> get shotMillis => $composableBuilder(
    column: $table.shotMillis,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BrewOutcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<DateTime> get brewedAt =>
      $composableBuilder(column: $table.brewedAt, builder: (column) => column);

  GeneratedColumn<String> get recipeCode => $composableBuilder(
    column: $table.recipeCode,
    builder: (column) => column,
  );

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableAnnotationComposer get grinderId {
    final $$GrindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableAnnotationComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> tasteNotesRefs<T extends Object>(
    Expression<T> Function($$TasteNotesTableAnnotationComposer a) f,
  ) {
    final $$TasteNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tasteNotes,
      getReferencedColumn: (t) => t.brewId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TasteNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.tasteNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BrewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrewsTable,
          BrewRow,
          $$BrewsTableFilterComposer,
          $$BrewsTableOrderingComposer,
          $$BrewsTableAnnotationComposer,
          $$BrewsTableCreateCompanionBuilder,
          $$BrewsTableUpdateCompanionBuilder,
          (BrewRow, $$BrewsTableReferences),
          BrewRow,
          PrefetchHooks Function({
            bool beanId,
            bool grinderId,
            bool tasteNotesRefs,
          })
        > {
  $$BrewsTableTableManager(_$AppDatabase db, $BrewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BrewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BrewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BrewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                Value<int?> grinderId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<int?> grindTicks = const Value.absent(),
                Value<int> doseDg = const Value.absent(),
                Value<int> ratioX10 = const Value.absent(),
                Value<int> yieldDg = const Value.absent(),
                Value<int?> shotMillis = const Value.absent(),
                Value<BrewOutcome?> outcome = const Value.absent(),
                Value<DateTime> brewedAt = const Value.absent(),
                Value<String?> recipeCode = const Value.absent(),
              }) => BrewsCompanion(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                grindTicks: grindTicks,
                doseDg: doseDg,
                ratioX10: ratioX10,
                yieldDg: yieldDg,
                shotMillis: shotMillis,
                outcome: outcome,
                brewedAt: brewedAt,
                recipeCode: recipeCode,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                Value<int?> grinderId = const Value.absent(),
                required String method,
                Value<int?> grindTicks = const Value.absent(),
                required int doseDg,
                required int ratioX10,
                required int yieldDg,
                Value<int?> shotMillis = const Value.absent(),
                Value<BrewOutcome?> outcome = const Value.absent(),
                required DateTime brewedAt,
                Value<String?> recipeCode = const Value.absent(),
              }) => BrewsCompanion.insert(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                grindTicks: grindTicks,
                doseDg: doseDg,
                ratioX10: ratioX10,
                yieldDg: yieldDg,
                shotMillis: shotMillis,
                outcome: outcome,
                brewedAt: brewedAt,
                recipeCode: recipeCode,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BrewsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({beanId = false, grinderId = false, tasteNotesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (tasteNotesRefs) db.tasteNotes],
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
                        if (beanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.beanId,
                                    referencedTable: $$BrewsTableReferences
                                        ._beanIdTable(db),
                                    referencedColumn: $$BrewsTableReferences
                                        ._beanIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (grinderId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.grinderId,
                                    referencedTable: $$BrewsTableReferences
                                        ._grinderIdTable(db),
                                    referencedColumn: $$BrewsTableReferences
                                        ._grinderIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tasteNotesRefs)
                        await $_getPrefetchedData<
                          BrewRow,
                          $BrewsTable,
                          TasteNoteRow
                        >(
                          currentTable: table,
                          referencedTable: $$BrewsTableReferences
                              ._tasteNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BrewsTableReferences(
                                db,
                                table,
                                p0,
                              ).tasteNotesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.brewId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BrewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrewsTable,
      BrewRow,
      $$BrewsTableFilterComposer,
      $$BrewsTableOrderingComposer,
      $$BrewsTableAnnotationComposer,
      $$BrewsTableCreateCompanionBuilder,
      $$BrewsTableUpdateCompanionBuilder,
      (BrewRow, $$BrewsTableReferences),
      BrewRow,
      PrefetchHooks Function({bool beanId, bool grinderId, bool tasteNotesRefs})
    >;
typedef $$TasteNotesTableCreateCompanionBuilder =
    TasteNotesCompanion Function({
      Value<int> id,
      Value<int?> brewId,
      Value<int?> beanId,
      Value<int?> grinderId,
      required String method,
      required String taste,
      required String action,
      Value<int?> fromTicks,
      Value<int?> toTicks,
      required DateTime tastedAt,
    });
typedef $$TasteNotesTableUpdateCompanionBuilder =
    TasteNotesCompanion Function({
      Value<int> id,
      Value<int?> brewId,
      Value<int?> beanId,
      Value<int?> grinderId,
      Value<String> method,
      Value<String> taste,
      Value<String> action,
      Value<int?> fromTicks,
      Value<int?> toTicks,
      Value<DateTime> tastedAt,
    });

final class $$TasteNotesTableReferences
    extends BaseReferences<_$AppDatabase, $TasteNotesTable, TasteNoteRow> {
  $$TasteNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BrewsTable _brewIdTable(_$AppDatabase db) => db.brews.createAlias(
    $_aliasNameGenerator(db.tasteNotes.brewId, db.brews.id),
  );

  $$BrewsTableProcessedTableManager? get brewId {
    final $_column = $_itemColumn<int>('brew_id');
    if ($_column == null) return null;
    final manager = $$BrewsTableTableManager(
      $_db,
      $_db.brews,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_brewIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BeansTable _beanIdTable(_$AppDatabase db) => db.beans.createAlias(
    $_aliasNameGenerator(db.tasteNotes.beanId, db.beans.id),
  );

  $$BeansTableProcessedTableManager? get beanId {
    final $_column = $_itemColumn<int>('bean_id');
    if ($_column == null) return null;
    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GrindersTable _grinderIdTable(_$AppDatabase db) =>
      db.grinders.createAlias(
        $_aliasNameGenerator(db.tasteNotes.grinderId, db.grinders.id),
      );

  $$GrindersTableProcessedTableManager? get grinderId {
    final $_column = $_itemColumn<int>('grinder_id');
    if ($_column == null) return null;
    final manager = $$GrindersTableTableManager(
      $_db,
      $_db.grinders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grinderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TasteNotesTableFilterComposer
    extends Composer<_$AppDatabase, $TasteNotesTable> {
  $$TasteNotesTableFilterComposer({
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

  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get taste => $composableBuilder(
    column: $table.taste,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fromTicks => $composableBuilder(
    column: $table.fromTicks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toTicks => $composableBuilder(
    column: $table.toTicks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tastedAt => $composableBuilder(
    column: $table.tastedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BrewsTableFilterComposer get brewId {
    final $$BrewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brewId,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableFilterComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableFilterComposer get grinderId {
    final $$GrindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableFilterComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasteNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $TasteNotesTable> {
  $$TasteNotesTableOrderingComposer({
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

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get taste => $composableBuilder(
    column: $table.taste,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fromTicks => $composableBuilder(
    column: $table.fromTicks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toTicks => $composableBuilder(
    column: $table.toTicks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tastedAt => $composableBuilder(
    column: $table.tastedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BrewsTableOrderingComposer get brewId {
    final $$BrewsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brewId,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableOrderingComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableOrderingComposer get grinderId {
    final $$GrindersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableOrderingComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasteNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TasteNotesTable> {
  $$TasteNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get taste =>
      $composableBuilder(column: $table.taste, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<int> get fromTicks =>
      $composableBuilder(column: $table.fromTicks, builder: (column) => column);

  GeneratedColumn<int> get toTicks =>
      $composableBuilder(column: $table.toTicks, builder: (column) => column);

  GeneratedColumn<DateTime> get tastedAt =>
      $composableBuilder(column: $table.tastedAt, builder: (column) => column);

  $$BrewsTableAnnotationComposer get brewId {
    final $$BrewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brewId,
      referencedTable: $db.brews,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrewsTableAnnotationComposer(
            $db: $db,
            $table: $db.brews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GrindersTableAnnotationComposer get grinderId {
    final $$GrindersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.grinders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GrindersTableAnnotationComposer(
            $db: $db,
            $table: $db.grinders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TasteNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasteNotesTable,
          TasteNoteRow,
          $$TasteNotesTableFilterComposer,
          $$TasteNotesTableOrderingComposer,
          $$TasteNotesTableAnnotationComposer,
          $$TasteNotesTableCreateCompanionBuilder,
          $$TasteNotesTableUpdateCompanionBuilder,
          (TasteNoteRow, $$TasteNotesTableReferences),
          TasteNoteRow,
          PrefetchHooks Function({bool brewId, bool beanId, bool grinderId})
        > {
  $$TasteNotesTableTableManager(_$AppDatabase db, $TasteNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TasteNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TasteNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TasteNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> brewId = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                Value<int?> grinderId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> taste = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<int?> fromTicks = const Value.absent(),
                Value<int?> toTicks = const Value.absent(),
                Value<DateTime> tastedAt = const Value.absent(),
              }) => TasteNotesCompanion(
                id: id,
                brewId: brewId,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                taste: taste,
                action: action,
                fromTicks: fromTicks,
                toTicks: toTicks,
                tastedAt: tastedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> brewId = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                Value<int?> grinderId = const Value.absent(),
                required String method,
                required String taste,
                required String action,
                Value<int?> fromTicks = const Value.absent(),
                Value<int?> toTicks = const Value.absent(),
                required DateTime tastedAt,
              }) => TasteNotesCompanion.insert(
                id: id,
                brewId: brewId,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                taste: taste,
                action: action,
                fromTicks: fromTicks,
                toTicks: toTicks,
                tastedAt: tastedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TasteNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({brewId = false, beanId = false, grinderId = false}) {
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
                        if (brewId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.brewId,
                                    referencedTable: $$TasteNotesTableReferences
                                        ._brewIdTable(db),
                                    referencedColumn:
                                        $$TasteNotesTableReferences
                                            ._brewIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (beanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.beanId,
                                    referencedTable: $$TasteNotesTableReferences
                                        ._beanIdTable(db),
                                    referencedColumn:
                                        $$TasteNotesTableReferences
                                            ._beanIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }
                        if (grinderId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.grinderId,
                                    referencedTable: $$TasteNotesTableReferences
                                        ._grinderIdTable(db),
                                    referencedColumn:
                                        $$TasteNotesTableReferences
                                            ._grinderIdTable(db)
                                            .id,
                                  )
                                  as T;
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

typedef $$TasteNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasteNotesTable,
      TasteNoteRow,
      $$TasteNotesTableFilterComposer,
      $$TasteNotesTableOrderingComposer,
      $$TasteNotesTableAnnotationComposer,
      $$TasteNotesTableCreateCompanionBuilder,
      $$TasteNotesTableUpdateCompanionBuilder,
      (TasteNoteRow, $$TasteNotesTableReferences),
      TasteNoteRow,
      PrefetchHooks Function({bool brewId, bool beanId, bool grinderId})
    >;
typedef $$FilterRecipesTableCreateCompanionBuilder =
    FilterRecipesCompanion Function({
      Value<int> id,
      required String code,
      required DateTime updatedAt,
      Value<int> uses,
      Value<DateTime?> lastUsedAt,
    });
typedef $$FilterRecipesTableUpdateCompanionBuilder =
    FilterRecipesCompanion Function({
      Value<int> id,
      Value<String> code,
      Value<DateTime> updatedAt,
      Value<int> uses,
      Value<DateTime?> lastUsedAt,
    });

class $$FilterRecipesTableFilterComposer
    extends Composer<_$AppDatabase, $FilterRecipesTable> {
  $$FilterRecipesTableFilterComposer({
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

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FilterRecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $FilterRecipesTable> {
  $$FilterRecipesTableOrderingComposer({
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

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get uses => $composableBuilder(
    column: $table.uses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FilterRecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FilterRecipesTable> {
  $$FilterRecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get uses =>
      $composableBuilder(column: $table.uses, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
    column: $table.lastUsedAt,
    builder: (column) => column,
  );
}

class $$FilterRecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FilterRecipesTable,
          FilterRecipeRow,
          $$FilterRecipesTableFilterComposer,
          $$FilterRecipesTableOrderingComposer,
          $$FilterRecipesTableAnnotationComposer,
          $$FilterRecipesTableCreateCompanionBuilder,
          $$FilterRecipesTableUpdateCompanionBuilder,
          (
            FilterRecipeRow,
            BaseReferences<_$AppDatabase, $FilterRecipesTable, FilterRecipeRow>,
          ),
          FilterRecipeRow,
          PrefetchHooks Function()
        > {
  $$FilterRecipesTableTableManager(_$AppDatabase db, $FilterRecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FilterRecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FilterRecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FilterRecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> uses = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => FilterRecipesCompanion(
                id: id,
                code: code,
                updatedAt: updatedAt,
                uses: uses,
                lastUsedAt: lastUsedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String code,
                required DateTime updatedAt,
                Value<int> uses = const Value.absent(),
                Value<DateTime?> lastUsedAt = const Value.absent(),
              }) => FilterRecipesCompanion.insert(
                id: id,
                code: code,
                updatedAt: updatedAt,
                uses: uses,
                lastUsedAt: lastUsedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FilterRecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FilterRecipesTable,
      FilterRecipeRow,
      $$FilterRecipesTableFilterComposer,
      $$FilterRecipesTableOrderingComposer,
      $$FilterRecipesTableAnnotationComposer,
      $$FilterRecipesTableCreateCompanionBuilder,
      $$FilterRecipesTableUpdateCompanionBuilder,
      (
        FilterRecipeRow,
        BaseReferences<_$AppDatabase, $FilterRecipesTable, FilterRecipeRow>,
      ),
      FilterRecipeRow,
      PrefetchHooks Function()
    >;
typedef $$BrewNotesTableCreateCompanionBuilder =
    BrewNotesCompanion Function({
      required int beanId,
      required String method,
      required String note,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$BrewNotesTableUpdateCompanionBuilder =
    BrewNotesCompanion Function({
      Value<int> beanId,
      Value<String> method,
      Value<String> note,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$BrewNotesTableReferences
    extends BaseReferences<_$AppDatabase, $BrewNotesTable, BrewNoteRow> {
  $$BrewNotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BeansTable _beanIdTable(_$AppDatabase db) => db.beans.createAlias(
    $_aliasNameGenerator(db.brewNotes.beanId, db.beans.id),
  );

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<int>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BrewNotesTableFilterComposer
    extends Composer<_$AppDatabase, $BrewNotesTable> {
  $$BrewNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrewNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $BrewNotesTable> {
  $$BrewNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrewNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BrewNotesTable> {
  $$BrewNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BrewNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrewNotesTable,
          BrewNoteRow,
          $$BrewNotesTableFilterComposer,
          $$BrewNotesTableOrderingComposer,
          $$BrewNotesTableAnnotationComposer,
          $$BrewNotesTableCreateCompanionBuilder,
          $$BrewNotesTableUpdateCompanionBuilder,
          (BrewNoteRow, $$BrewNotesTableReferences),
          BrewNoteRow,
          PrefetchHooks Function({bool beanId})
        > {
  $$BrewNotesTableTableManager(_$AppDatabase db, $BrewNotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BrewNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BrewNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BrewNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> beanId = const Value.absent(),
                Value<String> method = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BrewNotesCompanion(
                beanId: beanId,
                method: method,
                note: note,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int beanId,
                required String method,
                required String note,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => BrewNotesCompanion.insert(
                beanId: beanId,
                method: method,
                note: note,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BrewNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false}) {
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
                    if (beanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.beanId,
                                referencedTable: $$BrewNotesTableReferences
                                    ._beanIdTable(db),
                                referencedColumn: $$BrewNotesTableReferences
                                    ._beanIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$BrewNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrewNotesTable,
      BrewNoteRow,
      $$BrewNotesTableFilterComposer,
      $$BrewNotesTableOrderingComposer,
      $$BrewNotesTableAnnotationComposer,
      $$BrewNotesTableCreateCompanionBuilder,
      $$BrewNotesTableUpdateCompanionBuilder,
      (BrewNoteRow, $$BrewNotesTableReferences),
      BrewNoteRow,
      PrefetchHooks Function({bool beanId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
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

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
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

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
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

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          SettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            SettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
          ),
          SettingRow,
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
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      SettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        SettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, SettingRow>,
      ),
      SettingRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$BeansTableTableManager get beans =>
      $$BeansTableTableManager(_db, _db.beans);
  $$BeanPhotosTableTableManager get beanPhotos =>
      $$BeanPhotosTableTableManager(_db, _db.beanPhotos);
  $$GrindersTableTableManager get grinders =>
      $$GrindersTableTableManager(_db, _db.grinders);
  $$GrindSettingsTableTableManager get grindSettings =>
      $$GrindSettingsTableTableManager(_db, _db.grindSettings);
  $$BrewsTableTableManager get brews =>
      $$BrewsTableTableManager(_db, _db.brews);
  $$TasteNotesTableTableManager get tasteNotes =>
      $$TasteNotesTableTableManager(_db, _db.tasteNotes);
  $$FilterRecipesTableTableManager get filterRecipes =>
      $$FilterRecipesTableTableManager(_db, _db.filterRecipes);
  $$BrewNotesTableTableManager get brewNotes =>
      $$BrewNotesTableTableManager(_db, _db.brewNotes);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
