// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $EntriesTable extends Entries with TableInfo<$EntriesTable, EntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntriesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<bool> common = GeneratedColumn<bool>(
    'common',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("common" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, common, priority];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entries';
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      common: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}common'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
    );
  }

  @override
  $EntriesTable createAlias(String alias) {
    return $EntriesTable(attachedDatabase, alias);
  }
}

class EntryRow extends DataClass implements Insertable<EntryRow> {
  /// The entry sequence number (`<ent_seq>`).
  final int id;

  /// Whether any kanji or reading element carries a "(P)" priority.
  final bool common;

  /// Frequency score, smaller is more frequent. See `priorityScore`.
  final int priority;
  const EntryRow({
    required this.id,
    required this.common,
    required this.priority,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['common'] = Variable<bool>(common);
    map['priority'] = Variable<int>(priority);
    return map;
  }

  EntriesCompanion toCompanion(bool nullToAbsent) {
    return EntriesCompanion(
      id: Value(id),
      common: Value(common),
      priority: Value(priority),
    );
  }

  factory EntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntryRow(
      id: serializer.fromJson<int>(json['id']),
      common: serializer.fromJson<bool>(json['common']),
      priority: serializer.fromJson<int>(json['priority']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'common': serializer.toJson<bool>(common),
      'priority': serializer.toJson<int>(priority),
    };
  }

  EntryRow copyWith({int? id, bool? common, int? priority}) => EntryRow(
    id: id ?? this.id,
    common: common ?? this.common,
    priority: priority ?? this.priority,
  );
  EntryRow copyWithCompanion(EntriesCompanion data) {
    return EntryRow(
      id: data.id.present ? data.id.value : this.id,
      common: data.common.present ? data.common.value : this.common,
      priority: data.priority.present ? data.priority.value : this.priority,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntryRow(')
          ..write('id: $id, ')
          ..write('common: $common, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, common, priority);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntryRow &&
          other.id == this.id &&
          other.common == this.common &&
          other.priority == this.priority);
}

class EntriesCompanion extends UpdateCompanion<EntryRow> {
  final Value<int> id;
  final Value<bool> common;
  final Value<int> priority;
  const EntriesCompanion({
    this.id = const Value.absent(),
    this.common = const Value.absent(),
    this.priority = const Value.absent(),
  });
  EntriesCompanion.insert({
    this.id = const Value.absent(),
    required bool common,
    required int priority,
  }) : common = Value(common),
       priority = Value(priority);
  static Insertable<EntryRow> custom({
    Expression<int>? id,
    Expression<bool>? common,
    Expression<int>? priority,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (common != null) 'common': common,
      if (priority != null) 'priority': priority,
    });
  }

  EntriesCompanion copyWith({
    Value<int>? id,
    Value<bool>? common,
    Value<int>? priority,
  }) {
    return EntriesCompanion(
      id: id ?? this.id,
      common: common ?? this.common,
      priority: priority ?? this.priority,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (common.present) {
      map['common'] = Variable<bool>(common.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntriesCompanion(')
          ..write('id: $id, ')
          ..write('common: $common, ')
          ..write('priority: $priority')
          ..write(')'))
        .toString();
  }
}

class $KanjiElementsTable extends KanjiElements
    with TableInfo<$KanjiElementsTable, KanjiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KanjiElementsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> normalized = GeneratedColumn<String>(
    'normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  information = GeneratedColumn<String>(
    'information',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($KanjiElementsTable.$converterinformationn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  priorities = GeneratedColumn<String>(
    'priorities',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($KanjiElementsTable.$converterprioritiesn);
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    position,
    element,
    normalized,
    information,
    priorities,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kanji_elements';
  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, position};
  @override
  KanjiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KanjiRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      normalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized'],
      )!,
      information: $KanjiElementsTable.$converterinformationn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}information'],
        ),
      ),
      priorities: $KanjiElementsTable.$converterprioritiesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priorities'],
        ),
      ),
    );
  }

  @override
  $KanjiElementsTable createAlias(String alias) {
    return $KanjiElementsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterinformation =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterinformationn =
      NullAwareTypeConverter.wrap($converterinformation);
  static TypeConverter<List<String>, String> $converterpriorities =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterprioritiesn =
      NullAwareTypeConverter.wrap($converterpriorities);
  @override
  bool get withoutRowId => true;
}

class KanjiRow extends DataClass implements Insertable<KanjiRow> {
  /// The entry this element belongs to.
  final int entryId;

  /// Zero-based position inside the entry.
  final int position;

  /// The written form (`<keb>`).
  final String element;

  /// [element] folded with `foldText`, which is what keywords are compared
  /// with.
  final String normalized;

  /// The `<ke_inf>` codes.
  final List<String>? information;

