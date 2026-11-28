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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    roastLevel,
    roastDate,
    photoAt,
    createdAt,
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
  const BeanRow({
    required this.id,
    this.title,
    required this.roastLevel,
    this.roastDate,
    this.photoAt,
    required this.createdAt,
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
    };
  }

  BeanRow copyWith({
    int? id,
    Value<String?> title = const Value.absent(),
    RoastLevel? roastLevel,
    Value<DateTime?> roastDate = const Value.absent(),
    Value<DateTime?> photoAt = const Value.absent(),
    DateTime? createdAt,
  }) => BeanRow(
    id: id ?? this.id,
    title: title.present ? title.value : this.title,
    roastLevel: roastLevel ?? this.roastLevel,
    roastDate: roastDate.present ? roastDate.value : this.roastDate,
    photoAt: photoAt.present ? photoAt.value : this.photoAt,
    createdAt: createdAt ?? this.createdAt,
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
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, roastLevel, roastDate, photoAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanRow &&
          other.id == this.id &&
          other.title == this.title &&
          other.roastLevel == this.roastLevel &&
          other.roastDate == this.roastDate &&
          other.photoAt == this.photoAt &&
          other.createdAt == this.createdAt);
}

class BeansCompanion extends UpdateCompanion<BeanRow> {
  final Value<int> id;
  final Value<String?> title;
  final Value<RoastLevel> roastLevel;
  final Value<DateTime?> roastDate;
  final Value<DateTime?> photoAt;
  final Value<DateTime> createdAt;
  const BeansCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.roastLevel = const Value.absent(),
    this.roastDate = const Value.absent(),
    this.photoAt = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BeansCompanion.insert({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    required RoastLevel roastLevel,
    this.roastDate = const Value.absent(),
    this.photoAt = const Value.absent(),
    required DateTime createdAt,
  }) : roastLevel = Value(roastLevel),
       createdAt = Value(createdAt);
  static Insertable<BeanRow> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? roastLevel,
    Expression<DateTime>? roastDate,
    Expression<DateTime>? photoAt,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (roastLevel != null) 'roast_level': roastLevel,
      if (roastDate != null) 'roast_date': roastDate,
      if (photoAt != null) 'photo_at': photoAt,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BeansCompanion copyWith({
    Value<int>? id,
    Value<String?>? title,
    Value<RoastLevel>? roastLevel,
    Value<DateTime?>? roastDate,
    Value<DateTime?>? photoAt,
    Value<DateTime>? createdAt,
  }) {
    return BeansCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      roastLevel: roastLevel ?? this.roastLevel,
      roastDate: roastDate ?? this.roastDate,
      photoAt: photoAt ?? this.photoAt,
      createdAt: createdAt ?? this.createdAt,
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
          ..write('createdAt: $createdAt')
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
  final int fixStepClicks;
  final int position;
  final DateTime createdAt;
  const GrinderRow({
    required this.id,
    required this.name,
    required this.firstNumber,
    required this.lastNumber,
    required this.stepsPerNumber,
    required this.higherIsFiner,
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
  static const VerificationMeta _clicksMeta = const VerificationMeta('clicks');
  @override
  late final GeneratedColumn<int> clicks = GeneratedColumn<int>(
    'clicks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
    clicks,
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
    if (data.containsKey('clicks')) {
      context.handle(
        _clicksMeta,
        clicks.isAcceptableOrUnknown(data['clicks']!, _clicksMeta),
      );
    } else if (isInserting) {
      context.missing(_clicksMeta);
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
      clicks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clicks'],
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
  final int clicks;
  final DateTime savedAt;
  const GrindSettingRow({
    required this.id,
    this.beanId,
    required this.grinderId,
    required this.method,
    required this.clicks,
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
    map['clicks'] = Variable<int>(clicks);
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
      clicks: Value(clicks),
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
      clicks: serializer.fromJson<int>(json['clicks']),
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
      'clicks': serializer.toJson<int>(clicks),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  GrindSettingRow copyWith({
    int? id,
    Value<int?> beanId = const Value.absent(),
    int? grinderId,
    String? method,
    int? clicks,
    DateTime? savedAt,
  }) => GrindSettingRow(
    id: id ?? this.id,
    beanId: beanId.present ? beanId.value : this.beanId,
    grinderId: grinderId ?? this.grinderId,
    method: method ?? this.method,
    clicks: clicks ?? this.clicks,
    savedAt: savedAt ?? this.savedAt,
  );
  GrindSettingRow copyWithCompanion(GrindSettingsCompanion data) {
    return GrindSettingRow(
      id: data.id.present ? data.id.value : this.id,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      grinderId: data.grinderId.present ? data.grinderId.value : this.grinderId,
      method: data.method.present ? data.method.value : this.method,
      clicks: data.clicks.present ? data.clicks.value : this.clicks,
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
          ..write('clicks: $clicks, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, beanId, grinderId, method, clicks, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GrindSettingRow &&
          other.id == this.id &&
          other.beanId == this.beanId &&
          other.grinderId == this.grinderId &&
          other.method == this.method &&
          other.clicks == this.clicks &&
          other.savedAt == this.savedAt);
}

class GrindSettingsCompanion extends UpdateCompanion<GrindSettingRow> {
  final Value<int> id;
  final Value<int?> beanId;
  final Value<int> grinderId;
  final Value<String> method;
  final Value<int> clicks;
  final Value<DateTime> savedAt;
  const GrindSettingsCompanion({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.method = const Value.absent(),
    this.clicks = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  GrindSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.beanId = const Value.absent(),
    required int grinderId,
    required String method,
    required int clicks,
    required DateTime savedAt,
  }) : grinderId = Value(grinderId),
       method = Value(method),
       clicks = Value(clicks),
       savedAt = Value(savedAt);
  static Insertable<GrindSettingRow> custom({
    Expression<int>? id,
    Expression<int>? beanId,
    Expression<int>? grinderId,
    Expression<String>? method,
    Expression<int>? clicks,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (beanId != null) 'bean_id': beanId,
      if (grinderId != null) 'grinder_id': grinderId,
      if (method != null) 'method': method,
      if (clicks != null) 'clicks': clicks,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  GrindSettingsCompanion copyWith({
    Value<int>? id,
    Value<int?>? beanId,
    Value<int>? grinderId,
    Value<String>? method,
    Value<int>? clicks,
    Value<DateTime>? savedAt,
  }) {
    return GrindSettingsCompanion(
      id: id ?? this.id,
      beanId: beanId ?? this.beanId,
      grinderId: grinderId ?? this.grinderId,
      method: method ?? this.method,
      clicks: clicks ?? this.clicks,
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
    if (clicks.present) {
      map['clicks'] = Variable<int>(clicks.value);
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
          ..write('clicks: $clicks, ')
          ..write('savedAt: $savedAt')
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
    });
typedef $$BeansTableUpdateCompanionBuilder =
    BeansCompanion Function({
      Value<int> id,
      Value<String?> title,
      Value<RoastLevel> roastLevel,
      Value<DateTime?> roastDate,
      Value<DateTime?> photoAt,
      Value<DateTime> createdAt,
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
          PrefetchHooks Function({bool beanPhotosRefs, bool grindSettingsRefs})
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
              }) => BeansCompanion(
                id: id,
                title: title,
                roastLevel: roastLevel,
                roastDate: roastDate,
                photoAt: photoAt,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> title = const Value.absent(),
                required RoastLevel roastLevel,
                Value<DateTime?> roastDate = const Value.absent(),
                Value<DateTime?> photoAt = const Value.absent(),
                required DateTime createdAt,
              }) => BeansCompanion.insert(
                id: id,
                title: title,
                roastLevel: roastLevel,
                roastDate: roastDate,
                photoAt: photoAt,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BeansTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({beanPhotosRefs = false, grindSettingsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (beanPhotosRefs) db.beanPhotos,
                    if (grindSettingsRefs) db.grindSettings,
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
      PrefetchHooks Function({bool beanPhotosRefs, bool grindSettingsRefs})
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
          PrefetchHooks Function({bool grindSettingsRefs})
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
          prefetchHooksCallback: ({grindSettingsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (grindSettingsRefs) db.grindSettings,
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
                      managerFromTypedResult: (p0) => $$GrindersTableReferences(
                        db,
                        table,
                        p0,
                      ).grindSettingsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.grinderId == item.id),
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
      PrefetchHooks Function({bool grindSettingsRefs})
    >;
typedef $$GrindSettingsTableCreateCompanionBuilder =
    GrindSettingsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      required int grinderId,
      required String method,
      required int clicks,
      required DateTime savedAt,
    });
typedef $$GrindSettingsTableUpdateCompanionBuilder =
    GrindSettingsCompanion Function({
      Value<int> id,
      Value<int?> beanId,
      Value<int> grinderId,
      Value<String> method,
      Value<int> clicks,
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

  ColumnFilters<int> get clicks => $composableBuilder(
    column: $table.clicks,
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

  ColumnOrderings<int> get clicks => $composableBuilder(
    column: $table.clicks,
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

  GeneratedColumn<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => column);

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
                Value<int> clicks = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
              }) => GrindSettingsCompanion(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                clicks: clicks,
                savedAt: savedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> beanId = const Value.absent(),
                required int grinderId,
                required String method,
                required int clicks,
                required DateTime savedAt,
              }) => GrindSettingsCompanion.insert(
                id: id,
                beanId: beanId,
                grinderId: grinderId,
                method: method,
                clicks: clicks,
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
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
