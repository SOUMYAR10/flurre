// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $MediaCacheTableTable extends MediaCacheTable
    with TableInfo<$MediaCacheTableTable, MediaCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaCacheTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _alternateTitlesMeta = const VerificationMeta(
    'alternateTitles',
  );
  @override
  late final GeneratedColumn<String> alternateTitles = GeneratedColumn<String>(
    'alternate_titles',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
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
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _releaseYearMeta = const VerificationMeta(
    'releaseYear',
  );
  @override
  late final GeneratedColumn<int> releaseYear = GeneratedColumn<int>(
    'release_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingValueMeta = const VerificationMeta(
    'ratingValue',
  );
  @override
  late final GeneratedColumn<double> ratingValue = GeneratedColumn<double>(
    'rating_value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingScaleMeta = const VerificationMeta(
    'ratingScale',
  );
  @override
  late final GeneratedColumn<double> ratingScale = GeneratedColumn<double>(
    'rating_scale',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ratingNormalizedValueMeta =
      const VerificationMeta('ratingNormalizedValue');
  @override
  late final GeneratedColumn<double> ratingNormalizedValue =
      GeneratedColumn<double>(
        'rating_normalized_value',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ratingSourceMeta = const VerificationMeta(
    'ratingSource',
  );
  @override
  late final GeneratedColumn<String> ratingSource = GeneratedColumn<String>(
    'rating_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalEpisodeCountMeta = const VerificationMeta(
    'totalEpisodeCount',
  );
  @override
  late final GeneratedColumn<int> totalEpisodeCount = GeneratedColumn<int>(
    'total_episode_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  List<GeneratedColumn> get $columns => [
    id,
    title,
    alternateTitles,
    description,
    genres,
    releaseYear,
    status,
    ratingValue,
    ratingScale,
    ratingNormalizedValue,
    ratingSource,
    totalEpisodeCount,
    cachedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('alternate_titles')) {
      context.handle(
        _alternateTitlesMeta,
        alternateTitles.isAcceptableOrUnknown(
          data['alternate_titles']!,
          _alternateTitlesMeta,
        ),
      );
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
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    }
    if (data.containsKey('release_year')) {
      context.handle(
        _releaseYearMeta,
        releaseYear.isAcceptableOrUnknown(
          data['release_year']!,
          _releaseYearMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('rating_value')) {
      context.handle(
        _ratingValueMeta,
        ratingValue.isAcceptableOrUnknown(
          data['rating_value']!,
          _ratingValueMeta,
        ),
      );
    }
    if (data.containsKey('rating_scale')) {
      context.handle(
        _ratingScaleMeta,
        ratingScale.isAcceptableOrUnknown(
          data['rating_scale']!,
          _ratingScaleMeta,
        ),
      );
    }
    if (data.containsKey('rating_normalized_value')) {
      context.handle(
        _ratingNormalizedValueMeta,
        ratingNormalizedValue.isAcceptableOrUnknown(
          data['rating_normalized_value']!,
          _ratingNormalizedValueMeta,
        ),
      );
    }
    if (data.containsKey('rating_source')) {
      context.handle(
        _ratingSourceMeta,
        ratingSource.isAcceptableOrUnknown(
          data['rating_source']!,
          _ratingSourceMeta,
        ),
      );
    }
    if (data.containsKey('total_episode_count')) {
      context.handle(
        _totalEpisodeCountMeta,
        totalEpisodeCount.isAcceptableOrUnknown(
          data['total_episode_count']!,
          _totalEpisodeCountMeta,
        ),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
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
  MediaCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaCacheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      alternateTitles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternate_titles'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      )!,
      releaseYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}release_year'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      ratingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating_value'],
      ),
      ratingScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating_scale'],
      ),
      ratingNormalizedValue: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating_normalized_value'],
      ),
      ratingSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rating_source'],
      ),
      totalEpisodeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_episode_count'],
      ),
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MediaCacheTableTable createAlias(String alias) {
    return $MediaCacheTableTable(attachedDatabase, alias);
  }
}

class MediaCacheData extends DataClass implements Insertable<MediaCacheData> {
  /// Stable Flurre-internal identifier. Never changes after assignment.
  final String id;
  final String title;

  /// JSON-encoded list of alternate title strings.
  final String alternateTitles;
  final String? description;

  /// JSON-encoded list of genre strings.
  final String genres;
  final int? releaseYear;

  /// Serialized [MediaStatus] enum name (e.g. 'ongoing', 'completed').
  final String? status;
  final double? ratingValue;
  final double? ratingScale;