  /// The `<ke_pri>` codes.
  final List<String>? priorities;
  const KanjiRow({
    required this.entryId,
    required this.position,
    required this.element,
    required this.normalized,
    this.information,
    this.priorities,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['position'] = Variable<int>(position);
    map['element'] = Variable<String>(element);
    map['normalized'] = Variable<String>(normalized);
    if (!nullToAbsent || information != null) {
      map['information'] = Variable<String>(
        $KanjiElementsTable.$converterinformationn.toSql(information),
      );
    }
    if (!nullToAbsent || priorities != null) {
      map['priorities'] = Variable<String>(
        $KanjiElementsTable.$converterprioritiesn.toSql(priorities),
      );
    }
    return map;
  }

  KanjiElementsCompanion toCompanion(bool nullToAbsent) {
    return KanjiElementsCompanion(
      entryId: Value(entryId),
      position: Value(position),
      element: Value(element),
      normalized: Value(normalized),
      information: information == null && nullToAbsent
          ? const Value.absent()
          : Value(information),
      priorities: priorities == null && nullToAbsent
          ? const Value.absent()
          : Value(priorities),
    );
  }

  factory KanjiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KanjiRow(
      entryId: serializer.fromJson<int>(json['entryId']),
      position: serializer.fromJson<int>(json['position']),
      element: serializer.fromJson<String>(json['element']),
      normalized: serializer.fromJson<String>(json['normalized']),
      information: serializer.fromJson<List<String>?>(json['information']),
      priorities: serializer.fromJson<List<String>?>(json['priorities']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'position': serializer.toJson<int>(position),
      'element': serializer.toJson<String>(element),
      'normalized': serializer.toJson<String>(normalized),
      'information': serializer.toJson<List<String>?>(information),
      'priorities': serializer.toJson<List<String>?>(priorities),
    };
  }

  KanjiRow copyWith({
    int? entryId,
    int? position,
    String? element,
    String? normalized,
    Value<List<String>?> information = const Value.absent(),
    Value<List<String>?> priorities = const Value.absent(),
  }) => KanjiRow(
    entryId: entryId ?? this.entryId,
    position: position ?? this.position,
    element: element ?? this.element,
    normalized: normalized ?? this.normalized,
    information: information.present ? information.value : this.information,
    priorities: priorities.present ? priorities.value : this.priorities,
  );
  KanjiRow copyWithCompanion(KanjiElementsCompanion data) {
    return KanjiRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      position: data.position.present ? data.position.value : this.position,
      element: data.element.present ? data.element.value : this.element,
      normalized: data.normalized.present
          ? data.normalized.value
          : this.normalized,
      information: data.information.present
          ? data.information.value
          : this.information,
      priorities: data.priorities.present
          ? data.priorities.value
          : this.priorities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KanjiRow(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('element: $element, ')
          ..write('normalized: $normalized, ')
          ..write('information: $information, ')
          ..write('priorities: $priorities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    position,
    element,
    normalized,
    information,
    priorities,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KanjiRow &&
          other.entryId == this.entryId &&
          other.position == this.position &&
          other.element == this.element &&
          other.normalized == this.normalized &&
          other.information == this.information &&
          other.priorities == this.priorities);
}

class KanjiElementsCompanion extends UpdateCompanion<KanjiRow> {
  final Value<int> entryId;
  final Value<int> position;
  final Value<String> element;
  final Value<String> normalized;
  final Value<List<String>?> information;
  final Value<List<String>?> priorities;
  const KanjiElementsCompanion({
    this.entryId = const Value.absent(),
    this.position = const Value.absent(),
    this.element = const Value.absent(),
    this.normalized = const Value.absent(),
    this.information = const Value.absent(),
    this.priorities = const Value.absent(),
  });
  KanjiElementsCompanion.insert({
    required int entryId,
    required int position,
    required String element,
    required String normalized,
    this.information = const Value.absent(),
    this.priorities = const Value.absent(),
  }) : entryId = Value(entryId),
       position = Value(position),
       element = Value(element),
       normalized = Value(normalized);
  static Insertable<KanjiRow> custom({
    Expression<int>? entryId,
    Expression<int>? position,
    Expression<String>? element,
    Expression<String>? normalized,
    Expression<String>? information,
    Expression<String>? priorities,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (position != null) 'position': position,
      if (element != null) 'element': element,
      if (normalized != null) 'normalized': normalized,
      if (information != null) 'information': information,
      if (priorities != null) 'priorities': priorities,
    });
  }

  KanjiElementsCompanion copyWith({
    Value<int>? entryId,
    Value<int>? position,
    Value<String>? element,
    Value<String>? normalized,
    Value<List<String>?>? information,
    Value<List<String>?>? priorities,
  }) {
    return KanjiElementsCompanion(
      entryId: entryId ?? this.entryId,
      position: position ?? this.position,
      element: element ?? this.element,
      normalized: normalized ?? this.normalized,
      information: information ?? this.information,
      priorities: priorities ?? this.priorities,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (normalized.present) {
      map['normalized'] = Variable<String>(normalized.value);
    }
    if (information.present) {
      map['information'] = Variable<String>(
        $KanjiElementsTable.$converterinformationn.toSql(information.value),
      );
    }
    if (priorities.present) {
      map['priorities'] = Variable<String>(
        $KanjiElementsTable.$converterprioritiesn.toSql(priorities.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KanjiElementsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('element: $element, ')
          ..write('normalized: $normalized, ')
          ..write('information: $information, ')
          ..write('priorities: $priorities')
          ..write(')'))
        .toString();
  }
}

class $ReadingElementsTable extends ReadingElements
    with TableInfo<$ReadingElementsTable, ReadingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingElementsTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> element = GeneratedColumn<String>(
    'element',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> normalized = GeneratedColumn<String>(
    'normalized',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> romaji = GeneratedColumn<String>(
    'romaji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<bool> noKanji = GeneratedColumn<bool>(
    'no_kanji',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("no_kanji" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  restrictions = GeneratedColumn<String>(
    'restrictions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($ReadingElementsTable.$converterrestrictionsn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  information = GeneratedColumn<String>(
    'information',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($ReadingElementsTable.$converterinformationn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  priorities = GeneratedColumn<String>(
    'priorities',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($ReadingElementsTable.$converterprioritiesn);
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    position,
    element,
    normalized,
    romaji,
    noKanji,
    restrictions,
    information,
    priorities,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_elements';
  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, position};
  @override
  ReadingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      element: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}element'],
      )!,
      normalized: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized'],
      )!,
      romaji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}romaji'],
      )!,
      noKanji: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}no_kanji'],
      )!,
      restrictions: $ReadingElementsTable.$converterrestrictionsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}restrictions'],
        ),
      ),
      information: $ReadingElementsTable.$converterinformationn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}information'],
        ),
      ),
      priorities: $ReadingElementsTable.$converterprioritiesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}priorities'],
        ),
      ),
    );
  }

  @override
  $ReadingElementsTable createAlias(String alias) {
    return $ReadingElementsTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterrestrictions =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterrestrictionsn =
      NullAwareTypeConverter.wrap($converterrestrictions);
  static TypeConverter<List<String>, String> $converterinformation =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterinformationn =
      NullAwareTypeConverter.wrap($converterinformation);
  static TypeConverter<List<String>, String> $converterpriorities =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterprioritiesn =
      NullAwareTypeConverter.wrap($converterpriorities);
  @override
  bool get withoutRowId => true;
}

class ReadingRow extends DataClass implements Insertable<ReadingRow> {
  /// The entry this element belongs to.
  final int entryId;

  /// Zero-based position inside the entry.
  final int position;

  /// The reading (`<reb>`).
  final String element;

  /// [element] folded with `foldText`.
  final String normalized;

  /// The romanisation of [element], see `toRomaji`.
  final String romaji;

  /// Whether `<re_nokanji>` is present.
  final bool noKanji;

  /// The `<re_restr>` values.
  final List<String>? restrictions;

  /// The `<re_inf>` codes.
  final List<String>? information;