  /// Explicitly stored normalized 0–10 value, when the provider supplies it.
  final double? ratingNormalizedValue;
  final String? ratingSource;
  final int? totalEpisodeCount;
  final DateTime cachedAt;
  final DateTime updatedAt;
  const MediaCacheData({
    required this.id,
    required this.title,
    required this.alternateTitles,
    this.description,
    required this.genres,
    this.releaseYear,
    this.status,
    this.ratingValue,
    this.ratingScale,
    this.ratingNormalizedValue,
    this.ratingSource,
    this.totalEpisodeCount,
    required this.cachedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['alternate_titles'] = Variable<String>(alternateTitles);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['genres'] = Variable<String>(genres);
    if (!nullToAbsent || releaseYear != null) {
      map['release_year'] = Variable<int>(releaseYear);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || ratingValue != null) {
      map['rating_value'] = Variable<double>(ratingValue);
    }
    if (!nullToAbsent || ratingScale != null) {
      map['rating_scale'] = Variable<double>(ratingScale);
    }
    if (!nullToAbsent || ratingNormalizedValue != null) {
      map['rating_normalized_value'] = Variable<double>(ratingNormalizedValue);
    }
    if (!nullToAbsent || ratingSource != null) {
      map['rating_source'] = Variable<String>(ratingSource);
    }
    if (!nullToAbsent || totalEpisodeCount != null) {
      map['total_episode_count'] = Variable<int>(totalEpisodeCount);
    }
    map['cached_at'] = Variable<DateTime>(cachedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MediaCacheTableCompanion toCompanion(bool nullToAbsent) {
    return MediaCacheTableCompanion(
      id: Value(id),
      title: Value(title),
      alternateTitles: Value(alternateTitles),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      genres: Value(genres),
      releaseYear: releaseYear == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseYear),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      ratingValue: ratingValue == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingValue),
      ratingScale: ratingScale == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingScale),
      ratingNormalizedValue: ratingNormalizedValue == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingNormalizedValue),
      ratingSource: ratingSource == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingSource),
      totalEpisodeCount: totalEpisodeCount == null && nullToAbsent
          ? const Value.absent()
          : Value(totalEpisodeCount),
      cachedAt: Value(cachedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory MediaCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaCacheData(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      alternateTitles: serializer.fromJson<String>(json['alternateTitles']),
      description: serializer.fromJson<String?>(json['description']),
      genres: serializer.fromJson<String>(json['genres']),
      releaseYear: serializer.fromJson<int?>(json['releaseYear']),
      status: serializer.fromJson<String?>(json['status']),
      ratingValue: serializer.fromJson<double?>(json['ratingValue']),
      ratingScale: serializer.fromJson<double?>(json['ratingScale']),
      ratingNormalizedValue: serializer.fromJson<double?>(
        json['ratingNormalizedValue'],
      ),
      ratingSource: serializer.fromJson<String?>(json['ratingSource']),
      totalEpisodeCount: serializer.fromJson<int?>(json['totalEpisodeCount']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'alternateTitles': serializer.toJson<String>(alternateTitles),
      'description': serializer.toJson<String?>(description),
      'genres': serializer.toJson<String>(genres),
      'releaseYear': serializer.toJson<int?>(releaseYear),
      'status': serializer.toJson<String?>(status),
      'ratingValue': serializer.toJson<double?>(ratingValue),
      'ratingScale': serializer.toJson<double?>(ratingScale),
      'ratingNormalizedValue': serializer.toJson<double?>(
        ratingNormalizedValue,
      ),
      'ratingSource': serializer.toJson<String?>(ratingSource),
      'totalEpisodeCount': serializer.toJson<int?>(totalEpisodeCount),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MediaCacheData copyWith({
    String? id,
    String? title,
    String? alternateTitles,
    Value<String?> description = const Value.absent(),
    String? genres,
    Value<int?> releaseYear = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<double?> ratingValue = const Value.absent(),
    Value<double?> ratingScale = const Value.absent(),
    Value<double?> ratingNormalizedValue = const Value.absent(),
    Value<String?> ratingSource = const Value.absent(),
    Value<int?> totalEpisodeCount = const Value.absent(),
    DateTime? cachedAt,
    DateTime? updatedAt,
  }) => MediaCacheData(
    id: id ?? this.id,
    title: title ?? this.title,
    alternateTitles: alternateTitles ?? this.alternateTitles,
    description: description.present ? description.value : this.description,
    genres: genres ?? this.genres,
    releaseYear: releaseYear.present ? releaseYear.value : this.releaseYear,
    status: status.present ? status.value : this.status,
    ratingValue: ratingValue.present ? ratingValue.value : this.ratingValue,
    ratingScale: ratingScale.present ? ratingScale.value : this.ratingScale,
    ratingNormalizedValue: ratingNormalizedValue.present
        ? ratingNormalizedValue.value
        : this.ratingNormalizedValue,
    ratingSource: ratingSource.present ? ratingSource.value : this.ratingSource,
    totalEpisodeCount: totalEpisodeCount.present
        ? totalEpisodeCount.value
        : this.totalEpisodeCount,
    cachedAt: cachedAt ?? this.cachedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MediaCacheData copyWithCompanion(MediaCacheTableCompanion data) {
    return MediaCacheData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      alternateTitles: data.alternateTitles.present
          ? data.alternateTitles.value
          : this.alternateTitles,
      description: data.description.present
          ? data.description.value
          : this.description,
      genres: data.genres.present ? data.genres.value : this.genres,
      releaseYear: data.releaseYear.present
          ? data.releaseYear.value
          : this.releaseYear,
      status: data.status.present ? data.status.value : this.status,
      ratingValue: data.ratingValue.present
          ? data.ratingValue.value
          : this.ratingValue,
      ratingScale: data.ratingScale.present
          ? data.ratingScale.value
          : this.ratingScale,
      ratingNormalizedValue: data.ratingNormalizedValue.present
          ? data.ratingNormalizedValue.value
          : this.ratingNormalizedValue,
      ratingSource: data.ratingSource.present
          ? data.ratingSource.value
          : this.ratingSource,
      totalEpisodeCount: data.totalEpisodeCount.present
          ? data.totalEpisodeCount.value
          : this.totalEpisodeCount,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaCacheData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('alternateTitles: $alternateTitles, ')
          ..write('description: $description, ')
          ..write('genres: $genres, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('status: $status, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('ratingScale: $ratingScale, ')
          ..write('ratingNormalizedValue: $ratingNormalizedValue, ')
          ..write('ratingSource: $ratingSource, ')
          ..write('totalEpisodeCount: $totalEpisodeCount, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    alternateTitles,
    description,
    genres,
    releaseYear,
    status,
    ratingValue,
    ratingScale,
    ratingNormalizedValue,
    ratingSource,
    totalEpisodeCount,
    cachedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaCacheData &&
          other.id == this.id &&
          other.title == this.title &&
          other.alternateTitles == this.alternateTitles &&
          other.description == this.description &&
          other.genres == this.genres &&
          other.releaseYear == this.releaseYear &&
          other.status == this.status &&
          other.ratingValue == this.ratingValue &&
          other.ratingScale == this.ratingScale &&
          other.ratingNormalizedValue == this.ratingNormalizedValue &&
          other.ratingSource == this.ratingSource &&
          other.totalEpisodeCount == this.totalEpisodeCount &&
          other.cachedAt == this.cachedAt &&
          other.updatedAt == this.updatedAt);
}

class MediaCacheTableCompanion extends UpdateCompanion<MediaCacheData> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> alternateTitles;
  final Value<String?> description;
  final Value<String> genres;
  final Value<int?> releaseYear;
  final Value<String?> status;
  final Value<double?> ratingValue;
  final Value<double?> ratingScale;
  final Value<double?> ratingNormalizedValue;
  final Value<String?> ratingSource;
  final Value<int?> totalEpisodeCount;
  final Value<DateTime> cachedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MediaCacheTableCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.alternateTitles = const Value.absent(),
    this.description = const Value.absent(),
    this.genres = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.status = const Value.absent(),
    this.ratingValue = const Value.absent(),
    this.ratingScale = const Value.absent(),
    this.ratingNormalizedValue = const Value.absent(),
    this.ratingSource = const Value.absent(),
    this.totalEpisodeCount = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaCacheTableCompanion.insert({
    required String id,
    required String title,
    this.alternateTitles = const Value.absent(),
    this.description = const Value.absent(),
    this.genres = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.status = const Value.absent(),
    this.ratingValue = const Value.absent(),
    this.ratingScale = const Value.absent(),
    this.ratingNormalizedValue = const Value.absent(),
    this.ratingSource = const Value.absent(),
    this.totalEpisodeCount = const Value.absent(),
    required DateTime cachedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       cachedAt = Value(cachedAt),
       updatedAt = Value(updatedAt);
  static Insertable<MediaCacheData> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? alternateTitles,
    Expression<String>? description,
    Expression<String>? genres,
    Expression<int>? releaseYear,
    Expression<String>? status,
    Expression<double>? ratingValue,
    Expression<double>? ratingScale,
    Expression<double>? ratingNormalizedValue,
    Expression<String>? ratingSource,
    Expression<int>? totalEpisodeCount,
    Expression<DateTime>? cachedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (alternateTitles != null) 'alternate_titles': alternateTitles,
      if (description != null) 'description': description,
      if (genres != null) 'genres': genres,
      if (releaseYear != null) 'release_year': releaseYear,
      if (status != null) 'status': status,
      if (ratingValue != null) 'rating_value': ratingValue,
      if (ratingScale != null) 'rating_scale': ratingScale,
      if (ratingNormalizedValue != null)
        'rating_normalized_value': ratingNormalizedValue,
      if (ratingSource != null) 'rating_source': ratingSource,
      if (totalEpisodeCount != null) 'total_episode_count': totalEpisodeCount,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaCacheTableCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? alternateTitles,
    Value<String?>? description,
    Value<String>? genres,
    Value<int?>? releaseYear,
    Value<String?>? status,
    Value<double?>? ratingValue,
    Value<double?>? ratingScale,
    Value<double?>? ratingNormalizedValue,
    Value<String?>? ratingSource,
    Value<int?>? totalEpisodeCount,
    Value<DateTime>? cachedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MediaCacheTableCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      alternateTitles: alternateTitles ?? this.alternateTitles,
      description: description ?? this.description,
      genres: genres ?? this.genres,
      releaseYear: releaseYear ?? this.releaseYear,
      status: status ?? this.status,
      ratingValue: ratingValue ?? this.ratingValue,
      ratingScale: ratingScale ?? this.ratingScale,
      ratingNormalizedValue:
          ratingNormalizedValue ?? this.ratingNormalizedValue,
      ratingSource: ratingSource ?? this.ratingSource,
      totalEpisodeCount: totalEpisodeCount ?? this.totalEpisodeCount,
      cachedAt: cachedAt ?? this.cachedAt,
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
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (alternateTitles.present) {
      map['alternate_titles'] = Variable<String>(alternateTitles.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (releaseYear.present) {
      map['release_year'] = Variable<int>(releaseYear.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (ratingValue.present) {
      map['rating_value'] = Variable<double>(ratingValue.value);
    }
    if (ratingScale.present) {
      map['rating_scale'] = Variable<double>(ratingScale.value);
    }
    if (ratingNormalizedValue.present) {
      map['rating_normalized_value'] = Variable<double>(
        ratingNormalizedValue.value,
      );
    }
    if (ratingSource.present) {
      map['rating_source'] = Variable<String>(ratingSource.value);
    }
    if (totalEpisodeCount.present) {
      map['total_episode_count'] = Variable<int>(totalEpisodeCount.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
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
    return (StringBuffer('MediaCacheTableCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('alternateTitles: $alternateTitles, ')
          ..write('description: $description, ')
          ..write('genres: $genres, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('status: $status, ')
          ..write('ratingValue: $ratingValue, ')
          ..write('ratingScale: $ratingScale, ')
          ..write('ratingNormalizedValue: $ratingNormalizedValue, ')
          ..write('ratingSource: $ratingSource, ')
          ..write('totalEpisodeCount: $totalEpisodeCount, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProviderIdsTableTable extends ProviderIdsTable
    with TableInfo<$ProviderIdsTableTable, ProviderIdData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProviderIdsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<int> rowId = GeneratedColumn<int>(
    'row_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerSpecificIdMeta =
      const VerificationMeta('providerSpecificId');
  @override
  late final GeneratedColumn<String> providerSpecificId =
      GeneratedColumn<String>(
        'provider_specific_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rowId,
    entityType,
    entityId,
    provider,
    providerSpecificId,
    url,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'provider_ids';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProviderIdData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('provider_specific_id')) {
      context.handle(
        _providerSpecificIdMeta,
        providerSpecificId.isAcceptableOrUnknown(
          data['provider_specific_id']!,
          _providerSpecificIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerSpecificIdMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rowId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entityType, entityId, provider},
  ];
  @override
  ProviderIdData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProviderIdData(
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      providerSpecificId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_specific_id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      ),
    );
  }

  @override
  $ProviderIdsTableTable createAlias(String alias) {
    return $ProviderIdsTableTable(attachedDatabase, alias);
  }
}

class ProviderIdData extends DataClass implements Insertable<ProviderIdData> {
  final int rowId;

  /// The kind of entity: 'media', 'season', or 'episode'.
  final String entityType;

  /// Flurre-internal ID of the entity.
  final String entityId;

  /// Stable provider key (e.g. 'anilist', 'mal', 'tmdb').
  final String provider;

  /// The ID of the entity within the external provider's system.
  final String providerSpecificId;

  /// Optional URL or reference on the provider's platform.
  final String? url;
  const ProviderIdData({
    required this.rowId,
    required this.entityType,
    required this.entityId,
    required this.provider,
    required this.providerSpecificId,
    this.url,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['row_id'] = Variable<int>(rowId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['provider'] = Variable<String>(provider);
    map['provider_specific_id'] = Variable<String>(providerSpecificId);
    if (!nullToAbsent || url != null) {
      map['url'] = Variable<String>(url);
    }
    return map;
  }

  ProviderIdsTableCompanion toCompanion(bool nullToAbsent) {
    return ProviderIdsTableCompanion(
      rowId: Value(rowId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      provider: Value(provider),
      providerSpecificId: Value(providerSpecificId),
      url: url == null && nullToAbsent ? const Value.absent() : Value(url),
    );
  }

  factory ProviderIdData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProviderIdData(
      rowId: serializer.fromJson<int>(json['rowId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      provider: serializer.fromJson<String>(json['provider']),
      providerSpecificId: serializer.fromJson<String>(
        json['providerSpecificId'],
      ),
      url: serializer.fromJson<String?>(json['url']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rowId': serializer.toJson<int>(rowId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'provider': serializer.toJson<String>(provider),
      'providerSpecificId': serializer.toJson<String>(providerSpecificId),
      'url': serializer.toJson<String?>(url),
    };
  }

  ProviderIdData copyWith({
    int? rowId,
    String? entityType,
    String? entityId,
    String? provider,
    String? providerSpecificId,
    Value<String?> url = const Value.absent(),
  }) => ProviderIdData(
    rowId: rowId ?? this.rowId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    provider: provider ?? this.provider,
    providerSpecificId: providerSpecificId ?? this.providerSpecificId,
    url: url.present ? url.value : this.url,
  );
  ProviderIdData copyWithCompanion(ProviderIdsTableCompanion data) {
    return ProviderIdData(
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      provider: data.provider.present ? data.provider.value : this.provider,
      providerSpecificId: data.providerSpecificId.present
          ? data.providerSpecificId.value
          : this.providerSpecificId,
      url: data.url.present ? data.url.value : this.url,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProviderIdData(')
          ..write('rowId: $rowId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('provider: $provider, ')
          ..write('providerSpecificId: $providerSpecificId, ')
          ..write('url: $url')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    rowId,
    entityType,
    entityId,
    provider,
    providerSpecificId,
    url,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProviderIdData &&
          other.rowId == this.rowId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.provider == this.provider &&
          other.providerSpecificId == this.providerSpecificId &&
          other.url == this.url);
}

class ProviderIdsTableCompanion extends UpdateCompanion<ProviderIdData> {
  final Value<int> rowId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> provider;
  final Value<String> providerSpecificId;
  final Value<String?> url;
  const ProviderIdsTableCompanion({
    this.rowId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.provider = const Value.absent(),
    this.providerSpecificId = const Value.absent(),
    this.url = const Value.absent(),
  });
  ProviderIdsTableCompanion.insert({
    this.rowId = const Value.absent(),
    required String entityType,
    required String entityId,
    required String provider,
    required String providerSpecificId,
    this.url = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       provider = Value(provider),
       providerSpecificId = Value(providerSpecificId);
  static Insertable<ProviderIdData> custom({
    Expression<int>? rowId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? provider,
    Expression<String>? providerSpecificId,
    Expression<String>? url,
  }) {
    return RawValuesInsertable({
      if (rowId != null) 'row_id': rowId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (provider != null) 'provider': provider,
      if (providerSpecificId != null)
        'provider_specific_id': providerSpecificId,
      if (url != null) 'url': url,
    });
  }

  ProviderIdsTableCompanion copyWith({
    Value<int>? rowId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? provider,
    Value<String>? providerSpecificId,
    Value<String?>? url,
  }) {
    return ProviderIdsTableCompanion(
      rowId: rowId ?? this.rowId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      provider: provider ?? this.provider,
      providerSpecificId: providerSpecificId ?? this.providerSpecificId,
      url: url ?? this.url,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rowId.present) {
      map['row_id'] = Variable<int>(rowId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (providerSpecificId.present) {
      map['provider_specific_id'] = Variable<String>(providerSpecificId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProviderIdsTableCompanion(')
          ..write('rowId: $rowId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('provider: $provider, ')
          ..write('providerSpecificId: $providerSpecificId, ')
          ..write('url: $url')
          ..write(')'))
        .toString();
  }
}

class $ArtworksTableTable extends ArtworksTable
    with TableInfo<$ArtworksTableTable, ArtworkData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtworksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<int> rowId = GeneratedColumn<int>(
    'row_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _providerHintMeta = const VerificationMeta(
    'providerHint',
  );
  @override
  late final GeneratedColumn<String> providerHint = GeneratedColumn<String>(
    'provider_hint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rowId,
    mediaId,
    type,
    source,
    width,
    height,
    providerHint,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artworks';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtworkData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('row_id')) {
      context.handle(
        _rowIdMeta,
        rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta),
      );
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('provider_hint')) {
      context.handle(
        _providerHintMeta,
        providerHint.isAcceptableOrUnknown(
          data['provider_hint']!,
          _providerHintMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rowId};
  @override
  ArtworkData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtworkData(
      rowId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      ),
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      ),
      providerHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_hint'],
      ),
    );
  }

  @override
  $ArtworksTableTable createAlias(String alias) {
    return $ArtworksTableTable(attachedDatabase, alias);
  }
}

class ArtworkData extends DataClass implements Insertable<ArtworkData> {
  final int rowId;

  /// Flurre-internal media ID this artwork belongs to.
  final String mediaId;

  /// Serialized [ArtworkType] enum name (e.g. 'poster', 'backdrop').
  final String type;

  /// URL or provider-specific source reference. No binary data.
  final String source;
  final int? width;
  final int? height;

  /// Optional hint indicating which provider supplied this artwork.
  final String? providerHint;
  const ArtworkData({
    required this.rowId,
    required this.mediaId,
    required this.type,
    required this.source,
    this.width,
    this.height,
    this.providerHint,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['row_id'] = Variable<int>(rowId);
    map['media_id'] = Variable<String>(mediaId);
    map['type'] = Variable<String>(type);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<int>(width);
    }
    if (!nullToAbsent || height != null) {
      map['height'] = Variable<int>(height);
    }
    if (!nullToAbsent || providerHint != null) {
      map['provider_hint'] = Variable<String>(providerHint);
    }
    return map;
  }

  ArtworksTableCompanion toCompanion(bool nullToAbsent) {
    return ArtworksTableCompanion(
      rowId: Value(rowId),
      mediaId: Value(mediaId),
      type: Value(type),
      source: Value(source),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      height: height == null && nullToAbsent
          ? const Value.absent()
          : Value(height),
      providerHint: providerHint == null && nullToAbsent
          ? const Value.absent()
          : Value(providerHint),
    );
  }

  factory ArtworkData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtworkData(
      rowId: serializer.fromJson<int>(json['rowId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      type: serializer.fromJson<String>(json['type']),
      source: serializer.fromJson<String>(json['source']),
      width: serializer.fromJson<int?>(json['width']),
      height: serializer.fromJson<int?>(json['height']),
      providerHint: serializer.fromJson<String?>(json['providerHint']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rowId': serializer.toJson<int>(rowId),
      'mediaId': serializer.toJson<String>(mediaId),
      'type': serializer.toJson<String>(type),
      'source': serializer.toJson<String>(source),
      'width': serializer.toJson<int?>(width),
      'height': serializer.toJson<int?>(height),
      'providerHint': serializer.toJson<String?>(providerHint),
    };
  }

  ArtworkData copyWith({
    int? rowId,
    String? mediaId,
    String? type,
    String? source,
    Value<int?> width = const Value.absent(),
    Value<int?> height = const Value.absent(),
    Value<String?> providerHint = const Value.absent(),
  }) => ArtworkData(
    rowId: rowId ?? this.rowId,
    mediaId: mediaId ?? this.mediaId,
    type: type ?? this.type,
    source: source ?? this.source,
    width: width.present ? width.value : this.width,
    height: height.present ? height.value : this.height,
    providerHint: providerHint.present ? providerHint.value : this.providerHint,
  );
  ArtworkData copyWithCompanion(ArtworksTableCompanion data) {
    return ArtworkData(
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      type: data.type.present ? data.type.value : this.type,
      source: data.source.present ? data.source.value : this.source,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      providerHint: data.providerHint.present
          ? data.providerHint.value
          : this.providerHint,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtworkData(')
          ..write('rowId: $rowId, ')
          ..write('mediaId: $mediaId, ')
          ..write('type: $type, ')
          ..write('source: $source, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('providerHint: $providerHint')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(rowId, mediaId, type, source, width, height, providerHint);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtworkData &&
          other.rowId == this.rowId &&
          other.mediaId == this.mediaId &&
          other.type == this.type &&
          other.source == this.source &&
          other.width == this.width &&
          other.height == this.height &&
          other.providerHint == this.providerHint);
}

class ArtworksTableCompanion extends UpdateCompanion<ArtworkData> {
  final Value<int> rowId;
  final Value<String> mediaId;
  final Value<String> type;
  final Value<String> source;
  final Value<int?> width;
  final Value<int?> height;
  final Value<String?> providerHint;
  const ArtworksTableCompanion({
    this.rowId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.type = const Value.absent(),
    this.source = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.providerHint = const Value.absent(),
  });
  ArtworksTableCompanion.insert({
    this.rowId = const Value.absent(),
    required String mediaId,
    required String type,
    required String source,
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.providerHint = const Value.absent(),
  }) : mediaId = Value(mediaId),
       type = Value(type),
       source = Value(source);
  static Insertable<ArtworkData> custom({
    Expression<int>? rowId,
    Expression<String>? mediaId,
    Expression<String>? type,
    Expression<String>? source,
    Expression<int>? width,
    Expression<int>? height,
    Expression<String>? providerHint,
  }) {
    return RawValuesInsertable({
      if (rowId != null) 'row_id': rowId,
      if (mediaId != null) 'media_id': mediaId,
      if (type != null) 'type': type,
      if (source != null) 'source': source,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (providerHint != null) 'provider_hint': providerHint,
    });
  }

  ArtworksTableCompanion copyWith({
    Value<int>? rowId,
    Value<String>? mediaId,
    Value<String>? type,
    Value<String>? source,
    Value<int?>? width,
    Value<int?>? height,
    Value<String?>? providerHint,
  }) {
    return ArtworksTableCompanion(
      rowId: rowId ?? this.rowId,
      mediaId: mediaId ?? this.mediaId,
      type: type ?? this.type,
      source: source ?? this.source,
      width: width ?? this.width,
      height: height ?? this.height,
      providerHint: providerHint ?? this.providerHint,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rowId.present) {
      map['row_id'] = Variable<int>(rowId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (providerHint.present) {
      map['provider_hint'] = Variable<String>(providerHint.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtworksTableCompanion(')
          ..write('rowId: $rowId, ')
          ..write('mediaId: $mediaId, ')
          ..write('type: $type, ')
          ..write('source: $source, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('providerHint: $providerHint')
          ..write(')'))
        .toString();
  }
}

class $SeasonsTableTable extends SeasonsTable
    with TableInfo<$SeasonsTableTable, SeasonData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SeasonsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeCountMeta = const VerificationMeta(
    'episodeCount',
  );
  @override
  late final GeneratedColumn<int> episodeCount = GeneratedColumn<int>(
    'episode_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  List<GeneratedColumn> get $columns => [
    id,
    mediaId,
    seasonNumber,
    title,
    episodeCount,
    cachedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<SeasonData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('episode_count')) {
      context.handle(
        _episodeCountMeta,
        episodeCount.isAcceptableOrUnknown(
          data['episode_count']!,
          _episodeCountMeta,
        ),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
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
  SeasonData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SeasonData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      episodeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_count'],
      ),
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SeasonsTableTable createAlias(String alias) {
    return $SeasonsTableTable(attachedDatabase, alias);
  }
}

class SeasonData extends DataClass implements Insertable<SeasonData> {
  /// Stable Flurre-internal season identifier.
  final String id;

  /// Parent media Flurre-internal ID.
  final String mediaId;

  /// 1-based season number.
  final int seasonNumber;
  final String? title;
  final int? episodeCount;
  final DateTime cachedAt;
  final DateTime updatedAt;
  const SeasonData({
    required this.id,
    required this.mediaId,
    required this.seasonNumber,
    this.title,
    this.episodeCount,
    required this.cachedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['media_id'] = Variable<String>(mediaId);
    map['season_number'] = Variable<int>(seasonNumber);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || episodeCount != null) {
      map['episode_count'] = Variable<int>(episodeCount);
    }
    map['cached_at'] = Variable<DateTime>(cachedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SeasonsTableCompanion toCompanion(bool nullToAbsent) {
    return SeasonsTableCompanion(
      id: Value(id),
      mediaId: Value(mediaId),
      seasonNumber: Value(seasonNumber),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      episodeCount: episodeCount == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeCount),
      cachedAt: Value(cachedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SeasonData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SeasonData(
      id: serializer.fromJson<String>(json['id']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      title: serializer.fromJson<String?>(json['title']),
      episodeCount: serializer.fromJson<int?>(json['episodeCount']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mediaId': serializer.toJson<String>(mediaId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'title': serializer.toJson<String?>(title),
      'episodeCount': serializer.toJson<int?>(episodeCount),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SeasonData copyWith({
    String? id,
    String? mediaId,
    int? seasonNumber,
    Value<String?> title = const Value.absent(),
    Value<int?> episodeCount = const Value.absent(),
    DateTime? cachedAt,
    DateTime? updatedAt,
  }) => SeasonData(
    id: id ?? this.id,
    mediaId: mediaId ?? this.mediaId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    title: title.present ? title.value : this.title,
    episodeCount: episodeCount.present ? episodeCount.value : this.episodeCount,
    cachedAt: cachedAt ?? this.cachedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SeasonData copyWithCompanion(SeasonsTableCompanion data) {
    return SeasonData(
      id: data.id.present ? data.id.value : this.id,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      title: data.title.present ? data.title.value : this.title,
      episodeCount: data.episodeCount.present
          ? data.episodeCount.value
          : this.episodeCount,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SeasonData(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('title: $title, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mediaId,
    seasonNumber,
    title,
    episodeCount,
    cachedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SeasonData &&
          other.id == this.id &&
          other.mediaId == this.mediaId &&
          other.seasonNumber == this.seasonNumber &&
          other.title == this.title &&
          other.episodeCount == this.episodeCount &&
          other.cachedAt == this.cachedAt &&
          other.updatedAt == this.updatedAt);
}

class SeasonsTableCompanion extends UpdateCompanion<SeasonData> {
  final Value<String> id;
  final Value<String> mediaId;
  final Value<int> seasonNumber;
  final Value<String?> title;
  final Value<int?> episodeCount;
  final Value<DateTime> cachedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SeasonsTableCompanion({
    this.id = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.episodeCount = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SeasonsTableCompanion.insert({
    required String id,
    required String mediaId,
    required int seasonNumber,
    this.title = const Value.absent(),
    this.episodeCount = const Value.absent(),
    required DateTime cachedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mediaId = Value(mediaId),
       seasonNumber = Value(seasonNumber),
       cachedAt = Value(cachedAt),
       updatedAt = Value(updatedAt);
  static Insertable<SeasonData> custom({
    Expression<String>? id,
    Expression<String>? mediaId,
    Expression<int>? seasonNumber,
    Expression<String>? title,
    Expression<int>? episodeCount,
    Expression<DateTime>? cachedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaId != null) 'media_id': mediaId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (title != null) 'title': title,
      if (episodeCount != null) 'episode_count': episodeCount,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SeasonsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? mediaId,
    Value<int>? seasonNumber,
    Value<String?>? title,
    Value<int?>? episodeCount,
    Value<DateTime>? cachedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SeasonsTableCompanion(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      title: title ?? this.title,
      episodeCount: episodeCount ?? this.episodeCount,
      cachedAt: cachedAt ?? this.cachedAt,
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
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (episodeCount.present) {
      map['episode_count'] = Variable<int>(episodeCount.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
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
    return (StringBuffer('SeasonsTableCompanion(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('title: $title, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpisodesTableTable extends EpisodesTable
    with TableInfo<$EpisodesTableTable, EpisodeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpisodesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonIdMeta = const VerificationMeta(
    'seasonId',
  );
  @override
  late final GeneratedColumn<String> seasonId = GeneratedColumn<String>(
    'season_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeNumberMeta = const VerificationMeta(
    'episodeNumber',
  );
  @override
  late final GeneratedColumn<int> episodeNumber = GeneratedColumn<int>(
    'episode_number',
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _thumbnailSourceMeta = const VerificationMeta(
    'thumbnailSource',
  );
  @override
  late final GeneratedColumn<String> thumbnailSource = GeneratedColumn<String>(
    'thumbnail_source',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailTypeMeta = const VerificationMeta(
    'thumbnailType',
  );
  @override
  late final GeneratedColumn<String> thumbnailType = GeneratedColumn<String>(
    'thumbnail_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailWidthMeta = const VerificationMeta(
    'thumbnailWidth',
  );
  @override
  late final GeneratedColumn<int> thumbnailWidth = GeneratedColumn<int>(
    'thumbnail_width',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailHeightMeta = const VerificationMeta(
    'thumbnailHeight',
  );
  @override
  late final GeneratedColumn<int> thumbnailHeight = GeneratedColumn<int>(
    'thumbnail_height',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailProviderHintMeta =
      const VerificationMeta('thumbnailProviderHint');
  @override
  late final GeneratedColumn<String> thumbnailProviderHint =
      GeneratedColumn<String>(
        'thumbnail_provider_hint',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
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
  static const VerificationMeta _airDateMeta = const VerificationMeta(
    'airDate',
  );
  @override
  late final GeneratedColumn<DateTime> airDate = GeneratedColumn<DateTime>(
    'air_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  List<GeneratedColumn> get $columns => [
    id,
    mediaId,
    seasonId,
    episodeNumber,
    title,
    description,
    thumbnailSource,
    thumbnailType,
    thumbnailWidth,
    thumbnailHeight,
    thumbnailProviderHint,
    durationSeconds,
    airDate,
    cachedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpisodeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('season_id')) {
      context.handle(
        _seasonIdMeta,
        seasonId.isAcceptableOrUnknown(data['season_id']!, _seasonIdMeta),
      );
    }
    if (data.containsKey('episode_number')) {
      context.handle(
        _episodeNumberMeta,
        episodeNumber.isAcceptableOrUnknown(
          data['episode_number']!,
          _episodeNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_episodeNumberMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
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
    if (data.containsKey('thumbnail_source')) {
      context.handle(
        _thumbnailSourceMeta,
        thumbnailSource.isAcceptableOrUnknown(
          data['thumbnail_source']!,
          _thumbnailSourceMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_type')) {
      context.handle(
        _thumbnailTypeMeta,
        thumbnailType.isAcceptableOrUnknown(
          data['thumbnail_type']!,
          _thumbnailTypeMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_width')) {
      context.handle(
        _thumbnailWidthMeta,
        thumbnailWidth.isAcceptableOrUnknown(
          data['thumbnail_width']!,
          _thumbnailWidthMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_height')) {
      context.handle(
        _thumbnailHeightMeta,
        thumbnailHeight.isAcceptableOrUnknown(
          data['thumbnail_height']!,
          _thumbnailHeightMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_provider_hint')) {
      context.handle(
        _thumbnailProviderHintMeta,
        thumbnailProviderHint.isAcceptableOrUnknown(
          data['thumbnail_provider_hint']!,
          _thumbnailProviderHintMeta,
        ),
      );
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
    if (data.containsKey('air_date')) {
      context.handle(
        _airDateMeta,
        airDate.isAcceptableOrUnknown(data['air_date']!, _airDateMeta),
      );
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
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
  EpisodeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpisodeData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      seasonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}season_id'],
      ),
      episodeNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_number'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      thumbnailSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_source'],
      ),
      thumbnailType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_type'],
      ),
      thumbnailWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thumbnail_width'],
      ),
      thumbnailHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}thumbnail_height'],
      ),
      thumbnailProviderHint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_provider_hint'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      airDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}air_date'],
      ),
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EpisodesTableTable createAlias(String alias) {
    return $EpisodesTableTable(attachedDatabase, alias);
  }
}

class EpisodeData extends DataClass implements Insertable<EpisodeData> {
  /// Stable Flurre-internal episode identifier.
  final String id;

  /// Parent media Flurre-internal ID.
  final String mediaId;

  /// Parent season Flurre-internal ID. Null for season-less series.
  final String? seasonId;

  /// 1-based episode number within its season or series.
  final int episodeNumber;
  final String? title;
  final String? description;
  final String? thumbnailSource;

  /// Serialized [ArtworkType] enum name.
  final String? thumbnailType;
  final int? thumbnailWidth;
  final int? thumbnailHeight;
  final String? thumbnailProviderHint;
  final int? durationSeconds;

  /// Original air/release date stored as UTC.
  final DateTime? airDate;
  final DateTime cachedAt;
  final DateTime updatedAt;
  const EpisodeData({
    required this.id,
    required this.mediaId,
    this.seasonId,
    required this.episodeNumber,
    this.title,
    this.description,
    this.thumbnailSource,
    this.thumbnailType,
    this.thumbnailWidth,
    this.thumbnailHeight,
    this.thumbnailProviderHint,
    this.durationSeconds,
    this.airDate,
    required this.cachedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['media_id'] = Variable<String>(mediaId);
    if (!nullToAbsent || seasonId != null) {
      map['season_id'] = Variable<String>(seasonId);
    }
    map['episode_number'] = Variable<int>(episodeNumber);
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || thumbnailSource != null) {
      map['thumbnail_source'] = Variable<String>(thumbnailSource);
    }
    if (!nullToAbsent || thumbnailType != null) {
      map['thumbnail_type'] = Variable<String>(thumbnailType);
    }
    if (!nullToAbsent || thumbnailWidth != null) {
      map['thumbnail_width'] = Variable<int>(thumbnailWidth);
    }
    if (!nullToAbsent || thumbnailHeight != null) {
      map['thumbnail_height'] = Variable<int>(thumbnailHeight);
    }
    if (!nullToAbsent || thumbnailProviderHint != null) {
      map['thumbnail_provider_hint'] = Variable<String>(thumbnailProviderHint);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || airDate != null) {
      map['air_date'] = Variable<DateTime>(airDate);
    }
    map['cached_at'] = Variable<DateTime>(cachedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EpisodesTableCompanion toCompanion(bool nullToAbsent) {
    return EpisodesTableCompanion(
      id: Value(id),
      mediaId: Value(mediaId),
      seasonId: seasonId == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonId),
      episodeNumber: Value(episodeNumber),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      thumbnailSource: thumbnailSource == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailSource),
      thumbnailType: thumbnailType == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailType),
      thumbnailWidth: thumbnailWidth == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailWidth),
      thumbnailHeight: thumbnailHeight == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailHeight),
      thumbnailProviderHint: thumbnailProviderHint == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailProviderHint),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      airDate: airDate == null && nullToAbsent
          ? const Value.absent()
          : Value(airDate),
      cachedAt: Value(cachedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory EpisodeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpisodeData(
      id: serializer.fromJson<String>(json['id']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      seasonId: serializer.fromJson<String?>(json['seasonId']),
      episodeNumber: serializer.fromJson<int>(json['episodeNumber']),
      title: serializer.fromJson<String?>(json['title']),
      description: serializer.fromJson<String?>(json['description']),
      thumbnailSource: serializer.fromJson<String?>(json['thumbnailSource']),
      thumbnailType: serializer.fromJson<String?>(json['thumbnailType']),
      thumbnailWidth: serializer.fromJson<int?>(json['thumbnailWidth']),
      thumbnailHeight: serializer.fromJson<int?>(json['thumbnailHeight']),
      thumbnailProviderHint: serializer.fromJson<String?>(
        json['thumbnailProviderHint'],
      ),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      airDate: serializer.fromJson<DateTime?>(json['airDate']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mediaId': serializer.toJson<String>(mediaId),
      'seasonId': serializer.toJson<String?>(seasonId),
      'episodeNumber': serializer.toJson<int>(episodeNumber),
      'title': serializer.toJson<String?>(title),
      'description': serializer.toJson<String?>(description),
      'thumbnailSource': serializer.toJson<String?>(thumbnailSource),
      'thumbnailType': serializer.toJson<String?>(thumbnailType),
      'thumbnailWidth': serializer.toJson<int?>(thumbnailWidth),
      'thumbnailHeight': serializer.toJson<int?>(thumbnailHeight),
      'thumbnailProviderHint': serializer.toJson<String?>(
        thumbnailProviderHint,
      ),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'airDate': serializer.toJson<DateTime?>(airDate),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EpisodeData copyWith({
    String? id,
    String? mediaId,
    Value<String?> seasonId = const Value.absent(),
    int? episodeNumber,
    Value<String?> title = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> thumbnailSource = const Value.absent(),
    Value<String?> thumbnailType = const Value.absent(),
    Value<int?> thumbnailWidth = const Value.absent(),
    Value<int?> thumbnailHeight = const Value.absent(),
    Value<String?> thumbnailProviderHint = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<DateTime?> airDate = const Value.absent(),
    DateTime? cachedAt,
    DateTime? updatedAt,
  }) => EpisodeData(
    id: id ?? this.id,
    mediaId: mediaId ?? this.mediaId,
    seasonId: seasonId.present ? seasonId.value : this.seasonId,
    episodeNumber: episodeNumber ?? this.episodeNumber,
    title: title.present ? title.value : this.title,
    description: description.present ? description.value : this.description,
    thumbnailSource: thumbnailSource.present
        ? thumbnailSource.value
        : this.thumbnailSource,
    thumbnailType: thumbnailType.present
        ? thumbnailType.value
        : this.thumbnailType,
    thumbnailWidth: thumbnailWidth.present
        ? thumbnailWidth.value
        : this.thumbnailWidth,
    thumbnailHeight: thumbnailHeight.present
        ? thumbnailHeight.value
        : this.thumbnailHeight,
    thumbnailProviderHint: thumbnailProviderHint.present
        ? thumbnailProviderHint.value
        : this.thumbnailProviderHint,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    airDate: airDate.present ? airDate.value : this.airDate,
    cachedAt: cachedAt ?? this.cachedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EpisodeData copyWithCompanion(EpisodesTableCompanion data) {
    return EpisodeData(
      id: data.id.present ? data.id.value : this.id,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      seasonId: data.seasonId.present ? data.seasonId.value : this.seasonId,
      episodeNumber: data.episodeNumber.present
          ? data.episodeNumber.value
          : this.episodeNumber,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      thumbnailSource: data.thumbnailSource.present
          ? data.thumbnailSource.value
          : this.thumbnailSource,
      thumbnailType: data.thumbnailType.present
          ? data.thumbnailType.value
          : this.thumbnailType,
      thumbnailWidth: data.thumbnailWidth.present
          ? data.thumbnailWidth.value
          : this.thumbnailWidth,
      thumbnailHeight: data.thumbnailHeight.present
          ? data.thumbnailHeight.value
          : this.thumbnailHeight,
      thumbnailProviderHint: data.thumbnailProviderHint.present
          ? data.thumbnailProviderHint.value
          : this.thumbnailProviderHint,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      airDate: data.airDate.present ? data.airDate.value : this.airDate,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpisodeData(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('seasonId: $seasonId, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('thumbnailSource: $thumbnailSource, ')
          ..write('thumbnailType: $thumbnailType, ')
          ..write('thumbnailWidth: $thumbnailWidth, ')
          ..write('thumbnailHeight: $thumbnailHeight, ')
          ..write('thumbnailProviderHint: $thumbnailProviderHint, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('airDate: $airDate, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mediaId,
    seasonId,
    episodeNumber,
    title,
    description,
    thumbnailSource,
    thumbnailType,
    thumbnailWidth,
    thumbnailHeight,
    thumbnailProviderHint,
    durationSeconds,
    airDate,
    cachedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpisodeData &&
          other.id == this.id &&
          other.mediaId == this.mediaId &&
          other.seasonId == this.seasonId &&
          other.episodeNumber == this.episodeNumber &&
          other.title == this.title &&
          other.description == this.description &&
          other.thumbnailSource == this.thumbnailSource &&
          other.thumbnailType == this.thumbnailType &&
          other.thumbnailWidth == this.thumbnailWidth &&
          other.thumbnailHeight == this.thumbnailHeight &&
          other.thumbnailProviderHint == this.thumbnailProviderHint &&
          other.durationSeconds == this.durationSeconds &&
          other.airDate == this.airDate &&
          other.cachedAt == this.cachedAt &&
          other.updatedAt == this.updatedAt);
}

class EpisodesTableCompanion extends UpdateCompanion<EpisodeData> {
  final Value<String> id;
  final Value<String> mediaId;
  final Value<String?> seasonId;
  final Value<int> episodeNumber;
  final Value<String?> title;
  final Value<String?> description;
  final Value<String?> thumbnailSource;
  final Value<String?> thumbnailType;
  final Value<int?> thumbnailWidth;
  final Value<int?> thumbnailHeight;
  final Value<String?> thumbnailProviderHint;
  final Value<int?> durationSeconds;
  final Value<DateTime?> airDate;
  final Value<DateTime> cachedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EpisodesTableCompanion({
    this.id = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.seasonId = const Value.absent(),
    this.episodeNumber = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.thumbnailSource = const Value.absent(),
    this.thumbnailType = const Value.absent(),
    this.thumbnailWidth = const Value.absent(),
    this.thumbnailHeight = const Value.absent(),
    this.thumbnailProviderHint = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.airDate = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpisodesTableCompanion.insert({
    required String id,
    required String mediaId,
    this.seasonId = const Value.absent(),
    required int episodeNumber,
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.thumbnailSource = const Value.absent(),
    this.thumbnailType = const Value.absent(),
    this.thumbnailWidth = const Value.absent(),
    this.thumbnailHeight = const Value.absent(),
    this.thumbnailProviderHint = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.airDate = const Value.absent(),
    required DateTime cachedAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mediaId = Value(mediaId),
       episodeNumber = Value(episodeNumber),
       cachedAt = Value(cachedAt),
       updatedAt = Value(updatedAt);
  static Insertable<EpisodeData> custom({
    Expression<String>? id,
    Expression<String>? mediaId,
    Expression<String>? seasonId,
    Expression<int>? episodeNumber,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? thumbnailSource,
    Expression<String>? thumbnailType,
    Expression<int>? thumbnailWidth,
    Expression<int>? thumbnailHeight,
    Expression<String>? thumbnailProviderHint,
    Expression<int>? durationSeconds,
    Expression<DateTime>? airDate,
    Expression<DateTime>? cachedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaId != null) 'media_id': mediaId,
      if (seasonId != null) 'season_id': seasonId,
      if (episodeNumber != null) 'episode_number': episodeNumber,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (thumbnailSource != null) 'thumbnail_source': thumbnailSource,
      if (thumbnailType != null) 'thumbnail_type': thumbnailType,
      if (thumbnailWidth != null) 'thumbnail_width': thumbnailWidth,
      if (thumbnailHeight != null) 'thumbnail_height': thumbnailHeight,
      if (thumbnailProviderHint != null)
        'thumbnail_provider_hint': thumbnailProviderHint,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (airDate != null) 'air_date': airDate,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpisodesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? mediaId,
    Value<String?>? seasonId,
    Value<int>? episodeNumber,
    Value<String?>? title,
    Value<String?>? description,
    Value<String?>? thumbnailSource,
    Value<String?>? thumbnailType,
    Value<int?>? thumbnailWidth,
    Value<int?>? thumbnailHeight,
    Value<String?>? thumbnailProviderHint,
    Value<int?>? durationSeconds,
    Value<DateTime?>? airDate,
    Value<DateTime>? cachedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EpisodesTableCompanion(
      id: id ?? this.id,
      mediaId: mediaId ?? this.mediaId,
      seasonId: seasonId ?? this.seasonId,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      thumbnailSource: thumbnailSource ?? this.thumbnailSource,
      thumbnailType: thumbnailType ?? this.thumbnailType,
      thumbnailWidth: thumbnailWidth ?? this.thumbnailWidth,
      thumbnailHeight: thumbnailHeight ?? this.thumbnailHeight,
      thumbnailProviderHint:
          thumbnailProviderHint ?? this.thumbnailProviderHint,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      airDate: airDate ?? this.airDate,
      cachedAt: cachedAt ?? this.cachedAt,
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
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (seasonId.present) {
      map['season_id'] = Variable<String>(seasonId.value);
    }
    if (episodeNumber.present) {
      map['episode_number'] = Variable<int>(episodeNumber.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (thumbnailSource.present) {
      map['thumbnail_source'] = Variable<String>(thumbnailSource.value);
    }
    if (thumbnailType.present) {
      map['thumbnail_type'] = Variable<String>(thumbnailType.value);
    }
    if (thumbnailWidth.present) {
      map['thumbnail_width'] = Variable<int>(thumbnailWidth.value);
    }
    if (thumbnailHeight.present) {
      map['thumbnail_height'] = Variable<int>(thumbnailHeight.value);
    }
    if (thumbnailProviderHint.present) {
      map['thumbnail_provider_hint'] = Variable<String>(
        thumbnailProviderHint.value,
      );
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (airDate.present) {
      map['air_date'] = Variable<DateTime>(airDate.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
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
    return (StringBuffer('EpisodesTableCompanion(')
          ..write('id: $id, ')
          ..write('mediaId: $mediaId, ')
          ..write('seasonId: $seasonId, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('thumbnailSource: $thumbnailSource, ')
          ..write('thumbnailType: $thumbnailType, ')
          ..write('thumbnailWidth: $thumbnailWidth, ')
          ..write('thumbnailHeight: $thumbnailHeight, ')
          ..write('thumbnailProviderHint: $thumbnailProviderHint, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('airDate: $airDate, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchProgressTableTable extends WatchProgressTable
    with TableInfo<$WatchProgressTableTable, WatchProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionSecondsMeta = const VerificationMeta(
    'positionSeconds',
  );
  @override
  late final GeneratedColumn<int> positionSeconds = GeneratedColumn<int>(
    'position_seconds',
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
  static const VerificationMeta _completionStateMeta = const VerificationMeta(
    'completionState',
  );
  @override
  late final GeneratedColumn<String> completionState = GeneratedColumn<String>(
    'completion_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastWatchedAtMeta = const VerificationMeta(
    'lastWatchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWatchedAt =
      GeneratedColumn<DateTime>(
        'last_watched_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _episodeNumberMeta = const VerificationMeta(
    'episodeNumber',
  );
  @override
  late final GeneratedColumn<double> episodeNumber = GeneratedColumn<double>(
    'episode_number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeTitleMeta = const VerificationMeta(
    'episodeTitle',
  );
  @override
  late final GeneratedColumn<String> episodeTitle = GeneratedColumn<String>(
    'episode_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    mediaId,
    episodeId,
    positionSeconds,
    durationSeconds,
    completionState,
    lastWatchedAt,
    episodeNumber,
    episodeTitle,
    thumbnailUrl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_episodeIdMeta);
    }
    if (data.containsKey('position_seconds')) {
      context.handle(
        _positionSecondsMeta,
        positionSeconds.isAcceptableOrUnknown(
          data['position_seconds']!,
          _positionSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionSecondsMeta);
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
    if (data.containsKey('completion_state')) {
      context.handle(
        _completionStateMeta,
        completionState.isAcceptableOrUnknown(
          data['completion_state']!,
          _completionStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completionStateMeta);
    }
    if (data.containsKey('last_watched_at')) {
      context.handle(
        _lastWatchedAtMeta,
        lastWatchedAt.isAcceptableOrUnknown(
          data['last_watched_at']!,
          _lastWatchedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastWatchedAtMeta);
    }
    if (data.containsKey('episode_number')) {
      context.handle(
        _episodeNumberMeta,
        episodeNumber.isAcceptableOrUnknown(
          data['episode_number']!,
          _episodeNumberMeta,
        ),
      );
    }
    if (data.containsKey('episode_title')) {
      context.handle(
        _episodeTitleMeta,
        episodeTitle.isAcceptableOrUnknown(
          data['episode_title']!,
          _episodeTitleMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mediaId, episodeId};
  @override
  WatchProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchProgressData(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      )!,
      positionSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_seconds'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      completionState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completion_state'],
      )!,
      lastWatchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_watched_at'],
      )!,
      episodeNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}episode_number'],
      ),
      episodeTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_title'],
      ),
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      ),
    );
  }

  @override
  $WatchProgressTableTable createAlias(String alias) {
    return $WatchProgressTableTable(attachedDatabase, alias);
  }
}

class WatchProgressData extends DataClass
    implements Insertable<WatchProgressData> {
  /// Flurre-internal media ID.
  final String mediaId;

  /// Flurre-internal episode ID.
  final String episodeId;
  final int positionSeconds;
  final int? durationSeconds;

  /// Serialized [WatchCompletionState] enum name.
  final String completionState;
  final DateTime lastWatchedAt;

  /// Cached metadata for Continue Watching UI (prevents API calls).
  final double? episodeNumber;
  final String? episodeTitle;
  final String? thumbnailUrl;
  const WatchProgressData({
    required this.mediaId,
    required this.episodeId,
    required this.positionSeconds,
    this.durationSeconds,
    required this.completionState,
    required this.lastWatchedAt,
    this.episodeNumber,
    this.episodeTitle,
    this.thumbnailUrl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['episode_id'] = Variable<String>(episodeId);
    map['position_seconds'] = Variable<int>(positionSeconds);
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    map['completion_state'] = Variable<String>(completionState);
    map['last_watched_at'] = Variable<DateTime>(lastWatchedAt);
    if (!nullToAbsent || episodeNumber != null) {
      map['episode_number'] = Variable<double>(episodeNumber);
    }
    if (!nullToAbsent || episodeTitle != null) {
      map['episode_title'] = Variable<String>(episodeTitle);
    }
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    return map;
  }

  WatchProgressTableCompanion toCompanion(bool nullToAbsent) {
    return WatchProgressTableCompanion(
      mediaId: Value(mediaId),
      episodeId: Value(episodeId),
      positionSeconds: Value(positionSeconds),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      completionState: Value(completionState),
      lastWatchedAt: Value(lastWatchedAt),
      episodeNumber: episodeNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeNumber),
      episodeTitle: episodeTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeTitle),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailUrl),
    );
  }

  factory WatchProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchProgressData(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      episodeId: serializer.fromJson<String>(json['episodeId']),
      positionSeconds: serializer.fromJson<int>(json['positionSeconds']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      completionState: serializer.fromJson<String>(json['completionState']),
      lastWatchedAt: serializer.fromJson<DateTime>(json['lastWatchedAt']),
      episodeNumber: serializer.fromJson<double?>(json['episodeNumber']),
      episodeTitle: serializer.fromJson<String?>(json['episodeTitle']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnailUrl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'episodeId': serializer.toJson<String>(episodeId),
      'positionSeconds': serializer.toJson<int>(positionSeconds),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'completionState': serializer.toJson<String>(completionState),
      'lastWatchedAt': serializer.toJson<DateTime>(lastWatchedAt),
      'episodeNumber': serializer.toJson<double?>(episodeNumber),
      'episodeTitle': serializer.toJson<String?>(episodeTitle),
      'thumbnailUrl': serializer.toJson<String?>(thumbnailUrl),
    };
  }

  WatchProgressData copyWith({
    String? mediaId,
    String? episodeId,
    int? positionSeconds,
    Value<int?> durationSeconds = const Value.absent(),
    String? completionState,
    DateTime? lastWatchedAt,
    Value<double?> episodeNumber = const Value.absent(),
    Value<String?> episodeTitle = const Value.absent(),
    Value<String?> thumbnailUrl = const Value.absent(),
  }) => WatchProgressData(
    mediaId: mediaId ?? this.mediaId,
    episodeId: episodeId ?? this.episodeId,
    positionSeconds: positionSeconds ?? this.positionSeconds,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    completionState: completionState ?? this.completionState,
    lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
    episodeNumber: episodeNumber.present
        ? episodeNumber.value
        : this.episodeNumber,
    episodeTitle: episodeTitle.present ? episodeTitle.value : this.episodeTitle,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
  );
  WatchProgressData copyWithCompanion(WatchProgressTableCompanion data) {
    return WatchProgressData(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      positionSeconds: data.positionSeconds.present
          ? data.positionSeconds.value
          : this.positionSeconds,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      completionState: data.completionState.present
          ? data.completionState.value
          : this.completionState,
      lastWatchedAt: data.lastWatchedAt.present
          ? data.lastWatchedAt.value
          : this.lastWatchedAt,
      episodeNumber: data.episodeNumber.present
          ? data.episodeNumber.value
          : this.episodeNumber,
      episodeTitle: data.episodeTitle.present
          ? data.episodeTitle.value
          : this.episodeTitle,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressData(')
          ..write('mediaId: $mediaId, ')
          ..write('episodeId: $episodeId, ')
          ..write('positionSeconds: $positionSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completionState: $completionState, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('episodeTitle: $episodeTitle, ')
          ..write('thumbnailUrl: $thumbnailUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mediaId,
    episodeId,
    positionSeconds,
    durationSeconds,
    completionState,
    lastWatchedAt,
    episodeNumber,
    episodeTitle,
    thumbnailUrl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchProgressData &&
          other.mediaId == this.mediaId &&
          other.episodeId == this.episodeId &&
          other.positionSeconds == this.positionSeconds &&
          other.durationSeconds == this.durationSeconds &&
          other.completionState == this.completionState &&
          other.lastWatchedAt == this.lastWatchedAt &&
          other.episodeNumber == this.episodeNumber &&
          other.episodeTitle == this.episodeTitle &&
          other.thumbnailUrl == this.thumbnailUrl);
}

class WatchProgressTableCompanion extends UpdateCompanion<WatchProgressData> {
  final Value<String> mediaId;
  final Value<String> episodeId;
  final Value<int> positionSeconds;
  final Value<int?> durationSeconds;
  final Value<String> completionState;
  final Value<DateTime> lastWatchedAt;
  final Value<double?> episodeNumber;
  final Value<String?> episodeTitle;
  final Value<String?> thumbnailUrl;
  final Value<int> rowid;
  const WatchProgressTableCompanion({
    this.mediaId = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.positionSeconds = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.completionState = const Value.absent(),
    this.lastWatchedAt = const Value.absent(),
    this.episodeNumber = const Value.absent(),
    this.episodeTitle = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchProgressTableCompanion.insert({
    required String mediaId,
    required String episodeId,
    required int positionSeconds,
    this.durationSeconds = const Value.absent(),
    required String completionState,
    required DateTime lastWatchedAt,
    this.episodeNumber = const Value.absent(),
    this.episodeTitle = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       episodeId = Value(episodeId),
       positionSeconds = Value(positionSeconds),
       completionState = Value(completionState),
       lastWatchedAt = Value(lastWatchedAt);
  static Insertable<WatchProgressData> custom({
    Expression<String>? mediaId,
    Expression<String>? episodeId,
    Expression<int>? positionSeconds,
    Expression<int>? durationSeconds,
    Expression<String>? completionState,
    Expression<DateTime>? lastWatchedAt,
    Expression<double>? episodeNumber,
    Expression<String>? episodeTitle,
    Expression<String>? thumbnailUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (episodeId != null) 'episode_id': episodeId,
      if (positionSeconds != null) 'position_seconds': positionSeconds,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (completionState != null) 'completion_state': completionState,
      if (lastWatchedAt != null) 'last_watched_at': lastWatchedAt,
      if (episodeNumber != null) 'episode_number': episodeNumber,
      if (episodeTitle != null) 'episode_title': episodeTitle,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchProgressTableCompanion copyWith({
    Value<String>? mediaId,
    Value<String>? episodeId,
    Value<int>? positionSeconds,
    Value<int?>? durationSeconds,
    Value<String>? completionState,
    Value<DateTime>? lastWatchedAt,
    Value<double?>? episodeNumber,
    Value<String?>? episodeTitle,
    Value<String?>? thumbnailUrl,
    Value<int>? rowid,
  }) {
    return WatchProgressTableCompanion(
      mediaId: mediaId ?? this.mediaId,
      episodeId: episodeId ?? this.episodeId,
      positionSeconds: positionSeconds ?? this.positionSeconds,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      completionState: completionState ?? this.completionState,
      lastWatchedAt: lastWatchedAt ?? this.lastWatchedAt,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      episodeTitle: episodeTitle ?? this.episodeTitle,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (positionSeconds.present) {
      map['position_seconds'] = Variable<int>(positionSeconds.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (completionState.present) {
      map['completion_state'] = Variable<String>(completionState.value);
    }
    if (lastWatchedAt.present) {
      map['last_watched_at'] = Variable<DateTime>(lastWatchedAt.value);
    }
    if (episodeNumber.present) {
      map['episode_number'] = Variable<double>(episodeNumber.value);
    }
    if (episodeTitle.present) {
      map['episode_title'] = Variable<String>(episodeTitle.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchProgressTableCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('episodeId: $episodeId, ')
          ..write('positionSeconds: $positionSeconds, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('completionState: $completionState, ')
          ..write('lastWatchedAt: $lastWatchedAt, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('episodeTitle: $episodeTitle, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryItemsTableTable extends LibraryItemsTable
    with TableInfo<$LibraryItemsTableTable, LibraryItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryItemsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isInWatchlistMeta = const VerificationMeta(
    'isInWatchlist',
  );
  @override
  late final GeneratedColumn<bool> isInWatchlist = GeneratedColumn<bool>(
    'is_in_watchlist',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_in_watchlist" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  List<GeneratedColumn> get $columns => [
    mediaId,
    addedAt,
    isInWatchlist,
    isFavorite,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('is_in_watchlist')) {
      context.handle(
        _isInWatchlistMeta,
        isInWatchlist.isAcceptableOrUnknown(
          data['is_in_watchlist']!,
          _isInWatchlistMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {mediaId};
  @override
  LibraryItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryItemData(
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      isInWatchlist: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_in_watchlist'],
      )!,
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LibraryItemsTableTable createAlias(String alias) {
    return $LibraryItemsTableTable(attachedDatabase, alias);
  }
}

class LibraryItemData extends DataClass implements Insertable<LibraryItemData> {
  /// Flurre-internal media ID. One row per media item.
  final String mediaId;

  /// UTC timestamp when this item was added to the library.
  final DateTime addedAt;
  final bool isInWatchlist;
  final bool isFavorite;

  /// UTC timestamp of the last state change.
  final DateTime updatedAt;
  const LibraryItemData({
    required this.mediaId,
    required this.addedAt,
    required this.isInWatchlist,
    required this.isFavorite,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['media_id'] = Variable<String>(mediaId);
    map['added_at'] = Variable<DateTime>(addedAt);
    map['is_in_watchlist'] = Variable<bool>(isInWatchlist);
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LibraryItemsTableCompanion toCompanion(bool nullToAbsent) {
    return LibraryItemsTableCompanion(
      mediaId: Value(mediaId),
      addedAt: Value(addedAt),
      isInWatchlist: Value(isInWatchlist),
      isFavorite: Value(isFavorite),
      updatedAt: Value(updatedAt),
    );
  }

  factory LibraryItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryItemData(
      mediaId: serializer.fromJson<String>(json['mediaId']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      isInWatchlist: serializer.fromJson<bool>(json['isInWatchlist']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mediaId': serializer.toJson<String>(mediaId),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'isInWatchlist': serializer.toJson<bool>(isInWatchlist),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LibraryItemData copyWith({
    String? mediaId,
    DateTime? addedAt,
    bool? isInWatchlist,
    bool? isFavorite,
    DateTime? updatedAt,
  }) => LibraryItemData(
    mediaId: mediaId ?? this.mediaId,
    addedAt: addedAt ?? this.addedAt,
    isInWatchlist: isInWatchlist ?? this.isInWatchlist,
    isFavorite: isFavorite ?? this.isFavorite,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LibraryItemData copyWithCompanion(LibraryItemsTableCompanion data) {
    return LibraryItemData(
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      isInWatchlist: data.isInWatchlist.present
          ? data.isInWatchlist.value
          : this.isInWatchlist,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryItemData(')
          ..write('mediaId: $mediaId, ')
          ..write('addedAt: $addedAt, ')
          ..write('isInWatchlist: $isInWatchlist, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(mediaId, addedAt, isInWatchlist, isFavorite, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryItemData &&
          other.mediaId == this.mediaId &&
          other.addedAt == this.addedAt &&
          other.isInWatchlist == this.isInWatchlist &&
          other.isFavorite == this.isFavorite &&
          other.updatedAt == this.updatedAt);
}

class LibraryItemsTableCompanion extends UpdateCompanion<LibraryItemData> {
  final Value<String> mediaId;
  final Value<DateTime> addedAt;
  final Value<bool> isInWatchlist;
  final Value<bool> isFavorite;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LibraryItemsTableCompanion({
    this.mediaId = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.isInWatchlist = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryItemsTableCompanion.insert({
    required String mediaId,
    required DateTime addedAt,
    this.isInWatchlist = const Value.absent(),
    this.isFavorite = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : mediaId = Value(mediaId),
       addedAt = Value(addedAt),
       updatedAt = Value(updatedAt);
  static Insertable<LibraryItemData> custom({
    Expression<String>? mediaId,
    Expression<DateTime>? addedAt,
    Expression<bool>? isInWatchlist,
    Expression<bool>? isFavorite,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mediaId != null) 'media_id': mediaId,
      if (addedAt != null) 'added_at': addedAt,
      if (isInWatchlist != null) 'is_in_watchlist': isInWatchlist,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryItemsTableCompanion copyWith({
    Value<String>? mediaId,
    Value<DateTime>? addedAt,
    Value<bool>? isInWatchlist,
    Value<bool>? isFavorite,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LibraryItemsTableCompanion(
      mediaId: mediaId ?? this.mediaId,
      addedAt: addedAt ?? this.addedAt,
      isInWatchlist: isInWatchlist ?? this.isInWatchlist,
      isFavorite: isFavorite ?? this.isFavorite,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (isInWatchlist.present) {
      map['is_in_watchlist'] = Variable<bool>(isInWatchlist.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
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
    return (StringBuffer('LibraryItemsTableCompanion(')
          ..write('mediaId: $mediaId, ')
          ..write('addedAt: $addedAt, ')
          ..write('isInWatchlist: $isInWatchlist, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProviderPreferencesTableTable extends ProviderPreferencesTable
    with TableInfo<$ProviderPreferencesTableTable, ProviderPreferenceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProviderPreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryProviderIdMeta = const VerificationMeta(
    'primaryProviderId',
  );
  @override
  late final GeneratedColumn<String> primaryProviderId =
      GeneratedColumn<String>(
        'primary_provider_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _secondaryProviderIdsMeta =
      const VerificationMeta('secondaryProviderIds');
  @override
  late final GeneratedColumn<String> secondaryProviderIds =
      GeneratedColumn<String>(
        'secondary_provider_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _fallbackProviderIdsMeta =
      const VerificationMeta('fallbackProviderIds');
  @override
  late final GeneratedColumn<String> fallbackProviderIds =
      GeneratedColumn<String>(
        'fallback_provider_ids',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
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
  List<GeneratedColumn> get $columns => [
    feature,
    primaryProviderId,
    secondaryProviderIds,
    fallbackProviderIds,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'provider_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProviderPreferenceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('primary_provider_id')) {
      context.handle(
        _primaryProviderIdMeta,
        primaryProviderId.isAcceptableOrUnknown(
          data['primary_provider_id']!,
          _primaryProviderIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryProviderIdMeta);
    }
    if (data.containsKey('secondary_provider_ids')) {
      context.handle(
        _secondaryProviderIdsMeta,
        secondaryProviderIds.isAcceptableOrUnknown(
          data['secondary_provider_ids']!,
          _secondaryProviderIdsMeta,
        ),
      );
    }
    if (data.containsKey('fallback_provider_ids')) {
      context.handle(
        _fallbackProviderIdsMeta,
        fallbackProviderIds.isAcceptableOrUnknown(
          data['fallback_provider_ids']!,
          _fallbackProviderIdsMeta,
        ),
      );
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
  Set<GeneratedColumn> get $primaryKey => {feature};
  @override
  ProviderPreferenceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProviderPreferenceData(
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      primaryProviderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_provider_id'],
      )!,
      secondaryProviderIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_provider_ids'],
      )!,
      fallbackProviderIds: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fallback_provider_ids'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProviderPreferencesTableTable createAlias(String alias) {
    return $ProviderPreferencesTableTable(attachedDatabase, alias);
  }
}

class ProviderPreferenceData extends DataClass
    implements Insertable<ProviderPreferenceData> {
  /// Feature context key, e.g. 'search', 'metadata', 'recommendations'.
  /// One row per feature. Acts as the primary key.
  final String feature;
  final String primaryProviderId;

  /// JSON-encoded ordered list of secondary provider IDs.
  final String secondaryProviderIds;

  /// JSON-encoded ordered list of fallback provider IDs.
  final String fallbackProviderIds;
  final DateTime updatedAt;
  const ProviderPreferenceData({
    required this.feature,
    required this.primaryProviderId,
    required this.secondaryProviderIds,
    required this.fallbackProviderIds,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['feature'] = Variable<String>(feature);
    map['primary_provider_id'] = Variable<String>(primaryProviderId);
    map['secondary_provider_ids'] = Variable<String>(secondaryProviderIds);
    map['fallback_provider_ids'] = Variable<String>(fallbackProviderIds);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProviderPreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return ProviderPreferencesTableCompanion(
      feature: Value(feature),
      primaryProviderId: Value(primaryProviderId),
      secondaryProviderIds: Value(secondaryProviderIds),
      fallbackProviderIds: Value(fallbackProviderIds),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProviderPreferenceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProviderPreferenceData(
      feature: serializer.fromJson<String>(json['feature']),
      primaryProviderId: serializer.fromJson<String>(json['primaryProviderId']),
      secondaryProviderIds: serializer.fromJson<String>(
        json['secondaryProviderIds'],
      ),
      fallbackProviderIds: serializer.fromJson<String>(
        json['fallbackProviderIds'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'feature': serializer.toJson<String>(feature),
      'primaryProviderId': serializer.toJson<String>(primaryProviderId),
      'secondaryProviderIds': serializer.toJson<String>(secondaryProviderIds),
      'fallbackProviderIds': serializer.toJson<String>(fallbackProviderIds),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProviderPreferenceData copyWith({
    String? feature,
    String? primaryProviderId,
    String? secondaryProviderIds,
    String? fallbackProviderIds,
    DateTime? updatedAt,
  }) => ProviderPreferenceData(
    feature: feature ?? this.feature,
    primaryProviderId: primaryProviderId ?? this.primaryProviderId,
    secondaryProviderIds: secondaryProviderIds ?? this.secondaryProviderIds,
    fallbackProviderIds: fallbackProviderIds ?? this.fallbackProviderIds,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProviderPreferenceData copyWithCompanion(
    ProviderPreferencesTableCompanion data,
  ) {
    return ProviderPreferenceData(
      feature: data.feature.present ? data.feature.value : this.feature,
      primaryProviderId: data.primaryProviderId.present
          ? data.primaryProviderId.value
          : this.primaryProviderId,
      secondaryProviderIds: data.secondaryProviderIds.present
          ? data.secondaryProviderIds.value
          : this.secondaryProviderIds,
      fallbackProviderIds: data.fallbackProviderIds.present
          ? data.fallbackProviderIds.value
          : this.fallbackProviderIds,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProviderPreferenceData(')
          ..write('feature: $feature, ')
          ..write('primaryProviderId: $primaryProviderId, ')
          ..write('secondaryProviderIds: $secondaryProviderIds, ')
          ..write('fallbackProviderIds: $fallbackProviderIds, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    feature,
    primaryProviderId,
    secondaryProviderIds,
    fallbackProviderIds,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProviderPreferenceData &&
          other.feature == this.feature &&
          other.primaryProviderId == this.primaryProviderId &&
          other.secondaryProviderIds == this.secondaryProviderIds &&
          other.fallbackProviderIds == this.fallbackProviderIds &&
          other.updatedAt == this.updatedAt);
}

class ProviderPreferencesTableCompanion
    extends UpdateCompanion<ProviderPreferenceData> {
  final Value<String> feature;
  final Value<String> primaryProviderId;
  final Value<String> secondaryProviderIds;
  final Value<String> fallbackProviderIds;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProviderPreferencesTableCompanion({
    this.feature = const Value.absent(),
    this.primaryProviderId = const Value.absent(),
    this.secondaryProviderIds = const Value.absent(),
    this.fallbackProviderIds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProviderPreferencesTableCompanion.insert({
    required String feature,
    required String primaryProviderId,
    this.secondaryProviderIds = const Value.absent(),
    this.fallbackProviderIds = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : feature = Value(feature),
       primaryProviderId = Value(primaryProviderId),
       updatedAt = Value(updatedAt);
  static Insertable<ProviderPreferenceData> custom({
    Expression<String>? feature,
    Expression<String>? primaryProviderId,
    Expression<String>? secondaryProviderIds,
    Expression<String>? fallbackProviderIds,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (feature != null) 'feature': feature,
      if (primaryProviderId != null) 'primary_provider_id': primaryProviderId,
      if (secondaryProviderIds != null)
        'secondary_provider_ids': secondaryProviderIds,
      if (fallbackProviderIds != null)
        'fallback_provider_ids': fallbackProviderIds,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProviderPreferencesTableCompanion copyWith({
    Value<String>? feature,
    Value<String>? primaryProviderId,
    Value<String>? secondaryProviderIds,
    Value<String>? fallbackProviderIds,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProviderPreferencesTableCompanion(
      feature: feature ?? this.feature,
      primaryProviderId: primaryProviderId ?? this.primaryProviderId,
      secondaryProviderIds: secondaryProviderIds ?? this.secondaryProviderIds,
      fallbackProviderIds: fallbackProviderIds ?? this.fallbackProviderIds,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (primaryProviderId.present) {
      map['primary_provider_id'] = Variable<String>(primaryProviderId.value);
    }
    if (secondaryProviderIds.present) {
      map['secondary_provider_ids'] = Variable<String>(
        secondaryProviderIds.value,
      );
    }
    if (fallbackProviderIds.present) {
      map['fallback_provider_ids'] = Variable<String>(
        fallbackProviderIds.value,
      );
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
    return (StringBuffer('ProviderPreferencesTableCompanion(')
          ..write('feature: $feature, ')
          ..write('primaryProviderId: $primaryProviderId, ')
          ..write('secondaryProviderIds: $secondaryProviderIds, ')
          ..write('fallbackProviderIds: $fallbackProviderIds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MetadataCacheEntriesTableTable extends MetadataCacheEntriesTable
    with TableInfo<$MetadataCacheEntriesTableTable, MetadataCacheEntryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MetadataCacheEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerIdMeta = const VerificationMeta(
    'providerId',
  );
  @override
  late final GeneratedColumn<String> providerId = GeneratedColumn<String>(
    'provider_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cachedAtMeta = const VerificationMeta(
    'cachedAt',
  );
  @override
  late final GeneratedColumn<DateTime> cachedAt = GeneratedColumn<DateTime>(
    'cached_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    entityType,
    entityId,
    providerId,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'metadata_cache_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MetadataCacheEntryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('provider_id')) {
      context.handle(
        _providerIdMeta,
        providerId.isAcceptableOrUnknown(data['provider_id']!, _providerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_providerIdMeta);
    }
    if (data.containsKey('cached_at')) {
      context.handle(
        _cachedAtMeta,
        cachedAt.isAcceptableOrUnknown(data['cached_at']!, _cachedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_cachedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityType, entityId, providerId};
  @override
  MetadataCacheEntryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MetadataCacheEntryData(
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      providerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_id'],
      )!,
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $MetadataCacheEntriesTableTable createAlias(String alias) {
    return $MetadataCacheEntriesTableTable(attachedDatabase, alias);
  }
}

class MetadataCacheEntryData extends DataClass
    implements Insertable<MetadataCacheEntryData> {
  /// Entity kind: 'media', 'season', 'episode', or a logical
  /// collection key such as 'trending'.
  final String entityType;

  /// Flurre-internal entity ID, or a logical collection key.
  final String entityId;

  /// The provider that supplied the cached data.
  final String providerId;

  /// UTC timestamp of the last successful fetch from this provider.
  final DateTime cachedAt;
  const MetadataCacheEntryData({
    required this.entityType,
    required this.entityId,
    required this.providerId,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['provider_id'] = Variable<String>(providerId);
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  MetadataCacheEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return MetadataCacheEntriesTableCompanion(
      entityType: Value(entityType),
      entityId: Value(entityId),
      providerId: Value(providerId),
      cachedAt: Value(cachedAt),
    );
  }

  factory MetadataCacheEntryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MetadataCacheEntryData(
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      providerId: serializer.fromJson<String>(json['providerId']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'providerId': serializer.toJson<String>(providerId),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  MetadataCacheEntryData copyWith({
    String? entityType,
    String? entityId,
    String? providerId,
    DateTime? cachedAt,
  }) => MetadataCacheEntryData(
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    providerId: providerId ?? this.providerId,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  MetadataCacheEntryData copyWithCompanion(
    MetadataCacheEntriesTableCompanion data,
  ) {
    return MetadataCacheEntryData(
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      providerId: data.providerId.present
          ? data.providerId.value
          : this.providerId,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MetadataCacheEntryData(')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('providerId: $providerId, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entityType, entityId, providerId, cachedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MetadataCacheEntryData &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.providerId == this.providerId &&
          other.cachedAt == this.cachedAt);
}

class MetadataCacheEntriesTableCompanion
    extends UpdateCompanion<MetadataCacheEntryData> {
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<String> providerId;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const MetadataCacheEntriesTableCompanion({
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.providerId = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MetadataCacheEntriesTableCompanion.insert({
    required String entityType,
    required String entityId,
    required String providerId,
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : entityType = Value(entityType),
       entityId = Value(entityId),
       providerId = Value(providerId),
       cachedAt = Value(cachedAt);
  static Insertable<MetadataCacheEntryData> custom({
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<String>? providerId,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (providerId != null) 'provider_id': providerId,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MetadataCacheEntriesTableCompanion copyWith({
    Value<String>? entityType,
    Value<String>? entityId,
    Value<String>? providerId,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return MetadataCacheEntriesTableCompanion(
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      providerId: providerId ?? this.providerId,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (providerId.present) {
      map['provider_id'] = Variable<String>(providerId.value);
    }
    if (cachedAt.present) {
      map['cached_at'] = Variable<DateTime>(cachedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MetadataCacheEntriesTableCompanion(')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('providerId: $providerId, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistsTableTable extends PlaylistsTable
    with TableInfo<$PlaylistsTableTable, PlaylistData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _providerPlaylistIdMeta =
      const VerificationMeta('providerPlaylistId');
  @override
  late final GeneratedColumn<String> providerPlaylistId =
      GeneratedColumn<String>(
        'provider_playlist_id',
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    provider,
    providerPlaylistId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistData> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('provider_playlist_id')) {
      context.handle(
        _providerPlaylistIdMeta,
        providerPlaylistId.isAcceptableOrUnknown(
          data['provider_playlist_id']!,
          _providerPlaylistIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_providerPlaylistIdMeta);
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
  PlaylistData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      providerPlaylistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider_playlist_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlaylistsTableTable createAlias(String alias) {
    return $PlaylistsTableTable(attachedDatabase, alias);
  }
}

class PlaylistData extends DataClass implements Insertable<PlaylistData> {
  /// Stable Flurre-internal playlist ID (e.g. 'crunchyroll:1234').
  final String id;

  /// User-defined name of the playlist.
  final String name;

  /// Optional description.
  final String? description;

  /// The provider this playlist originated from (e.g. 'crunchyroll').
  final String provider;

  /// The provider's original ID for this playlist.
  final String providerPlaylistId;

  /// Last modification date.
  final DateTime updatedAt;
  const PlaylistData({
    required this.id,
    required this.name,
    this.description,
    required this.provider,
    required this.providerPlaylistId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['provider'] = Variable<String>(provider);
    map['provider_playlist_id'] = Variable<String>(providerPlaylistId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlaylistsTableCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsTableCompanion(
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      provider: Value(provider),
      providerPlaylistId: Value(providerPlaylistId),
      updatedAt: Value(updatedAt),
    );
  }

  factory PlaylistData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistData(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      provider: serializer.fromJson<String>(json['provider']),
      providerPlaylistId: serializer.fromJson<String>(
        json['providerPlaylistId'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'provider': serializer.toJson<String>(provider),
      'providerPlaylistId': serializer.toJson<String>(providerPlaylistId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PlaylistData copyWith({
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    String? provider,
    String? providerPlaylistId,
    DateTime? updatedAt,
  }) => PlaylistData(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    provider: provider ?? this.provider,
    providerPlaylistId: providerPlaylistId ?? this.providerPlaylistId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PlaylistData copyWithCompanion(PlaylistsTableCompanion data) {
    return PlaylistData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      provider: data.provider.present ? data.provider.value : this.provider,
      providerPlaylistId: data.providerPlaylistId.present
          ? data.providerPlaylistId.value
          : this.providerPlaylistId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('provider: $provider, ')
          ..write('providerPlaylistId: $providerPlaylistId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    provider,
    providerPlaylistId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistData &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.provider == this.provider &&
          other.providerPlaylistId == this.providerPlaylistId &&
          other.updatedAt == this.updatedAt);
}

class PlaylistsTableCompanion extends UpdateCompanion<PlaylistData> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> provider;
  final Value<String> providerPlaylistId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlaylistsTableCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.provider = const Value.absent(),
    this.providerPlaylistId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsTableCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    required String provider,
    required String providerPlaylistId,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       provider = Value(provider),
       providerPlaylistId = Value(providerPlaylistId),
       updatedAt = Value(updatedAt);
  static Insertable<PlaylistData> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? provider,
    Expression<String>? providerPlaylistId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (provider != null) 'provider': provider,
      if (providerPlaylistId != null)
        'provider_playlist_id': providerPlaylistId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsTableCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? provider,
    Value<String>? providerPlaylistId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlaylistsTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      provider: provider ?? this.provider,
      providerPlaylistId: providerPlaylistId ?? this.providerPlaylistId,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (providerPlaylistId.present) {
      map['provider_playlist_id'] = Variable<String>(providerPlaylistId.value);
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
    return (StringBuffer('PlaylistsTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('provider: $provider, ')
          ..write('providerPlaylistId: $providerPlaylistId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistItemsTableTable extends PlaylistItemsTable
    with TableInfo<$PlaylistItemsTableTable, PlaylistItemData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistItemsTableTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playlistIdMeta = const VerificationMeta(
    'playlistId',
  );
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
    'playlist_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaIdMeta = const VerificationMeta(
    'mediaId',
  );
  @override
  late final GeneratedColumn<String> mediaId = GeneratedColumn<String>(
    'media_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playlistId,
    mediaId,
    position,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaylistItemData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
        _playlistIdMeta,
        playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('media_id')) {
      context.handle(
        _mediaIdMeta,
        mediaId.isAcceptableOrUnknown(data['media_id']!, _mediaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistItemData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistItemData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playlistId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}playlist_id'],
      )!,
      mediaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $PlaylistItemsTableTable createAlias(String alias) {
    return $PlaylistItemsTableTable(attachedDatabase, alias);
  }
}

class PlaylistItemData extends DataClass
    implements Insertable<PlaylistItemData> {
  /// Auto-incrementing primary key for the many-to-many relationship.
  final int id;

  /// Reference to the playlist.
  final String playlistId;

  /// Reference to the canonical media.
  final String mediaId;

  /// 0-indexed position within the playlist, if ordered.
  final int position;

  /// When this item was added or synced.
  final DateTime addedAt;
  const PlaylistItemData({
    required this.id,
    required this.playlistId,
    required this.mediaId,
    required this.position,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['playlist_id'] = Variable<String>(playlistId);
    map['media_id'] = Variable<String>(mediaId);
    map['position'] = Variable<int>(position);
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  PlaylistItemsTableCompanion toCompanion(bool nullToAbsent) {
    return PlaylistItemsTableCompanion(
      id: Value(id),
      playlistId: Value(playlistId),
      mediaId: Value(mediaId),
      position: Value(position),
      addedAt: Value(addedAt),
    );
  }

  factory PlaylistItemData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistItemData(
      id: serializer.fromJson<int>(json['id']),
      playlistId: serializer.fromJson<String>(json['playlistId']),
      mediaId: serializer.fromJson<String>(json['mediaId']),
      position: serializer.fromJson<int>(json['position']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playlistId': serializer.toJson<String>(playlistId),
      'mediaId': serializer.toJson<String>(mediaId),
      'position': serializer.toJson<int>(position),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  PlaylistItemData copyWith({
    int? id,
    String? playlistId,
    String? mediaId,
    int? position,
    DateTime? addedAt,
  }) => PlaylistItemData(
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    mediaId: mediaId ?? this.mediaId,
    position: position ?? this.position,
    addedAt: addedAt ?? this.addedAt,
  );
  PlaylistItemData copyWithCompanion(PlaylistItemsTableCompanion data) {
    return PlaylistItemData(
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present
          ? data.playlistId.value
          : this.playlistId,
      mediaId: data.mediaId.present ? data.mediaId.value : this.mediaId,
      position: data.position.present ? data.position.value : this.position,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemData(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, playlistId, mediaId, position, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistItemData &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.mediaId == this.mediaId &&
          other.position == this.position &&
          other.addedAt == this.addedAt);
}

class PlaylistItemsTableCompanion extends UpdateCompanion<PlaylistItemData> {
  final Value<int> id;
  final Value<String> playlistId;
  final Value<String> mediaId;
  final Value<int> position;
  final Value<DateTime> addedAt;
  const PlaylistItemsTableCompanion({
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.mediaId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedAt = const Value.absent(),
  });
  PlaylistItemsTableCompanion.insert({
    this.id = const Value.absent(),
    required String playlistId,
    required String mediaId,
    required int position,
    required DateTime addedAt,
  }) : playlistId = Value(playlistId),
       mediaId = Value(mediaId),
       position = Value(position),
       addedAt = Value(addedAt);
  static Insertable<PlaylistItemData> custom({
    Expression<int>? id,
    Expression<String>? playlistId,
    Expression<String>? mediaId,
    Expression<int>? position,
    Expression<DateTime>? addedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (mediaId != null) 'media_id': mediaId,
      if (position != null) 'position': position,
      if (addedAt != null) 'added_at': addedAt,
    });
  }

  PlaylistItemsTableCompanion copyWith({
    Value<int>? id,
    Value<String>? playlistId,
    Value<String>? mediaId,
    Value<int>? position,
    Value<DateTime>? addedAt,
  }) {
    return PlaylistItemsTableCompanion(
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      mediaId: mediaId ?? this.mediaId,
      position: position ?? this.position,
      addedAt: addedAt ?? this.addedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (mediaId.present) {
      map['media_id'] = Variable<String>(mediaId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemsTableCompanion(')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('mediaId: $mediaId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MediaCacheTableTable mediaCacheTable = $MediaCacheTableTable(
    this,
  );
  late final $ProviderIdsTableTable providerIdsTable = $ProviderIdsTableTable(
    this,
  );
  late final $ArtworksTableTable artworksTable = $ArtworksTableTable(this);
  late final $SeasonsTableTable seasonsTable = $SeasonsTableTable(this);
  late final $EpisodesTableTable episodesTable = $EpisodesTableTable(this);
  late final $WatchProgressTableTable watchProgressTable =
      $WatchProgressTableTable(this);
  late final $LibraryItemsTableTable libraryItemsTable =
      $LibraryItemsTableTable(this);
  late final $ProviderPreferencesTableTable providerPreferencesTable =
      $ProviderPreferencesTableTable(this);
  late final $MetadataCacheEntriesTableTable metadataCacheEntriesTable =
      $MetadataCacheEntriesTableTable(this);
  late final $PlaylistsTableTable playlistsTable = $PlaylistsTableTable(this);
  late final $PlaylistItemsTableTable playlistItemsTable =
      $PlaylistItemsTableTable(this);
  late final MediaDao mediaDao = MediaDao(this as AppDatabase);
  late final SeasonDao seasonDao = SeasonDao(this as AppDatabase);
  late final WatchProgressDao watchProgressDao = WatchProgressDao(
    this as AppDatabase,
  );
  late final LibraryDao libraryDao = LibraryDao(this as AppDatabase);
  late final ProviderPreferenceDao providerPreferenceDao =
      ProviderPreferenceDao(this as AppDatabase);
  late final MetadataCacheDao metadataCacheDao = MetadataCacheDao(
    this as AppDatabase,
  );
  late final PlaylistDao playlistDao = PlaylistDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    mediaCacheTable,
    providerIdsTable,
    artworksTable,
    seasonsTable,
    episodesTable,
    watchProgressTable,
    libraryItemsTable,
    providerPreferencesTable,
    metadataCacheEntriesTable,
    playlistsTable,
    playlistItemsTable,
  ];
}

typedef $$MediaCacheTableTableCreateCompanionBuilder =
    MediaCacheTableCompanion Function({
      required String id,
      required String title,
      Value<String> alternateTitles,
      Value<String?> description,
      Value<String> genres,
      Value<int?> releaseYear,
      Value<String?> status,
      Value<double?> ratingValue,
      Value<double?> ratingScale,
      Value<double?> ratingNormalizedValue,
      Value<String?> ratingSource,
      Value<int?> totalEpisodeCount,
      required DateTime cachedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$MediaCacheTableTableUpdateCompanionBuilder =
    MediaCacheTableCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> alternateTitles,
      Value<String?> description,
      Value<String> genres,
      Value<int?> releaseYear,
      Value<String?> status,
      Value<double?> ratingValue,
      Value<double?> ratingScale,
      Value<double?> ratingNormalizedValue,
      Value<String?> ratingSource,
      Value<int?> totalEpisodeCount,
      Value<DateTime> cachedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MediaCacheTableTableFilterComposer
    extends Composer<_$AppDatabase, $MediaCacheTableTable> {
  $$MediaCacheTableTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alternateTitles => $composableBuilder(
    column: $table.alternateTitles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratingValue => $composableBuilder(
    column: $table.ratingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratingScale => $composableBuilder(
    column: $table.ratingScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratingNormalizedValue => $composableBuilder(
    column: $table.ratingNormalizedValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ratingSource => $composableBuilder(
    column: $table.ratingSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalEpisodeCount => $composableBuilder(
    column: $table.totalEpisodeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MediaCacheTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MediaCacheTableTable> {
  $$MediaCacheTableTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alternateTitles => $composableBuilder(
    column: $table.alternateTitles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratingValue => $composableBuilder(
    column: $table.ratingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratingScale => $composableBuilder(
    column: $table.ratingScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratingNormalizedValue => $composableBuilder(
    column: $table.ratingNormalizedValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ratingSource => $composableBuilder(
    column: $table.ratingSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalEpisodeCount => $composableBuilder(
    column: $table.totalEpisodeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaCacheTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MediaCacheTableTable> {
  $$MediaCacheTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get alternateTitles => $composableBuilder(
    column: $table.alternateTitles,
    builder: (column) => column,
  );

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get ratingValue => $composableBuilder(
    column: $table.ratingValue,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ratingScale => $composableBuilder(
    column: $table.ratingScale,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ratingNormalizedValue => $composableBuilder(
    column: $table.ratingNormalizedValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ratingSource => $composableBuilder(
    column: $table.ratingSource,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalEpisodeCount => $composableBuilder(
    column: $table.totalEpisodeCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MediaCacheTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MediaCacheTableTable,
          MediaCacheData,
          $$MediaCacheTableTableFilterComposer,
          $$MediaCacheTableTableOrderingComposer,
          $$MediaCacheTableTableAnnotationComposer,
          $$MediaCacheTableTableCreateCompanionBuilder,
          $$MediaCacheTableTableUpdateCompanionBuilder,
          (
            MediaCacheData,
            BaseReferences<
              _$AppDatabase,
              $MediaCacheTableTable,
              MediaCacheData
            >,
          ),
          MediaCacheData,
          PrefetchHooks Function()
        > {
  $$MediaCacheTableTableTableManager(
    _$AppDatabase db,
    $MediaCacheTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaCacheTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaCacheTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaCacheTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> alternateTitles = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<double?> ratingValue = const Value.absent(),
                Value<double?> ratingScale = const Value.absent(),
                Value<double?> ratingNormalizedValue = const Value.absent(),
                Value<String?> ratingSource = const Value.absent(),
                Value<int?> totalEpisodeCount = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaCacheTableCompanion(
                id: id,
                title: title,
                alternateTitles: alternateTitles,
                description: description,
                genres: genres,
                releaseYear: releaseYear,
                status: status,
                ratingValue: ratingValue,
                ratingScale: ratingScale,
                ratingNormalizedValue: ratingNormalizedValue,
                ratingSource: ratingSource,
                totalEpisodeCount: totalEpisodeCount,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                Value<String> alternateTitles = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<double?> ratingValue = const Value.absent(),
                Value<double?> ratingScale = const Value.absent(),
                Value<double?> ratingNormalizedValue = const Value.absent(),
                Value<String?> ratingSource = const Value.absent(),
                Value<int?> totalEpisodeCount = const Value.absent(),
                required DateTime cachedAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaCacheTableCompanion.insert(
                id: id,
                title: title,
                alternateTitles: alternateTitles,
                description: description,
                genres: genres,
                releaseYear: releaseYear,
                status: status,
                ratingValue: ratingValue,
                ratingScale: ratingScale,
                ratingNormalizedValue: ratingNormalizedValue,
                ratingSource: ratingSource,
                totalEpisodeCount: totalEpisodeCount,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MediaCacheTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MediaCacheTableTable,
      MediaCacheData,
      $$MediaCacheTableTableFilterComposer,
      $$MediaCacheTableTableOrderingComposer,
      $$MediaCacheTableTableAnnotationComposer,
      $$MediaCacheTableTableCreateCompanionBuilder,
      $$MediaCacheTableTableUpdateCompanionBuilder,
      (
        MediaCacheData,
        BaseReferences<_$AppDatabase, $MediaCacheTableTable, MediaCacheData>,
      ),
      MediaCacheData,
      PrefetchHooks Function()
    >;
typedef $$ProviderIdsTableTableCreateCompanionBuilder =
    ProviderIdsTableCompanion Function({
      Value<int> rowId,
      required String entityType,
      required String entityId,
      required String provider,
      required String providerSpecificId,
      Value<String?> url,
    });
typedef $$ProviderIdsTableTableUpdateCompanionBuilder =
    ProviderIdsTableCompanion Function({
      Value<int> rowId,
      Value<String> entityType,
      Value<String> entityId,
      Value<String> provider,
      Value<String> providerSpecificId,
      Value<String?> url,
    });

class $$ProviderIdsTableTableFilterComposer
    extends Composer<_$AppDatabase, $ProviderIdsTableTable> {
  $$ProviderIdsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerSpecificId => $composableBuilder(
    column: $table.providerSpecificId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProviderIdsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ProviderIdsTableTable> {
  $$ProviderIdsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerSpecificId => $composableBuilder(
    column: $table.providerSpecificId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProviderIdsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProviderIdsTableTable> {
  $$ProviderIdsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get providerSpecificId => $composableBuilder(
    column: $table.providerSpecificId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);
}

class $$ProviderIdsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProviderIdsTableTable,
          ProviderIdData,
          $$ProviderIdsTableTableFilterComposer,
          $$ProviderIdsTableTableOrderingComposer,
          $$ProviderIdsTableTableAnnotationComposer,
          $$ProviderIdsTableTableCreateCompanionBuilder,
          $$ProviderIdsTableTableUpdateCompanionBuilder,
          (
            ProviderIdData,
            BaseReferences<
              _$AppDatabase,
              $ProviderIdsTableTable,
              ProviderIdData
            >,
          ),
          ProviderIdData,
          PrefetchHooks Function()
        > {
  $$ProviderIdsTableTableTableManager(
    _$AppDatabase db,
    $ProviderIdsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProviderIdsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProviderIdsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProviderIdsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> providerSpecificId = const Value.absent(),
                Value<String?> url = const Value.absent(),
              }) => ProviderIdsTableCompanion(
                rowId: rowId,
                entityType: entityType,
                entityId: entityId,
                provider: provider,
                providerSpecificId: providerSpecificId,
                url: url,
              ),
          createCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                required String entityType,
                required String entityId,
                required String provider,
                required String providerSpecificId,
                Value<String?> url = const Value.absent(),
              }) => ProviderIdsTableCompanion.insert(
                rowId: rowId,
                entityType: entityType,
                entityId: entityId,
                provider: provider,
                providerSpecificId: providerSpecificId,
                url: url,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProviderIdsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProviderIdsTableTable,
      ProviderIdData,
      $$ProviderIdsTableTableFilterComposer,
      $$ProviderIdsTableTableOrderingComposer,
      $$ProviderIdsTableTableAnnotationComposer,
      $$ProviderIdsTableTableCreateCompanionBuilder,
      $$ProviderIdsTableTableUpdateCompanionBuilder,
      (
        ProviderIdData,
        BaseReferences<_$AppDatabase, $ProviderIdsTableTable, ProviderIdData>,
      ),
      ProviderIdData,
      PrefetchHooks Function()
    >;
typedef $$ArtworksTableTableCreateCompanionBuilder =
    ArtworksTableCompanion Function({
      Value<int> rowId,
      required String mediaId,
      required String type,
      required String source,
      Value<int?> width,
      Value<int?> height,
      Value<String?> providerHint,
    });
typedef $$ArtworksTableTableUpdateCompanionBuilder =
    ArtworksTableCompanion Function({
      Value<int> rowId,
      Value<String> mediaId,
      Value<String> type,
      Value<String> source,
      Value<int?> width,
      Value<int?> height,
      Value<String?> providerHint,
    });

class $$ArtworksTableTableFilterComposer
    extends Composer<_$AppDatabase, $ArtworksTableTable> {
  $$ArtworksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerHint => $composableBuilder(
    column: $table.providerHint,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArtworksTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtworksTableTable> {
  $$ArtworksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rowId => $composableBuilder(
    column: $table.rowId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerHint => $composableBuilder(
    column: $table.providerHint,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtworksTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtworksTableTable> {
  $$ArtworksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<String> get providerHint => $composableBuilder(
    column: $table.providerHint,
    builder: (column) => column,
  );
}

class $$ArtworksTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtworksTableTable,
          ArtworkData,
          $$ArtworksTableTableFilterComposer,
          $$ArtworksTableTableOrderingComposer,
          $$ArtworksTableTableAnnotationComposer,
          $$ArtworksTableTableCreateCompanionBuilder,
          $$ArtworksTableTableUpdateCompanionBuilder,
          (
            ArtworkData,
            BaseReferences<_$AppDatabase, $ArtworksTableTable, ArtworkData>,
          ),
          ArtworkData,
          PrefetchHooks Function()
        > {
  $$ArtworksTableTableTableManager(_$AppDatabase db, $ArtworksTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtworksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ArtworksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ArtworksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> providerHint = const Value.absent(),
              }) => ArtworksTableCompanion(
                rowId: rowId,
                mediaId: mediaId,
                type: type,
                source: source,
                width: width,
                height: height,
                providerHint: providerHint,
              ),
          createCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                required String mediaId,
                required String type,
                required String source,
                Value<int?> width = const Value.absent(),
                Value<int?> height = const Value.absent(),
                Value<String?> providerHint = const Value.absent(),
              }) => ArtworksTableCompanion.insert(
                rowId: rowId,
                mediaId: mediaId,
                type: type,
                source: source,
                width: width,
                height: height,
                providerHint: providerHint,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtworksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtworksTableTable,
      ArtworkData,
      $$ArtworksTableTableFilterComposer,
      $$ArtworksTableTableOrderingComposer,
      $$ArtworksTableTableAnnotationComposer,
      $$ArtworksTableTableCreateCompanionBuilder,
      $$ArtworksTableTableUpdateCompanionBuilder,
      (
        ArtworkData,
        BaseReferences<_$AppDatabase, $ArtworksTableTable, ArtworkData>,
      ),
      ArtworkData,
      PrefetchHooks Function()
    >;
typedef $$SeasonsTableTableCreateCompanionBuilder =
    SeasonsTableCompanion Function({
      required String id,
      required String mediaId,
      required int seasonNumber,
      Value<String?> title,
      Value<int?> episodeCount,
      required DateTime cachedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SeasonsTableTableUpdateCompanionBuilder =
    SeasonsTableCompanion Function({
      Value<String> id,
      Value<String> mediaId,
      Value<int> seasonNumber,
      Value<String?> title,
      Value<int?> episodeCount,
      Value<DateTime> cachedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SeasonsTableTableFilterComposer
    extends Composer<_$AppDatabase, $SeasonsTableTable> {
  $$SeasonsTableTableFilterComposer({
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

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SeasonsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $SeasonsTableTable> {
  $$SeasonsTableTableOrderingComposer({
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

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SeasonsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $SeasonsTableTable> {
  $$SeasonsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SeasonsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SeasonsTableTable,
          SeasonData,
          $$SeasonsTableTableFilterComposer,
          $$SeasonsTableTableOrderingComposer,
          $$SeasonsTableTableAnnotationComposer,
          $$SeasonsTableTableCreateCompanionBuilder,
          $$SeasonsTableTableUpdateCompanionBuilder,
          (
            SeasonData,
            BaseReferences<_$AppDatabase, $SeasonsTableTable, SeasonData>,
          ),
          SeasonData,
          PrefetchHooks Function()
        > {
  $$SeasonsTableTableTableManager(_$AppDatabase db, $SeasonsTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SeasonsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SeasonsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SeasonsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int?> episodeCount = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SeasonsTableCompanion(
                id: id,
                mediaId: mediaId,
                seasonNumber: seasonNumber,
                title: title,
                episodeCount: episodeCount,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mediaId,
                required int seasonNumber,
                Value<String?> title = const Value.absent(),
                Value<int?> episodeCount = const Value.absent(),
                required DateTime cachedAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SeasonsTableCompanion.insert(
                id: id,
                mediaId: mediaId,
                seasonNumber: seasonNumber,
                title: title,
                episodeCount: episodeCount,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SeasonsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SeasonsTableTable,
      SeasonData,
      $$SeasonsTableTableFilterComposer,
      $$SeasonsTableTableOrderingComposer,
      $$SeasonsTableTableAnnotationComposer,
      $$SeasonsTableTableCreateCompanionBuilder,
      $$SeasonsTableTableUpdateCompanionBuilder,
      (
        SeasonData,
        BaseReferences<_$AppDatabase, $SeasonsTableTable, SeasonData>,
      ),
      SeasonData,
      PrefetchHooks Function()
    >;
typedef $$EpisodesTableTableCreateCompanionBuilder =
    EpisodesTableCompanion Function({
      required String id,
      required String mediaId,
      Value<String?> seasonId,
      required int episodeNumber,
      Value<String?> title,
      Value<String?> description,
      Value<String?> thumbnailSource,
      Value<String?> thumbnailType,
      Value<int?> thumbnailWidth,
      Value<int?> thumbnailHeight,
      Value<String?> thumbnailProviderHint,
      Value<int?> durationSeconds,
      Value<DateTime?> airDate,
      required DateTime cachedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$EpisodesTableTableUpdateCompanionBuilder =
    EpisodesTableCompanion Function({
      Value<String> id,
      Value<String> mediaId,
      Value<String?> seasonId,
      Value<int> episodeNumber,
      Value<String?> title,
      Value<String?> description,
      Value<String?> thumbnailSource,
      Value<String?> thumbnailType,
      Value<int?> thumbnailWidth,
      Value<int?> thumbnailHeight,
      Value<String?> thumbnailProviderHint,
      Value<int?> durationSeconds,
      Value<DateTime?> airDate,
      Value<DateTime> cachedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$EpisodesTableTableFilterComposer
    extends Composer<_$AppDatabase, $EpisodesTableTable> {
  $$EpisodesTableTableFilterComposer({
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

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seasonId => $composableBuilder(
    column: $table.seasonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailSource => $composableBuilder(
    column: $table.thumbnailSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailType => $composableBuilder(
    column: $table.thumbnailType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get thumbnailWidth => $composableBuilder(
    column: $table.thumbnailWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get thumbnailHeight => $composableBuilder(
    column: $table.thumbnailHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailProviderHint => $composableBuilder(
    column: $table.thumbnailProviderHint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EpisodesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $EpisodesTableTable> {
  $$EpisodesTableTableOrderingComposer({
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

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seasonId => $composableBuilder(
    column: $table.seasonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailSource => $composableBuilder(
    column: $table.thumbnailSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailType => $composableBuilder(
    column: $table.thumbnailType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get thumbnailWidth => $composableBuilder(
    column: $table.thumbnailWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get thumbnailHeight => $composableBuilder(
    column: $table.thumbnailHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailProviderHint => $composableBuilder(
    column: $table.thumbnailProviderHint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EpisodesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $EpisodesTableTable> {
  $$EpisodesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get seasonId =>
      $composableBuilder(column: $table.seasonId, builder: (column) => column);

  GeneratedColumn<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailSource => $composableBuilder(
    column: $table.thumbnailSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailType => $composableBuilder(
    column: $table.thumbnailType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get thumbnailWidth => $composableBuilder(
    column: $table.thumbnailWidth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get thumbnailHeight => $composableBuilder(
    column: $table.thumbnailHeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailProviderHint => $composableBuilder(
    column: $table.thumbnailProviderHint,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get airDate =>
      $composableBuilder(column: $table.airDate, builder: (column) => column);

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$EpisodesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EpisodesTableTable,
          EpisodeData,
          $$EpisodesTableTableFilterComposer,
          $$EpisodesTableTableOrderingComposer,
          $$EpisodesTableTableAnnotationComposer,
          $$EpisodesTableTableCreateCompanionBuilder,
          $$EpisodesTableTableUpdateCompanionBuilder,
          (
            EpisodeData,
            BaseReferences<_$AppDatabase, $EpisodesTableTable, EpisodeData>,
          ),
          EpisodeData,
          PrefetchHooks Function()
        > {
  $$EpisodesTableTableTableManager(_$AppDatabase db, $EpisodesTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpisodesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpisodesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpisodesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<String?> seasonId = const Value.absent(),
                Value<int> episodeNumber = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> thumbnailSource = const Value.absent(),
                Value<String?> thumbnailType = const Value.absent(),
                Value<int?> thumbnailWidth = const Value.absent(),
                Value<int?> thumbnailHeight = const Value.absent(),
                Value<String?> thumbnailProviderHint = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<DateTime?> airDate = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpisodesTableCompanion(
                id: id,
                mediaId: mediaId,
                seasonId: seasonId,
                episodeNumber: episodeNumber,
                title: title,
                description: description,
                thumbnailSource: thumbnailSource,
                thumbnailType: thumbnailType,
                thumbnailWidth: thumbnailWidth,
                thumbnailHeight: thumbnailHeight,
                thumbnailProviderHint: thumbnailProviderHint,
                durationSeconds: durationSeconds,
                airDate: airDate,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mediaId,
                Value<String?> seasonId = const Value.absent(),
                required int episodeNumber,
                Value<String?> title = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> thumbnailSource = const Value.absent(),
                Value<String?> thumbnailType = const Value.absent(),
                Value<int?> thumbnailWidth = const Value.absent(),
                Value<int?> thumbnailHeight = const Value.absent(),
                Value<String?> thumbnailProviderHint = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<DateTime?> airDate = const Value.absent(),
                required DateTime cachedAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EpisodesTableCompanion.insert(
                id: id,
                mediaId: mediaId,
                seasonId: seasonId,
                episodeNumber: episodeNumber,
                title: title,
                description: description,
                thumbnailSource: thumbnailSource,
                thumbnailType: thumbnailType,
                thumbnailWidth: thumbnailWidth,
                thumbnailHeight: thumbnailHeight,
                thumbnailProviderHint: thumbnailProviderHint,
                durationSeconds: durationSeconds,
                airDate: airDate,
                cachedAt: cachedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EpisodesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EpisodesTableTable,
      EpisodeData,
      $$EpisodesTableTableFilterComposer,
      $$EpisodesTableTableOrderingComposer,
      $$EpisodesTableTableAnnotationComposer,
      $$EpisodesTableTableCreateCompanionBuilder,
      $$EpisodesTableTableUpdateCompanionBuilder,
      (
        EpisodeData,
        BaseReferences<_$AppDatabase, $EpisodesTableTable, EpisodeData>,
      ),
      EpisodeData,
      PrefetchHooks Function()
    >;
typedef $$WatchProgressTableTableCreateCompanionBuilder =
    WatchProgressTableCompanion Function({
      required String mediaId,
      required String episodeId,
      required int positionSeconds,
      Value<int?> durationSeconds,
      required String completionState,
      required DateTime lastWatchedAt,
      Value<double?> episodeNumber,
      Value<String?> episodeTitle,
      Value<String?> thumbnailUrl,
      Value<int> rowid,
    });
typedef $$WatchProgressTableTableUpdateCompanionBuilder =
    WatchProgressTableCompanion Function({
      Value<String> mediaId,
      Value<String> episodeId,
      Value<int> positionSeconds,
      Value<int?> durationSeconds,
      Value<String> completionState,
      Value<DateTime> lastWatchedAt,
      Value<double?> episodeNumber,
      Value<String?> episodeTitle,
      Value<String?> thumbnailUrl,
      Value<int> rowid,
    });

class $$WatchProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $WatchProgressTableTable> {
  $$WatchProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completionState => $composableBuilder(
    column: $table.completionState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get episodeTitle => $composableBuilder(
    column: $table.episodeTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $WatchProgressTableTable> {
  $$WatchProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completionState => $composableBuilder(
    column: $table.completionState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeTitle => $composableBuilder(
    column: $table.episodeTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $WatchProgressTableTable> {
  $$WatchProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<String> get episodeId =>
      $composableBuilder(column: $table.episodeId, builder: (column) => column);

  GeneratedColumn<int> get positionSeconds => $composableBuilder(
    column: $table.positionSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completionState => $composableBuilder(
    column: $table.completionState,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastWatchedAt => $composableBuilder(
    column: $table.lastWatchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get episodeTitle => $composableBuilder(
    column: $table.episodeTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );
}

class $$WatchProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WatchProgressTableTable,
          WatchProgressData,
          $$WatchProgressTableTableFilterComposer,
          $$WatchProgressTableTableOrderingComposer,
          $$WatchProgressTableTableAnnotationComposer,
          $$WatchProgressTableTableCreateCompanionBuilder,
          $$WatchProgressTableTableUpdateCompanionBuilder,
          (
            WatchProgressData,
            BaseReferences<
              _$AppDatabase,
              $WatchProgressTableTable,
              WatchProgressData
            >,
          ),
          WatchProgressData,
          PrefetchHooks Function()
        > {
  $$WatchProgressTableTableTableManager(
    _$AppDatabase db,
    $WatchProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<String> episodeId = const Value.absent(),
                Value<int> positionSeconds = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<String> completionState = const Value.absent(),
                Value<DateTime> lastWatchedAt = const Value.absent(),
                Value<double?> episodeNumber = const Value.absent(),
                Value<String?> episodeTitle = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressTableCompanion(
                mediaId: mediaId,
                episodeId: episodeId,
                positionSeconds: positionSeconds,
                durationSeconds: durationSeconds,
                completionState: completionState,
                lastWatchedAt: lastWatchedAt,
                episodeNumber: episodeNumber,
                episodeTitle: episodeTitle,
                thumbnailUrl: thumbnailUrl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required String episodeId,
                required int positionSeconds,
                Value<int?> durationSeconds = const Value.absent(),
                required String completionState,
                required DateTime lastWatchedAt,
                Value<double?> episodeNumber = const Value.absent(),
                Value<String?> episodeTitle = const Value.absent(),
                Value<String?> thumbnailUrl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchProgressTableCompanion.insert(
                mediaId: mediaId,
                episodeId: episodeId,
                positionSeconds: positionSeconds,
                durationSeconds: durationSeconds,
                completionState: completionState,
                lastWatchedAt: lastWatchedAt,
                episodeNumber: episodeNumber,
                episodeTitle: episodeTitle,
                thumbnailUrl: thumbnailUrl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WatchProgressTableTable,
      WatchProgressData,
      $$WatchProgressTableTableFilterComposer,
      $$WatchProgressTableTableOrderingComposer,
      $$WatchProgressTableTableAnnotationComposer,
      $$WatchProgressTableTableCreateCompanionBuilder,
      $$WatchProgressTableTableUpdateCompanionBuilder,
      (
        WatchProgressData,
        BaseReferences<
          _$AppDatabase,
          $WatchProgressTableTable,
          WatchProgressData
        >,
      ),
      WatchProgressData,
      PrefetchHooks Function()
    >;
typedef $$LibraryItemsTableTableCreateCompanionBuilder =
    LibraryItemsTableCompanion Function({
      required String mediaId,
      required DateTime addedAt,
      Value<bool> isInWatchlist,
      Value<bool> isFavorite,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LibraryItemsTableTableUpdateCompanionBuilder =
    LibraryItemsTableCompanion Function({
      Value<String> mediaId,
      Value<DateTime> addedAt,
      Value<bool> isInWatchlist,
      Value<bool> isFavorite,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LibraryItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryItemsTableTable> {
  $$LibraryItemsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isInWatchlist => $composableBuilder(
    column: $table.isInWatchlist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryItemsTableTable> {
  $$LibraryItemsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isInWatchlist => $composableBuilder(
    column: $table.isInWatchlist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryItemsTableTable> {
  $$LibraryItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<bool> get isInWatchlist => $composableBuilder(
    column: $table.isInWatchlist,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LibraryItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryItemsTableTable,
          LibraryItemData,
          $$LibraryItemsTableTableFilterComposer,
          $$LibraryItemsTableTableOrderingComposer,
          $$LibraryItemsTableTableAnnotationComposer,
          $$LibraryItemsTableTableCreateCompanionBuilder,
          $$LibraryItemsTableTableUpdateCompanionBuilder,
          (
            LibraryItemData,
            BaseReferences<
              _$AppDatabase,
              $LibraryItemsTableTable,
              LibraryItemData
            >,
          ),
          LibraryItemData,
          PrefetchHooks Function()
        > {
  $$LibraryItemsTableTableTableManager(
    _$AppDatabase db,
    $LibraryItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryItemsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> mediaId = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<bool> isInWatchlist = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryItemsTableCompanion(
                mediaId: mediaId,
                addedAt: addedAt,
                isInWatchlist: isInWatchlist,
                isFavorite: isFavorite,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mediaId,
                required DateTime addedAt,
                Value<bool> isInWatchlist = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryItemsTableCompanion.insert(
                mediaId: mediaId,
                addedAt: addedAt,
                isInWatchlist: isInWatchlist,
                isFavorite: isFavorite,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryItemsTableTable,
      LibraryItemData,
      $$LibraryItemsTableTableFilterComposer,
      $$LibraryItemsTableTableOrderingComposer,
      $$LibraryItemsTableTableAnnotationComposer,
      $$LibraryItemsTableTableCreateCompanionBuilder,
      $$LibraryItemsTableTableUpdateCompanionBuilder,
      (
        LibraryItemData,
        BaseReferences<_$AppDatabase, $LibraryItemsTableTable, LibraryItemData>,
      ),
      LibraryItemData,
      PrefetchHooks Function()
    >;
typedef $$ProviderPreferencesTableTableCreateCompanionBuilder =
    ProviderPreferencesTableCompanion Function({
      required String feature,
      required String primaryProviderId,
      Value<String> secondaryProviderIds,
      Value<String> fallbackProviderIds,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ProviderPreferencesTableTableUpdateCompanionBuilder =
    ProviderPreferencesTableCompanion Function({
      Value<String> feature,
      Value<String> primaryProviderId,
      Value<String> secondaryProviderIds,
      Value<String> fallbackProviderIds,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ProviderPreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $ProviderPreferencesTableTable> {
  $$ProviderPreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryProviderId => $composableBuilder(
    column: $table.primaryProviderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryProviderIds => $composableBuilder(
    column: $table.secondaryProviderIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fallbackProviderIds => $composableBuilder(
    column: $table.fallbackProviderIds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProviderPreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ProviderPreferencesTableTable> {
  $$ProviderPreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryProviderId => $composableBuilder(
    column: $table.primaryProviderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryProviderIds => $composableBuilder(
    column: $table.secondaryProviderIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fallbackProviderIds => $composableBuilder(
    column: $table.fallbackProviderIds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProviderPreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProviderPreferencesTableTable> {
  $$ProviderPreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<String> get primaryProviderId => $composableBuilder(
    column: $table.primaryProviderId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryProviderIds => $composableBuilder(
    column: $table.secondaryProviderIds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fallbackProviderIds => $composableBuilder(
    column: $table.fallbackProviderIds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ProviderPreferencesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProviderPreferencesTableTable,
          ProviderPreferenceData,
          $$ProviderPreferencesTableTableFilterComposer,
          $$ProviderPreferencesTableTableOrderingComposer,
          $$ProviderPreferencesTableTableAnnotationComposer,
          $$ProviderPreferencesTableTableCreateCompanionBuilder,
          $$ProviderPreferencesTableTableUpdateCompanionBuilder,
          (
            ProviderPreferenceData,
            BaseReferences<
              _$AppDatabase,
              $ProviderPreferencesTableTable,
              ProviderPreferenceData
            >,
          ),
          ProviderPreferenceData,
          PrefetchHooks Function()
        > {
  $$ProviderPreferencesTableTableTableManager(
    _$AppDatabase db,
    $ProviderPreferencesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProviderPreferencesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ProviderPreferencesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ProviderPreferencesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> feature = const Value.absent(),
                Value<String> primaryProviderId = const Value.absent(),
                Value<String> secondaryProviderIds = const Value.absent(),
                Value<String> fallbackProviderIds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProviderPreferencesTableCompanion(
                feature: feature,
                primaryProviderId: primaryProviderId,
                secondaryProviderIds: secondaryProviderIds,
                fallbackProviderIds: fallbackProviderIds,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String feature,
                required String primaryProviderId,
                Value<String> secondaryProviderIds = const Value.absent(),
                Value<String> fallbackProviderIds = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProviderPreferencesTableCompanion.insert(
                feature: feature,
                primaryProviderId: primaryProviderId,
                secondaryProviderIds: secondaryProviderIds,
                fallbackProviderIds: fallbackProviderIds,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProviderPreferencesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProviderPreferencesTableTable,
      ProviderPreferenceData,
      $$ProviderPreferencesTableTableFilterComposer,
      $$ProviderPreferencesTableTableOrderingComposer,
      $$ProviderPreferencesTableTableAnnotationComposer,
      $$ProviderPreferencesTableTableCreateCompanionBuilder,
      $$ProviderPreferencesTableTableUpdateCompanionBuilder,
      (
        ProviderPreferenceData,
        BaseReferences<
          _$AppDatabase,
          $ProviderPreferencesTableTable,
          ProviderPreferenceData
        >,
      ),
      ProviderPreferenceData,
      PrefetchHooks Function()
    >;
typedef $$MetadataCacheEntriesTableTableCreateCompanionBuilder =
    MetadataCacheEntriesTableCompanion Function({
      required String entityType,
      required String entityId,
      required String providerId,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$MetadataCacheEntriesTableTableUpdateCompanionBuilder =
    MetadataCacheEntriesTableCompanion Function({
      Value<String> entityType,
      Value<String> entityId,
      Value<String> providerId,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$MetadataCacheEntriesTableTableFilterComposer
    extends Composer<_$AppDatabase, $MetadataCacheEntriesTableTable> {
  $$MetadataCacheEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MetadataCacheEntriesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $MetadataCacheEntriesTableTable> {
  $$MetadataCacheEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MetadataCacheEntriesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $MetadataCacheEntriesTableTable> {
  $$MetadataCacheEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get providerId => $composableBuilder(
    column: $table.providerId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$MetadataCacheEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MetadataCacheEntriesTableTable,
          MetadataCacheEntryData,
          $$MetadataCacheEntriesTableTableFilterComposer,
          $$MetadataCacheEntriesTableTableOrderingComposer,
          $$MetadataCacheEntriesTableTableAnnotationComposer,
          $$MetadataCacheEntriesTableTableCreateCompanionBuilder,
          $$MetadataCacheEntriesTableTableUpdateCompanionBuilder,
          (
            MetadataCacheEntryData,
            BaseReferences<
              _$AppDatabase,
              $MetadataCacheEntriesTableTable,
              MetadataCacheEntryData
            >,
          ),
          MetadataCacheEntryData,
          PrefetchHooks Function()
        > {
  $$MetadataCacheEntriesTableTableTableManager(
    _$AppDatabase db,
    $MetadataCacheEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MetadataCacheEntriesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$MetadataCacheEntriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$MetadataCacheEntriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<String> providerId = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MetadataCacheEntriesTableCompanion(
                entityType: entityType,
                entityId: entityId,
                providerId: providerId,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String entityType,
                required String entityId,
                required String providerId,
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => MetadataCacheEntriesTableCompanion.insert(
                entityType: entityType,
                entityId: entityId,
                providerId: providerId,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MetadataCacheEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MetadataCacheEntriesTableTable,
      MetadataCacheEntryData,
      $$MetadataCacheEntriesTableTableFilterComposer,
      $$MetadataCacheEntriesTableTableOrderingComposer,
      $$MetadataCacheEntriesTableTableAnnotationComposer,
      $$MetadataCacheEntriesTableTableCreateCompanionBuilder,
      $$MetadataCacheEntriesTableTableUpdateCompanionBuilder,
      (
        MetadataCacheEntryData,
        BaseReferences<
          _$AppDatabase,
          $MetadataCacheEntriesTableTable,
          MetadataCacheEntryData
        >,
      ),
      MetadataCacheEntryData,
      PrefetchHooks Function()
    >;
typedef $$PlaylistsTableTableCreateCompanionBuilder =
    PlaylistsTableCompanion Function({
      required String id,
      required String name,
      Value<String?> description,
      required String provider,
      required String providerPlaylistId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$PlaylistsTableTableUpdateCompanionBuilder =
    PlaylistsTableCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> description,
      Value<String> provider,
      Value<String> providerPlaylistId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PlaylistsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistsTableTable> {
  $$PlaylistsTableTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get providerPlaylistId => $composableBuilder(
    column: $table.providerPlaylistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaylistsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistsTableTable> {
  $$PlaylistsTableTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get providerPlaylistId => $composableBuilder(
    column: $table.providerPlaylistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistsTableTable> {
  $$PlaylistsTableTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get providerPlaylistId => $composableBuilder(
    column: $table.providerPlaylistId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlaylistsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistsTableTable,
          PlaylistData,
          $$PlaylistsTableTableFilterComposer,
          $$PlaylistsTableTableOrderingComposer,
          $$PlaylistsTableTableAnnotationComposer,
          $$PlaylistsTableTableCreateCompanionBuilder,
          $$PlaylistsTableTableUpdateCompanionBuilder,
          (
            PlaylistData,
            BaseReferences<_$AppDatabase, $PlaylistsTableTable, PlaylistData>,
          ),
          PlaylistData,
          PrefetchHooks Function()
        > {
  $$PlaylistsTableTableTableManager(
    _$AppDatabase db,
    $PlaylistsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> providerPlaylistId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsTableCompanion(
                id: id,
                name: name,
                description: description,
                provider: provider,
                providerPlaylistId: providerPlaylistId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                required String provider,
                required String providerPlaylistId,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsTableCompanion.insert(
                id: id,
                name: name,
                description: description,
                provider: provider,
                providerPlaylistId: providerPlaylistId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistsTableTable,
      PlaylistData,
      $$PlaylistsTableTableFilterComposer,
      $$PlaylistsTableTableOrderingComposer,
      $$PlaylistsTableTableAnnotationComposer,
      $$PlaylistsTableTableCreateCompanionBuilder,
      $$PlaylistsTableTableUpdateCompanionBuilder,
      (
        PlaylistData,
        BaseReferences<_$AppDatabase, $PlaylistsTableTable, PlaylistData>,
      ),
      PlaylistData,
      PrefetchHooks Function()
    >;
typedef $$PlaylistItemsTableTableCreateCompanionBuilder =
    PlaylistItemsTableCompanion Function({
      Value<int> id,
      required String playlistId,
      required String mediaId,
      required int position,
      required DateTime addedAt,
    });
typedef $$PlaylistItemsTableTableUpdateCompanionBuilder =
    PlaylistItemsTableCompanion Function({
      Value<int> id,
      Value<String> playlistId,
      Value<String> mediaId,
      Value<int> position,
      Value<DateTime> addedAt,
    });

class $$PlaylistItemsTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTableTable> {
  $$PlaylistItemsTableTableFilterComposer({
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

  ColumnFilters<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaylistItemsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTableTable> {
  $$PlaylistItemsTableTableOrderingComposer({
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

  ColumnOrderings<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaId => $composableBuilder(
    column: $table.mediaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaylistItemsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlaylistItemsTableTable> {
  $$PlaylistItemsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get playlistId => $composableBuilder(
    column: $table.playlistId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaId =>
      $composableBuilder(column: $table.mediaId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$PlaylistItemsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistItemsTableTable,
          PlaylistItemData,
          $$PlaylistItemsTableTableFilterComposer,
          $$PlaylistItemsTableTableOrderingComposer,
          $$PlaylistItemsTableTableAnnotationComposer,
          $$PlaylistItemsTableTableCreateCompanionBuilder,
          $$PlaylistItemsTableTableUpdateCompanionBuilder,
          (
            PlaylistItemData,
            BaseReferences<
              _$AppDatabase,
              $PlaylistItemsTableTable,
              PlaylistItemData
            >,
          ),
          PlaylistItemData,
          PrefetchHooks Function()
        > {
  $$PlaylistItemsTableTableTableManager(
    _$AppDatabase db,
    $PlaylistItemsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaylistItemsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaylistItemsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlaylistItemsTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> playlistId = const Value.absent(),
                Value<String> mediaId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
              }) => PlaylistItemsTableCompanion(
                id: id,
                playlistId: playlistId,
                mediaId: mediaId,
                position: position,
                addedAt: addedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String playlistId,
                required String mediaId,
                required int position,
                required DateTime addedAt,
              }) => PlaylistItemsTableCompanion.insert(
                id: id,
                playlistId: playlistId,
                mediaId: mediaId,
                position: position,
                addedAt: addedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistItemsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistItemsTableTable,
      PlaylistItemData,
      $$PlaylistItemsTableTableFilterComposer,
      $$PlaylistItemsTableTableOrderingComposer,
      $$PlaylistItemsTableTableAnnotationComposer,
      $$PlaylistItemsTableTableCreateCompanionBuilder,
      $$PlaylistItemsTableTableUpdateCompanionBuilder,
      (
        PlaylistItemData,
        BaseReferences<
          _$AppDatabase,
          $PlaylistItemsTableTable,
          PlaylistItemData
        >,
      ),
      PlaylistItemData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MediaCacheTableTableTableManager get mediaCacheTable =>
      $$MediaCacheTableTableTableManager(_db, _db.mediaCacheTable);
  $$ProviderIdsTableTableTableManager get providerIdsTable =>
      $$ProviderIdsTableTableTableManager(_db, _db.providerIdsTable);
  $$ArtworksTableTableTableManager get artworksTable =>
      $$ArtworksTableTableTableManager(_db, _db.artworksTable);
  $$SeasonsTableTableTableManager get seasonsTable =>
      $$SeasonsTableTableTableManager(_db, _db.seasonsTable);
  $$EpisodesTableTableTableManager get episodesTable =>
      $$EpisodesTableTableTableManager(_db, _db.episodesTable);
  $$WatchProgressTableTableTableManager get watchProgressTable =>
      $$WatchProgressTableTableTableManager(_db, _db.watchProgressTable);
  $$LibraryItemsTableTableTableManager get libraryItemsTable =>
      $$LibraryItemsTableTableTableManager(_db, _db.libraryItemsTable);
  $$ProviderPreferencesTableTableTableManager get providerPreferencesTable =>
      $$ProviderPreferencesTableTableTableManager(
        _db,
        _db.providerPreferencesTable,
      );
  $$MetadataCacheEntriesTableTableTableManager get metadataCacheEntriesTable =>
      $$MetadataCacheEntriesTableTableTableManager(
        _db,
        _db.metadataCacheEntriesTable,
      );
  $$PlaylistsTableTableTableManager get playlistsTable =>
      $$PlaylistsTableTableTableManager(_db, _db.playlistsTable);
  $$PlaylistItemsTableTableTableManager get playlistItemsTable =>
      $$PlaylistItemsTableTableTableManager(_db, _db.playlistItemsTable);
}