  /// The `<re_pri>` codes.
  final List<String>? priorities;
  const ReadingRow({
    required this.entryId,
    required this.position,
    required this.element,
    required this.normalized,
    required this.romaji,
    required this.noKanji,
    this.restrictions,
    this.information,
    this.priorities,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['position'] = Variable<int>(position);
    map['element'] = Variable<String>(element);
    map['normalized'] = Variable<String>(normalized);
    map['romaji'] = Variable<String>(romaji);
    map['no_kanji'] = Variable<bool>(noKanji);
    if (!nullToAbsent || restrictions != null) {
      map['restrictions'] = Variable<String>(
        $ReadingElementsTable.$converterrestrictionsn.toSql(restrictions),
      );
    }
    if (!nullToAbsent || information != null) {
      map['information'] = Variable<String>(
        $ReadingElementsTable.$converterinformationn.toSql(information),
      );
    }
    if (!nullToAbsent || priorities != null) {
      map['priorities'] = Variable<String>(
        $ReadingElementsTable.$converterprioritiesn.toSql(priorities),
      );
    }
    return map;
  }

  ReadingElementsCompanion toCompanion(bool nullToAbsent) {
    return ReadingElementsCompanion(
      entryId: Value(entryId),
      position: Value(position),
      element: Value(element),
      normalized: Value(normalized),
      romaji: Value(romaji),
      noKanji: Value(noKanji),
      restrictions: restrictions == null && nullToAbsent
          ? const Value.absent()
          : Value(restrictions),
      information: information == null && nullToAbsent
          ? const Value.absent()
          : Value(information),
      priorities: priorities == null && nullToAbsent
          ? const Value.absent()
          : Value(priorities),
    );
  }

  factory ReadingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingRow(
      entryId: serializer.fromJson<int>(json['entryId']),
      position: serializer.fromJson<int>(json['position']),
      element: serializer.fromJson<String>(json['element']),
      normalized: serializer.fromJson<String>(json['normalized']),
      romaji: serializer.fromJson<String>(json['romaji']),
      noKanji: serializer.fromJson<bool>(json['noKanji']),
      restrictions: serializer.fromJson<List<String>?>(json['restrictions']),
      information: serializer.fromJson<List<String>?>(json['information']),
      priorities: serializer.fromJson<List<String>?>(json['priorities']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'position': serializer.toJson<int>(position),
      'element': serializer.toJson<String>(element),
      'normalized': serializer.toJson<String>(normalized),
      'romaji': serializer.toJson<String>(romaji),
      'noKanji': serializer.toJson<bool>(noKanji),
      'restrictions': serializer.toJson<List<String>?>(restrictions),
      'information': serializer.toJson<List<String>?>(information),
      'priorities': serializer.toJson<List<String>?>(priorities),
    };
  }

  ReadingRow copyWith({
    int? entryId,
    int? position,
    String? element,
    String? normalized,
    String? romaji,
    bool? noKanji,
    Value<List<String>?> restrictions = const Value.absent(),
    Value<List<String>?> information = const Value.absent(),
    Value<List<String>?> priorities = const Value.absent(),
  }) => ReadingRow(
    entryId: entryId ?? this.entryId,
    position: position ?? this.position,
    element: element ?? this.element,
    normalized: normalized ?? this.normalized,
    romaji: romaji ?? this.romaji,
    noKanji: noKanji ?? this.noKanji,
    restrictions: restrictions.present ? restrictions.value : this.restrictions,
    information: information.present ? information.value : this.information,
    priorities: priorities.present ? priorities.value : this.priorities,
  );
  ReadingRow copyWithCompanion(ReadingElementsCompanion data) {
    return ReadingRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      position: data.position.present ? data.position.value : this.position,
      element: data.element.present ? data.element.value : this.element,
      normalized: data.normalized.present
          ? data.normalized.value
          : this.normalized,
      romaji: data.romaji.present ? data.romaji.value : this.romaji,
      noKanji: data.noKanji.present ? data.noKanji.value : this.noKanji,
      restrictions: data.restrictions.present
          ? data.restrictions.value
          : this.restrictions,
      information: data.information.present
          ? data.information.value
          : this.information,
      priorities: data.priorities.present
          ? data.priorities.value
          : this.priorities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingRow(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('element: $element, ')
          ..write('normalized: $normalized, ')
          ..write('romaji: $romaji, ')
          ..write('noKanji: $noKanji, ')
          ..write('restrictions: $restrictions, ')
          ..write('information: $information, ')
          ..write('priorities: $priorities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    position,
    element,
    normalized,
    romaji,
    noKanji,
    restrictions,
    information,
    priorities,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingRow &&
          other.entryId == this.entryId &&
          other.position == this.position &&
          other.element == this.element &&
          other.normalized == this.normalized &&
          other.romaji == this.romaji &&
          other.noKanji == this.noKanji &&
          other.restrictions == this.restrictions &&
          other.information == this.information &&
          other.priorities == this.priorities);
}

class ReadingElementsCompanion extends UpdateCompanion<ReadingRow> {
  final Value<int> entryId;
  final Value<int> position;
  final Value<String> element;
  final Value<String> normalized;
  final Value<String> romaji;
  final Value<bool> noKanji;
  final Value<List<String>?> restrictions;
  final Value<List<String>?> information;
  final Value<List<String>?> priorities;
  const ReadingElementsCompanion({
    this.entryId = const Value.absent(),
    this.position = const Value.absent(),
    this.element = const Value.absent(),
    this.normalized = const Value.absent(),
    this.romaji = const Value.absent(),
    this.noKanji = const Value.absent(),
    this.restrictions = const Value.absent(),
    this.information = const Value.absent(),
    this.priorities = const Value.absent(),
  });
  ReadingElementsCompanion.insert({
    required int entryId,
    required int position,
    required String element,
    required String normalized,
    required String romaji,
    this.noKanji = const Value.absent(),
    this.restrictions = const Value.absent(),
    this.information = const Value.absent(),
    this.priorities = const Value.absent(),
  }) : entryId = Value(entryId),
       position = Value(position),
       element = Value(element),
       normalized = Value(normalized),
       romaji = Value(romaji);
  static Insertable<ReadingRow> custom({
    Expression<int>? entryId,
    Expression<int>? position,
    Expression<String>? element,
    Expression<String>? normalized,
    Expression<String>? romaji,
    Expression<bool>? noKanji,
    Expression<String>? restrictions,
    Expression<String>? information,
    Expression<String>? priorities,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (position != null) 'position': position,
      if (element != null) 'element': element,
      if (normalized != null) 'normalized': normalized,
      if (romaji != null) 'romaji': romaji,
      if (noKanji != null) 'no_kanji': noKanji,
      if (restrictions != null) 'restrictions': restrictions,
      if (information != null) 'information': information,
      if (priorities != null) 'priorities': priorities,
    });
  }

  ReadingElementsCompanion copyWith({
    Value<int>? entryId,
    Value<int>? position,
    Value<String>? element,
    Value<String>? normalized,
    Value<String>? romaji,
    Value<bool>? noKanji,
    Value<List<String>?>? restrictions,
    Value<List<String>?>? information,
    Value<List<String>?>? priorities,
  }) {
    return ReadingElementsCompanion(
      entryId: entryId ?? this.entryId,
      position: position ?? this.position,
      element: element ?? this.element,
      normalized: normalized ?? this.normalized,
      romaji: romaji ?? this.romaji,
      noKanji: noKanji ?? this.noKanji,
      restrictions: restrictions ?? this.restrictions,
      information: information ?? this.information,
      priorities: priorities ?? this.priorities,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (element.present) {
      map['element'] = Variable<String>(element.value);
    }
    if (normalized.present) {
      map['normalized'] = Variable<String>(normalized.value);
    }
    if (romaji.present) {
      map['romaji'] = Variable<String>(romaji.value);
    }
    if (noKanji.present) {
      map['no_kanji'] = Variable<bool>(noKanji.value);
    }
    if (restrictions.present) {
      map['restrictions'] = Variable<String>(
        $ReadingElementsTable.$converterrestrictionsn.toSql(restrictions.value),
      );
    }
    if (information.present) {
      map['information'] = Variable<String>(
        $ReadingElementsTable.$converterinformationn.toSql(information.value),
      );
    }
    if (priorities.present) {
      map['priorities'] = Variable<String>(
        $ReadingElementsTable.$converterprioritiesn.toSql(priorities.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingElementsCompanion(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('element: $element, ')
          ..write('normalized: $normalized, ')
          ..write('romaji: $romaji, ')
          ..write('noKanji: $noKanji, ')
          ..write('restrictions: $restrictions, ')
          ..write('information: $information, ')
          ..write('priorities: $priorities')
          ..write(')'))
        .toString();
  }
}

class $SensesTable extends Senses with TableInfo<$SensesTable, SenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  kanjiRestrictions = GeneratedColumn<String>(
    'kanji_restrictions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$converterkanjiRestrictionsn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  readingRestrictions = GeneratedColumn<String>(
    'reading_restrictions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$converterreadingRestrictionsn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  crossReferences = GeneratedColumn<String>(
    'cross_references',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$convertercrossReferencesn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> antonyms =
      GeneratedColumn<String>(
        'antonyms',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($SensesTable.$converterantonymsn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  partsOfSpeech = GeneratedColumn<String>(
    'parts_of_speech',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$converterpartsOfSpeechn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> fields =
      GeneratedColumn<String>(
        'fields',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($SensesTable.$converterfieldsn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  miscellaneous = GeneratedColumn<String>(
    'miscellaneous',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$convertermiscellaneousn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String>
  information = GeneratedColumn<String>(
    'information',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<List<String>?>($SensesTable.$converterinformationn);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>?, String> dialects =
      GeneratedColumn<String>(
        'dialects',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<String>?>($SensesTable.$converterdialectsn);
  @override
  late final GeneratedColumnWithTypeConverter<
    List<StoredLanguageSource>?,
    String
  >
  languageSources =
      GeneratedColumn<String>(
        'language_sources',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<List<StoredLanguageSource>?>(
        $SensesTable.$converterlanguageSourcesn,
      );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    position,
    kanjiRestrictions,
    readingRestrictions,
    crossReferences,
    antonyms,
    partsOfSpeech,
    fields,
    miscellaneous,
    information,
    dialects,
    languageSources,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'senses';
  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, position};
  @override
  SenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SenseRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      kanjiRestrictions: $SensesTable.$converterkanjiRestrictionsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kanji_restrictions'],
        ),
      ),
      readingRestrictions: $SensesTable.$converterreadingRestrictionsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reading_restrictions'],
        ),
      ),
      crossReferences: $SensesTable.$convertercrossReferencesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}cross_references'],
        ),
      ),
      antonyms: $SensesTable.$converterantonymsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}antonyms'],
        ),
      ),
      partsOfSpeech: $SensesTable.$converterpartsOfSpeechn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}parts_of_speech'],
        ),
      ),
      fields: $SensesTable.$converterfieldsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}fields'],
        ),
      ),
      miscellaneous: $SensesTable.$convertermiscellaneousn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}miscellaneous'],
        ),
      ),
      information: $SensesTable.$converterinformationn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}information'],
        ),
      ),
      dialects: $SensesTable.$converterdialectsn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dialects'],
        ),
      ),
      languageSources: $SensesTable.$converterlanguageSourcesn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}language_sources'],
        ),
      ),
    );
  }

  @override
  $SensesTable createAlias(String alias) {
    return $SensesTable(attachedDatabase, alias);
  }

  static TypeConverter<List<String>, String> $converterkanjiRestrictions =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterkanjiRestrictionsn =
      NullAwareTypeConverter.wrap($converterkanjiRestrictions);
  static TypeConverter<List<String>, String> $converterreadingRestrictions =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterreadingRestrictionsn =
      NullAwareTypeConverter.wrap($converterreadingRestrictions);
  static TypeConverter<List<String>, String> $convertercrossReferences =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $convertercrossReferencesn =
      NullAwareTypeConverter.wrap($convertercrossReferences);
  static TypeConverter<List<String>, String> $converterantonyms =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterantonymsn =
      NullAwareTypeConverter.wrap($converterantonyms);
  static TypeConverter<List<String>, String> $converterpartsOfSpeech =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterpartsOfSpeechn =
      NullAwareTypeConverter.wrap($converterpartsOfSpeech);
  static TypeConverter<List<String>, String> $converterfields =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterfieldsn =
      NullAwareTypeConverter.wrap($converterfields);
  static TypeConverter<List<String>, String> $convertermiscellaneous =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $convertermiscellaneousn =
      NullAwareTypeConverter.wrap($convertermiscellaneous);
  static TypeConverter<List<String>, String> $converterinformation =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterinformationn =
      NullAwareTypeConverter.wrap($converterinformation);
  static TypeConverter<List<String>, String> $converterdialects =
      const StringListConverter();
  static TypeConverter<List<String>?, String?> $converterdialectsn =
      NullAwareTypeConverter.wrap($converterdialects);
  static TypeConverter<List<StoredLanguageSource>, String>
  $converterlanguageSources = const LanguageSourceListConverter();
  static TypeConverter<List<StoredLanguageSource>?, String?>
  $converterlanguageSourcesn = NullAwareTypeConverter.wrap(
    $converterlanguageSources,
  );
  @override
  bool get withoutRowId => true;
}

class SenseRow extends DataClass implements Insertable<SenseRow> {
  /// The entry this sense belongs to.
  final int entryId;

  /// Zero-based position inside the entry.
  final int position;

  /// The `<stagk>` values.
  final List<String>? kanjiRestrictions;

  /// The `<stagr>` values.
  final List<String>? readingRestrictions;

  /// The `<xref>` values.
  final List<String>? crossReferences;

  /// The `<ant>` values.
  final List<String>? antonyms;

  /// The `<pos>` codes.
  final List<String>? partsOfSpeech;

  /// The `<field>` codes.
  final List<String>? fields;

  /// The `<misc>` codes.
  final List<String>? miscellaneous;

  /// The `<s_inf>` values.
  final List<String>? information;

  /// The `<dial>` codes.
  final List<String>? dialects;

  /// The `<lsource>` elements.
  final List<StoredLanguageSource>? languageSources;
  const SenseRow({
    required this.entryId,
    required this.position,
    this.kanjiRestrictions,
    this.readingRestrictions,
    this.crossReferences,
    this.antonyms,
    this.partsOfSpeech,
    this.fields,
    this.miscellaneous,
    this.information,
    this.dialects,
    this.languageSources,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['position'] = Variable<int>(position);
    if (!nullToAbsent || kanjiRestrictions != null) {
      map['kanji_restrictions'] = Variable<String>(
        $SensesTable.$converterkanjiRestrictionsn.toSql(kanjiRestrictions),
      );
    }
    if (!nullToAbsent || readingRestrictions != null) {
      map['reading_restrictions'] = Variable<String>(
        $SensesTable.$converterreadingRestrictionsn.toSql(readingRestrictions),
      );
    }
    if (!nullToAbsent || crossReferences != null) {
      map['cross_references'] = Variable<String>(
        $SensesTable.$convertercrossReferencesn.toSql(crossReferences),
      );
    }
    if (!nullToAbsent || antonyms != null) {
      map['antonyms'] = Variable<String>(
        $SensesTable.$converterantonymsn.toSql(antonyms),
      );
    }
    if (!nullToAbsent || partsOfSpeech != null) {
      map['parts_of_speech'] = Variable<String>(
        $SensesTable.$converterpartsOfSpeechn.toSql(partsOfSpeech),
      );
    }
    if (!nullToAbsent || fields != null) {
      map['fields'] = Variable<String>(
        $SensesTable.$converterfieldsn.toSql(fields),
      );
    }
    if (!nullToAbsent || miscellaneous != null) {
      map['miscellaneous'] = Variable<String>(
        $SensesTable.$convertermiscellaneousn.toSql(miscellaneous),
      );
    }
    if (!nullToAbsent || information != null) {
      map['information'] = Variable<String>(
        $SensesTable.$converterinformationn.toSql(information),
      );
    }
    if (!nullToAbsent || dialects != null) {
      map['dialects'] = Variable<String>(
        $SensesTable.$converterdialectsn.toSql(dialects),
      );
    }
    if (!nullToAbsent || languageSources != null) {
      map['language_sources'] = Variable<String>(
        $SensesTable.$converterlanguageSourcesn.toSql(languageSources),
      );
    }
    return map;
  }

  SensesCompanion toCompanion(bool nullToAbsent) {
    return SensesCompanion(
      entryId: Value(entryId),
      position: Value(position),
      kanjiRestrictions: kanjiRestrictions == null && nullToAbsent
          ? const Value.absent()
          : Value(kanjiRestrictions),
      readingRestrictions: readingRestrictions == null && nullToAbsent
          ? const Value.absent()
          : Value(readingRestrictions),
      crossReferences: crossReferences == null && nullToAbsent
          ? const Value.absent()
          : Value(crossReferences),
      antonyms: antonyms == null && nullToAbsent
          ? const Value.absent()
          : Value(antonyms),
      partsOfSpeech: partsOfSpeech == null && nullToAbsent
          ? const Value.absent()
          : Value(partsOfSpeech),
      fields: fields == null && nullToAbsent
          ? const Value.absent()
          : Value(fields),
      miscellaneous: miscellaneous == null && nullToAbsent
          ? const Value.absent()
          : Value(miscellaneous),
      information: information == null && nullToAbsent
          ? const Value.absent()
          : Value(information),
      dialects: dialects == null && nullToAbsent
          ? const Value.absent()
          : Value(dialects),
      languageSources: languageSources == null && nullToAbsent
          ? const Value.absent()
          : Value(languageSources),
    );
  }

  factory SenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SenseRow(
      entryId: serializer.fromJson<int>(json['entryId']),
      position: serializer.fromJson<int>(json['position']),
      kanjiRestrictions: serializer.fromJson<List<String>?>(
        json['kanjiRestrictions'],
      ),
      readingRestrictions: serializer.fromJson<List<String>?>(
        json['readingRestrictions'],
      ),
      crossReferences: serializer.fromJson<List<String>?>(
        json['crossReferences'],
      ),
      antonyms: serializer.fromJson<List<String>?>(json['antonyms']),
      partsOfSpeech: serializer.fromJson<List<String>?>(json['partsOfSpeech']),
      fields: serializer.fromJson<List<String>?>(json['fields']),
      miscellaneous: serializer.fromJson<List<String>?>(json['miscellaneous']),
      information: serializer.fromJson<List<String>?>(json['information']),
      dialects: serializer.fromJson<List<String>?>(json['dialects']),
      languageSources: serializer.fromJson<List<StoredLanguageSource>?>(
        json['languageSources'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'position': serializer.toJson<int>(position),
      'kanjiRestrictions': serializer.toJson<List<String>?>(kanjiRestrictions),
      'readingRestrictions': serializer.toJson<List<String>?>(
        readingRestrictions,
      ),
      'crossReferences': serializer.toJson<List<String>?>(crossReferences),
      'antonyms': serializer.toJson<List<String>?>(antonyms),
      'partsOfSpeech': serializer.toJson<List<String>?>(partsOfSpeech),
      'fields': serializer.toJson<List<String>?>(fields),
      'miscellaneous': serializer.toJson<List<String>?>(miscellaneous),
      'information': serializer.toJson<List<String>?>(information),
      'dialects': serializer.toJson<List<String>?>(dialects),
      'languageSources': serializer.toJson<List<StoredLanguageSource>?>(
        languageSources,
      ),
    };
  }

  SenseRow copyWith({
    int? entryId,
    int? position,
    Value<List<String>?> kanjiRestrictions = const Value.absent(),
    Value<List<String>?> readingRestrictions = const Value.absent(),
    Value<List<String>?> crossReferences = const Value.absent(),
    Value<List<String>?> antonyms = const Value.absent(),
    Value<List<String>?> partsOfSpeech = const Value.absent(),
    Value<List<String>?> fields = const Value.absent(),
    Value<List<String>?> miscellaneous = const Value.absent(),
    Value<List<String>?> information = const Value.absent(),
    Value<List<String>?> dialects = const Value.absent(),
    Value<List<StoredLanguageSource>?> languageSources = const Value.absent(),
  }) => SenseRow(
    entryId: entryId ?? this.entryId,
    position: position ?? this.position,
    kanjiRestrictions: kanjiRestrictions.present
        ? kanjiRestrictions.value
        : this.kanjiRestrictions,
    readingRestrictions: readingRestrictions.present
        ? readingRestrictions.value
        : this.readingRestrictions,
    crossReferences: crossReferences.present
        ? crossReferences.value
        : this.crossReferences,
    antonyms: antonyms.present ? antonyms.value : this.antonyms,
    partsOfSpeech: partsOfSpeech.present
        ? partsOfSpeech.value
        : this.partsOfSpeech,
    fields: fields.present ? fields.value : this.fields,
    miscellaneous: miscellaneous.present
        ? miscellaneous.value
        : this.miscellaneous,
    information: information.present ? information.value : this.information,
    dialects: dialects.present ? dialects.value : this.dialects,
    languageSources: languageSources.present
        ? languageSources.value
        : this.languageSources,
  );
  SenseRow copyWithCompanion(SensesCompanion data) {
    return SenseRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      position: data.position.present ? data.position.value : this.position,
      kanjiRestrictions: data.kanjiRestrictions.present
          ? data.kanjiRestrictions.value
          : this.kanjiRestrictions,
      readingRestrictions: data.readingRestrictions.present
          ? data.readingRestrictions.value
          : this.readingRestrictions,
      crossReferences: data.crossReferences.present
          ? data.crossReferences.value
          : this.crossReferences,
      antonyms: data.antonyms.present ? data.antonyms.value : this.antonyms,
      partsOfSpeech: data.partsOfSpeech.present
          ? data.partsOfSpeech.value
          : this.partsOfSpeech,
      fields: data.fields.present ? data.fields.value : this.fields,
      miscellaneous: data.miscellaneous.present
          ? data.miscellaneous.value
          : this.miscellaneous,
      information: data.information.present
          ? data.information.value
          : this.information,
      dialects: data.dialects.present ? data.dialects.value : this.dialects,
      languageSources: data.languageSources.present
          ? data.languageSources.value
          : this.languageSources,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SenseRow(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('kanjiRestrictions: $kanjiRestrictions, ')
          ..write('readingRestrictions: $readingRestrictions, ')
          ..write('crossReferences: $crossReferences, ')
          ..write('antonyms: $antonyms, ')
          ..write('partsOfSpeech: $partsOfSpeech, ')
          ..write('fields: $fields, ')
          ..write('miscellaneous: $miscellaneous, ')
          ..write('information: $information, ')
          ..write('dialects: $dialects, ')
          ..write('languageSources: $languageSources')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    entryId,
    position,
    kanjiRestrictions,
    readingRestrictions,
    crossReferences,
    antonyms,
    partsOfSpeech,
    fields,
    miscellaneous,
    information,
    dialects,
    languageSources,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SenseRow &&
          other.entryId == this.entryId &&
          other.position == this.position &&
          other.kanjiRestrictions == this.kanjiRestrictions &&
          other.readingRestrictions == this.readingRestrictions &&
          other.crossReferences == this.crossReferences &&
          other.antonyms == this.antonyms &&
          other.partsOfSpeech == this.partsOfSpeech &&
          other.fields == this.fields &&
          other.miscellaneous == this.miscellaneous &&
          other.information == this.information &&
          other.dialects == this.dialects &&
          other.languageSources == this.languageSources);
}

class SensesCompanion extends UpdateCompanion<SenseRow> {
  final Value<int> entryId;
  final Value<int> position;
  final Value<List<String>?> kanjiRestrictions;
  final Value<List<String>?> readingRestrictions;
  final Value<List<String>?> crossReferences;
  final Value<List<String>?> antonyms;
  final Value<List<String>?> partsOfSpeech;
  final Value<List<String>?> fields;
  final Value<List<String>?> miscellaneous;
  final Value<List<String>?> information;
  final Value<List<String>?> dialects;
  final Value<List<StoredLanguageSource>?> languageSources;
  const SensesCompanion({
    this.entryId = const Value.absent(),
    this.position = const Value.absent(),
    this.kanjiRestrictions = const Value.absent(),
    this.readingRestrictions = const Value.absent(),
    this.crossReferences = const Value.absent(),
    this.antonyms = const Value.absent(),
    this.partsOfSpeech = const Value.absent(),
    this.fields = const Value.absent(),
    this.miscellaneous = const Value.absent(),
    this.information = const Value.absent(),
    this.dialects = const Value.absent(),
    this.languageSources = const Value.absent(),
  });
  SensesCompanion.insert({
    required int entryId,
    required int position,
    this.kanjiRestrictions = const Value.absent(),
    this.readingRestrictions = const Value.absent(),
    this.crossReferences = const Value.absent(),
    this.antonyms = const Value.absent(),
    this.partsOfSpeech = const Value.absent(),
    this.fields = const Value.absent(),
    this.miscellaneous = const Value.absent(),
    this.information = const Value.absent(),
    this.dialects = const Value.absent(),
    this.languageSources = const Value.absent(),
  }) : entryId = Value(entryId),
       position = Value(position);
  static Insertable<SenseRow> custom({
    Expression<int>? entryId,
    Expression<int>? position,
    Expression<String>? kanjiRestrictions,
    Expression<String>? readingRestrictions,
    Expression<String>? crossReferences,
    Expression<String>? antonyms,
    Expression<String>? partsOfSpeech,
    Expression<String>? fields,
    Expression<String>? miscellaneous,
    Expression<String>? information,
    Expression<String>? dialects,
    Expression<String>? languageSources,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (position != null) 'position': position,
      if (kanjiRestrictions != null) 'kanji_restrictions': kanjiRestrictions,
      if (readingRestrictions != null)
        'reading_restrictions': readingRestrictions,
      if (crossReferences != null) 'cross_references': crossReferences,
      if (antonyms != null) 'antonyms': antonyms,
      if (partsOfSpeech != null) 'parts_of_speech': partsOfSpeech,
      if (fields != null) 'fields': fields,
      if (miscellaneous != null) 'miscellaneous': miscellaneous,
      if (information != null) 'information': information,
      if (dialects != null) 'dialects': dialects,
      if (languageSources != null) 'language_sources': languageSources,
    });
  }

  SensesCompanion copyWith({
    Value<int>? entryId,
    Value<int>? position,
    Value<List<String>?>? kanjiRestrictions,
    Value<List<String>?>? readingRestrictions,
    Value<List<String>?>? crossReferences,
    Value<List<String>?>? antonyms,
    Value<List<String>?>? partsOfSpeech,
    Value<List<String>?>? fields,
    Value<List<String>?>? miscellaneous,
    Value<List<String>?>? information,
    Value<List<String>?>? dialects,
    Value<List<StoredLanguageSource>?>? languageSources,
  }) {
    return SensesCompanion(
      entryId: entryId ?? this.entryId,
      position: position ?? this.position,
      kanjiRestrictions: kanjiRestrictions ?? this.kanjiRestrictions,
      readingRestrictions: readingRestrictions ?? this.readingRestrictions,
      crossReferences: crossReferences ?? this.crossReferences,
      antonyms: antonyms ?? this.antonyms,
      partsOfSpeech: partsOfSpeech ?? this.partsOfSpeech,
      fields: fields ?? this.fields,
      miscellaneous: miscellaneous ?? this.miscellaneous,
      information: information ?? this.information,
      dialects: dialects ?? this.dialects,
      languageSources: languageSources ?? this.languageSources,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kanjiRestrictions.present) {
      map['kanji_restrictions'] = Variable<String>(
        $SensesTable.$converterkanjiRestrictionsn.toSql(
          kanjiRestrictions.value,
        ),
      );
    }
    if (readingRestrictions.present) {
      map['reading_restrictions'] = Variable<String>(
        $SensesTable.$converterreadingRestrictionsn.toSql(
          readingRestrictions.value,
        ),
      );
    }
    if (crossReferences.present) {
      map['cross_references'] = Variable<String>(
        $SensesTable.$convertercrossReferencesn.toSql(crossReferences.value),
      );
    }
    if (antonyms.present) {
      map['antonyms'] = Variable<String>(
        $SensesTable.$converterantonymsn.toSql(antonyms.value),
      );
    }
    if (partsOfSpeech.present) {
      map['parts_of_speech'] = Variable<String>(
        $SensesTable.$converterpartsOfSpeechn.toSql(partsOfSpeech.value),
      );
    }
    if (fields.present) {
      map['fields'] = Variable<String>(
        $SensesTable.$converterfieldsn.toSql(fields.value),
      );
    }
    if (miscellaneous.present) {
      map['miscellaneous'] = Variable<String>(
        $SensesTable.$convertermiscellaneousn.toSql(miscellaneous.value),
      );
    }
    if (information.present) {
      map['information'] = Variable<String>(
        $SensesTable.$converterinformationn.toSql(information.value),
      );
    }
    if (dialects.present) {
      map['dialects'] = Variable<String>(
        $SensesTable.$converterdialectsn.toSql(dialects.value),
      );
    }
    if (languageSources.present) {
      map['language_sources'] = Variable<String>(
        $SensesTable.$converterlanguageSourcesn.toSql(languageSources.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensesCompanion(')
          ..write('entryId: $entryId, ')
          ..write('position: $position, ')
          ..write('kanjiRestrictions: $kanjiRestrictions, ')
          ..write('readingRestrictions: $readingRestrictions, ')
          ..write('crossReferences: $crossReferences, ')
          ..write('antonyms: $antonyms, ')
          ..write('partsOfSpeech: $partsOfSpeech, ')
          ..write('fields: $fields, ')
          ..write('miscellaneous: $miscellaneous, ')
          ..write('information: $information, ')
          ..write('dialects: $dialects, ')
          ..write('languageSources: $languageSources')
          ..write(')'))
        .toString();
  }
}

class $GlossesTable extends Glosses with TableInfo<$GlossesTable, GlossRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlossesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<int> entryId = GeneratedColumn<int>(
    'entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> sensePosition = GeneratedColumn<int>(
    'sense_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entryId,
    sensePosition,
    position,
    language,
    type,
    content,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glosses';
  @override
  Set<GeneratedColumn> get $primaryKey => {entryId, sensePosition, position};
  @override
  GlossRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlossRow(
      entryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entry_id'],
      )!,
      sensePosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sense_position'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
    );
  }

  @override
  $GlossesTable createAlias(String alias) {
    return $GlossesTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class GlossRow extends DataClass implements Insertable<GlossRow> {
  /// The entry this glossary belongs to.
  final int entryId;

  /// Position of the sense inside the entry, see [Senses.position].
  final int sensePosition;

  /// Zero-based position inside the sense.
  final int position;

  /// ISO 639-2/B code of the language of [content].
  final String language;

  /// The `g_type` attribute.
  final String? type;

  /// The glossary text.
  final String content;
  const GlossRow({
    required this.entryId,
    required this.sensePosition,
    required this.position,
    required this.language,
    this.type,
    required this.content,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entry_id'] = Variable<int>(entryId);
    map['sense_position'] = Variable<int>(sensePosition);
    map['position'] = Variable<int>(position);
    map['language'] = Variable<String>(language);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    map['content'] = Variable<String>(content);
    return map;
  }

  GlossesCompanion toCompanion(bool nullToAbsent) {
    return GlossesCompanion(
      entryId: Value(entryId),
      sensePosition: Value(sensePosition),
      position: Value(position),
      language: Value(language),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      content: Value(content),
    );
  }

  factory GlossRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlossRow(
      entryId: serializer.fromJson<int>(json['entryId']),
      sensePosition: serializer.fromJson<int>(json['sensePosition']),
      position: serializer.fromJson<int>(json['position']),
      language: serializer.fromJson<String>(json['language']),
      type: serializer.fromJson<String?>(json['type']),
      content: serializer.fromJson<String>(json['content']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entryId': serializer.toJson<int>(entryId),
      'sensePosition': serializer.toJson<int>(sensePosition),
      'position': serializer.toJson<int>(position),
      'language': serializer.toJson<String>(language),
      'type': serializer.toJson<String?>(type),
      'content': serializer.toJson<String>(content),
    };
  }

  GlossRow copyWith({
    int? entryId,
    int? sensePosition,
    int? position,
    String? language,
    Value<String?> type = const Value.absent(),
    String? content,
  }) => GlossRow(
    entryId: entryId ?? this.entryId,
    sensePosition: sensePosition ?? this.sensePosition,
    position: position ?? this.position,
    language: language ?? this.language,
    type: type.present ? type.value : this.type,
    content: content ?? this.content,
  );
  GlossRow copyWithCompanion(GlossesCompanion data) {
    return GlossRow(
      entryId: data.entryId.present ? data.entryId.value : this.entryId,
      sensePosition: data.sensePosition.present
          ? data.sensePosition.value
          : this.sensePosition,
      position: data.position.present ? data.position.value : this.position,
      language: data.language.present ? data.language.value : this.language,
      type: data.type.present ? data.type.value : this.type,
      content: data.content.present ? data.content.value : this.content,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlossRow(')
          ..write('entryId: $entryId, ')
          ..write('sensePosition: $sensePosition, ')
          ..write('position: $position, ')
          ..write('language: $language, ')
          ..write('type: $type, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(entryId, sensePosition, position, language, type, content);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlossRow &&
          other.entryId == this.entryId &&
          other.sensePosition == this.sensePosition &&
          other.position == this.position &&
          other.language == this.language &&
          other.type == this.type &&
          other.content == this.content);
}

class GlossesCompanion extends UpdateCompanion<GlossRow> {
  final Value<int> entryId;
  final Value<int> sensePosition;
  final Value<int> position;
  final Value<String> language;
  final Value<String?> type;
  final Value<String> content;
  const GlossesCompanion({
    this.entryId = const Value.absent(),
    this.sensePosition = const Value.absent(),
    this.position = const Value.absent(),
    this.language = const Value.absent(),
    this.type = const Value.absent(),
    this.content = const Value.absent(),
  });
  GlossesCompanion.insert({
    required int entryId,
    required int sensePosition,
    required int position,
    required String language,
    this.type = const Value.absent(),
    required String content,
  }) : entryId = Value(entryId),
       sensePosition = Value(sensePosition),
       position = Value(position),
       language = Value(language),
       content = Value(content);
  static Insertable<GlossRow> custom({
    Expression<int>? entryId,
    Expression<int>? sensePosition,
    Expression<int>? position,
    Expression<String>? language,
    Expression<String>? type,
    Expression<String>? content,
  }) {
    return RawValuesInsertable({
      if (entryId != null) 'entry_id': entryId,
      if (sensePosition != null) 'sense_position': sensePosition,
      if (position != null) 'position': position,
      if (language != null) 'language': language,
      if (type != null) 'type': type,
      if (content != null) 'content': content,
    });
  }

  GlossesCompanion copyWith({
    Value<int>? entryId,
    Value<int>? sensePosition,
    Value<int>? position,
    Value<String>? language,
    Value<String?>? type,
    Value<String>? content,
  }) {
    return GlossesCompanion(
      entryId: entryId ?? this.entryId,
      sensePosition: sensePosition ?? this.sensePosition,
      position: position ?? this.position,
      language: language ?? this.language,
      type: type ?? this.type,
      content: content ?? this.content,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entryId.present) {
      map['entry_id'] = Variable<int>(entryId.value);
    }
    if (sensePosition.present) {
      map['sense_position'] = Variable<int>(sensePosition.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlossesCompanion(')
          ..write('entryId: $entryId, ')
          ..write('sensePosition: $sensePosition, ')
          ..write('position: $position, ')
          ..write('language: $language, ')
          ..write('type: $type, ')
          ..write('content: $content')
          ..write(')'))
        .toString();
  }
}

class $MetadataTable extends Metadata
    with TableInfo<$MetadataTable, MetadataRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetadataTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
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
  static const String $name = 'metadata';
  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  MetadataRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetadataRow(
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
  $MetadataTable createAlias(String alias) {
    return $MetadataTable(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
}

class MetadataRow extends DataClass implements Insertable<MetadataRow> {
  /// The name of the fact.
  final String key;

  /// Its value.
  final String value;
  const MetadataRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  MetadataCompanion toCompanion(bool nullToAbsent) {
    return MetadataCompanion(key: Value(key), value: Value(value));
  }

  factory MetadataRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetadataRow(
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

  MetadataRow copyWith({String? key, String? value}) =>
      MetadataRow(key: key ?? this.key, value: value ?? this.value);
  MetadataRow copyWithCompanion(MetadataCompanion data) {
    return MetadataRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetadataRow(')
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
      (other is MetadataRow &&
          other.key == this.key &&
          other.value == this.value);
}

class MetadataCompanion extends UpdateCompanion<MetadataRow> {
  final Value<String> key;
  final Value<String> value;
  const MetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
  });
  MetadataCompanion.insert({required String key, required String value})
    : key = Value(key),
      value = Value(value);
  static Insertable<MetadataRow> custom({
    Expression<String>? key,
    Expression<String>? value,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
    });
  }

  MetadataCompanion copyWith({Value<String>? key, Value<String>? value}) {
    return MetadataCompanion(key: key ?? this.key, value: value ?? this.value);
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
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }
}

abstract class _$JMDictDatabase extends GeneratedDatabase {
  _$JMDictDatabase(QueryExecutor e) : super(e);
  late final $EntriesTable entries = $EntriesTable(this);
  late final $KanjiElementsTable kanjiElements = $KanjiElementsTable(this);
  late final $ReadingElementsTable readingElements = $ReadingElementsTable(
    this,
  );
  late final $SensesTable senses = $SensesTable(this);
  late final $GlossesTable glosses = $GlossesTable(this);
  late final $MetadataTable metadata = $MetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    entries,
    kanjiElements,
    readingElements,
    senses,
    glosses,
    metadata,
  ];
}
