// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TracksTable extends Tracks with TableInfo<$TracksTable, TrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>('source', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>('title', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _artistsJsonMeta = const VerificationMeta('artistsJson');
  @override
  late final GeneratedColumn<String> artistsJson = GeneratedColumn<String>(
    'artists_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _albumIdMeta = const VerificationMeta('albumId');
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>('album_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _albumTitleMeta = const VerificationMeta('albumTitle');
  @override
  late final GeneratedColumn<String> albumTitle = GeneratedColumn<String>('album_title', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _durationMsMeta = const VerificationMeta('durationMs');
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>('duration_ms', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _artworkUrlMeta = const VerificationMeta('artworkUrl');
  @override
  late final GeneratedColumn<String> artworkUrl = GeneratedColumn<String>('artwork_url', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _explicitMeta = const VerificationMeta('explicit');
  @override
  late final GeneratedColumn<bool> explicit = GeneratedColumn<bool>(
    'explicit',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("explicit" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>('year', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _trackNoMeta = const VerificationMeta('trackNo');
  @override
  late final GeneratedColumn<int> trackNo = GeneratedColumn<int>('track_no', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _discNoMeta = const VerificationMeta('discNo');
  @override
  late final GeneratedColumn<int> discNo = GeneratedColumn<int>('disc_no', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _loudnessDbMeta = const VerificationMeta('loudnessDb');
  @override
  late final GeneratedColumn<double> loudnessDb = GeneratedColumn<double>('loudness_db', aliasedName, true, type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _localDeviceIdMeta = const VerificationMeta('localDeviceId');
  @override
  late final GeneratedColumn<String> localDeviceId = GeneratedColumn<String>('local_device_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _localRelPathMeta = const VerificationMeta('localRelPath');
  @override
  late final GeneratedColumn<String> localRelPath = GeneratedColumn<String>('local_rel_path', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _codecMeta = const VerificationMeta('codec');
  @override
  late final GeneratedColumn<String> codec = GeneratedColumn<String>('codec', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _bitrateMeta = const VerificationMeta('bitrate');
  @override
  late final GeneratedColumn<int> bitrate = GeneratedColumn<int>('bitrate', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
    hlc,
    deleted,
    updatedBy,
    id,
    source,
    title,
    artistsJson,
    albumId,
    albumTitle,
    durationMs,
    artworkUrl,
    explicit,
    year,
    trackNo,
    discNo,
    loudnessDb,
    localDeviceId,
    localRelPath,
    codec,
    bitrate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(Insertable<TrackRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta, source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists_json')) {
      context.handle(_artistsJsonMeta, artistsJson.isAcceptableOrUnknown(data['artists_json']!, _artistsJsonMeta));
    }
    if (data.containsKey('album_id')) {
      context.handle(_albumIdMeta, albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta));
    }
    if (data.containsKey('album_title')) {
      context.handle(_albumTitleMeta, albumTitle.isAcceptableOrUnknown(data['album_title']!, _albumTitleMeta));
    }
    if (data.containsKey('duration_ms')) {
      context.handle(_durationMsMeta, durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta));
    }
    if (data.containsKey('artwork_url')) {
      context.handle(_artworkUrlMeta, artworkUrl.isAcceptableOrUnknown(data['artwork_url']!, _artworkUrlMeta));
    }
    if (data.containsKey('explicit')) {
      context.handle(_explicitMeta, explicit.isAcceptableOrUnknown(data['explicit']!, _explicitMeta));
    }
    if (data.containsKey('year')) {
      context.handle(_yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    }
    if (data.containsKey('track_no')) {
      context.handle(_trackNoMeta, trackNo.isAcceptableOrUnknown(data['track_no']!, _trackNoMeta));
    }
    if (data.containsKey('disc_no')) {
      context.handle(_discNoMeta, discNo.isAcceptableOrUnknown(data['disc_no']!, _discNoMeta));
    }
    if (data.containsKey('loudness_db')) {
      context.handle(_loudnessDbMeta, loudnessDb.isAcceptableOrUnknown(data['loudness_db']!, _loudnessDbMeta));
    }
    if (data.containsKey('local_device_id')) {
      context.handle(_localDeviceIdMeta, localDeviceId.isAcceptableOrUnknown(data['local_device_id']!, _localDeviceIdMeta));
    }
    if (data.containsKey('local_rel_path')) {
      context.handle(_localRelPathMeta, localRelPath.isAcceptableOrUnknown(data['local_rel_path']!, _localRelPathMeta));
    }
    if (data.containsKey('codec')) {
      context.handle(_codecMeta, codec.isAcceptableOrUnknown(data['codec']!, _codecMeta));
    }
    if (data.containsKey('bitrate')) {
      context.handle(_bitrateMeta, bitrate.isAcceptableOrUnknown(data['bitrate']!, _bitrateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      source: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artistsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artists_json'])!,
      albumId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}album_id']),
      albumTitle: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}album_title']),
      durationMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}duration_ms']),
      artworkUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artwork_url']),
      explicit: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}explicit'])!,
      year: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}year']),
      trackNo: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}track_no']),
      discNo: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}disc_no']),
      loudnessDb: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}loudness_db']),
      localDeviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}local_device_id']),
      localRelPath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}local_rel_path']),
      codec: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}codec']),
      bitrate: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}bitrate']),
    );
  }

  @override
  $TracksTable createAlias(String alias) {
    return $TracksTable(attachedDatabase, alias);
  }
}

class TrackRow extends DataClass implements Insertable<TrackRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String source;
  final String title;
  final String artistsJson;
  final String? albumId;
  final String? albumTitle;
  final int? durationMs;
  final String? artworkUrl;
  final bool explicit;
  final int? year;
  final int? trackNo;
  final int? discNo;
  final double? loudnessDb;
  final String? localDeviceId;
  final String? localRelPath;
  final String? codec;
  final int? bitrate;
  const TrackRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.source,
    required this.title,
    required this.artistsJson,
    this.albumId,
    this.albumTitle,
    this.durationMs,
    this.artworkUrl,
    required this.explicit,
    this.year,
    this.trackNo,
    this.discNo,
    this.loudnessDb,
    this.localDeviceId,
    this.localRelPath,
    this.codec,
    this.bitrate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['source'] = Variable<String>(source);
    map['title'] = Variable<String>(title);
    map['artists_json'] = Variable<String>(artistsJson);
    if (!nullToAbsent || albumId != null) {
      map['album_id'] = Variable<String>(albumId);
    }
    if (!nullToAbsent || albumTitle != null) {
      map['album_title'] = Variable<String>(albumTitle);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || artworkUrl != null) {
      map['artwork_url'] = Variable<String>(artworkUrl);
    }
    map['explicit'] = Variable<bool>(explicit);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    if (!nullToAbsent || trackNo != null) {
      map['track_no'] = Variable<int>(trackNo);
    }
    if (!nullToAbsent || discNo != null) {
      map['disc_no'] = Variable<int>(discNo);
    }
    if (!nullToAbsent || loudnessDb != null) {
      map['loudness_db'] = Variable<double>(loudnessDb);
    }
    if (!nullToAbsent || localDeviceId != null) {
      map['local_device_id'] = Variable<String>(localDeviceId);
    }
    if (!nullToAbsent || localRelPath != null) {
      map['local_rel_path'] = Variable<String>(localRelPath);
    }
    if (!nullToAbsent || codec != null) {
      map['codec'] = Variable<String>(codec);
    }
    if (!nullToAbsent || bitrate != null) {
      map['bitrate'] = Variable<int>(bitrate);
    }
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      source: Value(source),
      title: Value(title),
      artistsJson: Value(artistsJson),
      albumId: albumId == null && nullToAbsent ? const Value.absent() : Value(albumId),
      albumTitle: albumTitle == null && nullToAbsent ? const Value.absent() : Value(albumTitle),
      durationMs: durationMs == null && nullToAbsent ? const Value.absent() : Value(durationMs),
      artworkUrl: artworkUrl == null && nullToAbsent ? const Value.absent() : Value(artworkUrl),
      explicit: Value(explicit),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      trackNo: trackNo == null && nullToAbsent ? const Value.absent() : Value(trackNo),
      discNo: discNo == null && nullToAbsent ? const Value.absent() : Value(discNo),
      loudnessDb: loudnessDb == null && nullToAbsent ? const Value.absent() : Value(loudnessDb),
      localDeviceId: localDeviceId == null && nullToAbsent ? const Value.absent() : Value(localDeviceId),
      localRelPath: localRelPath == null && nullToAbsent ? const Value.absent() : Value(localRelPath),
      codec: codec == null && nullToAbsent ? const Value.absent() : Value(codec),
      bitrate: bitrate == null && nullToAbsent ? const Value.absent() : Value(bitrate),
    );
  }

  factory TrackRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      source: serializer.fromJson<String>(json['source']),
      title: serializer.fromJson<String>(json['title']),
      artistsJson: serializer.fromJson<String>(json['artists_json']),
      albumId: serializer.fromJson<String?>(json['album_id']),
      albumTitle: serializer.fromJson<String?>(json['album_title']),
      durationMs: serializer.fromJson<int?>(json['duration_ms']),
      artworkUrl: serializer.fromJson<String?>(json['artwork_url']),
      explicit: serializer.fromJson<bool>(json['explicit']),
      year: serializer.fromJson<int?>(json['year']),
      trackNo: serializer.fromJson<int?>(json['track_no']),
      discNo: serializer.fromJson<int?>(json['disc_no']),
      loudnessDb: serializer.fromJson<double?>(json['loudness_db']),
      localDeviceId: serializer.fromJson<String?>(json['local_device_id']),
      localRelPath: serializer.fromJson<String?>(json['local_rel_path']),
      codec: serializer.fromJson<String?>(json['codec']),
      bitrate: serializer.fromJson<int?>(json['bitrate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'source': serializer.toJson<String>(source),
      'title': serializer.toJson<String>(title),
      'artists_json': serializer.toJson<String>(artistsJson),
      'album_id': serializer.toJson<String?>(albumId),
      'album_title': serializer.toJson<String?>(albumTitle),
      'duration_ms': serializer.toJson<int?>(durationMs),
      'artwork_url': serializer.toJson<String?>(artworkUrl),
      'explicit': serializer.toJson<bool>(explicit),
      'year': serializer.toJson<int?>(year),
      'track_no': serializer.toJson<int?>(trackNo),
      'disc_no': serializer.toJson<int?>(discNo),
      'loudness_db': serializer.toJson<double?>(loudnessDb),
      'local_device_id': serializer.toJson<String?>(localDeviceId),
      'local_rel_path': serializer.toJson<String?>(localRelPath),
      'codec': serializer.toJson<String?>(codec),
      'bitrate': serializer.toJson<int?>(bitrate),
    };
  }

  TrackRow copyWith({
    String? hlc,
    bool? deleted,
    String? updatedBy,
    String? id,
    String? source,
    String? title,
    String? artistsJson,
    Value<String?> albumId = const Value.absent(),
    Value<String?> albumTitle = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<String?> artworkUrl = const Value.absent(),
    bool? explicit,
    Value<int?> year = const Value.absent(),
    Value<int?> trackNo = const Value.absent(),
    Value<int?> discNo = const Value.absent(),
    Value<double?> loudnessDb = const Value.absent(),
    Value<String?> localDeviceId = const Value.absent(),
    Value<String?> localRelPath = const Value.absent(),
    Value<String?> codec = const Value.absent(),
    Value<int?> bitrate = const Value.absent(),
  }) => TrackRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    source: source ?? this.source,
    title: title ?? this.title,
    artistsJson: artistsJson ?? this.artistsJson,
    albumId: albumId.present ? albumId.value : this.albumId,
    albumTitle: albumTitle.present ? albumTitle.value : this.albumTitle,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    artworkUrl: artworkUrl.present ? artworkUrl.value : this.artworkUrl,
    explicit: explicit ?? this.explicit,
    year: year.present ? year.value : this.year,
    trackNo: trackNo.present ? trackNo.value : this.trackNo,
    discNo: discNo.present ? discNo.value : this.discNo,
    loudnessDb: loudnessDb.present ? loudnessDb.value : this.loudnessDb,
    localDeviceId: localDeviceId.present ? localDeviceId.value : this.localDeviceId,
    localRelPath: localRelPath.present ? localRelPath.value : this.localRelPath,
    codec: codec.present ? codec.value : this.codec,
    bitrate: bitrate.present ? bitrate.value : this.bitrate,
  );
  TrackRow copyWithCompanion(TracksCompanion data) {
    return TrackRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      source: data.source.present ? data.source.value : this.source,
      title: data.title.present ? data.title.value : this.title,
      artistsJson: data.artistsJson.present ? data.artistsJson.value : this.artistsJson,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      albumTitle: data.albumTitle.present ? data.albumTitle.value : this.albumTitle,
      durationMs: data.durationMs.present ? data.durationMs.value : this.durationMs,
      artworkUrl: data.artworkUrl.present ? data.artworkUrl.value : this.artworkUrl,
      explicit: data.explicit.present ? data.explicit.value : this.explicit,
      year: data.year.present ? data.year.value : this.year,
      trackNo: data.trackNo.present ? data.trackNo.value : this.trackNo,
      discNo: data.discNo.present ? data.discNo.value : this.discNo,
      loudnessDb: data.loudnessDb.present ? data.loudnessDb.value : this.loudnessDb,
      localDeviceId: data.localDeviceId.present ? data.localDeviceId.value : this.localDeviceId,
      localRelPath: data.localRelPath.present ? data.localRelPath.value : this.localRelPath,
      codec: data.codec.present ? data.codec.value : this.codec,
      bitrate: data.bitrate.present ? data.bitrate.value : this.bitrate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('title: $title, ')
          ..write('artistsJson: $artistsJson, ')
          ..write('albumId: $albumId, ')
          ..write('albumTitle: $albumTitle, ')
          ..write('durationMs: $durationMs, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('explicit: $explicit, ')
          ..write('year: $year, ')
          ..write('trackNo: $trackNo, ')
          ..write('discNo: $discNo, ')
          ..write('loudnessDb: $loudnessDb, ')
          ..write('localDeviceId: $localDeviceId, ')
          ..write('localRelPath: $localRelPath, ')
          ..write('codec: $codec, ')
          ..write('bitrate: $bitrate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    hlc,
    deleted,
    updatedBy,
    id,
    source,
    title,
    artistsJson,
    albumId,
    albumTitle,
    durationMs,
    artworkUrl,
    explicit,
    year,
    trackNo,
    discNo,
    loudnessDb,
    localDeviceId,
    localRelPath,
    codec,
    bitrate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.source == this.source &&
          other.title == this.title &&
          other.artistsJson == this.artistsJson &&
          other.albumId == this.albumId &&
          other.albumTitle == this.albumTitle &&
          other.durationMs == this.durationMs &&
          other.artworkUrl == this.artworkUrl &&
          other.explicit == this.explicit &&
          other.year == this.year &&
          other.trackNo == this.trackNo &&
          other.discNo == this.discNo &&
          other.loudnessDb == this.loudnessDb &&
          other.localDeviceId == this.localDeviceId &&
          other.localRelPath == this.localRelPath &&
          other.codec == this.codec &&
          other.bitrate == this.bitrate);
}

class TracksCompanion extends UpdateCompanion<TrackRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> source;
  final Value<String> title;
  final Value<String> artistsJson;
  final Value<String?> albumId;
  final Value<String?> albumTitle;
  final Value<int?> durationMs;
  final Value<String?> artworkUrl;
  final Value<bool> explicit;
  final Value<int?> year;
  final Value<int?> trackNo;
  final Value<int?> discNo;
  final Value<double?> loudnessDb;
  final Value<String?> localDeviceId;
  final Value<String?> localRelPath;
  final Value<String?> codec;
  final Value<int?> bitrate;
  final Value<int> rowid;
  const TracksCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.source = const Value.absent(),
    this.title = const Value.absent(),
    this.artistsJson = const Value.absent(),
    this.albumId = const Value.absent(),
    this.albumTitle = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.explicit = const Value.absent(),
    this.year = const Value.absent(),
    this.trackNo = const Value.absent(),
    this.discNo = const Value.absent(),
    this.loudnessDb = const Value.absent(),
    this.localDeviceId = const Value.absent(),
    this.localRelPath = const Value.absent(),
    this.codec = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String source,
    required String title,
    this.artistsJson = const Value.absent(),
    this.albumId = const Value.absent(),
    this.albumTitle = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.explicit = const Value.absent(),
    this.year = const Value.absent(),
    this.trackNo = const Value.absent(),
    this.discNo = const Value.absent(),
    this.loudnessDb = const Value.absent(),
    this.localDeviceId = const Value.absent(),
    this.localRelPath = const Value.absent(),
    this.codec = const Value.absent(),
    this.bitrate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       source = Value(source),
       title = Value(title);
  static Insertable<TrackRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? source,
    Expression<String>? title,
    Expression<String>? artistsJson,
    Expression<String>? albumId,
    Expression<String>? albumTitle,
    Expression<int>? durationMs,
    Expression<String>? artworkUrl,
    Expression<bool>? explicit,
    Expression<int>? year,
    Expression<int>? trackNo,
    Expression<int>? discNo,
    Expression<double>? loudnessDb,
    Expression<String>? localDeviceId,
    Expression<String>? localRelPath,
    Expression<String>? codec,
    Expression<int>? bitrate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (source != null) 'source': source,
      if (title != null) 'title': title,
      if (artistsJson != null) 'artists_json': artistsJson,
      if (albumId != null) 'album_id': albumId,
      if (albumTitle != null) 'album_title': albumTitle,
      if (durationMs != null) 'duration_ms': durationMs,
      if (artworkUrl != null) 'artwork_url': artworkUrl,
      if (explicit != null) 'explicit': explicit,
      if (year != null) 'year': year,
      if (trackNo != null) 'track_no': trackNo,
      if (discNo != null) 'disc_no': discNo,
      if (loudnessDb != null) 'loudness_db': loudnessDb,
      if (localDeviceId != null) 'local_device_id': localDeviceId,
      if (localRelPath != null) 'local_rel_path': localRelPath,
      if (codec != null) 'codec': codec,
      if (bitrate != null) 'bitrate': bitrate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? source,
    Value<String>? title,
    Value<String>? artistsJson,
    Value<String?>? albumId,
    Value<String?>? albumTitle,
    Value<int?>? durationMs,
    Value<String?>? artworkUrl,
    Value<bool>? explicit,
    Value<int?>? year,
    Value<int?>? trackNo,
    Value<int?>? discNo,
    Value<double?>? loudnessDb,
    Value<String?>? localDeviceId,
    Value<String?>? localRelPath,
    Value<String?>? codec,
    Value<int?>? bitrate,
    Value<int>? rowid,
  }) {
    return TracksCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      source: source ?? this.source,
      title: title ?? this.title,
      artistsJson: artistsJson ?? this.artistsJson,
      albumId: albumId ?? this.albumId,
      albumTitle: albumTitle ?? this.albumTitle,
      durationMs: durationMs ?? this.durationMs,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      explicit: explicit ?? this.explicit,
      year: year ?? this.year,
      trackNo: trackNo ?? this.trackNo,
      discNo: discNo ?? this.discNo,
      loudnessDb: loudnessDb ?? this.loudnessDb,
      localDeviceId: localDeviceId ?? this.localDeviceId,
      localRelPath: localRelPath ?? this.localRelPath,
      codec: codec ?? this.codec,
      bitrate: bitrate ?? this.bitrate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artistsJson.present) {
      map['artists_json'] = Variable<String>(artistsJson.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (albumTitle.present) {
      map['album_title'] = Variable<String>(albumTitle.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (artworkUrl.present) {
      map['artwork_url'] = Variable<String>(artworkUrl.value);
    }
    if (explicit.present) {
      map['explicit'] = Variable<bool>(explicit.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (trackNo.present) {
      map['track_no'] = Variable<int>(trackNo.value);
    }
    if (discNo.present) {
      map['disc_no'] = Variable<int>(discNo.value);
    }
    if (loudnessDb.present) {
      map['loudness_db'] = Variable<double>(loudnessDb.value);
    }
    if (localDeviceId.present) {
      map['local_device_id'] = Variable<String>(localDeviceId.value);
    }
    if (localRelPath.present) {
      map['local_rel_path'] = Variable<String>(localRelPath.value);
    }
    if (codec.present) {
      map['codec'] = Variable<String>(codec.value);
    }
    if (bitrate.present) {
      map['bitrate'] = Variable<int>(bitrate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('source: $source, ')
          ..write('title: $title, ')
          ..write('artistsJson: $artistsJson, ')
          ..write('albumId: $albumId, ')
          ..write('albumTitle: $albumTitle, ')
          ..write('durationMs: $durationMs, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('explicit: $explicit, ')
          ..write('year: $year, ')
          ..write('trackNo: $trackNo, ')
          ..write('discNo: $discNo, ')
          ..write('loudnessDb: $loudnessDb, ')
          ..write('localDeviceId: $localDeviceId, ')
          ..write('localRelPath: $localRelPath, ')
          ..write('codec: $codec, ')
          ..write('bitrate: $bitrate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AlbumsTable extends Albums with TableInfo<$AlbumsTable, AlbumRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlbumsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>('title', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _artistsJsonMeta = const VerificationMeta('artistsJson');
  @override
  late final GeneratedColumn<String> artistsJson = GeneratedColumn<String>(
    'artists_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>('year', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>('type', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('album'));
  static const VerificationMeta _artworkUrlMeta = const VerificationMeta('artworkUrl');
  @override
  late final GeneratedColumn<String> artworkUrl = GeneratedColumn<String>('artwork_url', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _trackCountMeta = const VerificationMeta('trackCount');
  @override
  late final GeneratedColumn<int> trackCount = GeneratedColumn<int>('track_count', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, title, artistsJson, year, type, artworkUrl, trackCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(Insertable<AlbumRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artists_json')) {
      context.handle(_artistsJsonMeta, artistsJson.isAcceptableOrUnknown(data['artists_json']!, _artistsJsonMeta));
    }
    if (data.containsKey('year')) {
      context.handle(_yearMeta, year.isAcceptableOrUnknown(data['year']!, _yearMeta));
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('artwork_url')) {
      context.handle(_artworkUrlMeta, artworkUrl.isAcceptableOrUnknown(data['artwork_url']!, _artworkUrlMeta));
    }
    if (data.containsKey('track_count')) {
      context.handle(_trackCountMeta, trackCount.isAcceptableOrUnknown(data['track_count']!, _trackCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlbumRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlbumRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artistsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artists_json'])!,
      year: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}year']),
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      artworkUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artwork_url']),
      trackCount: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}track_count']),
    );
  }

  @override
  $AlbumsTable createAlias(String alias) {
    return $AlbumsTable(attachedDatabase, alias);
  }
}

class AlbumRow extends DataClass implements Insertable<AlbumRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String title;
  final String artistsJson;
  final int? year;
  final String type;
  final String? artworkUrl;
  final int? trackCount;
  const AlbumRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.title,
    required this.artistsJson,
    this.year,
    required this.type,
    this.artworkUrl,
    this.trackCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['artists_json'] = Variable<String>(artistsJson);
    if (!nullToAbsent || year != null) {
      map['year'] = Variable<int>(year);
    }
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || artworkUrl != null) {
      map['artwork_url'] = Variable<String>(artworkUrl);
    }
    if (!nullToAbsent || trackCount != null) {
      map['track_count'] = Variable<int>(trackCount);
    }
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      title: Value(title),
      artistsJson: Value(artistsJson),
      year: year == null && nullToAbsent ? const Value.absent() : Value(year),
      type: Value(type),
      artworkUrl: artworkUrl == null && nullToAbsent ? const Value.absent() : Value(artworkUrl),
      trackCount: trackCount == null && nullToAbsent ? const Value.absent() : Value(trackCount),
    );
  }

  factory AlbumRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlbumRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artistsJson: serializer.fromJson<String>(json['artists_json']),
      year: serializer.fromJson<int?>(json['year']),
      type: serializer.fromJson<String>(json['type']),
      artworkUrl: serializer.fromJson<String?>(json['artwork_url']),
      trackCount: serializer.fromJson<int?>(json['track_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artists_json': serializer.toJson<String>(artistsJson),
      'year': serializer.toJson<int?>(year),
      'type': serializer.toJson<String>(type),
      'artwork_url': serializer.toJson<String?>(artworkUrl),
      'track_count': serializer.toJson<int?>(trackCount),
    };
  }

  AlbumRow copyWith({
    String? hlc,
    bool? deleted,
    String? updatedBy,
    String? id,
    String? title,
    String? artistsJson,
    Value<int?> year = const Value.absent(),
    String? type,
    Value<String?> artworkUrl = const Value.absent(),
    Value<int?> trackCount = const Value.absent(),
  }) => AlbumRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    title: title ?? this.title,
    artistsJson: artistsJson ?? this.artistsJson,
    year: year.present ? year.value : this.year,
    type: type ?? this.type,
    artworkUrl: artworkUrl.present ? artworkUrl.value : this.artworkUrl,
    trackCount: trackCount.present ? trackCount.value : this.trackCount,
  );
  AlbumRow copyWithCompanion(AlbumsCompanion data) {
    return AlbumRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artistsJson: data.artistsJson.present ? data.artistsJson.value : this.artistsJson,
      year: data.year.present ? data.year.value : this.year,
      type: data.type.present ? data.type.value : this.type,
      artworkUrl: data.artworkUrl.present ? data.artworkUrl.value : this.artworkUrl,
      trackCount: data.trackCount.present ? data.trackCount.value : this.trackCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlbumRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artistsJson: $artistsJson, ')
          ..write('year: $year, ')
          ..write('type: $type, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('trackCount: $trackCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, title, artistsJson, year, type, artworkUrl, trackCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlbumRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.title == this.title &&
          other.artistsJson == this.artistsJson &&
          other.year == this.year &&
          other.type == this.type &&
          other.artworkUrl == this.artworkUrl &&
          other.trackCount == this.trackCount);
}

class AlbumsCompanion extends UpdateCompanion<AlbumRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> title;
  final Value<String> artistsJson;
  final Value<int?> year;
  final Value<String> type;
  final Value<String?> artworkUrl;
  final Value<int?> trackCount;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artistsJson = const Value.absent(),
    this.year = const Value.absent(),
    this.type = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.trackCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String title,
    this.artistsJson = const Value.absent(),
    this.year = const Value.absent(),
    this.type = const Value.absent(),
    this.artworkUrl = const Value.absent(),
    this.trackCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title);
  static Insertable<AlbumRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artistsJson,
    Expression<int>? year,
    Expression<String>? type,
    Expression<String>? artworkUrl,
    Expression<int>? trackCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artistsJson != null) 'artists_json': artistsJson,
      if (year != null) 'year': year,
      if (type != null) 'type': type,
      if (artworkUrl != null) 'artwork_url': artworkUrl,
      if (trackCount != null) 'track_count': trackCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? title,
    Value<String>? artistsJson,
    Value<int?>? year,
    Value<String>? type,
    Value<String?>? artworkUrl,
    Value<int?>? trackCount,
    Value<int>? rowid,
  }) {
    return AlbumsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      title: title ?? this.title,
      artistsJson: artistsJson ?? this.artistsJson,
      year: year ?? this.year,
      type: type ?? this.type,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      trackCount: trackCount ?? this.trackCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artistsJson.present) {
      map['artists_json'] = Variable<String>(artistsJson.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (artworkUrl.present) {
      map['artwork_url'] = Variable<String>(artworkUrl.value);
    }
    if (trackCount.present) {
      map['track_count'] = Variable<int>(trackCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artistsJson: $artistsJson, ')
          ..write('year: $year, ')
          ..write('type: $type, ')
          ..write('artworkUrl: $artworkUrl, ')
          ..write('trackCount: $trackCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtistsTable extends Artists with TableInfo<$ArtistsTable, ArtistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta('thumbnailUrl');
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>('thumbnail_url', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, name, thumbnailUrl];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artists';
  @override
  VerificationContext validateIntegrity(Insertable<ArtistRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(_thumbnailUrlMeta, thumbnailUrl.isAcceptableOrUnknown(data['thumbnail_url']!, _thumbnailUrlMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArtistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtistRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      thumbnailUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}thumbnail_url']),
    );
  }

  @override
  $ArtistsTable createAlias(String alias) {
    return $ArtistsTable(attachedDatabase, alias);
  }
}

class ArtistRow extends DataClass implements Insertable<ArtistRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String name;
  final String? thumbnailUrl;
  const ArtistRow({required this.hlc, required this.deleted, required this.updatedBy, required this.id, required this.name, this.thumbnailUrl});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || thumbnailUrl != null) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    }
    return map;
  }

  ArtistsCompanion toCompanion(bool nullToAbsent) {
    return ArtistsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      thumbnailUrl: thumbnailUrl == null && nullToAbsent ? const Value.absent() : Value(thumbnailUrl),
    );
  }

  factory ArtistRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtistRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      thumbnailUrl: serializer.fromJson<String?>(json['thumbnail_url']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'thumbnail_url': serializer.toJson<String?>(thumbnailUrl),
    };
  }

  ArtistRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? name, Value<String?> thumbnailUrl = const Value.absent()}) => ArtistRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    thumbnailUrl: thumbnailUrl.present ? thumbnailUrl.value : this.thumbnailUrl,
  );
  ArtistRow copyWithCompanion(ArtistsCompanion data) {
    return ArtistRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      thumbnailUrl: data.thumbnailUrl.present ? data.thumbnailUrl.value : this.thumbnailUrl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtistRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('thumbnailUrl: $thumbnailUrl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, name, thumbnailUrl);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtistRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.thumbnailUrl == this.thumbnailUrl);
}

class ArtistsCompanion extends UpdateCompanion<ArtistRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> thumbnailUrl;
  final Value<int> rowid;
  const ArtistsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String name,
    this.thumbnailUrl = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<ArtistRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? thumbnailUrl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistsCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? id, Value<String>? name, Value<String?>? thumbnailUrl, Value<int>? rowid}) {
    return ArtistsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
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
    return (StringBuffer('ArtistsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LikesTable extends Likes with TableInfo<$LikesTable, LikeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LikesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _likedAtMeta = const VerificationMeta('likedAt');
  @override
  late final GeneratedColumn<int> likedAt = GeneratedColumn<int>('liked_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, trackId, likedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'likes';
  @override
  VerificationContext validateIntegrity(Insertable<LikeRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('liked_at')) {
      context.handle(_likedAtMeta, likedAt.isAcceptableOrUnknown(data['liked_at']!, _likedAtMeta));
    } else if (isInserting) {
      context.missing(_likedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  LikeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LikeRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      likedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}liked_at'])!,
    );
  }

  @override
  $LikesTable createAlias(String alias) {
    return $LikesTable(attachedDatabase, alias);
  }
}

class LikeRow extends DataClass implements Insertable<LikeRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String trackId;
  final int likedAt;
  const LikeRow({required this.hlc, required this.deleted, required this.updatedBy, required this.trackId, required this.likedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['track_id'] = Variable<String>(trackId);
    map['liked_at'] = Variable<int>(likedAt);
    return map;
  }

  LikesCompanion toCompanion(bool nullToAbsent) {
    return LikesCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), trackId: Value(trackId), likedAt: Value(likedAt));
  }

  factory LikeRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LikeRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      trackId: serializer.fromJson<String>(json['track_id']),
      likedAt: serializer.fromJson<int>(json['liked_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'track_id': serializer.toJson<String>(trackId),
      'liked_at': serializer.toJson<int>(likedAt),
    };
  }

  LikeRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? trackId, int? likedAt}) =>
      LikeRow(hlc: hlc ?? this.hlc, deleted: deleted ?? this.deleted, updatedBy: updatedBy ?? this.updatedBy, trackId: trackId ?? this.trackId, likedAt: likedAt ?? this.likedAt);
  LikeRow copyWithCompanion(LikesCompanion data) {
    return LikeRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      likedAt: data.likedAt.present ? data.likedAt.value : this.likedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LikeRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('likedAt: $likedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, trackId, likedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LikeRow && other.hlc == this.hlc && other.deleted == this.deleted && other.updatedBy == this.updatedBy && other.trackId == this.trackId && other.likedAt == this.likedAt);
}

class LikesCompanion extends UpdateCompanion<LikeRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> trackId;
  final Value<int> likedAt;
  final Value<int> rowid;
  const LikesCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.trackId = const Value.absent(),
    this.likedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LikesCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String trackId,
    required int likedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       likedAt = Value(likedAt);
  static Insertable<LikeRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? trackId,
    Expression<int>? likedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (trackId != null) 'track_id': trackId,
      if (likedAt != null) 'liked_at': likedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LikesCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? trackId, Value<int>? likedAt, Value<int>? rowid}) {
    return LikesCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      trackId: trackId ?? this.trackId,
      likedAt: likedAt ?? this.likedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (likedAt.present) {
      map['liked_at'] = Variable<int>(likedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LikesCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('likedAt: $likedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedTracksTable extends SavedTracks with TableInfo<$SavedTracksTable, SavedTrackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedTracksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _savedAtMeta = const VerificationMeta('savedAt');
  @override
  late final GeneratedColumn<int> savedAt = GeneratedColumn<int>('saved_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, trackId, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_tracks';
  @override
  VerificationContext validateIntegrity(Insertable<SavedTrackRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(_savedAtMeta, savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta));
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  SavedTrackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedTrackRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      savedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}saved_at'])!,
    );
  }

  @override
  $SavedTracksTable createAlias(String alias) {
    return $SavedTracksTable(attachedDatabase, alias);
  }
}

class SavedTrackRow extends DataClass implements Insertable<SavedTrackRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String trackId;
  final int savedAt;
  const SavedTrackRow({required this.hlc, required this.deleted, required this.updatedBy, required this.trackId, required this.savedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['track_id'] = Variable<String>(trackId);
    map['saved_at'] = Variable<int>(savedAt);
    return map;
  }

  SavedTracksCompanion toCompanion(bool nullToAbsent) {
    return SavedTracksCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), trackId: Value(trackId), savedAt: Value(savedAt));
  }

  factory SavedTrackRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedTrackRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      trackId: serializer.fromJson<String>(json['track_id']),
      savedAt: serializer.fromJson<int>(json['saved_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'track_id': serializer.toJson<String>(trackId),
      'saved_at': serializer.toJson<int>(savedAt),
    };
  }

  SavedTrackRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? trackId, int? savedAt}) =>
      SavedTrackRow(hlc: hlc ?? this.hlc, deleted: deleted ?? this.deleted, updatedBy: updatedBy ?? this.updatedBy, trackId: trackId ?? this.trackId, savedAt: savedAt ?? this.savedAt);
  SavedTrackRow copyWithCompanion(SavedTracksCompanion data) {
    return SavedTrackRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedTrackRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, trackId, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedTrackRow && other.hlc == this.hlc && other.deleted == this.deleted && other.updatedBy == this.updatedBy && other.trackId == this.trackId && other.savedAt == this.savedAt);
}

class SavedTracksCompanion extends UpdateCompanion<SavedTrackRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> trackId;
  final Value<int> savedAt;
  final Value<int> rowid;
  const SavedTracksCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.trackId = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedTracksCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String trackId,
    required int savedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       savedAt = Value(savedAt);
  static Insertable<SavedTrackRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? trackId,
    Expression<int>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (trackId != null) 'track_id': trackId,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedTracksCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? trackId, Value<int>? savedAt, Value<int>? rowid}) {
    return SavedTracksCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      trackId: trackId ?? this.trackId,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<int>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedTracksCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedAlbumsTable extends SavedAlbums with TableInfo<$SavedAlbumsTable, SavedAlbumRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedAlbumsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _albumIdMeta = const VerificationMeta('albumId');
  @override
  late final GeneratedColumn<String> albumId = GeneratedColumn<String>('album_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _savedAtMeta = const VerificationMeta('savedAt');
  @override
  late final GeneratedColumn<int> savedAt = GeneratedColumn<int>('saved_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta('pinnedAt');
  @override
  late final GeneratedColumn<int> pinnedAt = GeneratedColumn<int>('pinned_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, albumId, savedAt, pinnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_albums';
  @override
  VerificationContext validateIntegrity(Insertable<SavedAlbumRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('album_id')) {
      context.handle(_albumIdMeta, albumId.isAcceptableOrUnknown(data['album_id']!, _albumIdMeta));
    } else if (isInserting) {
      context.missing(_albumIdMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(_savedAtMeta, savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta));
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    if (data.containsKey('pinned_at')) {
      context.handle(_pinnedAtMeta, pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {albumId};
  @override
  SavedAlbumRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedAlbumRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      albumId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}album_id'])!,
      savedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}saved_at'])!,
      pinnedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}pinned_at']),
    );
  }

  @override
  $SavedAlbumsTable createAlias(String alias) {
    return $SavedAlbumsTable(attachedDatabase, alias);
  }
}

class SavedAlbumRow extends DataClass implements Insertable<SavedAlbumRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String albumId;
  final int savedAt;
  final int? pinnedAt;
  const SavedAlbumRow({required this.hlc, required this.deleted, required this.updatedBy, required this.albumId, required this.savedAt, this.pinnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['album_id'] = Variable<String>(albumId);
    map['saved_at'] = Variable<int>(savedAt);
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<int>(pinnedAt);
    }
    return map;
  }

  SavedAlbumsCompanion toCompanion(bool nullToAbsent) {
    return SavedAlbumsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      albumId: Value(albumId),
      savedAt: Value(savedAt),
      pinnedAt: pinnedAt == null && nullToAbsent ? const Value.absent() : Value(pinnedAt),
    );
  }

  factory SavedAlbumRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedAlbumRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      albumId: serializer.fromJson<String>(json['album_id']),
      savedAt: serializer.fromJson<int>(json['saved_at']),
      pinnedAt: serializer.fromJson<int?>(json['pinned_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'album_id': serializer.toJson<String>(albumId),
      'saved_at': serializer.toJson<int>(savedAt),
      'pinned_at': serializer.toJson<int?>(pinnedAt),
    };
  }

  SavedAlbumRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? albumId, int? savedAt, Value<int?> pinnedAt = const Value.absent()}) => SavedAlbumRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    albumId: albumId ?? this.albumId,
    savedAt: savedAt ?? this.savedAt,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
  );
  SavedAlbumRow copyWithCompanion(SavedAlbumsCompanion data) {
    return SavedAlbumRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      albumId: data.albumId.present ? data.albumId.value : this.albumId,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedAlbumRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('albumId: $albumId, ')
          ..write('savedAt: $savedAt, ')
          ..write('pinnedAt: $pinnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, albumId, savedAt, pinnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedAlbumRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.albumId == this.albumId &&
          other.savedAt == this.savedAt &&
          other.pinnedAt == this.pinnedAt);
}

class SavedAlbumsCompanion extends UpdateCompanion<SavedAlbumRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> albumId;
  final Value<int> savedAt;
  final Value<int?> pinnedAt;
  final Value<int> rowid;
  const SavedAlbumsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.albumId = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedAlbumsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String albumId,
    required int savedAt,
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : albumId = Value(albumId),
       savedAt = Value(savedAt);
  static Insertable<SavedAlbumRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? albumId,
    Expression<int>? savedAt,
    Expression<int>? pinnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (albumId != null) 'album_id': albumId,
      if (savedAt != null) 'saved_at': savedAt,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedAlbumsCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? albumId, Value<int>? savedAt, Value<int?>? pinnedAt, Value<int>? rowid}) {
    return SavedAlbumsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      albumId: albumId ?? this.albumId,
      savedAt: savedAt ?? this.savedAt,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (albumId.present) {
      map['album_id'] = Variable<String>(albumId.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<int>(savedAt.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<int>(pinnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedAlbumsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('albumId: $albumId, ')
          ..write('savedAt: $savedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FollowedArtistsTable extends FollowedArtists with TableInfo<$FollowedArtistsTable, FollowedArtistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FollowedArtistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _artistIdMeta = const VerificationMeta('artistId');
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>('artist_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _followedAtMeta = const VerificationMeta('followedAt');
  @override
  late final GeneratedColumn<int> followedAt = GeneratedColumn<int>('followed_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta('pinnedAt');
  @override
  late final GeneratedColumn<int> pinnedAt = GeneratedColumn<int>('pinned_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, artistId, followedAt, pinnedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'followed_artists';
  @override
  VerificationContext validateIntegrity(Insertable<FollowedArtistRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('artist_id')) {
      context.handle(_artistIdMeta, artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta));
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('followed_at')) {
      context.handle(_followedAtMeta, followedAt.isAcceptableOrUnknown(data['followed_at']!, _followedAtMeta));
    } else if (isInserting) {
      context.missing(_followedAtMeta);
    }
    if (data.containsKey('pinned_at')) {
      context.handle(_pinnedAtMeta, pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artistId};
  @override
  FollowedArtistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FollowedArtistRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      artistId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artist_id'])!,
      followedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}followed_at'])!,
      pinnedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}pinned_at']),
    );
  }

  @override
  $FollowedArtistsTable createAlias(String alias) {
    return $FollowedArtistsTable(attachedDatabase, alias);
  }
}

class FollowedArtistRow extends DataClass implements Insertable<FollowedArtistRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String artistId;
  final int followedAt;
  final int? pinnedAt;
  const FollowedArtistRow({required this.hlc, required this.deleted, required this.updatedBy, required this.artistId, required this.followedAt, this.pinnedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['artist_id'] = Variable<String>(artistId);
    map['followed_at'] = Variable<int>(followedAt);
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<int>(pinnedAt);
    }
    return map;
  }

  FollowedArtistsCompanion toCompanion(bool nullToAbsent) {
    return FollowedArtistsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      artistId: Value(artistId),
      followedAt: Value(followedAt),
      pinnedAt: pinnedAt == null && nullToAbsent ? const Value.absent() : Value(pinnedAt),
    );
  }

  factory FollowedArtistRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FollowedArtistRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      artistId: serializer.fromJson<String>(json['artist_id']),
      followedAt: serializer.fromJson<int>(json['followed_at']),
      pinnedAt: serializer.fromJson<int?>(json['pinned_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'artist_id': serializer.toJson<String>(artistId),
      'followed_at': serializer.toJson<int>(followedAt),
      'pinned_at': serializer.toJson<int?>(pinnedAt),
    };
  }

  FollowedArtistRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? artistId, int? followedAt, Value<int?> pinnedAt = const Value.absent()}) => FollowedArtistRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    artistId: artistId ?? this.artistId,
    followedAt: followedAt ?? this.followedAt,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
  );
  FollowedArtistRow copyWithCompanion(FollowedArtistsCompanion data) {
    return FollowedArtistRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      followedAt: data.followedAt.present ? data.followedAt.value : this.followedAt,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FollowedArtistRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('artistId: $artistId, ')
          ..write('followedAt: $followedAt, ')
          ..write('pinnedAt: $pinnedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, artistId, followedAt, pinnedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FollowedArtistRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.artistId == this.artistId &&
          other.followedAt == this.followedAt &&
          other.pinnedAt == this.pinnedAt);
}

class FollowedArtistsCompanion extends UpdateCompanion<FollowedArtistRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> artistId;
  final Value<int> followedAt;
  final Value<int?> pinnedAt;
  final Value<int> rowid;
  const FollowedArtistsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.artistId = const Value.absent(),
    this.followedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FollowedArtistsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String artistId,
    required int followedAt,
    this.pinnedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : artistId = Value(artistId),
       followedAt = Value(followedAt);
  static Insertable<FollowedArtistRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? artistId,
    Expression<int>? followedAt,
    Expression<int>? pinnedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (artistId != null) 'artist_id': artistId,
      if (followedAt != null) 'followed_at': followedAt,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FollowedArtistsCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? artistId, Value<int>? followedAt, Value<int?>? pinnedAt, Value<int>? rowid}) {
    return FollowedArtistsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      artistId: artistId ?? this.artistId,
      followedAt: followedAt ?? this.followedAt,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (followedAt.present) {
      map['followed_at'] = Variable<int>(followedAt.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<int>(pinnedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FollowedArtistsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('artistId: $artistId, ')
          ..write('followedAt: $followedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistsTable extends Playlists with TableInfo<$PlaylistsTable, PlaylistRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 100),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>('description', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _coverModeMeta = const VerificationMeta('coverMode');
  @override
  late final GeneratedColumn<String> coverMode = GeneratedColumn<String>(
    'cover_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _coverObjectMeta = const VerificationMeta('coverObject');
  @override
  late final GeneratedColumn<String> coverObject = GeneratedColumn<String>('cover_object', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceRefMeta = const VerificationMeta('sourceRef');
  @override
  late final GeneratedColumn<String> sourceRef = GeneratedColumn<String>('source_ref', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sourceSyncedAtMeta = const VerificationMeta('sourceSyncedAt');
  @override
  late final GeneratedColumn<int> sourceSyncedAt = GeneratedColumn<int>('source_synced_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pinnedAtMeta = const VerificationMeta('pinnedAt');
  @override
  late final GeneratedColumn<int> pinnedAt = GeneratedColumn<int>('pinned_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>('created_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, name, description, coverMode, coverObject, sourceRef, sourceSyncedAt, pinnedAt, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(Insertable<PlaylistRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(_descriptionMeta, description.isAcceptableOrUnknown(data['description']!, _descriptionMeta));
    }
    if (data.containsKey('cover_mode')) {
      context.handle(_coverModeMeta, coverMode.isAcceptableOrUnknown(data['cover_mode']!, _coverModeMeta));
    }
    if (data.containsKey('cover_object')) {
      context.handle(_coverObjectMeta, coverObject.isAcceptableOrUnknown(data['cover_object']!, _coverObjectMeta));
    }
    if (data.containsKey('source_ref')) {
      context.handle(_sourceRefMeta, sourceRef.isAcceptableOrUnknown(data['source_ref']!, _sourceRefMeta));
    }
    if (data.containsKey('source_synced_at')) {
      context.handle(_sourceSyncedAtMeta, sourceSyncedAt.isAcceptableOrUnknown(data['source_synced_at']!, _sourceSyncedAtMeta));
    }
    if (data.containsKey('pinned_at')) {
      context.handle(_pinnedAtMeta, pinnedAt.isAcceptableOrUnknown(data['pinned_at']!, _pinnedAtMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      description: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}description']),
      coverMode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cover_mode'])!,
      coverObject: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cover_object']),
      sourceRef: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}source_ref']),
      sourceSyncedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}source_synced_at']),
      pinnedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}pinned_at']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PlaylistsTable createAlias(String alias) {
    return $PlaylistsTable(attachedDatabase, alias);
  }
}

class PlaylistRow extends DataClass implements Insertable<PlaylistRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String name;
  final String? description;
  final String coverMode;
  final String? coverObject;
  final String? sourceRef;
  final int? sourceSyncedAt;
  final int? pinnedAt;
  final int createdAt;
  const PlaylistRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.name,
    this.description,
    required this.coverMode,
    this.coverObject,
    this.sourceRef,
    this.sourceSyncedAt,
    this.pinnedAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    map['cover_mode'] = Variable<String>(coverMode);
    if (!nullToAbsent || coverObject != null) {
      map['cover_object'] = Variable<String>(coverObject);
    }
    if (!nullToAbsent || sourceRef != null) {
      map['source_ref'] = Variable<String>(sourceRef);
    }
    if (!nullToAbsent || sourceSyncedAt != null) {
      map['source_synced_at'] = Variable<int>(sourceSyncedAt);
    }
    if (!nullToAbsent || pinnedAt != null) {
      map['pinned_at'] = Variable<int>(pinnedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      description: description == null && nullToAbsent ? const Value.absent() : Value(description),
      coverMode: Value(coverMode),
      coverObject: coverObject == null && nullToAbsent ? const Value.absent() : Value(coverObject),
      sourceRef: sourceRef == null && nullToAbsent ? const Value.absent() : Value(sourceRef),
      sourceSyncedAt: sourceSyncedAt == null && nullToAbsent ? const Value.absent() : Value(sourceSyncedAt),
      pinnedAt: pinnedAt == null && nullToAbsent ? const Value.absent() : Value(pinnedAt),
      createdAt: Value(createdAt),
    );
  }

  factory PlaylistRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      coverMode: serializer.fromJson<String>(json['cover_mode']),
      coverObject: serializer.fromJson<String?>(json['cover_object']),
      sourceRef: serializer.fromJson<String?>(json['source_ref']),
      sourceSyncedAt: serializer.fromJson<int?>(json['source_synced_at']),
      pinnedAt: serializer.fromJson<int?>(json['pinned_at']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'cover_mode': serializer.toJson<String>(coverMode),
      'cover_object': serializer.toJson<String?>(coverObject),
      'source_ref': serializer.toJson<String?>(sourceRef),
      'source_synced_at': serializer.toJson<int?>(sourceSyncedAt),
      'pinned_at': serializer.toJson<int?>(pinnedAt),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  PlaylistRow copyWith({
    String? hlc,
    bool? deleted,
    String? updatedBy,
    String? id,
    String? name,
    Value<String?> description = const Value.absent(),
    String? coverMode,
    Value<String?> coverObject = const Value.absent(),
    Value<String?> sourceRef = const Value.absent(),
    Value<int?> sourceSyncedAt = const Value.absent(),
    Value<int?> pinnedAt = const Value.absent(),
    int? createdAt,
  }) => PlaylistRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    coverMode: coverMode ?? this.coverMode,
    coverObject: coverObject.present ? coverObject.value : this.coverObject,
    sourceRef: sourceRef.present ? sourceRef.value : this.sourceRef,
    sourceSyncedAt: sourceSyncedAt.present ? sourceSyncedAt.value : this.sourceSyncedAt,
    pinnedAt: pinnedAt.present ? pinnedAt.value : this.pinnedAt,
    createdAt: createdAt ?? this.createdAt,
  );
  PlaylistRow copyWithCompanion(PlaylistsCompanion data) {
    return PlaylistRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present ? data.description.value : this.description,
      coverMode: data.coverMode.present ? data.coverMode.value : this.coverMode,
      coverObject: data.coverObject.present ? data.coverObject.value : this.coverObject,
      sourceRef: data.sourceRef.present ? data.sourceRef.value : this.sourceRef,
      sourceSyncedAt: data.sourceSyncedAt.present ? data.sourceSyncedAt.value : this.sourceSyncedAt,
      pinnedAt: data.pinnedAt.present ? data.pinnedAt.value : this.pinnedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverMode: $coverMode, ')
          ..write('coverObject: $coverObject, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('sourceSyncedAt: $sourceSyncedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, name, description, coverMode, coverObject, sourceRef, sourceSyncedAt, pinnedAt, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.coverMode == this.coverMode &&
          other.coverObject == this.coverObject &&
          other.sourceRef == this.sourceRef &&
          other.sourceSyncedAt == this.sourceSyncedAt &&
          other.pinnedAt == this.pinnedAt &&
          other.createdAt == this.createdAt);
}

class PlaylistsCompanion extends UpdateCompanion<PlaylistRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> description;
  final Value<String> coverMode;
  final Value<String?> coverObject;
  final Value<String?> sourceRef;
  final Value<int?> sourceSyncedAt;
  final Value<int?> pinnedAt;
  final Value<int> createdAt;
  final Value<int> rowid;
  const PlaylistsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.coverMode = const Value.absent(),
    this.coverObject = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.sourceSyncedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.coverMode = const Value.absent(),
    this.coverObject = const Value.absent(),
    this.sourceRef = const Value.absent(),
    this.sourceSyncedAt = const Value.absent(),
    this.pinnedAt = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<PlaylistRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? coverMode,
    Expression<String>? coverObject,
    Expression<String>? sourceRef,
    Expression<int>? sourceSyncedAt,
    Expression<int>? pinnedAt,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (coverMode != null) 'cover_mode': coverMode,
      if (coverObject != null) 'cover_object': coverObject,
      if (sourceRef != null) 'source_ref': sourceRef,
      if (sourceSyncedAt != null) 'source_synced_at': sourceSyncedAt,
      if (pinnedAt != null) 'pinned_at': pinnedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? description,
    Value<String>? coverMode,
    Value<String?>? coverObject,
    Value<String?>? sourceRef,
    Value<int?>? sourceSyncedAt,
    Value<int?>? pinnedAt,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return PlaylistsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverMode: coverMode ?? this.coverMode,
      coverObject: coverObject ?? this.coverObject,
      sourceRef: sourceRef ?? this.sourceRef,
      sourceSyncedAt: sourceSyncedAt ?? this.sourceSyncedAt,
      pinnedAt: pinnedAt ?? this.pinnedAt,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverMode.present) {
      map['cover_mode'] = Variable<String>(coverMode.value);
    }
    if (coverObject.present) {
      map['cover_object'] = Variable<String>(coverObject.value);
    }
    if (sourceRef.present) {
      map['source_ref'] = Variable<String>(sourceRef.value);
    }
    if (sourceSyncedAt.present) {
      map['source_synced_at'] = Variable<int>(sourceSyncedAt.value);
    }
    if (pinnedAt.present) {
      map['pinned_at'] = Variable<int>(pinnedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverMode: $coverMode, ')
          ..write('coverObject: $coverObject, ')
          ..write('sourceRef: $sourceRef, ')
          ..write('sourceSyncedAt: $sourceSyncedAt, ')
          ..write('pinnedAt: $pinnedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaylistItemsTable extends PlaylistItems with TableInfo<$PlaylistItemsTable, PlaylistItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaylistItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _playlistIdMeta = const VerificationMeta('playlistId');
  @override
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>('playlist_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta = const VerificationMeta('position');
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>('position', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addedAtMeta = const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>('added_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, playlistId, trackId, position, addedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_items';
  @override
  VerificationContext validateIntegrity(Insertable<PlaylistItemRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('playlist_id')) {
      context.handle(_playlistIdMeta, playlistId.isAcceptableOrUnknown(data['playlist_id']!, _playlistIdMeta));
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta, position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta, addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlaylistItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistItemRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      playlistId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}playlist_id'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      position: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}position'])!,
      addedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}added_at'])!,
    );
  }

  @override
  $PlaylistItemsTable createAlias(String alias) {
    return $PlaylistItemsTable(attachedDatabase, alias);
  }
}

class PlaylistItemRow extends DataClass implements Insertable<PlaylistItemRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String playlistId;
  final String trackId;
  final String position;
  final int addedAt;
  const PlaylistItemRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.playlistId,
    required this.trackId,
    required this.position,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['playlist_id'] = Variable<String>(playlistId);
    map['track_id'] = Variable<String>(trackId);
    map['position'] = Variable<String>(position);
    map['added_at'] = Variable<int>(addedAt);
    return map;
  }

  PlaylistItemsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistItemsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      playlistId: Value(playlistId),
      trackId: Value(trackId),
      position: Value(position),
      addedAt: Value(addedAt),
    );
  }

  factory PlaylistItemRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistItemRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      position: serializer.fromJson<String>(json['position']),
      addedAt: serializer.fromJson<int>(json['added_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'playlist_id': serializer.toJson<String>(playlistId),
      'track_id': serializer.toJson<String>(trackId),
      'position': serializer.toJson<String>(position),
      'added_at': serializer.toJson<int>(addedAt),
    };
  }

  PlaylistItemRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? playlistId, String? trackId, String? position, int? addedAt}) => PlaylistItemRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    playlistId: playlistId ?? this.playlistId,
    trackId: trackId ?? this.trackId,
    position: position ?? this.position,
    addedAt: addedAt ?? this.addedAt,
  );
  PlaylistItemRow copyWithCompanion(PlaylistItemsCompanion data) {
    return PlaylistItemRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      playlistId: data.playlistId.present ? data.playlistId.value : this.playlistId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      position: data.position.present ? data.position.value : this.position,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, playlistId, trackId, position, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistItemRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.playlistId == this.playlistId &&
          other.trackId == this.trackId &&
          other.position == this.position &&
          other.addedAt == this.addedAt);
}

class PlaylistItemsCompanion extends UpdateCompanion<PlaylistItemRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> playlistId;
  final Value<String> trackId;
  final Value<String> position;
  final Value<int> addedAt;
  final Value<int> rowid;
  const PlaylistItemsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.position = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistItemsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String playlistId,
    required String trackId,
    required String position,
    required int addedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       playlistId = Value(playlistId),
       trackId = Value(trackId),
       position = Value(position),
       addedAt = Value(addedAt);
  static Insertable<PlaylistItemRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? playlistId,
    Expression<String>? trackId,
    Expression<String>? position,
    Expression<int>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (playlistId != null) 'playlist_id': playlistId,
      if (trackId != null) 'track_id': trackId,
      if (position != null) 'position': position,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistItemsCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? playlistId,
    Value<String>? trackId,
    Value<String>? position,
    Value<int>? addedAt,
    Value<int>? rowid,
  }) {
    return PlaylistItemsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      playlistId: playlistId ?? this.playlistId,
      trackId: trackId ?? this.trackId,
      position: position ?? this.position,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistItemsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('playlistId: $playlistId, ')
          ..write('trackId: $trackId, ')
          ..write('position: $position, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HistoryTable extends History with TableInfo<$HistoryTable, HistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _startedAtMeta = const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<int> startedAt = GeneratedColumn<int>('started_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _msPlayedMeta = const VerificationMeta('msPlayed');
  @override
  late final GeneratedColumn<int> msPlayed = GeneratedColumn<int>('ms_played', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _countedMeta = const VerificationMeta('counted');
  @override
  late final GeneratedColumn<bool> counted = GeneratedColumn<bool>(
    'counted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("counted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contextTypeMeta = const VerificationMeta('contextType');
  @override
  late final GeneratedColumn<String> contextType = GeneratedColumn<String>('context_type', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _contextIdMeta = const VerificationMeta('contextId');
  @override
  late final GeneratedColumn<String> contextId = GeneratedColumn<String>('context_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _deviceIdMeta = const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>('device_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, trackId, startedAt, msPlayed, counted, contextType, contextId, deviceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history';
  @override
  VerificationContext validateIntegrity(Insertable<HistoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta, startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ms_played')) {
      context.handle(_msPlayedMeta, msPlayed.isAcceptableOrUnknown(data['ms_played']!, _msPlayedMeta));
    }
    if (data.containsKey('counted')) {
      context.handle(_countedMeta, counted.isAcceptableOrUnknown(data['counted']!, _countedMeta));
    }
    if (data.containsKey('context_type')) {
      context.handle(_contextTypeMeta, contextType.isAcceptableOrUnknown(data['context_type']!, _contextTypeMeta));
    }
    if (data.containsKey('context_id')) {
      context.handle(_contextIdMeta, contextId.isAcceptableOrUnknown(data['context_id']!, _contextIdMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta, deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      startedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}started_at'])!,
      msPlayed: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ms_played'])!,
      counted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}counted'])!,
      contextType: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}context_type']),
      contextId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}context_id']),
      deviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
    );
  }

  @override
  $HistoryTable createAlias(String alias) {
    return $HistoryTable(attachedDatabase, alias);
  }
}

class HistoryRow extends DataClass implements Insertable<HistoryRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String trackId;
  final int startedAt;
  final int msPlayed;
  final bool counted;
  final String? contextType;
  final String? contextId;
  final String deviceId;
  const HistoryRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.trackId,
    required this.startedAt,
    required this.msPlayed,
    required this.counted,
    this.contextType,
    this.contextId,
    required this.deviceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['track_id'] = Variable<String>(trackId);
    map['started_at'] = Variable<int>(startedAt);
    map['ms_played'] = Variable<int>(msPlayed);
    map['counted'] = Variable<bool>(counted);
    if (!nullToAbsent || contextType != null) {
      map['context_type'] = Variable<String>(contextType);
    }
    if (!nullToAbsent || contextId != null) {
      map['context_id'] = Variable<String>(contextId);
    }
    map['device_id'] = Variable<String>(deviceId);
    return map;
  }

  HistoryCompanion toCompanion(bool nullToAbsent) {
    return HistoryCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      trackId: Value(trackId),
      startedAt: Value(startedAt),
      msPlayed: Value(msPlayed),
      counted: Value(counted),
      contextType: contextType == null && nullToAbsent ? const Value.absent() : Value(contextType),
      contextId: contextId == null && nullToAbsent ? const Value.absent() : Value(contextId),
      deviceId: Value(deviceId),
    );
  }

  factory HistoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      startedAt: serializer.fromJson<int>(json['started_at']),
      msPlayed: serializer.fromJson<int>(json['ms_played']),
      counted: serializer.fromJson<bool>(json['counted']),
      contextType: serializer.fromJson<String?>(json['context_type']),
      contextId: serializer.fromJson<String?>(json['context_id']),
      deviceId: serializer.fromJson<String>(json['device_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'track_id': serializer.toJson<String>(trackId),
      'started_at': serializer.toJson<int>(startedAt),
      'ms_played': serializer.toJson<int>(msPlayed),
      'counted': serializer.toJson<bool>(counted),
      'context_type': serializer.toJson<String?>(contextType),
      'context_id': serializer.toJson<String?>(contextId),
      'device_id': serializer.toJson<String>(deviceId),
    };
  }

  HistoryRow copyWith({
    String? hlc,
    bool? deleted,
    String? updatedBy,
    String? id,
    String? trackId,
    int? startedAt,
    int? msPlayed,
    bool? counted,
    Value<String?> contextType = const Value.absent(),
    Value<String?> contextId = const Value.absent(),
    String? deviceId,
  }) => HistoryRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    startedAt: startedAt ?? this.startedAt,
    msPlayed: msPlayed ?? this.msPlayed,
    counted: counted ?? this.counted,
    contextType: contextType.present ? contextType.value : this.contextType,
    contextId: contextId.present ? contextId.value : this.contextId,
    deviceId: deviceId ?? this.deviceId,
  );
  HistoryRow copyWithCompanion(HistoryCompanion data) {
    return HistoryRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      msPlayed: data.msPlayed.present ? data.msPlayed.value : this.msPlayed,
      counted: data.counted.present ? data.counted.value : this.counted,
      contextType: data.contextType.present ? data.contextType.value : this.contextType,
      contextId: data.contextId.present ? data.contextId.value : this.contextId,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('startedAt: $startedAt, ')
          ..write('msPlayed: $msPlayed, ')
          ..write('counted: $counted, ')
          ..write('contextType: $contextType, ')
          ..write('contextId: $contextId, ')
          ..write('deviceId: $deviceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, trackId, startedAt, msPlayed, counted, contextType, contextId, deviceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.startedAt == this.startedAt &&
          other.msPlayed == this.msPlayed &&
          other.counted == this.counted &&
          other.contextType == this.contextType &&
          other.contextId == this.contextId &&
          other.deviceId == this.deviceId);
}

class HistoryCompanion extends UpdateCompanion<HistoryRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> trackId;
  final Value<int> startedAt;
  final Value<int> msPlayed;
  final Value<bool> counted;
  final Value<String?> contextType;
  final Value<String?> contextId;
  final Value<String> deviceId;
  final Value<int> rowid;
  const HistoryCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.msPlayed = const Value.absent(),
    this.counted = const Value.absent(),
    this.contextType = const Value.absent(),
    this.contextId = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String trackId,
    required int startedAt,
    this.msPlayed = const Value.absent(),
    this.counted = const Value.absent(),
    this.contextType = const Value.absent(),
    this.contextId = const Value.absent(),
    required String deviceId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trackId = Value(trackId),
       startedAt = Value(startedAt),
       deviceId = Value(deviceId);
  static Insertable<HistoryRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? trackId,
    Expression<int>? startedAt,
    Expression<int>? msPlayed,
    Expression<bool>? counted,
    Expression<String>? contextType,
    Expression<String>? contextId,
    Expression<String>? deviceId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (startedAt != null) 'started_at': startedAt,
      if (msPlayed != null) 'ms_played': msPlayed,
      if (counted != null) 'counted': counted,
      if (contextType != null) 'context_type': contextType,
      if (contextId != null) 'context_id': contextId,
      if (deviceId != null) 'device_id': deviceId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? trackId,
    Value<int>? startedAt,
    Value<int>? msPlayed,
    Value<bool>? counted,
    Value<String?>? contextType,
    Value<String?>? contextId,
    Value<String>? deviceId,
    Value<int>? rowid,
  }) {
    return HistoryCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      startedAt: startedAt ?? this.startedAt,
      msPlayed: msPlayed ?? this.msPlayed,
      counted: counted ?? this.counted,
      contextType: contextType ?? this.contextType,
      contextId: contextId ?? this.contextId,
      deviceId: deviceId ?? this.deviceId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<int>(startedAt.value);
    }
    if (msPlayed.present) {
      map['ms_played'] = Variable<int>(msPlayed.value);
    }
    if (counted.present) {
      map['counted'] = Variable<bool>(counted.value);
    }
    if (contextType.present) {
      map['context_type'] = Variable<String>(contextType.value);
    }
    if (contextId.present) {
      map['context_id'] = Variable<String>(contextId.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('startedAt: $startedAt, ')
          ..write('msPlayed: $msPlayed, ')
          ..write('counted: $counted, ')
          ..write('contextType: $contextType, ')
          ..write('contextId: $contextId, ')
          ..write('deviceId: $deviceId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LyricsEditsTable extends LyricsEdits with TableInfo<$LyricsEditsTable, LyricsEditRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LyricsEditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>('kind', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>('text', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, trackId, kind, body];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lyrics_edits';
  @override
  VerificationContext validateIntegrity(Insertable<LyricsEditRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('text')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['text']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  LyricsEditRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LyricsEditRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}text'])!,
    );
  }

  @override
  $LyricsEditsTable createAlias(String alias) {
    return $LyricsEditsTable(attachedDatabase, alias);
  }
}

class LyricsEditRow extends DataClass implements Insertable<LyricsEditRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String trackId;
  final String kind;
  final String body;
  const LyricsEditRow({required this.hlc, required this.deleted, required this.updatedBy, required this.trackId, required this.kind, required this.body});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['track_id'] = Variable<String>(trackId);
    map['kind'] = Variable<String>(kind);
    map['text'] = Variable<String>(body);
    return map;
  }

  LyricsEditsCompanion toCompanion(bool nullToAbsent) {
    return LyricsEditsCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), trackId: Value(trackId), kind: Value(kind), body: Value(body));
  }

  factory LyricsEditRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LyricsEditRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      trackId: serializer.fromJson<String>(json['track_id']),
      kind: serializer.fromJson<String>(json['kind']),
      body: serializer.fromJson<String>(json['text']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'track_id': serializer.toJson<String>(trackId),
      'kind': serializer.toJson<String>(kind),
      'text': serializer.toJson<String>(body),
    };
  }

  LyricsEditRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? trackId, String? kind, String? body}) =>
      LyricsEditRow(hlc: hlc ?? this.hlc, deleted: deleted ?? this.deleted, updatedBy: updatedBy ?? this.updatedBy, trackId: trackId ?? this.trackId, kind: kind ?? this.kind, body: body ?? this.body);
  LyricsEditRow copyWithCompanion(LyricsEditsCompanion data) {
    return LyricsEditRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LyricsEditRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('kind: $kind, ')
          ..write('body: $body')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, trackId, kind, body);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LyricsEditRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.trackId == this.trackId &&
          other.kind == this.kind &&
          other.body == this.body);
}

class LyricsEditsCompanion extends UpdateCompanion<LyricsEditRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> trackId;
  final Value<String> kind;
  final Value<String> body;
  final Value<int> rowid;
  const LyricsEditsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.trackId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LyricsEditsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String trackId,
    required String kind,
    required String body,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       kind = Value(kind),
       body = Value(body);
  static Insertable<LyricsEditRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? trackId,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (trackId != null) 'track_id': trackId,
      if (kind != null) 'kind': kind,
      if (body != null) 'text': body,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LyricsEditsCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? trackId, Value<String>? kind, Value<String>? body, Value<int>? rowid}) {
    return LyricsEditsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      trackId: trackId ?? this.trackId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LyricsEditsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('trackId: $trackId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks with TableInfo<$BookmarksTable, BookmarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMsMeta = const VerificationMeta('positionMs');
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>('position_ms', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>('label', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>('created_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, trackId, positionMs, label, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(Insertable<BookmarkRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('position_ms')) {
      context.handle(_positionMsMeta, positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta));
    } else if (isInserting) {
      context.missing(_positionMsMeta);
    }
    if (data.containsKey('label')) {
      context.handle(_labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BookmarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookmarkRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      positionMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position_ms'])!,
      label: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}label']),
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class BookmarkRow extends DataClass implements Insertable<BookmarkRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String trackId;
  final int positionMs;
  final String? label;
  final int createdAt;
  const BookmarkRow({required this.hlc, required this.deleted, required this.updatedBy, required this.id, required this.trackId, required this.positionMs, this.label, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['track_id'] = Variable<String>(trackId);
    map['position_ms'] = Variable<int>(positionMs);
    if (!nullToAbsent || label != null) {
      map['label'] = Variable<String>(label);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      trackId: Value(trackId),
      positionMs: Value(positionMs),
      label: label == null && nullToAbsent ? const Value.absent() : Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory BookmarkRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookmarkRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      trackId: serializer.fromJson<String>(json['track_id']),
      positionMs: serializer.fromJson<int>(json['position_ms']),
      label: serializer.fromJson<String?>(json['label']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'track_id': serializer.toJson<String>(trackId),
      'position_ms': serializer.toJson<int>(positionMs),
      'label': serializer.toJson<String?>(label),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  BookmarkRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? trackId, int? positionMs, Value<String?> label = const Value.absent(), int? createdAt}) => BookmarkRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    trackId: trackId ?? this.trackId,
    positionMs: positionMs ?? this.positionMs,
    label: label.present ? label.value : this.label,
    createdAt: createdAt ?? this.createdAt,
  );
  BookmarkRow copyWithCompanion(BookmarksCompanion data) {
    return BookmarkRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      positionMs: data.positionMs.present ? data.positionMs.value : this.positionMs,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookmarkRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('positionMs: $positionMs, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, trackId, positionMs, label, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookmarkRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.trackId == this.trackId &&
          other.positionMs == this.positionMs &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<BookmarkRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> trackId;
  final Value<int> positionMs;
  final Value<String?> label;
  final Value<int> createdAt;
  final Value<int> rowid;
  const BookmarksCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.trackId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String trackId,
    required int positionMs,
    this.label = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       trackId = Value(trackId),
       positionMs = Value(positionMs),
       createdAt = Value(createdAt);
  static Insertable<BookmarkRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? trackId,
    Expression<int>? positionMs,
    Expression<String>? label,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (trackId != null) 'track_id': trackId,
      if (positionMs != null) 'position_ms': positionMs,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BookmarksCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? trackId,
    Value<int>? positionMs,
    Value<String?>? label,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return BookmarksCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      trackId: trackId ?? this.trackId,
      positionMs: positionMs ?? this.positionMs,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('trackId: $trackId, ')
          ..write('positionMs: $positionMs, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EqPresetsTable extends EqPresets with TableInfo<$EqPresetsTable, EqPresetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EqPresetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _gainsJsonMeta = const VerificationMeta('gainsJson');
  @override
  late final GeneratedColumn<String> gainsJson = GeneratedColumn<String>('gains_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _preampDbMeta = const VerificationMeta('preampDb');
  @override
  late final GeneratedColumn<double> preampDb = GeneratedColumn<double>('preamp_db', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>('created_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, name, gainsJson, preampDb, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eq_presets';
  @override
  VerificationContext validateIntegrity(Insertable<EqPresetRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('gains_json')) {
      context.handle(_gainsJsonMeta, gainsJson.isAcceptableOrUnknown(data['gains_json']!, _gainsJsonMeta));
    } else if (isInserting) {
      context.missing(_gainsJsonMeta);
    }
    if (data.containsKey('preamp_db')) {
      context.handle(_preampDbMeta, preampDb.isAcceptableOrUnknown(data['preamp_db']!, _preampDbMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EqPresetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EqPresetRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      gainsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}gains_json'])!,
      preampDb: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}preamp_db'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $EqPresetsTable createAlias(String alias) {
    return $EqPresetsTable(attachedDatabase, alias);
  }
}

class EqPresetRow extends DataClass implements Insertable<EqPresetRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String name;
  final String gainsJson;
  final double preampDb;
  final int createdAt;
  const EqPresetRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.name,
    required this.gainsJson,
    required this.preampDb,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['gains_json'] = Variable<String>(gainsJson);
    map['preamp_db'] = Variable<double>(preampDb);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  EqPresetsCompanion toCompanion(bool nullToAbsent) {
    return EqPresetsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      gainsJson: Value(gainsJson),
      preampDb: Value(preampDb),
      createdAt: Value(createdAt),
    );
  }

  factory EqPresetRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EqPresetRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      gainsJson: serializer.fromJson<String>(json['gains_json']),
      preampDb: serializer.fromJson<double>(json['preamp_db']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'gains_json': serializer.toJson<String>(gainsJson),
      'preamp_db': serializer.toJson<double>(preampDb),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  EqPresetRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? name, String? gainsJson, double? preampDb, int? createdAt}) => EqPresetRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    gainsJson: gainsJson ?? this.gainsJson,
    preampDb: preampDb ?? this.preampDb,
    createdAt: createdAt ?? this.createdAt,
  );
  EqPresetRow copyWithCompanion(EqPresetsCompanion data) {
    return EqPresetRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      gainsJson: data.gainsJson.present ? data.gainsJson.value : this.gainsJson,
      preampDb: data.preampDb.present ? data.preampDb.value : this.preampDb,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EqPresetRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gainsJson: $gainsJson, ')
          ..write('preampDb: $preampDb, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, name, gainsJson, preampDb, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EqPresetRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.gainsJson == this.gainsJson &&
          other.preampDb == this.preampDb &&
          other.createdAt == this.createdAt);
}

class EqPresetsCompanion extends UpdateCompanion<EqPresetRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<String> gainsJson;
  final Value<double> preampDb;
  final Value<int> createdAt;
  final Value<int> rowid;
  const EqPresetsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.gainsJson = const Value.absent(),
    this.preampDb = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EqPresetsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String name,
    required String gainsJson,
    this.preampDb = const Value.absent(),
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       gainsJson = Value(gainsJson),
       createdAt = Value(createdAt);
  static Insertable<EqPresetRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? gainsJson,
    Expression<double>? preampDb,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (gainsJson != null) 'gains_json': gainsJson,
      if (preampDb != null) 'preamp_db': preampDb,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EqPresetsCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? name,
    Value<String>? gainsJson,
    Value<double>? preampDb,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return EqPresetsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      gainsJson: gainsJson ?? this.gainsJson,
      preampDb: preampDb ?? this.preampDb,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (gainsJson.present) {
      map['gains_json'] = Variable<String>(gainsJson.value);
    }
    if (preampDb.present) {
      map['preamp_db'] = Variable<double>(preampDb.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EqPresetsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('gainsJson: $gainsJson, ')
          ..write('preampDb: $preampDb, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedQueuesTable extends SavedQueues with TableInfo<$SavedQueuesTable, SavedQueueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedQueuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trackIdsJsonMeta = const VerificationMeta('trackIdsJson');
  @override
  late final GeneratedColumn<String> trackIdsJson = GeneratedColumn<String>('track_ids_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>('created_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, name, trackIdsJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_queues';
  @override
  VerificationContext validateIntegrity(Insertable<SavedQueueRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('track_ids_json')) {
      context.handle(_trackIdsJsonMeta, trackIdsJson.isAcceptableOrUnknown(data['track_ids_json']!, _trackIdsJsonMeta));
    } else if (isInserting) {
      context.missing(_trackIdsJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedQueueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedQueueRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      trackIdsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_ids_json'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $SavedQueuesTable createAlias(String alias) {
    return $SavedQueuesTable(attachedDatabase, alias);
  }
}

class SavedQueueRow extends DataClass implements Insertable<SavedQueueRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String name;
  final String trackIdsJson;
  final int createdAt;
  const SavedQueueRow({required this.hlc, required this.deleted, required this.updatedBy, required this.id, required this.name, required this.trackIdsJson, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['track_ids_json'] = Variable<String>(trackIdsJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  SavedQueuesCompanion toCompanion(bool nullToAbsent) {
    return SavedQueuesCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      trackIdsJson: Value(trackIdsJson),
      createdAt: Value(createdAt),
    );
  }

  factory SavedQueueRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedQueueRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      trackIdsJson: serializer.fromJson<String>(json['track_ids_json']),
      createdAt: serializer.fromJson<int>(json['created_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'track_ids_json': serializer.toJson<String>(trackIdsJson),
      'created_at': serializer.toJson<int>(createdAt),
    };
  }

  SavedQueueRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? name, String? trackIdsJson, int? createdAt}) => SavedQueueRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    trackIdsJson: trackIdsJson ?? this.trackIdsJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedQueueRow copyWithCompanion(SavedQueuesCompanion data) {
    return SavedQueueRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      trackIdsJson: data.trackIdsJson.present ? data.trackIdsJson.value : this.trackIdsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedQueueRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('trackIdsJson: $trackIdsJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, name, trackIdsJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedQueueRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.trackIdsJson == this.trackIdsJson &&
          other.createdAt == this.createdAt);
}

class SavedQueuesCompanion extends UpdateCompanion<SavedQueueRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<String> trackIdsJson;
  final Value<int> createdAt;
  final Value<int> rowid;
  const SavedQueuesCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.trackIdsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedQueuesCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String name,
    required String trackIdsJson,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       trackIdsJson = Value(trackIdsJson),
       createdAt = Value(createdAt);
  static Insertable<SavedQueueRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? trackIdsJson,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (trackIdsJson != null) 'track_ids_json': trackIdsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedQueuesCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? name,
    Value<String>? trackIdsJson,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedQueuesCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      trackIdsJson: trackIdsJson ?? this.trackIdsJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (trackIdsJson.present) {
      map['track_ids_json'] = Variable<String>(trackIdsJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedQueuesCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('trackIdsJson: $trackIdsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SearchHistoryTable extends SearchHistory with TableInfo<$SearchHistoryTable, SearchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SearchHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>('kind', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>('value', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>('label', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, kind, value, label, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'search_history';
  @override
  VerificationContext validateIntegrity(Insertable<SearchHistoryRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('label')) {
      context.handle(_labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SearchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SearchHistoryRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
      label: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $SearchHistoryTable createAlias(String alias) {
    return $SearchHistoryTable(attachedDatabase, alias);
  }
}

class SearchHistoryRow extends DataClass implements Insertable<SearchHistoryRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String kind;
  final String value;
  final String label;
  final int at;
  const SearchHistoryRow({required this.hlc, required this.deleted, required this.updatedBy, required this.id, required this.kind, required this.value, required this.label, required this.at});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['value'] = Variable<String>(value);
    map['label'] = Variable<String>(label);
    map['at'] = Variable<int>(at);
    return map;
  }

  SearchHistoryCompanion toCompanion(bool nullToAbsent) {
    return SearchHistoryCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), id: Value(id), kind: Value(kind), value: Value(value), label: Value(label), at: Value(at));
  }

  factory SearchHistoryRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SearchHistoryRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      value: serializer.fromJson<String>(json['value']),
      label: serializer.fromJson<String>(json['label']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'value': serializer.toJson<String>(value),
      'label': serializer.toJson<String>(label),
      'at': serializer.toJson<int>(at),
    };
  }

  SearchHistoryRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? kind, String? value, String? label, int? at}) => SearchHistoryRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    value: value ?? this.value,
    label: label ?? this.label,
    at: at ?? this.at,
  );
  SearchHistoryRow copyWithCompanion(SearchHistoryCompanion data) {
    return SearchHistoryRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      value: data.value.present ? data.value.value : this.value,
      label: data.label.present ? data.label.value : this.label,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('label: $label, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, kind, value, label, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SearchHistoryRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.value == this.value &&
          other.label == this.label &&
          other.at == this.at);
}

class SearchHistoryCompanion extends UpdateCompanion<SearchHistoryRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> kind;
  final Value<String> value;
  final Value<String> label;
  final Value<int> at;
  final Value<int> rowid;
  const SearchHistoryCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.value = const Value.absent(),
    this.label = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SearchHistoryCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String kind,
    required String value,
    required String label,
    required int at,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       value = Value(value),
       label = Value(label),
       at = Value(at);
  static Insertable<SearchHistoryRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? value,
    Expression<String>? label,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (value != null) 'value': value,
      if (label != null) 'label': label,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SearchHistoryCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? kind,
    Value<String>? value,
    Value<String>? label,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return SearchHistoryCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      value: value ?? this.value,
      label: label ?? this.label,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SearchHistoryCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('value: $value, ')
          ..write('label: $label, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TasteSeedsTable extends TasteSeeds with TableInfo<$TasteSeedsTable, TasteSeedRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TasteSeedsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _artistIdMeta = const VerificationMeta('artistId');
  @override
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>('artist_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, artistId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'taste_seeds';
  @override
  VerificationContext validateIntegrity(Insertable<TasteSeedRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('artist_id')) {
      context.handle(_artistIdMeta, artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta));
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {artistId};
  @override
  TasteSeedRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TasteSeedRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      artistId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}artist_id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  $TasteSeedsTable createAlias(String alias) {
    return $TasteSeedsTable(attachedDatabase, alias);
  }
}

class TasteSeedRow extends DataClass implements Insertable<TasteSeedRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String artistId;
  final String name;
  const TasteSeedRow({required this.hlc, required this.deleted, required this.updatedBy, required this.artistId, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['artist_id'] = Variable<String>(artistId);
    map['name'] = Variable<String>(name);
    return map;
  }

  TasteSeedsCompanion toCompanion(bool nullToAbsent) {
    return TasteSeedsCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), artistId: Value(artistId), name: Value(name));
  }

  factory TasteSeedRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TasteSeedRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      artistId: serializer.fromJson<String>(json['artist_id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'artist_id': serializer.toJson<String>(artistId),
      'name': serializer.toJson<String>(name),
    };
  }

  TasteSeedRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? artistId, String? name}) =>
      TasteSeedRow(hlc: hlc ?? this.hlc, deleted: deleted ?? this.deleted, updatedBy: updatedBy ?? this.updatedBy, artistId: artistId ?? this.artistId, name: name ?? this.name);
  TasteSeedRow copyWithCompanion(TasteSeedsCompanion data) {
    return TasteSeedRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TasteSeedRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('artistId: $artistId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, artistId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TasteSeedRow && other.hlc == this.hlc && other.deleted == this.deleted && other.updatedBy == this.updatedBy && other.artistId == this.artistId && other.name == this.name);
}

class TasteSeedsCompanion extends UpdateCompanion<TasteSeedRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> artistId;
  final Value<String> name;
  final Value<int> rowid;
  const TasteSeedsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.artistId = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TasteSeedsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String artistId,
    required String name,
    this.rowid = const Value.absent(),
  }) : artistId = Value(artistId),
       name = Value(name);
  static Insertable<TasteSeedRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? artistId,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (artistId != null) 'artist_id': artistId,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TasteSeedsCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? artistId, Value<String>? name, Value<int>? rowid}) {
    return TasteSeedsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      artistId: artistId ?? this.artistId,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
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
    return (StringBuffer('TasteSeedsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('artistId: $artistId, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsSyncedTable extends SettingsSynced with TableInfo<$SettingsSyncedTable, SyncedSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsSyncedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>('key', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta = const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>('value_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_synced';
  @override
  VerificationContext validateIntegrity(Insertable<SyncedSettingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta, valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncedSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncedSettingRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      valueJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
    );
  }

  @override
  $SettingsSyncedTable createAlias(String alias) {
    return $SettingsSyncedTable(attachedDatabase, alias);
  }
}

class SyncedSettingRow extends DataClass implements Insertable<SyncedSettingRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String key;
  final String valueJson;
  const SyncedSettingRow({required this.hlc, required this.deleted, required this.updatedBy, required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  SettingsSyncedCompanion toCompanion(bool nullToAbsent) {
    return SettingsSyncedCompanion(hlc: Value(hlc), deleted: Value(deleted), updatedBy: Value(updatedBy), key: Value(key), valueJson: Value(valueJson));
  }

  factory SyncedSettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncedSettingRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['value_json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'key': serializer.toJson<String>(key),
      'value_json': serializer.toJson<String>(valueJson),
    };
  }

  SyncedSettingRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? key, String? valueJson}) =>
      SyncedSettingRow(hlc: hlc ?? this.hlc, deleted: deleted ?? this.deleted, updatedBy: updatedBy ?? this.updatedBy, key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  SyncedSettingRow copyWithCompanion(SettingsSyncedCompanion data) {
    return SyncedSettingRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncedSettingRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncedSettingRow && other.hlc == this.hlc && other.deleted == this.deleted && other.updatedBy == this.updatedBy && other.key == this.key && other.valueJson == this.valueJson);
}

class SettingsSyncedCompanion extends UpdateCompanion<SyncedSettingRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const SettingsSyncedCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsSyncedCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<SyncedSettingRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsSyncedCompanion copyWith({Value<String>? hlc, Value<bool>? deleted, Value<String>? updatedBy, Value<String>? key, Value<String>? valueJson, Value<int>? rowid}) {
    return SettingsSyncedCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsSyncedCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DevicesTable extends Devices with TableInfo<$DevicesTable, DeviceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DevicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>('name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _platformMeta = const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>('platform', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _appVersionMeta = const VerificationMeta('appVersion');
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>('app_version', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta('lastSeenAt');
  @override
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>('last_seen_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, id, name, platform, appVersion, lastSeenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'devices';
  @override
  VerificationContext validateIntegrity(Insertable<DeviceRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta, platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('app_version')) {
      context.handle(_appVersionMeta, appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta));
    } else if (isInserting) {
      context.missing(_appVersionMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(_lastSeenAtMeta, lastSeenAt.isAcceptableOrUnknown(data['last_seen_at']!, _lastSeenAtMeta));
    } else if (isInserting) {
      context.missing(_lastSeenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeviceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      platform: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      appVersion: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_version'])!,
      lastSeenAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_seen_at'])!,
    );
  }

  @override
  $DevicesTable createAlias(String alias) {
    return $DevicesTable(attachedDatabase, alias);
  }
}

class DeviceRow extends DataClass implements Insertable<DeviceRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String id;
  final String name;
  final String platform;
  final String appVersion;
  final int lastSeenAt;
  const DeviceRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.id,
    required this.name,
    required this.platform,
    required this.appVersion,
    required this.lastSeenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['platform'] = Variable<String>(platform);
    map['app_version'] = Variable<String>(appVersion);
    map['last_seen_at'] = Variable<int>(lastSeenAt);
    return map;
  }

  DevicesCompanion toCompanion(bool nullToAbsent) {
    return DevicesCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      id: Value(id),
      name: Value(name),
      platform: Value(platform),
      appVersion: Value(appVersion),
      lastSeenAt: Value(lastSeenAt),
    );
  }

  factory DeviceRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      platform: serializer.fromJson<String>(json['platform']),
      appVersion: serializer.fromJson<String>(json['app_version']),
      lastSeenAt: serializer.fromJson<int>(json['last_seen_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'platform': serializer.toJson<String>(platform),
      'app_version': serializer.toJson<String>(appVersion),
      'last_seen_at': serializer.toJson<int>(lastSeenAt),
    };
  }

  DeviceRow copyWith({String? hlc, bool? deleted, String? updatedBy, String? id, String? name, String? platform, String? appVersion, int? lastSeenAt}) => DeviceRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    id: id ?? this.id,
    name: name ?? this.name,
    platform: platform ?? this.platform,
    appVersion: appVersion ?? this.appVersion,
    lastSeenAt: lastSeenAt ?? this.lastSeenAt,
  );
  DeviceRow copyWithCompanion(DevicesCompanion data) {
    return DeviceRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      platform: data.platform.present ? data.platform.value : this.platform,
      appVersion: data.appVersion.present ? data.appVersion.value : this.appVersion,
      lastSeenAt: data.lastSeenAt.present ? data.lastSeenAt.value : this.lastSeenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeviceRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastSeenAt: $lastSeenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, id, name, platform, appVersion, lastSeenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeviceRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.id == this.id &&
          other.name == this.name &&
          other.platform == this.platform &&
          other.appVersion == this.appVersion &&
          other.lastSeenAt == this.lastSeenAt);
}

class DevicesCompanion extends UpdateCompanion<DeviceRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> id;
  final Value<String> name;
  final Value<String> platform;
  final Value<String> appVersion;
  final Value<int> lastSeenAt;
  final Value<int> rowid;
  const DevicesCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.platform = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DevicesCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String id,
    required String name,
    required String platform,
    required String appVersion,
    required int lastSeenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       platform = Value(platform),
       appVersion = Value(appVersion),
       lastSeenAt = Value(lastSeenAt);
  static Insertable<DeviceRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? platform,
    Expression<String>? appVersion,
    Expression<int>? lastSeenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (platform != null) 'platform': platform,
      if (appVersion != null) 'app_version': appVersion,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DevicesCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? id,
    Value<String>? name,
    Value<String>? platform,
    Value<String>? appVersion,
    Value<int>? lastSeenAt,
    Value<int>? rowid,
  }) {
    return DevicesCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      id: id ?? this.id,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      appVersion: appVersion ?? this.appVersion,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DevicesCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('platform: $platform, ')
          ..write('appVersion: $appVersion, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlaybackSnapshotsTable extends PlaybackSnapshots with TableInfo<$PlaybackSnapshotsTable, PlaybackSnapshotRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta('updatedBy');
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>('updated_by', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _deviceIdMeta = const VerificationMeta('deviceId');
  @override
  late final GeneratedColumn<String> deviceId = GeneratedColumn<String>('device_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _positionMsMeta = const VerificationMeta('positionMs');
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>('position_ms', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _queueJsonMeta = const VerificationMeta('queueJson');
  @override
  late final GeneratedColumn<String> queueJson = GeneratedColumn<String>('queue_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('{}'));
  static const VerificationMeta _shuffleMeta = const VerificationMeta('shuffle');
  @override
  late final GeneratedColumn<bool> shuffle = GeneratedColumn<bool>(
    'shuffle',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("shuffle" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<String> repeat = GeneratedColumn<String>('repeat', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('off'));
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>('at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [hlc, deleted, updatedBy, deviceId, trackId, positionMs, queueJson, shuffle, repeat, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_snapshots';
  @override
  VerificationContext validateIntegrity(Insertable<PlaybackSnapshotRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta, deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('updated_by')) {
      context.handle(_updatedByMeta, updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta));
    }
    if (data.containsKey('device_id')) {
      context.handle(_deviceIdMeta, deviceId.isAcceptableOrUnknown(data['device_id']!, _deviceIdMeta));
    } else if (isInserting) {
      context.missing(_deviceIdMeta);
    }
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    }
    if (data.containsKey('position_ms')) {
      context.handle(_positionMsMeta, positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta));
    }
    if (data.containsKey('queue_json')) {
      context.handle(_queueJsonMeta, queueJson.isAcceptableOrUnknown(data['queue_json']!, _queueJsonMeta));
    }
    if (data.containsKey('shuffle')) {
      context.handle(_shuffleMeta, shuffle.isAcceptableOrUnknown(data['shuffle']!, _shuffleMeta));
    }
    if (data.containsKey('repeat')) {
      context.handle(_repeatMeta, repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deviceId};
  @override
  PlaybackSnapshotRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaybackSnapshotRow(
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      deleted: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      updatedBy: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_by'])!,
      deviceId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}device_id'])!,
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id']),
      positionMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}position_ms'])!,
      queueJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}queue_json'])!,
      shuffle: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}shuffle'])!,
      repeat: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}repeat'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
    );
  }

  @override
  $PlaybackSnapshotsTable createAlias(String alias) {
    return $PlaybackSnapshotsTable(attachedDatabase, alias);
  }
}

class PlaybackSnapshotRow extends DataClass implements Insertable<PlaybackSnapshotRow> {
  final String hlc;
  final bool deleted;
  final String updatedBy;
  final String deviceId;
  final String? trackId;
  final int positionMs;
  final String queueJson;
  final bool shuffle;
  final String repeat;
  final int at;
  const PlaybackSnapshotRow({
    required this.hlc,
    required this.deleted,
    required this.updatedBy,
    required this.deviceId,
    this.trackId,
    required this.positionMs,
    required this.queueJson,
    required this.shuffle,
    required this.repeat,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hlc'] = Variable<String>(hlc);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_by'] = Variable<String>(updatedBy);
    map['device_id'] = Variable<String>(deviceId);
    if (!nullToAbsent || trackId != null) {
      map['track_id'] = Variable<String>(trackId);
    }
    map['position_ms'] = Variable<int>(positionMs);
    map['queue_json'] = Variable<String>(queueJson);
    map['shuffle'] = Variable<bool>(shuffle);
    map['repeat'] = Variable<String>(repeat);
    map['at'] = Variable<int>(at);
    return map;
  }

  PlaybackSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return PlaybackSnapshotsCompanion(
      hlc: Value(hlc),
      deleted: Value(deleted),
      updatedBy: Value(updatedBy),
      deviceId: Value(deviceId),
      trackId: trackId == null && nullToAbsent ? const Value.absent() : Value(trackId),
      positionMs: Value(positionMs),
      queueJson: Value(queueJson),
      shuffle: Value(shuffle),
      repeat: Value(repeat),
      at: Value(at),
    );
  }

  factory PlaybackSnapshotRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaybackSnapshotRow(
      hlc: serializer.fromJson<String>(json['hlc']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedBy: serializer.fromJson<String>(json['updated_by']),
      deviceId: serializer.fromJson<String>(json['device_id']),
      trackId: serializer.fromJson<String?>(json['track_id']),
      positionMs: serializer.fromJson<int>(json['position_ms']),
      queueJson: serializer.fromJson<String>(json['queue_json']),
      shuffle: serializer.fromJson<bool>(json['shuffle']),
      repeat: serializer.fromJson<String>(json['repeat']),
      at: serializer.fromJson<int>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hlc': serializer.toJson<String>(hlc),
      'deleted': serializer.toJson<bool>(deleted),
      'updated_by': serializer.toJson<String>(updatedBy),
      'device_id': serializer.toJson<String>(deviceId),
      'track_id': serializer.toJson<String?>(trackId),
      'position_ms': serializer.toJson<int>(positionMs),
      'queue_json': serializer.toJson<String>(queueJson),
      'shuffle': serializer.toJson<bool>(shuffle),
      'repeat': serializer.toJson<String>(repeat),
      'at': serializer.toJson<int>(at),
    };
  }

  PlaybackSnapshotRow copyWith({
    String? hlc,
    bool? deleted,
    String? updatedBy,
    String? deviceId,
    Value<String?> trackId = const Value.absent(),
    int? positionMs,
    String? queueJson,
    bool? shuffle,
    String? repeat,
    int? at,
  }) => PlaybackSnapshotRow(
    hlc: hlc ?? this.hlc,
    deleted: deleted ?? this.deleted,
    updatedBy: updatedBy ?? this.updatedBy,
    deviceId: deviceId ?? this.deviceId,
    trackId: trackId.present ? trackId.value : this.trackId,
    positionMs: positionMs ?? this.positionMs,
    queueJson: queueJson ?? this.queueJson,
    shuffle: shuffle ?? this.shuffle,
    repeat: repeat ?? this.repeat,
    at: at ?? this.at,
  );
  PlaybackSnapshotRow copyWithCompanion(PlaybackSnapshotsCompanion data) {
    return PlaybackSnapshotRow(
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deviceId: data.deviceId.present ? data.deviceId.value : this.deviceId,
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      positionMs: data.positionMs.present ? data.positionMs.value : this.positionMs,
      queueJson: data.queueJson.present ? data.queueJson.value : this.queueJson,
      shuffle: data.shuffle.present ? data.shuffle.value : this.shuffle,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackSnapshotRow(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('trackId: $trackId, ')
          ..write('positionMs: $positionMs, ')
          ..write('queueJson: $queueJson, ')
          ..write('shuffle: $shuffle, ')
          ..write('repeat: $repeat, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(hlc, deleted, updatedBy, deviceId, trackId, positionMs, queueJson, shuffle, repeat, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaybackSnapshotRow &&
          other.hlc == this.hlc &&
          other.deleted == this.deleted &&
          other.updatedBy == this.updatedBy &&
          other.deviceId == this.deviceId &&
          other.trackId == this.trackId &&
          other.positionMs == this.positionMs &&
          other.queueJson == this.queueJson &&
          other.shuffle == this.shuffle &&
          other.repeat == this.repeat &&
          other.at == this.at);
}

class PlaybackSnapshotsCompanion extends UpdateCompanion<PlaybackSnapshotRow> {
  final Value<String> hlc;
  final Value<bool> deleted;
  final Value<String> updatedBy;
  final Value<String> deviceId;
  final Value<String?> trackId;
  final Value<int> positionMs;
  final Value<String> queueJson;
  final Value<bool> shuffle;
  final Value<String> repeat;
  final Value<int> at;
  final Value<int> rowid;
  const PlaybackSnapshotsCompanion({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deviceId = const Value.absent(),
    this.trackId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.queueJson = const Value.absent(),
    this.shuffle = const Value.absent(),
    this.repeat = const Value.absent(),
    this.at = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackSnapshotsCompanion.insert({
    this.hlc = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedBy = const Value.absent(),
    required String deviceId,
    this.trackId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.queueJson = const Value.absent(),
    this.shuffle = const Value.absent(),
    this.repeat = const Value.absent(),
    required int at,
    this.rowid = const Value.absent(),
  }) : deviceId = Value(deviceId),
       at = Value(at);
  static Insertable<PlaybackSnapshotRow> custom({
    Expression<String>? hlc,
    Expression<bool>? deleted,
    Expression<String>? updatedBy,
    Expression<String>? deviceId,
    Expression<String>? trackId,
    Expression<int>? positionMs,
    Expression<String>? queueJson,
    Expression<bool>? shuffle,
    Expression<String>? repeat,
    Expression<int>? at,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (hlc != null) 'hlc': hlc,
      if (deleted != null) 'deleted': deleted,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deviceId != null) 'device_id': deviceId,
      if (trackId != null) 'track_id': trackId,
      if (positionMs != null) 'position_ms': positionMs,
      if (queueJson != null) 'queue_json': queueJson,
      if (shuffle != null) 'shuffle': shuffle,
      if (repeat != null) 'repeat': repeat,
      if (at != null) 'at': at,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackSnapshotsCompanion copyWith({
    Value<String>? hlc,
    Value<bool>? deleted,
    Value<String>? updatedBy,
    Value<String>? deviceId,
    Value<String?>? trackId,
    Value<int>? positionMs,
    Value<String>? queueJson,
    Value<bool>? shuffle,
    Value<String>? repeat,
    Value<int>? at,
    Value<int>? rowid,
  }) {
    return PlaybackSnapshotsCompanion(
      hlc: hlc ?? this.hlc,
      deleted: deleted ?? this.deleted,
      updatedBy: updatedBy ?? this.updatedBy,
      deviceId: deviceId ?? this.deviceId,
      trackId: trackId ?? this.trackId,
      positionMs: positionMs ?? this.positionMs,
      queueJson: queueJson ?? this.queueJson,
      shuffle: shuffle ?? this.shuffle,
      repeat: repeat ?? this.repeat,
      at: at ?? this.at,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deviceId.present) {
      map['device_id'] = Variable<String>(deviceId.value);
    }
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (queueJson.present) {
      map['queue_json'] = Variable<String>(queueJson.value);
    }
    if (shuffle.present) {
      map['shuffle'] = Variable<bool>(shuffle.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<String>(repeat.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackSnapshotsCompanion(')
          ..write('hlc: $hlc, ')
          ..write('deleted: $deleted, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deviceId: $deviceId, ')
          ..write('trackId: $trackId, ')
          ..write('positionMs: $positionMs, ')
          ..write('queueJson: $queueJson, ')
          ..write('shuffle: $shuffle, ')
          ..write('repeat: $repeat, ')
          ..write('at: $at, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsDeviceTable extends SettingsDevice with TableInfo<$SettingsDeviceTable, DeviceSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsDeviceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>('key', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta = const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>('value_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings_device';
  @override
  VerificationContext validateIntegrity(Insertable<DeviceSettingRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta, valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  DeviceSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeviceSettingRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      valueJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
    );
  }

  @override
  $SettingsDeviceTable createAlias(String alias) {
    return $SettingsDeviceTable(attachedDatabase, alias);
  }
}

class DeviceSettingRow extends DataClass implements Insertable<DeviceSettingRow> {
  final String key;
  final String valueJson;
  const DeviceSettingRow({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  SettingsDeviceCompanion toCompanion(bool nullToAbsent) {
    return SettingsDeviceCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory DeviceSettingRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeviceSettingRow(key: serializer.fromJson<String>(json['key']), valueJson: serializer.fromJson<String>(json['value_json']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value_json': serializer.toJson<String>(valueJson)};
  }

  DeviceSettingRow copyWith({String? key, String? valueJson}) => DeviceSettingRow(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  DeviceSettingRow copyWithCompanion(SettingsDeviceCompanion data) {
    return DeviceSettingRow(key: data.key.present ? data.key.value : this.key, valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson);
  }

  @override
  String toString() {
    return (StringBuffer('DeviceSettingRow(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is DeviceSettingRow && other.key == this.key && other.valueJson == this.valueJson);
}

class SettingsDeviceCompanion extends UpdateCompanion<DeviceSettingRow> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const SettingsDeviceCompanion({this.key = const Value.absent(), this.valueJson = const Value.absent(), this.rowid = const Value.absent()});
  SettingsDeviceCompanion.insert({required String key, required String valueJson, this.rowid = const Value.absent()}) : key = Value(key), valueJson = Value(valueJson);
  static Insertable<DeviceSettingRow> custom({Expression<String>? key, Expression<String>? valueJson, Expression<int>? rowid}) {
    return RawValuesInsertable({if (key != null) 'key': key, if (valueJson != null) 'value_json': valueJson, if (rowid != null) 'rowid': rowid});
  }

  SettingsDeviceCompanion copyWith({Value<String>? key, Value<String>? valueJson, Value<int>? rowid}) {
    return SettingsDeviceCompanion(key: key ?? this.key, valueJson: valueJson ?? this.valueJson, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsDeviceCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadsTable extends Downloads with TableInfo<$DownloadsTable, DownloadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>('state', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _progressMeta = const VerificationMeta('progress');
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>('progress', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _bytesTotalMeta = const VerificationMeta('bytesTotal');
  @override
  late final GeneratedColumn<int> bytesTotal = GeneratedColumn<int>('bytes_total', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _bytesDoneMeta = const VerificationMeta('bytesDone');
  @override
  late final GeneratedColumn<int> bytesDone = GeneratedColumn<int>('bytes_done', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _filePathMeta = const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>('file_path', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>('format', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _qualityMeta = const VerificationMeta('quality');
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>('quality', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant('high'));
  static const VerificationMeta _errorCodeMeta = const VerificationMeta('errorCode');
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>('error_code', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _retriesMeta = const VerificationMeta('retries');
  @override
  late final GeneratedColumn<int> retries = GeneratedColumn<int>('retries', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta = const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>('created_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>('updated_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [trackId, state, progress, bytesTotal, bytesDone, filePath, format, quality, errorCode, retries, createdAt, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloads';
  @override
  VerificationContext validateIntegrity(Insertable<DownloadRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(_progressMeta, progress.isAcceptableOrUnknown(data['progress']!, _progressMeta));
    }
    if (data.containsKey('bytes_total')) {
      context.handle(_bytesTotalMeta, bytesTotal.isAcceptableOrUnknown(data['bytes_total']!, _bytesTotalMeta));
    }
    if (data.containsKey('bytes_done')) {
      context.handle(_bytesDoneMeta, bytesDone.isAcceptableOrUnknown(data['bytes_done']!, _bytesDoneMeta));
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta, filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    }
    if (data.containsKey('format')) {
      context.handle(_formatMeta, format.isAcceptableOrUnknown(data['format']!, _formatMeta));
    }
    if (data.containsKey('quality')) {
      context.handle(_qualityMeta, quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta));
    }
    if (data.containsKey('error_code')) {
      context.handle(_errorCodeMeta, errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta));
    }
    if (data.containsKey('retries')) {
      context.handle(_retriesMeta, retries.isAcceptableOrUnknown(data['retries']!, _retriesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta, createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  DownloadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadRow(
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      progress: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}progress'])!,
      bytesTotal: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}bytes_total']),
      bytesDone: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}bytes_done'])!,
      filePath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_path']),
      format: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}format']),
      quality: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}quality'])!,
      errorCode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}error_code']),
      retries: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}retries'])!,
      createdAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $DownloadsTable createAlias(String alias) {
    return $DownloadsTable(attachedDatabase, alias);
  }
}

class DownloadRow extends DataClass implements Insertable<DownloadRow> {
  final String trackId;
  final String state;
  final double progress;
  final int? bytesTotal;
  final int bytesDone;
  final String? filePath;
  final String? format;
  final String quality;
  final String? errorCode;
  final int retries;
  final int createdAt;
  final int updatedAt;
  const DownloadRow({
    required this.trackId,
    required this.state,
    required this.progress,
    this.bytesTotal,
    required this.bytesDone,
    this.filePath,
    this.format,
    required this.quality,
    this.errorCode,
    required this.retries,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['state'] = Variable<String>(state);
    map['progress'] = Variable<double>(progress);
    if (!nullToAbsent || bytesTotal != null) {
      map['bytes_total'] = Variable<int>(bytesTotal);
    }
    map['bytes_done'] = Variable<int>(bytesDone);
    if (!nullToAbsent || filePath != null) {
      map['file_path'] = Variable<String>(filePath);
    }
    if (!nullToAbsent || format != null) {
      map['format'] = Variable<String>(format);
    }
    map['quality'] = Variable<String>(quality);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    map['retries'] = Variable<int>(retries);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DownloadsCompanion toCompanion(bool nullToAbsent) {
    return DownloadsCompanion(
      trackId: Value(trackId),
      state: Value(state),
      progress: Value(progress),
      bytesTotal: bytesTotal == null && nullToAbsent ? const Value.absent() : Value(bytesTotal),
      bytesDone: Value(bytesDone),
      filePath: filePath == null && nullToAbsent ? const Value.absent() : Value(filePath),
      format: format == null && nullToAbsent ? const Value.absent() : Value(format),
      quality: Value(quality),
      errorCode: errorCode == null && nullToAbsent ? const Value.absent() : Value(errorCode),
      retries: Value(retries),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DownloadRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadRow(
      trackId: serializer.fromJson<String>(json['track_id']),
      state: serializer.fromJson<String>(json['state']),
      progress: serializer.fromJson<double>(json['progress']),
      bytesTotal: serializer.fromJson<int?>(json['bytes_total']),
      bytesDone: serializer.fromJson<int>(json['bytes_done']),
      filePath: serializer.fromJson<String?>(json['file_path']),
      format: serializer.fromJson<String?>(json['format']),
      quality: serializer.fromJson<String>(json['quality']),
      errorCode: serializer.fromJson<String?>(json['error_code']),
      retries: serializer.fromJson<int>(json['retries']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      updatedAt: serializer.fromJson<int>(json['updated_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'state': serializer.toJson<String>(state),
      'progress': serializer.toJson<double>(progress),
      'bytes_total': serializer.toJson<int?>(bytesTotal),
      'bytes_done': serializer.toJson<int>(bytesDone),
      'file_path': serializer.toJson<String?>(filePath),
      'format': serializer.toJson<String?>(format),
      'quality': serializer.toJson<String>(quality),
      'error_code': serializer.toJson<String?>(errorCode),
      'retries': serializer.toJson<int>(retries),
      'created_at': serializer.toJson<int>(createdAt),
      'updated_at': serializer.toJson<int>(updatedAt),
    };
  }

  DownloadRow copyWith({
    String? trackId,
    String? state,
    double? progress,
    Value<int?> bytesTotal = const Value.absent(),
    int? bytesDone,
    Value<String?> filePath = const Value.absent(),
    Value<String?> format = const Value.absent(),
    String? quality,
    Value<String?> errorCode = const Value.absent(),
    int? retries,
    int? createdAt,
    int? updatedAt,
  }) => DownloadRow(
    trackId: trackId ?? this.trackId,
    state: state ?? this.state,
    progress: progress ?? this.progress,
    bytesTotal: bytesTotal.present ? bytesTotal.value : this.bytesTotal,
    bytesDone: bytesDone ?? this.bytesDone,
    filePath: filePath.present ? filePath.value : this.filePath,
    format: format.present ? format.value : this.format,
    quality: quality ?? this.quality,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    retries: retries ?? this.retries,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DownloadRow copyWithCompanion(DownloadsCompanion data) {
    return DownloadRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      state: data.state.present ? data.state.value : this.state,
      progress: data.progress.present ? data.progress.value : this.progress,
      bytesTotal: data.bytesTotal.present ? data.bytesTotal.value : this.bytesTotal,
      bytesDone: data.bytesDone.present ? data.bytesDone.value : this.bytesDone,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      format: data.format.present ? data.format.value : this.format,
      quality: data.quality.present ? data.quality.value : this.quality,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      retries: data.retries.present ? data.retries.value : this.retries,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadRow(')
          ..write('trackId: $trackId, ')
          ..write('state: $state, ')
          ..write('progress: $progress, ')
          ..write('bytesTotal: $bytesTotal, ')
          ..write('bytesDone: $bytesDone, ')
          ..write('filePath: $filePath, ')
          ..write('format: $format, ')
          ..write('quality: $quality, ')
          ..write('errorCode: $errorCode, ')
          ..write('retries: $retries, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, state, progress, bytesTotal, bytesDone, filePath, format, quality, errorCode, retries, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadRow &&
          other.trackId == this.trackId &&
          other.state == this.state &&
          other.progress == this.progress &&
          other.bytesTotal == this.bytesTotal &&
          other.bytesDone == this.bytesDone &&
          other.filePath == this.filePath &&
          other.format == this.format &&
          other.quality == this.quality &&
          other.errorCode == this.errorCode &&
          other.retries == this.retries &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DownloadsCompanion extends UpdateCompanion<DownloadRow> {
  final Value<String> trackId;
  final Value<String> state;
  final Value<double> progress;
  final Value<int?> bytesTotal;
  final Value<int> bytesDone;
  final Value<String?> filePath;
  final Value<String?> format;
  final Value<String> quality;
  final Value<String?> errorCode;
  final Value<int> retries;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DownloadsCompanion({
    this.trackId = const Value.absent(),
    this.state = const Value.absent(),
    this.progress = const Value.absent(),
    this.bytesTotal = const Value.absent(),
    this.bytesDone = const Value.absent(),
    this.filePath = const Value.absent(),
    this.format = const Value.absent(),
    this.quality = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.retries = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadsCompanion.insert({
    required String trackId,
    required String state,
    this.progress = const Value.absent(),
    this.bytesTotal = const Value.absent(),
    this.bytesDone = const Value.absent(),
    this.filePath = const Value.absent(),
    this.format = const Value.absent(),
    this.quality = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.retries = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       state = Value(state),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DownloadRow> custom({
    Expression<String>? trackId,
    Expression<String>? state,
    Expression<double>? progress,
    Expression<int>? bytesTotal,
    Expression<int>? bytesDone,
    Expression<String>? filePath,
    Expression<String>? format,
    Expression<String>? quality,
    Expression<String>? errorCode,
    Expression<int>? retries,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (state != null) 'state': state,
      if (progress != null) 'progress': progress,
      if (bytesTotal != null) 'bytes_total': bytesTotal,
      if (bytesDone != null) 'bytes_done': bytesDone,
      if (filePath != null) 'file_path': filePath,
      if (format != null) 'format': format,
      if (quality != null) 'quality': quality,
      if (errorCode != null) 'error_code': errorCode,
      if (retries != null) 'retries': retries,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadsCompanion copyWith({
    Value<String>? trackId,
    Value<String>? state,
    Value<double>? progress,
    Value<int?>? bytesTotal,
    Value<int>? bytesDone,
    Value<String?>? filePath,
    Value<String?>? format,
    Value<String>? quality,
    Value<String?>? errorCode,
    Value<int>? retries,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DownloadsCompanion(
      trackId: trackId ?? this.trackId,
      state: state ?? this.state,
      progress: progress ?? this.progress,
      bytesTotal: bytesTotal ?? this.bytesTotal,
      bytesDone: bytesDone ?? this.bytesDone,
      filePath: filePath ?? this.filePath,
      format: format ?? this.format,
      quality: quality ?? this.quality,
      errorCode: errorCode ?? this.errorCode,
      retries: retries ?? this.retries,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (bytesTotal.present) {
      map['bytes_total'] = Variable<int>(bytesTotal.value);
    }
    if (bytesDone.present) {
      map['bytes_done'] = Variable<int>(bytesDone.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (retries.present) {
      map['retries'] = Variable<int>(retries.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('state: $state, ')
          ..write('progress: $progress, ')
          ..write('bytesTotal: $bytesTotal, ')
          ..write('bytesDone: $bytesDone, ')
          ..write('filePath: $filePath, ')
          ..write('format: $format, ')
          ..write('quality: $quality, ')
          ..write('errorCode: $errorCode, ')
          ..write('retries: $retries, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StreamCacheTable extends StreamCache with TableInfo<$StreamCacheTable, StreamCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StreamCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _filePathMeta = const VerificationMeta('filePath');
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>('file_path', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<int> bytes = GeneratedColumn<int>('bytes', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _completeMeta = const VerificationMeta('complete');
  @override
  late final GeneratedColumn<bool> complete = GeneratedColumn<bool>(
    'complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("complete" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastAccessAtMeta = const VerificationMeta('lastAccessAt');
  @override
  late final GeneratedColumn<int> lastAccessAt = GeneratedColumn<int>('last_access_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [trackId, filePath, bytes, complete, lastAccessAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stream_cache';
  @override
  VerificationContext validateIntegrity(Insertable<StreamCacheRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(_filePathMeta, filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta));
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(_bytesMeta, bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta));
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('complete')) {
      context.handle(_completeMeta, complete.isAcceptableOrUnknown(data['complete']!, _completeMeta));
    }
    if (data.containsKey('last_access_at')) {
      context.handle(_lastAccessAtMeta, lastAccessAt.isAcceptableOrUnknown(data['last_access_at']!, _lastAccessAtMeta));
    } else if (isInserting) {
      context.missing(_lastAccessAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  StreamCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StreamCacheRow(
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      filePath: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}file_path'])!,
      bytes: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}bytes'])!,
      complete: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}complete'])!,
      lastAccessAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_access_at'])!,
    );
  }

  @override
  $StreamCacheTable createAlias(String alias) {
    return $StreamCacheTable(attachedDatabase, alias);
  }
}

class StreamCacheRow extends DataClass implements Insertable<StreamCacheRow> {
  final String trackId;
  final String filePath;
  final int bytes;
  final bool complete;
  final int lastAccessAt;
  const StreamCacheRow({required this.trackId, required this.filePath, required this.bytes, required this.complete, required this.lastAccessAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['file_path'] = Variable<String>(filePath);
    map['bytes'] = Variable<int>(bytes);
    map['complete'] = Variable<bool>(complete);
    map['last_access_at'] = Variable<int>(lastAccessAt);
    return map;
  }

  StreamCacheCompanion toCompanion(bool nullToAbsent) {
    return StreamCacheCompanion(trackId: Value(trackId), filePath: Value(filePath), bytes: Value(bytes), complete: Value(complete), lastAccessAt: Value(lastAccessAt));
  }

  factory StreamCacheRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StreamCacheRow(
      trackId: serializer.fromJson<String>(json['track_id']),
      filePath: serializer.fromJson<String>(json['file_path']),
      bytes: serializer.fromJson<int>(json['bytes']),
      complete: serializer.fromJson<bool>(json['complete']),
      lastAccessAt: serializer.fromJson<int>(json['last_access_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'file_path': serializer.toJson<String>(filePath),
      'bytes': serializer.toJson<int>(bytes),
      'complete': serializer.toJson<bool>(complete),
      'last_access_at': serializer.toJson<int>(lastAccessAt),
    };
  }

  StreamCacheRow copyWith({String? trackId, String? filePath, int? bytes, bool? complete, int? lastAccessAt}) => StreamCacheRow(
    trackId: trackId ?? this.trackId,
    filePath: filePath ?? this.filePath,
    bytes: bytes ?? this.bytes,
    complete: complete ?? this.complete,
    lastAccessAt: lastAccessAt ?? this.lastAccessAt,
  );
  StreamCacheRow copyWithCompanion(StreamCacheCompanion data) {
    return StreamCacheRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      complete: data.complete.present ? data.complete.value : this.complete,
      lastAccessAt: data.lastAccessAt.present ? data.lastAccessAt.value : this.lastAccessAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StreamCacheRow(')
          ..write('trackId: $trackId, ')
          ..write('filePath: $filePath, ')
          ..write('bytes: $bytes, ')
          ..write('complete: $complete, ')
          ..write('lastAccessAt: $lastAccessAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, filePath, bytes, complete, lastAccessAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StreamCacheRow &&
          other.trackId == this.trackId &&
          other.filePath == this.filePath &&
          other.bytes == this.bytes &&
          other.complete == this.complete &&
          other.lastAccessAt == this.lastAccessAt);
}

class StreamCacheCompanion extends UpdateCompanion<StreamCacheRow> {
  final Value<String> trackId;
  final Value<String> filePath;
  final Value<int> bytes;
  final Value<bool> complete;
  final Value<int> lastAccessAt;
  final Value<int> rowid;
  const StreamCacheCompanion({
    this.trackId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.bytes = const Value.absent(),
    this.complete = const Value.absent(),
    this.lastAccessAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StreamCacheCompanion.insert({
    required String trackId,
    required String filePath,
    required int bytes,
    this.complete = const Value.absent(),
    required int lastAccessAt,
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       filePath = Value(filePath),
       bytes = Value(bytes),
       lastAccessAt = Value(lastAccessAt);
  static Insertable<StreamCacheRow> custom({
    Expression<String>? trackId,
    Expression<String>? filePath,
    Expression<int>? bytes,
    Expression<bool>? complete,
    Expression<int>? lastAccessAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (filePath != null) 'file_path': filePath,
      if (bytes != null) 'bytes': bytes,
      if (complete != null) 'complete': complete,
      if (lastAccessAt != null) 'last_access_at': lastAccessAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StreamCacheCompanion copyWith({Value<String>? trackId, Value<String>? filePath, Value<int>? bytes, Value<bool>? complete, Value<int>? lastAccessAt, Value<int>? rowid}) {
    return StreamCacheCompanion(
      trackId: trackId ?? this.trackId,
      filePath: filePath ?? this.filePath,
      bytes: bytes ?? this.bytes,
      complete: complete ?? this.complete,
      lastAccessAt: lastAccessAt ?? this.lastAccessAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<int>(bytes.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (lastAccessAt.present) {
      map['last_access_at'] = Variable<int>(lastAccessAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StreamCacheCompanion(')
          ..write('trackId: $trackId, ')
          ..write('filePath: $filePath, ')
          ..write('bytes: $bytes, ')
          ..write('complete: $complete, ')
          ..write('lastAccessAt: $lastAccessAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LyricsCacheTable extends LyricsCache with TableInfo<$LyricsCacheTable, LyricsCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LyricsCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>('kind', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>('text', aliasedName, true, type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _providerMeta = const VerificationMeta('provider');
  @override
  late final GeneratedColumn<String> provider = GeneratedColumn<String>('provider', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>('fetched_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notFoundMeta = const VerificationMeta('notFound');
  @override
  late final GeneratedColumn<bool> notFound = GeneratedColumn<bool>(
    'not_found',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("not_found" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [trackId, kind, body, provider, fetchedAt, notFound];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lyrics_cache';
  @override
  VerificationContext validateIntegrity(Insertable<LyricsCacheRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(_kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('text')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['text']!, _bodyMeta));
    }
    if (data.containsKey('provider')) {
      context.handle(_providerMeta, provider.isAcceptableOrUnknown(data['provider']!, _providerMeta));
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('not_found')) {
      context.handle(_notFoundMeta, notFound.isAcceptableOrUnknown(data['not_found']!, _notFoundMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  LyricsCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LyricsCacheRow(
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      kind: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}text']),
      provider: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}provider'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
      notFound: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}not_found'])!,
    );
  }

  @override
  $LyricsCacheTable createAlias(String alias) {
    return $LyricsCacheTable(attachedDatabase, alias);
  }
}

class LyricsCacheRow extends DataClass implements Insertable<LyricsCacheRow> {
  final String trackId;
  final String kind;
  final String? body;
  final String provider;
  final int fetchedAt;
  final bool notFound;
  const LyricsCacheRow({required this.trackId, required this.kind, this.body, required this.provider, required this.fetchedAt, required this.notFound});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || body != null) {
      map['text'] = Variable<String>(body);
    }
    map['provider'] = Variable<String>(provider);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['not_found'] = Variable<bool>(notFound);
    return map;
  }

  LyricsCacheCompanion toCompanion(bool nullToAbsent) {
    return LyricsCacheCompanion(
      trackId: Value(trackId),
      kind: Value(kind),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      provider: Value(provider),
      fetchedAt: Value(fetchedAt),
      notFound: Value(notFound),
    );
  }

  factory LyricsCacheRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LyricsCacheRow(
      trackId: serializer.fromJson<String>(json['track_id']),
      kind: serializer.fromJson<String>(json['kind']),
      body: serializer.fromJson<String?>(json['text']),
      provider: serializer.fromJson<String>(json['provider']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
      notFound: serializer.fromJson<bool>(json['not_found']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'kind': serializer.toJson<String>(kind),
      'text': serializer.toJson<String?>(body),
      'provider': serializer.toJson<String>(provider),
      'fetched_at': serializer.toJson<int>(fetchedAt),
      'not_found': serializer.toJson<bool>(notFound),
    };
  }

  LyricsCacheRow copyWith({String? trackId, String? kind, Value<String?> body = const Value.absent(), String? provider, int? fetchedAt, bool? notFound}) => LyricsCacheRow(
    trackId: trackId ?? this.trackId,
    kind: kind ?? this.kind,
    body: body.present ? body.value : this.body,
    provider: provider ?? this.provider,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    notFound: notFound ?? this.notFound,
  );
  LyricsCacheRow copyWithCompanion(LyricsCacheCompanion data) {
    return LyricsCacheRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      kind: data.kind.present ? data.kind.value : this.kind,
      body: data.body.present ? data.body.value : this.body,
      provider: data.provider.present ? data.provider.value : this.provider,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      notFound: data.notFound.present ? data.notFound.value : this.notFound,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LyricsCacheRow(')
          ..write('trackId: $trackId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('provider: $provider, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notFound: $notFound')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, kind, body, provider, fetchedAt, notFound);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LyricsCacheRow &&
          other.trackId == this.trackId &&
          other.kind == this.kind &&
          other.body == this.body &&
          other.provider == this.provider &&
          other.fetchedAt == this.fetchedAt &&
          other.notFound == this.notFound);
}

class LyricsCacheCompanion extends UpdateCompanion<LyricsCacheRow> {
  final Value<String> trackId;
  final Value<String> kind;
  final Value<String?> body;
  final Value<String> provider;
  final Value<int> fetchedAt;
  final Value<bool> notFound;
  final Value<int> rowid;
  const LyricsCacheCompanion({
    this.trackId = const Value.absent(),
    this.kind = const Value.absent(),
    this.body = const Value.absent(),
    this.provider = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.notFound = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LyricsCacheCompanion.insert({
    required String trackId,
    required String kind,
    this.body = const Value.absent(),
    required String provider,
    required int fetchedAt,
    this.notFound = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : trackId = Value(trackId),
       kind = Value(kind),
       provider = Value(provider),
       fetchedAt = Value(fetchedAt);
  static Insertable<LyricsCacheRow> custom({
    Expression<String>? trackId,
    Expression<String>? kind,
    Expression<String>? body,
    Expression<String>? provider,
    Expression<int>? fetchedAt,
    Expression<bool>? notFound,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (kind != null) 'kind': kind,
      if (body != null) 'text': body,
      if (provider != null) 'provider': provider,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (notFound != null) 'not_found': notFound,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LyricsCacheCompanion copyWith({Value<String>? trackId, Value<String>? kind, Value<String?>? body, Value<String>? provider, Value<int>? fetchedAt, Value<bool>? notFound, Value<int>? rowid}) {
    return LyricsCacheCompanion(
      trackId: trackId ?? this.trackId,
      kind: kind ?? this.kind,
      body: body ?? this.body,
      provider: provider ?? this.provider,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      notFound: notFound ?? this.notFound,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (body.present) {
      map['text'] = Variable<String>(body.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (notFound.present) {
      map['not_found'] = Variable<bool>(notFound.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LyricsCacheCompanion(')
          ..write('trackId: $trackId, ')
          ..write('kind: $kind, ')
          ..write('body: $body, ')
          ..write('provider: $provider, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('notFound: $notFound, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtworkPalettesTable extends ArtworkPalettes with TableInfo<$ArtworkPalettesTable, ArtworkPaletteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtworkPalettesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>('url', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _seedArgbMeta = const VerificationMeta('seedArgb');
  @override
  late final GeneratedColumn<int> seedArgb = GeneratedColumn<int>('seed_argb', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _chromaMeta = const VerificationMeta('chroma');
  @override
  late final GeneratedColumn<double> chroma = GeneratedColumn<double>('chroma', aliasedName, false, type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _computedAtMeta = const VerificationMeta('computedAt');
  @override
  late final GeneratedColumn<int> computedAt = GeneratedColumn<int>('computed_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [url, seedArgb, chroma, computedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artwork_palettes';
  @override
  VerificationContext validateIntegrity(Insertable<ArtworkPaletteRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('url')) {
      context.handle(_urlMeta, url.isAcceptableOrUnknown(data['url']!, _urlMeta));
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('seed_argb')) {
      context.handle(_seedArgbMeta, seedArgb.isAcceptableOrUnknown(data['seed_argb']!, _seedArgbMeta));
    } else if (isInserting) {
      context.missing(_seedArgbMeta);
    }
    if (data.containsKey('chroma')) {
      context.handle(_chromaMeta, chroma.isAcceptableOrUnknown(data['chroma']!, _chromaMeta));
    } else if (isInserting) {
      context.missing(_chromaMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(_computedAtMeta, computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta));
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {url};
  @override
  ArtworkPaletteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtworkPaletteRow(
      url: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}url'])!,
      seedArgb: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seed_argb'])!,
      chroma: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}chroma'])!,
      computedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}computed_at'])!,
    );
  }

  @override
  $ArtworkPalettesTable createAlias(String alias) {
    return $ArtworkPalettesTable(attachedDatabase, alias);
  }
}

class ArtworkPaletteRow extends DataClass implements Insertable<ArtworkPaletteRow> {
  final String url;
  final int seedArgb;
  final double chroma;
  final int computedAt;
  const ArtworkPaletteRow({required this.url, required this.seedArgb, required this.chroma, required this.computedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['url'] = Variable<String>(url);
    map['seed_argb'] = Variable<int>(seedArgb);
    map['chroma'] = Variable<double>(chroma);
    map['computed_at'] = Variable<int>(computedAt);
    return map;
  }

  ArtworkPalettesCompanion toCompanion(bool nullToAbsent) {
    return ArtworkPalettesCompanion(url: Value(url), seedArgb: Value(seedArgb), chroma: Value(chroma), computedAt: Value(computedAt));
  }

  factory ArtworkPaletteRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtworkPaletteRow(
      url: serializer.fromJson<String>(json['url']),
      seedArgb: serializer.fromJson<int>(json['seed_argb']),
      chroma: serializer.fromJson<double>(json['chroma']),
      computedAt: serializer.fromJson<int>(json['computed_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'url': serializer.toJson<String>(url),
      'seed_argb': serializer.toJson<int>(seedArgb),
      'chroma': serializer.toJson<double>(chroma),
      'computed_at': serializer.toJson<int>(computedAt),
    };
  }

  ArtworkPaletteRow copyWith({String? url, int? seedArgb, double? chroma, int? computedAt}) =>
      ArtworkPaletteRow(url: url ?? this.url, seedArgb: seedArgb ?? this.seedArgb, chroma: chroma ?? this.chroma, computedAt: computedAt ?? this.computedAt);
  ArtworkPaletteRow copyWithCompanion(ArtworkPalettesCompanion data) {
    return ArtworkPaletteRow(
      url: data.url.present ? data.url.value : this.url,
      seedArgb: data.seedArgb.present ? data.seedArgb.value : this.seedArgb,
      chroma: data.chroma.present ? data.chroma.value : this.chroma,
      computedAt: data.computedAt.present ? data.computedAt.value : this.computedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtworkPaletteRow(')
          ..write('url: $url, ')
          ..write('seedArgb: $seedArgb, ')
          ..write('chroma: $chroma, ')
          ..write('computedAt: $computedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(url, seedArgb, chroma, computedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ArtworkPaletteRow && other.url == this.url && other.seedArgb == this.seedArgb && other.chroma == this.chroma && other.computedAt == this.computedAt);
}

class ArtworkPalettesCompanion extends UpdateCompanion<ArtworkPaletteRow> {
  final Value<String> url;
  final Value<int> seedArgb;
  final Value<double> chroma;
  final Value<int> computedAt;
  final Value<int> rowid;
  const ArtworkPalettesCompanion({
    this.url = const Value.absent(),
    this.seedArgb = const Value.absent(),
    this.chroma = const Value.absent(),
    this.computedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtworkPalettesCompanion.insert({required String url, required int seedArgb, required double chroma, required int computedAt, this.rowid = const Value.absent()})
    : url = Value(url),
      seedArgb = Value(seedArgb),
      chroma = Value(chroma),
      computedAt = Value(computedAt);
  static Insertable<ArtworkPaletteRow> custom({Expression<String>? url, Expression<int>? seedArgb, Expression<double>? chroma, Expression<int>? computedAt, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (url != null) 'url': url,
      if (seedArgb != null) 'seed_argb': seedArgb,
      if (chroma != null) 'chroma': chroma,
      if (computedAt != null) 'computed_at': computedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtworkPalettesCompanion copyWith({Value<String>? url, Value<int>? seedArgb, Value<double>? chroma, Value<int>? computedAt, Value<int>? rowid}) {
    return ArtworkPalettesCompanion(url: url ?? this.url, seedArgb: seedArgb ?? this.seedArgb, chroma: chroma ?? this.chroma, computedAt: computedAt ?? this.computedAt, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (seedArgb.present) {
      map['seed_argb'] = Variable<int>(seedArgb.value);
    }
    if (chroma.present) {
      map['chroma'] = Variable<double>(chroma.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<int>(computedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtworkPalettesCompanion(')
          ..write('url: $url, ')
          ..write('seedArgb: $seedArgb, ')
          ..write('chroma: $chroma, ')
          ..write('computedAt: $computedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $YtCacheTable extends YtCache with TableInfo<$YtCacheTable, YtCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YtCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>('key', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>('json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>('fetched_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _ttlMsMeta = const VerificationMeta('ttlMs');
  @override
  late final GeneratedColumn<int> ttlMs = GeneratedColumn<int>('ttl_ms', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, json, fetchedAt, ttlMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'yt_cache';
  @override
  VerificationContext validateIntegrity(Insertable<YtCacheRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('json')) {
      context.handle(_jsonMeta, json.isAcceptableOrUnknown(data['json']!, _jsonMeta));
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('ttl_ms')) {
      context.handle(_ttlMsMeta, ttlMs.isAcceptableOrUnknown(data['ttl_ms']!, _ttlMsMeta));
    } else if (isInserting) {
      context.missing(_ttlMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  YtCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return YtCacheRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      json: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}json'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
      ttlMs: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ttl_ms'])!,
    );
  }

  @override
  $YtCacheTable createAlias(String alias) {
    return $YtCacheTable(attachedDatabase, alias);
  }
}

class YtCacheRow extends DataClass implements Insertable<YtCacheRow> {
  final String key;
  final String json;
  final int fetchedAt;
  final int ttlMs;
  const YtCacheRow({required this.key, required this.json, required this.fetchedAt, required this.ttlMs});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['json'] = Variable<String>(json);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['ttl_ms'] = Variable<int>(ttlMs);
    return map;
  }

  YtCacheCompanion toCompanion(bool nullToAbsent) {
    return YtCacheCompanion(key: Value(key), json: Value(json), fetchedAt: Value(fetchedAt), ttlMs: Value(ttlMs));
  }

  factory YtCacheRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return YtCacheRow(
      key: serializer.fromJson<String>(json['key']),
      json: serializer.fromJson<String>(json['json']),
      fetchedAt: serializer.fromJson<int>(json['fetched_at']),
      ttlMs: serializer.fromJson<int>(json['ttl_ms']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'json': serializer.toJson<String>(json), 'fetched_at': serializer.toJson<int>(fetchedAt), 'ttl_ms': serializer.toJson<int>(ttlMs)};
  }

  YtCacheRow copyWith({String? key, String? json, int? fetchedAt, int? ttlMs}) =>
      YtCacheRow(key: key ?? this.key, json: json ?? this.json, fetchedAt: fetchedAt ?? this.fetchedAt, ttlMs: ttlMs ?? this.ttlMs);
  YtCacheRow copyWithCompanion(YtCacheCompanion data) {
    return YtCacheRow(
      key: data.key.present ? data.key.value : this.key,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      ttlMs: data.ttlMs.present ? data.ttlMs.value : this.ttlMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('YtCacheRow(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttlMs: $ttlMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, json, fetchedAt, ttlMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is YtCacheRow && other.key == this.key && other.json == this.json && other.fetchedAt == this.fetchedAt && other.ttlMs == this.ttlMs);
}

class YtCacheCompanion extends UpdateCompanion<YtCacheRow> {
  final Value<String> key;
  final Value<String> json;
  final Value<int> fetchedAt;
  final Value<int> ttlMs;
  final Value<int> rowid;
  const YtCacheCompanion({
    this.key = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.ttlMs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  YtCacheCompanion.insert({required String key, required String json, required int fetchedAt, required int ttlMs, this.rowid = const Value.absent()})
    : key = Value(key),
      json = Value(json),
      fetchedAt = Value(fetchedAt),
      ttlMs = Value(ttlMs);
  static Insertable<YtCacheRow> custom({Expression<String>? key, Expression<String>? json, Expression<int>? fetchedAt, Expression<int>? ttlMs, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (ttlMs != null) 'ttl_ms': ttlMs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  YtCacheCompanion copyWith({Value<String>? key, Value<String>? json, Value<int>? fetchedAt, Value<int>? ttlMs, Value<int>? rowid}) {
    return YtCacheCompanion(key: key ?? this.key, json: json ?? this.json, fetchedAt: fetchedAt ?? this.fetchedAt, ttlMs: ttlMs ?? this.ttlMs, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (ttlMs.present) {
      map['ttl_ms'] = Variable<int>(ttlMs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YtCacheCompanion(')
          ..write('key: $key, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('ttlMs: $ttlMs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResolvedStreamsTable extends ResolvedStreams with TableInfo<$ResolvedStreamsTable, ResolvedStreamRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResolvedStreamsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>('json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiresAtMeta = const VerificationMeta('expiresAt');
  @override
  late final GeneratedColumn<int> expiresAt = GeneratedColumn<int>('expires_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [trackId, json, expiresAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'resolved_streams';
  @override
  VerificationContext validateIntegrity(Insertable<ResolvedStreamRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('json')) {
      context.handle(_jsonMeta, json.isAcceptableOrUnknown(data['json']!, _jsonMeta));
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(_expiresAtMeta, expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta));
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  ResolvedStreamRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResolvedStreamRow(
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      json: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}json'])!,
      expiresAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}expires_at'])!,
    );
  }

  @override
  $ResolvedStreamsTable createAlias(String alias) {
    return $ResolvedStreamsTable(attachedDatabase, alias);
  }
}

class ResolvedStreamRow extends DataClass implements Insertable<ResolvedStreamRow> {
  final String trackId;
  final String json;
  final int expiresAt;
  const ResolvedStreamRow({required this.trackId, required this.json, required this.expiresAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['json'] = Variable<String>(json);
    map['expires_at'] = Variable<int>(expiresAt);
    return map;
  }

  ResolvedStreamsCompanion toCompanion(bool nullToAbsent) {
    return ResolvedStreamsCompanion(trackId: Value(trackId), json: Value(json), expiresAt: Value(expiresAt));
  }

  factory ResolvedStreamRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResolvedStreamRow(trackId: serializer.fromJson<String>(json['track_id']), json: serializer.fromJson<String>(json['json']), expiresAt: serializer.fromJson<int>(json['expires_at']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'track_id': serializer.toJson<String>(trackId), 'json': serializer.toJson<String>(json), 'expires_at': serializer.toJson<int>(expiresAt)};
  }

  ResolvedStreamRow copyWith({String? trackId, String? json, int? expiresAt}) => ResolvedStreamRow(trackId: trackId ?? this.trackId, json: json ?? this.json, expiresAt: expiresAt ?? this.expiresAt);
  ResolvedStreamRow copyWithCompanion(ResolvedStreamsCompanion data) {
    return ResolvedStreamRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      json: data.json.present ? data.json.value : this.json,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResolvedStreamRow(')
          ..write('trackId: $trackId, ')
          ..write('json: $json, ')
          ..write('expiresAt: $expiresAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, json, expiresAt);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is ResolvedStreamRow && other.trackId == this.trackId && other.json == this.json && other.expiresAt == this.expiresAt);
}

class ResolvedStreamsCompanion extends UpdateCompanion<ResolvedStreamRow> {
  final Value<String> trackId;
  final Value<String> json;
  final Value<int> expiresAt;
  final Value<int> rowid;
  const ResolvedStreamsCompanion({this.trackId = const Value.absent(), this.json = const Value.absent(), this.expiresAt = const Value.absent(), this.rowid = const Value.absent()});
  ResolvedStreamsCompanion.insert({required String trackId, required String json, required int expiresAt, this.rowid = const Value.absent()})
    : trackId = Value(trackId),
      json = Value(json),
      expiresAt = Value(expiresAt);
  static Insertable<ResolvedStreamRow> custom({Expression<String>? trackId, Expression<String>? json, Expression<int>? expiresAt, Expression<int>? rowid}) {
    return RawValuesInsertable({if (trackId != null) 'track_id': trackId, if (json != null) 'json': json, if (expiresAt != null) 'expires_at': expiresAt, if (rowid != null) 'rowid': rowid});
  }

  ResolvedStreamsCompanion copyWith({Value<String>? trackId, Value<String>? json, Value<int>? expiresAt, Value<int>? rowid}) {
    return ResolvedStreamsCompanion(trackId: trackId ?? this.trackId, json: json ?? this.json, expiresAt: expiresAt ?? this.expiresAt, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<int>(expiresAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResolvedStreamsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('json: $json, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalFoldersTable extends LocalFolders with TableInfo<$LocalFoldersTable, LocalFolderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalFoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>('path', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _addedAtMeta = const VerificationMeta('addedAt');
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>('added_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _lastScanAtMeta = const VerificationMeta('lastScanAt');
  @override
  late final GeneratedColumn<int> lastScanAt = GeneratedColumn<int>('last_scan_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [path, addedAt, lastScanAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_folders';
  @override
  VerificationContext validateIntegrity(Insertable<LocalFolderRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path')) {
      context.handle(_pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('added_at')) {
      context.handle(_addedAtMeta, addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta));
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('last_scan_at')) {
      context.handle(_lastScanAtMeta, lastScanAt.isAcceptableOrUnknown(data['last_scan_at']!, _lastScanAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {path};
  @override
  LocalFolderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalFolderRow(
      path: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}path'])!,
      addedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}added_at'])!,
      lastScanAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_scan_at']),
    );
  }

  @override
  $LocalFoldersTable createAlias(String alias) {
    return $LocalFoldersTable(attachedDatabase, alias);
  }
}

class LocalFolderRow extends DataClass implements Insertable<LocalFolderRow> {
  final String path;
  final int addedAt;
  final int? lastScanAt;
  const LocalFolderRow({required this.path, required this.addedAt, this.lastScanAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path'] = Variable<String>(path);
    map['added_at'] = Variable<int>(addedAt);
    if (!nullToAbsent || lastScanAt != null) {
      map['last_scan_at'] = Variable<int>(lastScanAt);
    }
    return map;
  }

  LocalFoldersCompanion toCompanion(bool nullToAbsent) {
    return LocalFoldersCompanion(path: Value(path), addedAt: Value(addedAt), lastScanAt: lastScanAt == null && nullToAbsent ? const Value.absent() : Value(lastScanAt));
  }

  factory LocalFolderRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalFolderRow(path: serializer.fromJson<String>(json['path']), addedAt: serializer.fromJson<int>(json['added_at']), lastScanAt: serializer.fromJson<int?>(json['last_scan_at']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'path': serializer.toJson<String>(path), 'added_at': serializer.toJson<int>(addedAt), 'last_scan_at': serializer.toJson<int?>(lastScanAt)};
  }

  LocalFolderRow copyWith({String? path, int? addedAt, Value<int?> lastScanAt = const Value.absent()}) =>
      LocalFolderRow(path: path ?? this.path, addedAt: addedAt ?? this.addedAt, lastScanAt: lastScanAt.present ? lastScanAt.value : this.lastScanAt);
  LocalFolderRow copyWithCompanion(LocalFoldersCompanion data) {
    return LocalFolderRow(
      path: data.path.present ? data.path.value : this.path,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      lastScanAt: data.lastScanAt.present ? data.lastScanAt.value : this.lastScanAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalFolderRow(')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastScanAt: $lastScanAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(path, addedAt, lastScanAt);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is LocalFolderRow && other.path == this.path && other.addedAt == this.addedAt && other.lastScanAt == this.lastScanAt);
}

class LocalFoldersCompanion extends UpdateCompanion<LocalFolderRow> {
  final Value<String> path;
  final Value<int> addedAt;
  final Value<int?> lastScanAt;
  final Value<int> rowid;
  const LocalFoldersCompanion({this.path = const Value.absent(), this.addedAt = const Value.absent(), this.lastScanAt = const Value.absent(), this.rowid = const Value.absent()});
  LocalFoldersCompanion.insert({required String path, required int addedAt, this.lastScanAt = const Value.absent(), this.rowid = const Value.absent()}) : path = Value(path), addedAt = Value(addedAt);
  static Insertable<LocalFolderRow> custom({Expression<String>? path, Expression<int>? addedAt, Expression<int>? lastScanAt, Expression<int>? rowid}) {
    return RawValuesInsertable({if (path != null) 'path': path, if (addedAt != null) 'added_at': addedAt, if (lastScanAt != null) 'last_scan_at': lastScanAt, if (rowid != null) 'rowid': rowid});
  }

  LocalFoldersCompanion copyWith({Value<String>? path, Value<int>? addedAt, Value<int?>? lastScanAt, Value<int>? rowid}) {
    return LocalFoldersCompanion(path: path ?? this.path, addedAt: addedAt ?? this.addedAt, lastScanAt: lastScanAt ?? this.lastScanAt, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (lastScanAt.present) {
      map['last_scan_at'] = Variable<int>(lastScanAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalFoldersCompanion(')
          ..write('path: $path, ')
          ..write('addedAt: $addedAt, ')
          ..write('lastScanAt: $lastScanAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalFilesIndexTable extends LocalFilesIndex with TableInfo<$LocalFilesIndexTable, LocalFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalFilesIndexTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta = const VerificationMeta('trackId');
  @override
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>('track_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>('path', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>('size', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _mtimeMeta = const VerificationMeta('mtime');
  @override
  late final GeneratedColumn<int> mtime = GeneratedColumn<int>('mtime', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [trackId, path, size, mtime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_files_index';
  @override
  VerificationContext validateIntegrity(Insertable<LocalFileRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta, trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('path')) {
      context.handle(_pathMeta, path.isAcceptableOrUnknown(data['path']!, _pathMeta));
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('size')) {
      context.handle(_sizeMeta, size.isAcceptableOrUnknown(data['size']!, _sizeMeta));
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('mtime')) {
      context.handle(_mtimeMeta, mtime.isAcceptableOrUnknown(data['mtime']!, _mtimeMeta));
    } else if (isInserting) {
      context.missing(_mtimeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  LocalFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalFileRow(
      trackId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      path: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}path'])!,
      size: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}size'])!,
      mtime: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}mtime'])!,
    );
  }

  @override
  $LocalFilesIndexTable createAlias(String alias) {
    return $LocalFilesIndexTable(attachedDatabase, alias);
  }
}

class LocalFileRow extends DataClass implements Insertable<LocalFileRow> {
  final String trackId;
  final String path;
  final int size;
  final int mtime;
  const LocalFileRow({required this.trackId, required this.path, required this.size, required this.mtime});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['path'] = Variable<String>(path);
    map['size'] = Variable<int>(size);
    map['mtime'] = Variable<int>(mtime);
    return map;
  }

  LocalFilesIndexCompanion toCompanion(bool nullToAbsent) {
    return LocalFilesIndexCompanion(trackId: Value(trackId), path: Value(path), size: Value(size), mtime: Value(mtime));
  }

  factory LocalFileRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalFileRow(
      trackId: serializer.fromJson<String>(json['track_id']),
      path: serializer.fromJson<String>(json['path']),
      size: serializer.fromJson<int>(json['size']),
      mtime: serializer.fromJson<int>(json['mtime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'track_id': serializer.toJson<String>(trackId), 'path': serializer.toJson<String>(path), 'size': serializer.toJson<int>(size), 'mtime': serializer.toJson<int>(mtime)};
  }

  LocalFileRow copyWith({String? trackId, String? path, int? size, int? mtime}) =>
      LocalFileRow(trackId: trackId ?? this.trackId, path: path ?? this.path, size: size ?? this.size, mtime: mtime ?? this.mtime);
  LocalFileRow copyWithCompanion(LocalFilesIndexCompanion data) {
    return LocalFileRow(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      path: data.path.present ? data.path.value : this.path,
      size: data.size.present ? data.size.value : this.size,
      mtime: data.mtime.present ? data.mtime.value : this.mtime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalFileRow(')
          ..write('trackId: $trackId, ')
          ..write('path: $path, ')
          ..write('size: $size, ')
          ..write('mtime: $mtime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(trackId, path, size, mtime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is LocalFileRow && other.trackId == this.trackId && other.path == this.path && other.size == this.size && other.mtime == this.mtime);
}

class LocalFilesIndexCompanion extends UpdateCompanion<LocalFileRow> {
  final Value<String> trackId;
  final Value<String> path;
  final Value<int> size;
  final Value<int> mtime;
  final Value<int> rowid;
  const LocalFilesIndexCompanion({
    this.trackId = const Value.absent(),
    this.path = const Value.absent(),
    this.size = const Value.absent(),
    this.mtime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalFilesIndexCompanion.insert({required String trackId, required String path, required int size, required int mtime, this.rowid = const Value.absent()})
    : trackId = Value(trackId),
      path = Value(path),
      size = Value(size),
      mtime = Value(mtime);
  static Insertable<LocalFileRow> custom({Expression<String>? trackId, Expression<String>? path, Expression<int>? size, Expression<int>? mtime, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (path != null) 'path': path,
      if (size != null) 'size': size,
      if (mtime != null) 'mtime': mtime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalFilesIndexCompanion copyWith({Value<String>? trackId, Value<String>? path, Value<int>? size, Value<int>? mtime, Value<int>? rowid}) {
    return LocalFilesIndexCompanion(trackId: trackId ?? this.trackId, path: path ?? this.path, size: size ?? this.size, mtime: mtime ?? this.mtime, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (mtime.present) {
      map['mtime'] = Variable<int>(mtime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalFilesIndexCompanion(')
          ..write('trackId: $trackId, ')
          ..write('path: $path, ')
          ..write('size: $size, ')
          ..write('mtime: $mtime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MixesTable extends Mixes with TableInfo<$MixesTable, MixRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MixesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>('id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>('title', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _subtitleMeta = const VerificationMeta('subtitle');
  @override
  late final GeneratedColumn<String> subtitle = GeneratedColumn<String>('subtitle', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: false, defaultValue: const Constant(''));
  static const VerificationMeta _trackIdsJsonMeta = const VerificationMeta('trackIdsJson');
  @override
  late final GeneratedColumn<String> trackIdsJson = GeneratedColumn<String>('track_ids_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _builtForDateMeta = const VerificationMeta('builtForDate');
  @override
  late final GeneratedColumn<String> builtForDate = GeneratedColumn<String>('built_for_date', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, title, subtitle, trackIdsJson, builtForDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mixes';
  @override
  VerificationContext validateIntegrity(Insertable<MixRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(_titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('subtitle')) {
      context.handle(_subtitleMeta, subtitle.isAcceptableOrUnknown(data['subtitle']!, _subtitleMeta));
    }
    if (data.containsKey('track_ids_json')) {
      context.handle(_trackIdsJsonMeta, trackIdsJson.isAcceptableOrUnknown(data['track_ids_json']!, _trackIdsJsonMeta));
    } else if (isInserting) {
      context.missing(_trackIdsJsonMeta);
    }
    if (data.containsKey('built_for_date')) {
      context.handle(_builtForDateMeta, builtForDate.isAcceptableOrUnknown(data['built_for_date']!, _builtForDateMeta));
    } else if (isInserting) {
      context.missing(_builtForDateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MixRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MixRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      subtitle: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}subtitle'])!,
      trackIdsJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}track_ids_json'])!,
      builtForDate: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}built_for_date'])!,
    );
  }

  @override
  $MixesTable createAlias(String alias) {
    return $MixesTable(attachedDatabase, alias);
  }
}

class MixRow extends DataClass implements Insertable<MixRow> {
  final String id;
  final String title;
  final String subtitle;
  final String trackIdsJson;
  final String builtForDate;
  const MixRow({required this.id, required this.title, required this.subtitle, required this.trackIdsJson, required this.builtForDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['subtitle'] = Variable<String>(subtitle);
    map['track_ids_json'] = Variable<String>(trackIdsJson);
    map['built_for_date'] = Variable<String>(builtForDate);
    return map;
  }

  MixesCompanion toCompanion(bool nullToAbsent) {
    return MixesCompanion(id: Value(id), title: Value(title), subtitle: Value(subtitle), trackIdsJson: Value(trackIdsJson), builtForDate: Value(builtForDate));
  }

  factory MixRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MixRow(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      subtitle: serializer.fromJson<String>(json['subtitle']),
      trackIdsJson: serializer.fromJson<String>(json['track_ids_json']),
      builtForDate: serializer.fromJson<String>(json['built_for_date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'subtitle': serializer.toJson<String>(subtitle),
      'track_ids_json': serializer.toJson<String>(trackIdsJson),
      'built_for_date': serializer.toJson<String>(builtForDate),
    };
  }

  MixRow copyWith({String? id, String? title, String? subtitle, String? trackIdsJson, String? builtForDate}) =>
      MixRow(id: id ?? this.id, title: title ?? this.title, subtitle: subtitle ?? this.subtitle, trackIdsJson: trackIdsJson ?? this.trackIdsJson, builtForDate: builtForDate ?? this.builtForDate);
  MixRow copyWithCompanion(MixesCompanion data) {
    return MixRow(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      subtitle: data.subtitle.present ? data.subtitle.value : this.subtitle,
      trackIdsJson: data.trackIdsJson.present ? data.trackIdsJson.value : this.trackIdsJson,
      builtForDate: data.builtForDate.present ? data.builtForDate.value : this.builtForDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MixRow(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('trackIdsJson: $trackIdsJson, ')
          ..write('builtForDate: $builtForDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, subtitle, trackIdsJson, builtForDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MixRow && other.id == this.id && other.title == this.title && other.subtitle == this.subtitle && other.trackIdsJson == this.trackIdsJson && other.builtForDate == this.builtForDate);
}

class MixesCompanion extends UpdateCompanion<MixRow> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> subtitle;
  final Value<String> trackIdsJson;
  final Value<String> builtForDate;
  final Value<int> rowid;
  const MixesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.subtitle = const Value.absent(),
    this.trackIdsJson = const Value.absent(),
    this.builtForDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MixesCompanion.insert({
    required String id,
    required String title,
    this.subtitle = const Value.absent(),
    required String trackIdsJson,
    required String builtForDate,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       trackIdsJson = Value(trackIdsJson),
       builtForDate = Value(builtForDate);
  static Insertable<MixRow> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? subtitle,
    Expression<String>? trackIdsJson,
    Expression<String>? builtForDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (subtitle != null) 'subtitle': subtitle,
      if (trackIdsJson != null) 'track_ids_json': trackIdsJson,
      if (builtForDate != null) 'built_for_date': builtForDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MixesCompanion copyWith({Value<String>? id, Value<String>? title, Value<String>? subtitle, Value<String>? trackIdsJson, Value<String>? builtForDate, Value<int>? rowid}) {
    return MixesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      trackIdsJson: trackIdsJson ?? this.trackIdsJson,
      builtForDate: builtForDate ?? this.builtForDate,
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
    if (subtitle.present) {
      map['subtitle'] = Variable<String>(subtitle.value);
    }
    if (trackIdsJson.present) {
      map['track_ids_json'] = Variable<String>(trackIdsJson.value);
    }
    if (builtForDate.present) {
      map['built_for_date'] = Variable<String>(builtForDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MixesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('subtitle: $subtitle, ')
          ..write('trackIdsJson: $trackIdsJson, ')
          ..write('builtForDate: $builtForDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InsightsCacheTable extends InsightsCache with TableInfo<$InsightsCacheTable, InsightsCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsightsCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _periodMeta = const VerificationMeta('period');
  @override
  late final GeneratedColumn<String> period = GeneratedColumn<String>('period', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>('json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _computedAtMeta = const VerificationMeta('computedAt');
  @override
  late final GeneratedColumn<int> computedAt = GeneratedColumn<int>('computed_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [period, json, computedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insights_cache';
  @override
  VerificationContext validateIntegrity(Insertable<InsightsCacheRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('period')) {
      context.handle(_periodMeta, period.isAcceptableOrUnknown(data['period']!, _periodMeta));
    } else if (isInserting) {
      context.missing(_periodMeta);
    }
    if (data.containsKey('json')) {
      context.handle(_jsonMeta, json.isAcceptableOrUnknown(data['json']!, _jsonMeta));
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('computed_at')) {
      context.handle(_computedAtMeta, computedAt.isAcceptableOrUnknown(data['computed_at']!, _computedAtMeta));
    } else if (isInserting) {
      context.missing(_computedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {period};
  @override
  InsightsCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsightsCacheRow(
      period: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}period'])!,
      json: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}json'])!,
      computedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}computed_at'])!,
    );
  }

  @override
  $InsightsCacheTable createAlias(String alias) {
    return $InsightsCacheTable(attachedDatabase, alias);
  }
}

class InsightsCacheRow extends DataClass implements Insertable<InsightsCacheRow> {
  final String period;
  final String json;
  final int computedAt;
  const InsightsCacheRow({required this.period, required this.json, required this.computedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['period'] = Variable<String>(period);
    map['json'] = Variable<String>(json);
    map['computed_at'] = Variable<int>(computedAt);
    return map;
  }

  InsightsCacheCompanion toCompanion(bool nullToAbsent) {
    return InsightsCacheCompanion(period: Value(period), json: Value(json), computedAt: Value(computedAt));
  }

  factory InsightsCacheRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsightsCacheRow(period: serializer.fromJson<String>(json['period']), json: serializer.fromJson<String>(json['json']), computedAt: serializer.fromJson<int>(json['computed_at']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'period': serializer.toJson<String>(period), 'json': serializer.toJson<String>(json), 'computed_at': serializer.toJson<int>(computedAt)};
  }

  InsightsCacheRow copyWith({String? period, String? json, int? computedAt}) => InsightsCacheRow(period: period ?? this.period, json: json ?? this.json, computedAt: computedAt ?? this.computedAt);
  InsightsCacheRow copyWithCompanion(InsightsCacheCompanion data) {
    return InsightsCacheRow(
      period: data.period.present ? data.period.value : this.period,
      json: data.json.present ? data.json.value : this.json,
      computedAt: data.computedAt.present ? data.computedAt.value : this.computedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsightsCacheRow(')
          ..write('period: $period, ')
          ..write('json: $json, ')
          ..write('computedAt: $computedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(period, json, computedAt);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is InsightsCacheRow && other.period == this.period && other.json == this.json && other.computedAt == this.computedAt);
}

class InsightsCacheCompanion extends UpdateCompanion<InsightsCacheRow> {
  final Value<String> period;
  final Value<String> json;
  final Value<int> computedAt;
  final Value<int> rowid;
  const InsightsCacheCompanion({this.period = const Value.absent(), this.json = const Value.absent(), this.computedAt = const Value.absent(), this.rowid = const Value.absent()});
  InsightsCacheCompanion.insert({required String period, required String json, required int computedAt, this.rowid = const Value.absent()})
    : period = Value(period),
      json = Value(json),
      computedAt = Value(computedAt);
  static Insertable<InsightsCacheRow> custom({Expression<String>? period, Expression<String>? json, Expression<int>? computedAt, Expression<int>? rowid}) {
    return RawValuesInsertable({if (period != null) 'period': period, if (json != null) 'json': json, if (computedAt != null) 'computed_at': computedAt, if (rowid != null) 'rowid': rowid});
  }

  InsightsCacheCompanion copyWith({Value<String>? period, Value<String>? json, Value<int>? computedAt, Value<int>? rowid}) {
    return InsightsCacheCompanion(period: period ?? this.period, json: json ?? this.json, computedAt: computedAt ?? this.computedAt, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (period.present) {
      map['period'] = Variable<String>(period.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (computedAt.present) {
      map['computed_at'] = Variable<int>(computedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsightsCacheCompanion(')
          ..write('period: $period, ')
          ..write('json: $json, ')
          ..write('computedAt: $computedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _tableName_Meta = const VerificationMeta('tableName_');
  @override
  late final GeneratedColumn<String> tableName_ = GeneratedColumn<String>('table_name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<String> rowId = GeneratedColumn<String>('row_id', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>('payload_json', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hlcMeta = const VerificationMeta('hlc');
  @override
  late final GeneratedColumn<String> hlc = GeneratedColumn<String>('hlc', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _attemptsMeta = const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>('attempts', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _enqueuedAtMeta = const VerificationMeta('enqueuedAt');
  @override
  late final GeneratedColumn<int> enqueuedAt = GeneratedColumn<int>('enqueued_at', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [seq, tableName_, rowId, payloadJson, hlc, attempts, enqueuedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(_seqMeta, seq.isAcceptableOrUnknown(data['seq']!, _seqMeta));
    }
    if (data.containsKey('table_name')) {
      context.handle(_tableName_Meta, tableName_.isAcceptableOrUnknown(data['table_name']!, _tableName_Meta));
    } else if (isInserting) {
      context.missing(_tableName_Meta);
    }
    if (data.containsKey('row_id')) {
      context.handle(_rowIdMeta, rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta));
    } else if (isInserting) {
      context.missing(_rowIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(_payloadJsonMeta, payloadJson.isAcceptableOrUnknown(data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('hlc')) {
      context.handle(_hlcMeta, hlc.isAcceptableOrUnknown(data['hlc']!, _hlcMeta));
    } else if (isInserting) {
      context.missing(_hlcMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta, attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('enqueued_at')) {
      context.handle(_enqueuedAtMeta, enqueuedAt.isAcceptableOrUnknown(data['enqueued_at']!, _enqueuedAtMeta));
    } else if (isInserting) {
      context.missing(_enqueuedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      seq: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}seq'])!,
      tableName_: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}table_name'])!,
      rowId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}row_id'])!,
      payloadJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      hlc: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}hlc'])!,
      attempts: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      enqueuedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}enqueued_at'])!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int seq;
  final String tableName_;
  final String rowId;
  final String payloadJson;
  final String hlc;
  final int attempts;
  final int enqueuedAt;
  const OutboxRow({required this.seq, required this.tableName_, required this.rowId, required this.payloadJson, required this.hlc, required this.attempts, required this.enqueuedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['table_name'] = Variable<String>(tableName_);
    map['row_id'] = Variable<String>(rowId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['hlc'] = Variable<String>(hlc);
    map['attempts'] = Variable<int>(attempts);
    map['enqueued_at'] = Variable<int>(enqueuedAt);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      tableName_: Value(tableName_),
      rowId: Value(rowId),
      payloadJson: Value(payloadJson),
      hlc: Value(hlc),
      attempts: Value(attempts),
      enqueuedAt: Value(enqueuedAt),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      seq: serializer.fromJson<int>(json['seq']),
      tableName_: serializer.fromJson<String>(json['table_name']),
      rowId: serializer.fromJson<String>(json['row_id']),
      payloadJson: serializer.fromJson<String>(json['payload_json']),
      hlc: serializer.fromJson<String>(json['hlc']),
      attempts: serializer.fromJson<int>(json['attempts']),
      enqueuedAt: serializer.fromJson<int>(json['enqueued_at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'table_name': serializer.toJson<String>(tableName_),
      'row_id': serializer.toJson<String>(rowId),
      'payload_json': serializer.toJson<String>(payloadJson),
      'hlc': serializer.toJson<String>(hlc),
      'attempts': serializer.toJson<int>(attempts),
      'enqueued_at': serializer.toJson<int>(enqueuedAt),
    };
  }

  OutboxRow copyWith({int? seq, String? tableName_, String? rowId, String? payloadJson, String? hlc, int? attempts, int? enqueuedAt}) => OutboxRow(
    seq: seq ?? this.seq,
    tableName_: tableName_ ?? this.tableName_,
    rowId: rowId ?? this.rowId,
    payloadJson: payloadJson ?? this.payloadJson,
    hlc: hlc ?? this.hlc,
    attempts: attempts ?? this.attempts,
    enqueuedAt: enqueuedAt ?? this.enqueuedAt,
  );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      seq: data.seq.present ? data.seq.value : this.seq,
      tableName_: data.tableName_.present ? data.tableName_.value : this.tableName_,
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      payloadJson: data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      hlc: data.hlc.present ? data.hlc.value : this.hlc,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      enqueuedAt: data.enqueuedAt.present ? data.enqueuedAt.value : this.enqueuedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('seq: $seq, ')
          ..write('tableName_: $tableName_, ')
          ..write('rowId: $rowId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('hlc: $hlc, ')
          ..write('attempts: $attempts, ')
          ..write('enqueuedAt: $enqueuedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(seq, tableName_, rowId, payloadJson, hlc, attempts, enqueuedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.seq == this.seq &&
          other.tableName_ == this.tableName_ &&
          other.rowId == this.rowId &&
          other.payloadJson == this.payloadJson &&
          other.hlc == this.hlc &&
          other.attempts == this.attempts &&
          other.enqueuedAt == this.enqueuedAt);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> seq;
  final Value<String> tableName_;
  final Value<String> rowId;
  final Value<String> payloadJson;
  final Value<String> hlc;
  final Value<int> attempts;
  final Value<int> enqueuedAt;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.tableName_ = const Value.absent(),
    this.rowId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.hlc = const Value.absent(),
    this.attempts = const Value.absent(),
    this.enqueuedAt = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String tableName_,
    required String rowId,
    required String payloadJson,
    required String hlc,
    this.attempts = const Value.absent(),
    required int enqueuedAt,
  }) : tableName_ = Value(tableName_),
       rowId = Value(rowId),
       payloadJson = Value(payloadJson),
       hlc = Value(hlc),
       enqueuedAt = Value(enqueuedAt);
  static Insertable<OutboxRow> custom({
    Expression<int>? seq,
    Expression<String>? tableName_,
    Expression<String>? rowId,
    Expression<String>? payloadJson,
    Expression<String>? hlc,
    Expression<int>? attempts,
    Expression<int>? enqueuedAt,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (tableName_ != null) 'table_name': tableName_,
      if (rowId != null) 'row_id': rowId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (hlc != null) 'hlc': hlc,
      if (attempts != null) 'attempts': attempts,
      if (enqueuedAt != null) 'enqueued_at': enqueuedAt,
    });
  }

  OutboxCompanion copyWith({Value<int>? seq, Value<String>? tableName_, Value<String>? rowId, Value<String>? payloadJson, Value<String>? hlc, Value<int>? attempts, Value<int>? enqueuedAt}) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      tableName_: tableName_ ?? this.tableName_,
      rowId: rowId ?? this.rowId,
      payloadJson: payloadJson ?? this.payloadJson,
      hlc: hlc ?? this.hlc,
      attempts: attempts ?? this.attempts,
      enqueuedAt: enqueuedAt ?? this.enqueuedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (tableName_.present) {
      map['table_name'] = Variable<String>(tableName_.value);
    }
    if (rowId.present) {
      map['row_id'] = Variable<String>(rowId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (hlc.present) {
      map['hlc'] = Variable<String>(hlc.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (enqueuedAt.present) {
      map['enqueued_at'] = Variable<int>(enqueuedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('tableName_: $tableName_, ')
          ..write('rowId: $rowId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('hlc: $hlc, ')
          ..write('attempts: $attempts, ')
          ..write('enqueuedAt: $enqueuedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tableName_Meta = const VerificationMeta('tableName_');
  @override
  late final GeneratedColumn<String> tableName_ = GeneratedColumn<String>('table_name', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>('cursor', aliasedName, false, type: DriftSqlType.int, requiredDuringInsert: false, defaultValue: const Constant(0));
  static const VerificationMeta _lastPullAtMeta = const VerificationMeta('lastPullAt');
  @override
  late final GeneratedColumn<int> lastPullAt = GeneratedColumn<int>('last_pull_at', aliasedName, true, type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [tableName_, cursor, lastPullAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('table_name')) {
      context.handle(_tableName_Meta, tableName_.isAcceptableOrUnknown(data['table_name']!, _tableName_Meta));
    } else if (isInserting) {
      context.missing(_tableName_Meta);
    }
    if (data.containsKey('cursor')) {
      context.handle(_cursorMeta, cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta));
    }
    if (data.containsKey('last_pull_at')) {
      context.handle(_lastPullAtMeta, lastPullAt.isAcceptableOrUnknown(data['last_pull_at']!, _lastPullAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tableName_};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      tableName_: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}table_name'])!,
      cursor: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cursor'])!,
      lastPullAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_pull_at']),
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String tableName_;
  final int cursor;
  final int? lastPullAt;
  const SyncStateRow({required this.tableName_, required this.cursor, this.lastPullAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['table_name'] = Variable<String>(tableName_);
    map['cursor'] = Variable<int>(cursor);
    if (!nullToAbsent || lastPullAt != null) {
      map['last_pull_at'] = Variable<int>(lastPullAt);
    }
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(tableName_: Value(tableName_), cursor: Value(cursor), lastPullAt: lastPullAt == null && nullToAbsent ? const Value.absent() : Value(lastPullAt));
  }

  factory SyncStateRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(tableName_: serializer.fromJson<String>(json['table_name']), cursor: serializer.fromJson<int>(json['cursor']), lastPullAt: serializer.fromJson<int?>(json['last_pull_at']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'table_name': serializer.toJson<String>(tableName_), 'cursor': serializer.toJson<int>(cursor), 'last_pull_at': serializer.toJson<int?>(lastPullAt)};
  }

  SyncStateRow copyWith({String? tableName_, int? cursor, Value<int?> lastPullAt = const Value.absent()}) =>
      SyncStateRow(tableName_: tableName_ ?? this.tableName_, cursor: cursor ?? this.cursor, lastPullAt: lastPullAt.present ? lastPullAt.value : this.lastPullAt);
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      tableName_: data.tableName_.present ? data.tableName_.value : this.tableName_,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      lastPullAt: data.lastPullAt.present ? data.lastPullAt.value : this.lastPullAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('tableName_: $tableName_, ')
          ..write('cursor: $cursor, ')
          ..write('lastPullAt: $lastPullAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tableName_, cursor, lastPullAt);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is SyncStateRow && other.tableName_ == this.tableName_ && other.cursor == this.cursor && other.lastPullAt == this.lastPullAt);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> tableName_;
  final Value<int> cursor;
  final Value<int?> lastPullAt;
  final Value<int> rowid;
  const SyncStateCompanion({this.tableName_ = const Value.absent(), this.cursor = const Value.absent(), this.lastPullAt = const Value.absent(), this.rowid = const Value.absent()});
  SyncStateCompanion.insert({required String tableName_, this.cursor = const Value.absent(), this.lastPullAt = const Value.absent(), this.rowid = const Value.absent()})
    : tableName_ = Value(tableName_);
  static Insertable<SyncStateRow> custom({Expression<String>? tableName_, Expression<int>? cursor, Expression<int>? lastPullAt, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (tableName_ != null) 'table_name': tableName_,
      if (cursor != null) 'cursor': cursor,
      if (lastPullAt != null) 'last_pull_at': lastPullAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith({Value<String>? tableName_, Value<int>? cursor, Value<int?>? lastPullAt, Value<int>? rowid}) {
    return SyncStateCompanion(tableName_: tableName_ ?? this.tableName_, cursor: cursor ?? this.cursor, lastPullAt: lastPullAt ?? this.lastPullAt, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tableName_.present) {
      map['table_name'] = Variable<String>(tableName_.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (lastPullAt.present) {
      map['last_pull_at'] = Variable<int>(lastPullAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('tableName_: $tableName_, ')
          ..write('cursor: $cursor, ')
          ..write('lastPullAt: $lastPullAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KvTable extends Kv with TableInfo<$KvTable, KvRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KvTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>('key', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>('value', aliasedName, false, type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kv';
  @override
  VerificationContext validateIntegrity(Insertable<KvRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  KvRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KvRow(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $KvTable createAlias(String alias) {
    return $KvTable(attachedDatabase, alias);
  }
}

class KvRow extends DataClass implements Insertable<KvRow> {
  final String key;
  final String value;
  const KvRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  KvCompanion toCompanion(bool nullToAbsent) {
    return KvCompanion(key: Value(key), value: Value(value));
  }

  factory KvRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KvRow(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  KvRow copyWith({String? key, String? value}) => KvRow(key: key ?? this.key, value: value ?? this.value);
  KvRow copyWithCompanion(KvCompanion data) {
    return KvRow(key: data.key.present ? data.key.value : this.key, value: data.value.present ? data.value.value : this.value);
  }

  @override
  String toString() {
    return (StringBuffer('KvRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) => identical(this, other) || (other is KvRow && other.key == this.key && other.value == this.value);
}

class KvCompanion extends UpdateCompanion<KvRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const KvCompanion({this.key = const Value.absent(), this.value = const Value.absent(), this.rowid = const Value.absent()});
  KvCompanion.insert({required String key, required String value, this.rowid = const Value.absent()}) : key = Value(key), value = Value(value);
  static Insertable<KvRow> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({if (key != null) 'key': key, if (value != null) 'value': value, if (rowid != null) 'rowid': rowid});
  }

  KvCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return KvCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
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
    return (StringBuffer('KvCompanion(')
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
  late final $TracksTable tracks = $TracksTable(this);
  late final $AlbumsTable albums = $AlbumsTable(this);
  late final $ArtistsTable artists = $ArtistsTable(this);
  late final $LikesTable likes = $LikesTable(this);
  late final $SavedTracksTable savedTracks = $SavedTracksTable(this);
  late final $SavedAlbumsTable savedAlbums = $SavedAlbumsTable(this);
  late final $FollowedArtistsTable followedArtists = $FollowedArtistsTable(this);
  late final $PlaylistsTable playlists = $PlaylistsTable(this);
  late final $PlaylistItemsTable playlistItems = $PlaylistItemsTable(this);
  late final $HistoryTable history = $HistoryTable(this);
  late final $LyricsEditsTable lyricsEdits = $LyricsEditsTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $EqPresetsTable eqPresets = $EqPresetsTable(this);
  late final $SavedQueuesTable savedQueues = $SavedQueuesTable(this);
  late final $SearchHistoryTable searchHistory = $SearchHistoryTable(this);
  late final $TasteSeedsTable tasteSeeds = $TasteSeedsTable(this);
  late final $SettingsSyncedTable settingsSynced = $SettingsSyncedTable(this);
  late final $DevicesTable devices = $DevicesTable(this);
  late final $PlaybackSnapshotsTable playbackSnapshots = $PlaybackSnapshotsTable(this);
  late final $SettingsDeviceTable settingsDevice = $SettingsDeviceTable(this);
  late final $DownloadsTable downloads = $DownloadsTable(this);
  late final $StreamCacheTable streamCache = $StreamCacheTable(this);
  late final $LyricsCacheTable lyricsCache = $LyricsCacheTable(this);
  late final $ArtworkPalettesTable artworkPalettes = $ArtworkPalettesTable(this);
  late final $YtCacheTable ytCache = $YtCacheTable(this);
  late final $ResolvedStreamsTable resolvedStreams = $ResolvedStreamsTable(this);
  late final $LocalFoldersTable localFolders = $LocalFoldersTable(this);
  late final $LocalFilesIndexTable localFilesIndex = $LocalFilesIndexTable(this);
  late final $MixesTable mixes = $MixesTable(this);
  late final $InsightsCacheTable insightsCache = $InsightsCacheTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final $KvTable kv = $KvTable(this);
  late final Index playlistItemsPos = Index('playlist_items_pos', 'CREATE INDEX playlist_items_pos ON playlist_items (playlist_id, position)');
  late final Index playlistItemsTrack = Index('playlist_items_track', 'CREATE INDEX playlist_items_track ON playlist_items (track_id)');
  late final Index historyStarted = Index('history_started', 'CREATE INDEX history_started ON history (started_at)');
  late final Index historyTrack = Index('history_track', 'CREATE INDEX history_track ON history (track_id, started_at)');
  late final Index bookmarksTrack = Index('bookmarks_track', 'CREATE INDEX bookmarks_track ON bookmarks (track_id)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tracks,
    albums,
    artists,
    likes,
    savedTracks,
    savedAlbums,
    followedArtists,
    playlists,
    playlistItems,
    history,
    lyricsEdits,
    bookmarks,
    eqPresets,
    savedQueues,
    searchHistory,
    tasteSeeds,
    settingsSynced,
    devices,
    playbackSnapshots,
    settingsDevice,
    downloads,
    streamCache,
    lyricsCache,
    artworkPalettes,
    ytCache,
    resolvedStreams,
    localFolders,
    localFilesIndex,
    mixes,
    insightsCache,
    outbox,
    syncState,
    kv,
    playlistItemsPos,
    playlistItemsTrack,
    historyStarted,
    historyTrack,
    bookmarksTrack,
  ];
}

typedef $$TracksTableCreateCompanionBuilder = TracksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String source,
  required String title,
  Value<String> artistsJson,
  Value<String?> albumId,
  Value<String?> albumTitle,
  Value<int?> durationMs,
  Value<String?> artworkUrl,
  Value<bool> explicit,
  Value<int?> year,
  Value<int?> trackNo,
  Value<int?> discNo,
  Value<double?> loudnessDb,
  Value<String?> localDeviceId,
  Value<String?> localRelPath,
  Value<String?> codec,
  Value<int?> bitrate,
  Value<int> rowid,
});
typedef $$TracksTableUpdateCompanionBuilder = TracksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> source,
  Value<String> title,
  Value<String> artistsJson,
  Value<String?> albumId,
  Value<String?> albumTitle,
  Value<int?> durationMs,
  Value<String?> artworkUrl,
  Value<bool> explicit,
  Value<int?> year,
  Value<int?> trackNo,
  Value<int?> discNo,
  Value<double?> loudnessDb,
  Value<String?> localDeviceId,
  Value<String?> localRelPath,
  Value<String?> codec,
  Value<int?> bitrate,
  Value<int> rowid,
});

class $$TracksTableFilterComposer extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get albumTitle => $composableBuilder(column: $table.albumTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationMs => $composableBuilder(column: $table.durationMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get explicit => $composableBuilder(column: $table.explicit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trackNo => $composableBuilder(column: $table.trackNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get discNo => $composableBuilder(column: $table.discNo, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get loudnessDb => $composableBuilder(column: $table.loudnessDb, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localDeviceId => $composableBuilder(column: $table.localDeviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get localRelPath => $composableBuilder(column: $table.localRelPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get codec => $composableBuilder(column: $table.codec, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bitrate => $composableBuilder(column: $table.bitrate, builder: (column) => ColumnFilters(column));
}

class $$TracksTableOrderingComposer extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get albumTitle => $composableBuilder(column: $table.albumTitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationMs => $composableBuilder(column: $table.durationMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get explicit => $composableBuilder(column: $table.explicit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trackNo => $composableBuilder(column: $table.trackNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get discNo => $composableBuilder(column: $table.discNo, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get loudnessDb => $composableBuilder(column: $table.loudnessDb, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localDeviceId => $composableBuilder(column: $table.localDeviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get localRelPath => $composableBuilder(column: $table.localRelPath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get codec => $composableBuilder(column: $table.codec, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bitrate => $composableBuilder(column: $table.bitrate, builder: (column) => ColumnOrderings(column));
}

class $$TracksTableAnnotationComposer extends Composer<_$AppDatabase, $TracksTable> {
  $$TracksTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get source => $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => column);

  GeneratedColumn<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<String> get albumTitle => $composableBuilder(column: $table.albumTitle, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(column: $table.durationMs, builder: (column) => column);

  GeneratedColumn<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => column);

  GeneratedColumn<bool> get explicit => $composableBuilder(column: $table.explicit, builder: (column) => column);

  GeneratedColumn<int> get year => $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get trackNo => $composableBuilder(column: $table.trackNo, builder: (column) => column);

  GeneratedColumn<int> get discNo => $composableBuilder(column: $table.discNo, builder: (column) => column);

  GeneratedColumn<double> get loudnessDb => $composableBuilder(column: $table.loudnessDb, builder: (column) => column);

  GeneratedColumn<String> get localDeviceId => $composableBuilder(column: $table.localDeviceId, builder: (column) => column);

  GeneratedColumn<String> get localRelPath => $composableBuilder(column: $table.localRelPath, builder: (column) => column);

  GeneratedColumn<String> get codec => $composableBuilder(column: $table.codec, builder: (column) => column);

  GeneratedColumn<int> get bitrate => $composableBuilder(column: $table.bitrate, builder: (column) => column);
}

class $$TracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TracksTable,
          TrackRow,
          $$TracksTableFilterComposer,
          $$TracksTableOrderingComposer,
          $$TracksTableAnnotationComposer,
          $$TracksTableCreateCompanionBuilder,
          $$TracksTableUpdateCompanionBuilder,
          (TrackRow, BaseReferences<_$AppDatabase, $TracksTable, TrackRow>),
          TrackRow,
          PrefetchHooks Function()
        > {
  $$TracksTableTableManager(_$AppDatabase db, $TracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artistsJson = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String?> albumTitle = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<bool> explicit = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> trackNo = const Value.absent(),
                Value<int?> discNo = const Value.absent(),
                Value<double?> loudnessDb = const Value.absent(),
                Value<String?> localDeviceId = const Value.absent(),
                Value<String?> localRelPath = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                source: source,
                title: title,
                artistsJson: artistsJson,
                albumId: albumId,
                albumTitle: albumTitle,
                durationMs: durationMs,
                artworkUrl: artworkUrl,
                explicit: explicit,
                year: year,
                trackNo: trackNo,
                discNo: discNo,
                loudnessDb: loudnessDb,
                localDeviceId: localDeviceId,
                localRelPath: localRelPath,
                codec: codec,
                bitrate: bitrate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                required String id,
                required String source,
                required String title,
                Value<String> artistsJson = const Value.absent(),
                Value<String?> albumId = const Value.absent(),
                Value<String?> albumTitle = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<bool> explicit = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<int?> trackNo = const Value.absent(),
                Value<int?> discNo = const Value.absent(),
                Value<double?> loudnessDb = const Value.absent(),
                Value<String?> localDeviceId = const Value.absent(),
                Value<String?> localRelPath = const Value.absent(),
                Value<String?> codec = const Value.absent(),
                Value<int?> bitrate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TracksCompanion.insert(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                source: source,
                title: title,
                artistsJson: artistsJson,
                albumId: albumId,
                albumTitle: albumTitle,
                durationMs: durationMs,
                artworkUrl: artworkUrl,
                explicit: explicit,
                year: year,
                trackNo: trackNo,
                discNo: discNo,
                loudnessDb: loudnessDb,
                localDeviceId: localDeviceId,
                localRelPath: localRelPath,
                codec: codec,
                bitrate: bitrate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$TracksTable, TrackRow>(table), BaseReferences<_$AppDatabase, $TracksTable, TrackRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TracksTable,
      TrackRow,
      $$TracksTableFilterComposer,
      $$TracksTableOrderingComposer,
      $$TracksTableAnnotationComposer,
      $$TracksTableCreateCompanionBuilder,
      $$TracksTableUpdateCompanionBuilder,
      (TrackRow, BaseReferences<_$AppDatabase, $TracksTable, TrackRow>),
      TrackRow,
      PrefetchHooks Function()
    >;
typedef $$AlbumsTableCreateCompanionBuilder = AlbumsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String title,
  Value<String> artistsJson,
  Value<int?> year,
  Value<String> type,
  Value<String?> artworkUrl,
  Value<int?> trackCount,
  Value<int> rowid,
});
typedef $$AlbumsTableUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> title,
  Value<String> artistsJson,
  Value<int?> year,
  Value<String> type,
  Value<String?> artworkUrl,
  Value<int?> trackCount,
  Value<int> rowid,
});

class $$AlbumsTableFilterComposer extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get year => $composableBuilder(column: $table.year, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get trackCount => $composableBuilder(column: $table.trackCount, builder: (column) => ColumnFilters(column));
}

class $$AlbumsTableOrderingComposer extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get year => $composableBuilder(column: $table.year, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get trackCount => $composableBuilder(column: $table.trackCount, builder: (column) => ColumnOrderings(column));
}

class $$AlbumsTableAnnotationComposer extends Composer<_$AppDatabase, $AlbumsTable> {
  $$AlbumsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artistsJson => $composableBuilder(column: $table.artistsJson, builder: (column) => column);

  GeneratedColumn<int> get year => $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get artworkUrl => $composableBuilder(column: $table.artworkUrl, builder: (column) => column);

  GeneratedColumn<int> get trackCount => $composableBuilder(column: $table.trackCount, builder: (column) => column);
}

class $$AlbumsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlbumsTable,
          AlbumRow,
          $$AlbumsTableFilterComposer,
          $$AlbumsTableOrderingComposer,
          $$AlbumsTableAnnotationComposer,
          $$AlbumsTableCreateCompanionBuilder,
          $$AlbumsTableUpdateCompanionBuilder,
          (AlbumRow, BaseReferences<_$AppDatabase, $AlbumsTable, AlbumRow>),
          AlbumRow,
          PrefetchHooks Function()
        > {
  $$AlbumsTableTableManager(_$AppDatabase db, $AlbumsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AlbumsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AlbumsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AlbumsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> artistsJson = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<int?> trackCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                title: title,
                artistsJson: artistsJson,
                year: year,
                type: type,
                artworkUrl: artworkUrl,
                trackCount: trackCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                required String id,
                required String title,
                Value<String> artistsJson = const Value.absent(),
                Value<int?> year = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> artworkUrl = const Value.absent(),
                Value<int?> trackCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AlbumsCompanion.insert(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                title: title,
                artistsJson: artistsJson,
                year: year,
                type: type,
                artworkUrl: artworkUrl,
                trackCount: trackCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$AlbumsTable, AlbumRow>(table), BaseReferences<_$AppDatabase, $AlbumsTable, AlbumRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AlbumsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlbumsTable,
      AlbumRow,
      $$AlbumsTableFilterComposer,
      $$AlbumsTableOrderingComposer,
      $$AlbumsTableAnnotationComposer,
      $$AlbumsTableCreateCompanionBuilder,
      $$AlbumsTableUpdateCompanionBuilder,
      (AlbumRow, BaseReferences<_$AppDatabase, $AlbumsTable, AlbumRow>),
      AlbumRow,
      PrefetchHooks Function()
    >;
typedef $$ArtistsTableCreateCompanionBuilder = ArtistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String name,
  Value<String?> thumbnailUrl,
  Value<int> rowid,
});
typedef $$ArtistsTableUpdateCompanionBuilder = ArtistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> name,
  Value<String?> thumbnailUrl,
  Value<int> rowid,
});

class $$ArtistsTableFilterComposer extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(column: $table.thumbnailUrl, builder: (column) => ColumnFilters(column));
}

class $$ArtistsTableOrderingComposer extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(column: $table.thumbnailUrl, builder: (column) => ColumnOrderings(column));
}

class $$ArtistsTableAnnotationComposer extends Composer<_$AppDatabase, $ArtistsTable> {
  $$ArtistsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(column: $table.thumbnailUrl, builder: (column) => column);
}

class $$ArtistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtistsTable,
          ArtistRow,
          $$ArtistsTableFilterComposer,
          $$ArtistsTableOrderingComposer,
          $$ArtistsTableAnnotationComposer,
          $$ArtistsTableCreateCompanionBuilder,
          $$ArtistsTableUpdateCompanionBuilder,
          (ArtistRow, BaseReferences<_$AppDatabase, $ArtistsTable, ArtistRow>),
          ArtistRow,
          PrefetchHooks Function()
        > {
  $$ArtistsTableTableManager(_$AppDatabase db, $ArtistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ArtistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ArtistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ArtistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> thumbnailUrl = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ArtistsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, thumbnailUrl: thumbnailUrl, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String name,
            Value<String?> thumbnailUrl = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ArtistsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, thumbnailUrl: thumbnailUrl, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$ArtistsTable, ArtistRow>(table), BaseReferences<_$AppDatabase, $ArtistsTable, ArtistRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtistsTable,
      ArtistRow,
      $$ArtistsTableFilterComposer,
      $$ArtistsTableOrderingComposer,
      $$ArtistsTableAnnotationComposer,
      $$ArtistsTableCreateCompanionBuilder,
      $$ArtistsTableUpdateCompanionBuilder,
      (ArtistRow, BaseReferences<_$AppDatabase, $ArtistsTable, ArtistRow>),
      ArtistRow,
      PrefetchHooks Function()
    >;
typedef $$LikesTableCreateCompanionBuilder = LikesCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String trackId,
  required int likedAt,
  Value<int> rowid,
});
typedef $$LikesTableUpdateCompanionBuilder = LikesCompanion Function({Value<String> hlc, Value<bool> deleted, Value<String> updatedBy, Value<String> trackId, Value<int> likedAt, Value<int> rowid});

class $$LikesTableFilterComposer extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get likedAt => $composableBuilder(column: $table.likedAt, builder: (column) => ColumnFilters(column));
}

class $$LikesTableOrderingComposer extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get likedAt => $composableBuilder(column: $table.likedAt, builder: (column) => ColumnOrderings(column));
}

class $$LikesTableAnnotationComposer extends Composer<_$AppDatabase, $LikesTable> {
  $$LikesTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get likedAt => $composableBuilder(column: $table.likedAt, builder: (column) => column);
}

class $$LikesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LikesTable,
          LikeRow,
          $$LikesTableFilterComposer,
          $$LikesTableOrderingComposer,
          $$LikesTableAnnotationComposer,
          $$LikesTableCreateCompanionBuilder,
          $$LikesTableUpdateCompanionBuilder,
          (LikeRow, BaseReferences<_$AppDatabase, $LikesTable, LikeRow>),
          LikeRow,
          PrefetchHooks Function()
        > {
  $$LikesTableTableManager(_$AppDatabase db, $LikesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LikesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LikesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LikesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> trackId = const Value.absent(),
            Value<int> likedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LikesCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, likedAt: likedAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String trackId,
            required int likedAt,
            Value<int> rowid = const Value.absent(),
          }) => LikesCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, likedAt: likedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$LikesTable, LikeRow>(table), BaseReferences<_$AppDatabase, $LikesTable, LikeRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LikesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LikesTable,
      LikeRow,
      $$LikesTableFilterComposer,
      $$LikesTableOrderingComposer,
      $$LikesTableAnnotationComposer,
      $$LikesTableCreateCompanionBuilder,
      $$LikesTableUpdateCompanionBuilder,
      (LikeRow, BaseReferences<_$AppDatabase, $LikesTable, LikeRow>),
      LikeRow,
      PrefetchHooks Function()
    >;
typedef $$SavedTracksTableCreateCompanionBuilder = SavedTracksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String trackId,
  required int savedAt,
  Value<int> rowid,
});
typedef $$SavedTracksTableUpdateCompanionBuilder = SavedTracksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> trackId,
  Value<int> savedAt,
  Value<int> rowid,
});

class $$SavedTracksTableFilterComposer extends Composer<_$AppDatabase, $SavedTracksTable> {
  $$SavedTracksTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => ColumnFilters(column));
}

class $$SavedTracksTableOrderingComposer extends Composer<_$AppDatabase, $SavedTracksTable> {
  $$SavedTracksTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedTracksTableAnnotationComposer extends Composer<_$AppDatabase, $SavedTracksTable> {
  $$SavedTracksTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$SavedTracksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedTracksTable,
          SavedTrackRow,
          $$SavedTracksTableFilterComposer,
          $$SavedTracksTableOrderingComposer,
          $$SavedTracksTableAnnotationComposer,
          $$SavedTracksTableCreateCompanionBuilder,
          $$SavedTracksTableUpdateCompanionBuilder,
          (SavedTrackRow, BaseReferences<_$AppDatabase, $SavedTracksTable, SavedTrackRow>),
          SavedTrackRow,
          PrefetchHooks Function()
        > {
  $$SavedTracksTableTableManager(_$AppDatabase db, $SavedTracksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedTracksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedTracksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedTracksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> trackId = const Value.absent(),
            Value<int> savedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedTracksCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, savedAt: savedAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String trackId,
            required int savedAt,
            Value<int> rowid = const Value.absent(),
          }) => SavedTracksCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, savedAt: savedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$SavedTracksTable, SavedTrackRow>(table), BaseReferences<_$AppDatabase, $SavedTracksTable, SavedTrackRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedTracksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedTracksTable,
      SavedTrackRow,
      $$SavedTracksTableFilterComposer,
      $$SavedTracksTableOrderingComposer,
      $$SavedTracksTableAnnotationComposer,
      $$SavedTracksTableCreateCompanionBuilder,
      $$SavedTracksTableUpdateCompanionBuilder,
      (SavedTrackRow, BaseReferences<_$AppDatabase, $SavedTracksTable, SavedTrackRow>),
      SavedTrackRow,
      PrefetchHooks Function()
    >;
typedef $$SavedAlbumsTableCreateCompanionBuilder = SavedAlbumsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String albumId,
  required int savedAt,
  Value<int?> pinnedAt,
  Value<int> rowid,
});
typedef $$SavedAlbumsTableUpdateCompanionBuilder = SavedAlbumsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> albumId,
  Value<int> savedAt,
  Value<int?> pinnedAt,
  Value<int> rowid,
});

class $$SavedAlbumsTableFilterComposer extends Composer<_$AppDatabase, $SavedAlbumsTable> {
  $$SavedAlbumsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnFilters(column));
}

class $$SavedAlbumsTableOrderingComposer extends Composer<_$AppDatabase, $SavedAlbumsTable> {
  $$SavedAlbumsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedAlbumsTableAnnotationComposer extends Composer<_$AppDatabase, $SavedAlbumsTable> {
  $$SavedAlbumsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get albumId => $composableBuilder(column: $table.albumId, builder: (column) => column);

  GeneratedColumn<int> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => column);

  GeneratedColumn<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => column);
}

class $$SavedAlbumsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedAlbumsTable,
          SavedAlbumRow,
          $$SavedAlbumsTableFilterComposer,
          $$SavedAlbumsTableOrderingComposer,
          $$SavedAlbumsTableAnnotationComposer,
          $$SavedAlbumsTableCreateCompanionBuilder,
          $$SavedAlbumsTableUpdateCompanionBuilder,
          (SavedAlbumRow, BaseReferences<_$AppDatabase, $SavedAlbumsTable, SavedAlbumRow>),
          SavedAlbumRow,
          PrefetchHooks Function()
        > {
  $$SavedAlbumsTableTableManager(_$AppDatabase db, $SavedAlbumsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedAlbumsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedAlbumsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedAlbumsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> albumId = const Value.absent(),
            Value<int> savedAt = const Value.absent(),
            Value<int?> pinnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedAlbumsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, albumId: albumId, savedAt: savedAt, pinnedAt: pinnedAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String albumId,
            required int savedAt,
            Value<int?> pinnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedAlbumsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, albumId: albumId, savedAt: savedAt, pinnedAt: pinnedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$SavedAlbumsTable, SavedAlbumRow>(table), BaseReferences<_$AppDatabase, $SavedAlbumsTable, SavedAlbumRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedAlbumsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedAlbumsTable,
      SavedAlbumRow,
      $$SavedAlbumsTableFilterComposer,
      $$SavedAlbumsTableOrderingComposer,
      $$SavedAlbumsTableAnnotationComposer,
      $$SavedAlbumsTableCreateCompanionBuilder,
      $$SavedAlbumsTableUpdateCompanionBuilder,
      (SavedAlbumRow, BaseReferences<_$AppDatabase, $SavedAlbumsTable, SavedAlbumRow>),
      SavedAlbumRow,
      PrefetchHooks Function()
    >;
typedef $$FollowedArtistsTableCreateCompanionBuilder = FollowedArtistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String artistId,
  required int followedAt,
  Value<int?> pinnedAt,
  Value<int> rowid,
});
typedef $$FollowedArtistsTableUpdateCompanionBuilder = FollowedArtistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> artistId,
  Value<int> followedAt,
  Value<int?> pinnedAt,
  Value<int> rowid,
});

class $$FollowedArtistsTableFilterComposer extends Composer<_$AppDatabase, $FollowedArtistsTable> {
  $$FollowedArtistsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get followedAt => $composableBuilder(column: $table.followedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnFilters(column));
}

class $$FollowedArtistsTableOrderingComposer extends Composer<_$AppDatabase, $FollowedArtistsTable> {
  $$FollowedArtistsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get followedAt => $composableBuilder(column: $table.followedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnOrderings(column));
}

class $$FollowedArtistsTableAnnotationComposer extends Composer<_$AppDatabase, $FollowedArtistsTable> {
  $$FollowedArtistsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<int> get followedAt => $composableBuilder(column: $table.followedAt, builder: (column) => column);

  GeneratedColumn<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => column);
}

class $$FollowedArtistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FollowedArtistsTable,
          FollowedArtistRow,
          $$FollowedArtistsTableFilterComposer,
          $$FollowedArtistsTableOrderingComposer,
          $$FollowedArtistsTableAnnotationComposer,
          $$FollowedArtistsTableCreateCompanionBuilder,
          $$FollowedArtistsTableUpdateCompanionBuilder,
          (FollowedArtistRow, BaseReferences<_$AppDatabase, $FollowedArtistsTable, FollowedArtistRow>),
          FollowedArtistRow,
          PrefetchHooks Function()
        > {
  $$FollowedArtistsTableTableManager(_$AppDatabase db, $FollowedArtistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$FollowedArtistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$FollowedArtistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$FollowedArtistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> artistId = const Value.absent(),
            Value<int> followedAt = const Value.absent(),
            Value<int?> pinnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => FollowedArtistsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, artistId: artistId, followedAt: followedAt, pinnedAt: pinnedAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String artistId,
            required int followedAt,
            Value<int?> pinnedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => FollowedArtistsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, artistId: artistId, followedAt: followedAt, pinnedAt: pinnedAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$FollowedArtistsTable, FollowedArtistRow>(table), BaseReferences<_$AppDatabase, $FollowedArtistsTable, FollowedArtistRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FollowedArtistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FollowedArtistsTable,
      FollowedArtistRow,
      $$FollowedArtistsTableFilterComposer,
      $$FollowedArtistsTableOrderingComposer,
      $$FollowedArtistsTableAnnotationComposer,
      $$FollowedArtistsTableCreateCompanionBuilder,
      $$FollowedArtistsTableUpdateCompanionBuilder,
      (FollowedArtistRow, BaseReferences<_$AppDatabase, $FollowedArtistsTable, FollowedArtistRow>),
      FollowedArtistRow,
      PrefetchHooks Function()
    >;
typedef $$PlaylistsTableCreateCompanionBuilder = PlaylistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String name,
  Value<String?> description,
  Value<String> coverMode,
  Value<String?> coverObject,
  Value<String?> sourceRef,
  Value<int?> sourceSyncedAt,
  Value<int?> pinnedAt,
  required int createdAt,
  Value<int> rowid,
});
typedef $$PlaylistsTableUpdateCompanionBuilder = PlaylistsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> name,
  Value<String?> description,
  Value<String> coverMode,
  Value<String?> coverObject,
  Value<String?> sourceRef,
  Value<int?> sourceSyncedAt,
  Value<int?> pinnedAt,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$PlaylistsTableFilterComposer extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get description => $composableBuilder(column: $table.description, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverMode => $composableBuilder(column: $table.coverMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coverObject => $composableBuilder(column: $table.coverObject, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sourceRef => $composableBuilder(column: $table.sourceRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sourceSyncedAt => $composableBuilder(column: $table.sourceSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$PlaylistsTableOrderingComposer extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get description => $composableBuilder(column: $table.description, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverMode => $composableBuilder(column: $table.coverMode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coverObject => $composableBuilder(column: $table.coverObject, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sourceRef => $composableBuilder(column: $table.sourceRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sourceSyncedAt => $composableBuilder(column: $table.sourceSyncedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PlaylistsTableAnnotationComposer extends Composer<_$AppDatabase, $PlaylistsTable> {
  $$PlaylistsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(column: $table.description, builder: (column) => column);

  GeneratedColumn<String> get coverMode => $composableBuilder(column: $table.coverMode, builder: (column) => column);

  GeneratedColumn<String> get coverObject => $composableBuilder(column: $table.coverObject, builder: (column) => column);

  GeneratedColumn<String> get sourceRef => $composableBuilder(column: $table.sourceRef, builder: (column) => column);

  GeneratedColumn<int> get sourceSyncedAt => $composableBuilder(column: $table.sourceSyncedAt, builder: (column) => column);

  GeneratedColumn<int> get pinnedAt => $composableBuilder(column: $table.pinnedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PlaylistsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistsTable,
          PlaylistRow,
          $$PlaylistsTableFilterComposer,
          $$PlaylistsTableOrderingComposer,
          $$PlaylistsTableAnnotationComposer,
          $$PlaylistsTableCreateCompanionBuilder,
          $$PlaylistsTableUpdateCompanionBuilder,
          (PlaylistRow, BaseReferences<_$AppDatabase, $PlaylistsTable, PlaylistRow>),
          PlaylistRow,
          PrefetchHooks Function()
        > {
  $$PlaylistsTableTableManager(_$AppDatabase db, $PlaylistsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PlaylistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PlaylistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PlaylistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String> coverMode = const Value.absent(),
                Value<String?> coverObject = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<int?> sourceSyncedAt = const Value.absent(),
                Value<int?> pinnedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                name: name,
                description: description,
                coverMode: coverMode,
                coverObject: coverObject,
                sourceRef: sourceRef,
                sourceSyncedAt: sourceSyncedAt,
                pinnedAt: pinnedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                required String id,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String> coverMode = const Value.absent(),
                Value<String?> coverObject = const Value.absent(),
                Value<String?> sourceRef = const Value.absent(),
                Value<int?> sourceSyncedAt = const Value.absent(),
                Value<int?> pinnedAt = const Value.absent(),
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => PlaylistsCompanion.insert(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                name: name,
                description: description,
                coverMode: coverMode,
                coverObject: coverObject,
                sourceRef: sourceRef,
                sourceSyncedAt: sourceSyncedAt,
                pinnedAt: pinnedAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$PlaylistsTable, PlaylistRow>(table), BaseReferences<_$AppDatabase, $PlaylistsTable, PlaylistRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistsTable,
      PlaylistRow,
      $$PlaylistsTableFilterComposer,
      $$PlaylistsTableOrderingComposer,
      $$PlaylistsTableAnnotationComposer,
      $$PlaylistsTableCreateCompanionBuilder,
      $$PlaylistsTableUpdateCompanionBuilder,
      (PlaylistRow, BaseReferences<_$AppDatabase, $PlaylistsTable, PlaylistRow>),
      PlaylistRow,
      PrefetchHooks Function()
    >;
typedef $$PlaylistItemsTableCreateCompanionBuilder = PlaylistItemsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String playlistId,
  required String trackId,
  required String position,
  required int addedAt,
  Value<int> rowid,
});
typedef $$PlaylistItemsTableUpdateCompanionBuilder = PlaylistItemsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> playlistId,
  Value<String> trackId,
  Value<String> position,
  Value<int> addedAt,
  Value<int> rowid,
});

class $$PlaylistItemsTableFilterComposer extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get playlistId => $composableBuilder(column: $table.playlistId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => ColumnFilters(column));
}

class $$PlaylistItemsTableOrderingComposer extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get playlistId => $composableBuilder(column: $table.playlistId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get position => $composableBuilder(column: $table.position, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => ColumnOrderings(column));
}

class $$PlaylistItemsTableAnnotationComposer extends Composer<_$AppDatabase, $PlaylistItemsTable> {
  $$PlaylistItemsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get playlistId => $composableBuilder(column: $table.playlistId, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get position => $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$PlaylistItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaylistItemsTable,
          PlaylistItemRow,
          $$PlaylistItemsTableFilterComposer,
          $$PlaylistItemsTableOrderingComposer,
          $$PlaylistItemsTableAnnotationComposer,
          $$PlaylistItemsTableCreateCompanionBuilder,
          $$PlaylistItemsTableUpdateCompanionBuilder,
          (PlaylistItemRow, BaseReferences<_$AppDatabase, $PlaylistItemsTable, PlaylistItemRow>),
          PlaylistItemRow,
          PrefetchHooks Function()
        > {
  $$PlaylistItemsTableTableManager(_$AppDatabase db, $PlaylistItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PlaylistItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PlaylistItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PlaylistItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> playlistId = const Value.absent(),
            Value<String> trackId = const Value.absent(),
            Value<String> position = const Value.absent(),
            Value<int> addedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PlaylistItemsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, playlistId: playlistId, trackId: trackId, position: position, addedAt: addedAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String playlistId,
            required String trackId,
            required String position,
            required int addedAt,
            Value<int> rowid = const Value.absent(),
          }) => PlaylistItemsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, playlistId: playlistId, trackId: trackId, position: position, addedAt: addedAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$PlaylistItemsTable, PlaylistItemRow>(table), BaseReferences<_$AppDatabase, $PlaylistItemsTable, PlaylistItemRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaylistItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaylistItemsTable,
      PlaylistItemRow,
      $$PlaylistItemsTableFilterComposer,
      $$PlaylistItemsTableOrderingComposer,
      $$PlaylistItemsTableAnnotationComposer,
      $$PlaylistItemsTableCreateCompanionBuilder,
      $$PlaylistItemsTableUpdateCompanionBuilder,
      (PlaylistItemRow, BaseReferences<_$AppDatabase, $PlaylistItemsTable, PlaylistItemRow>),
      PlaylistItemRow,
      PrefetchHooks Function()
    >;
typedef $$HistoryTableCreateCompanionBuilder = HistoryCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String trackId,
  required int startedAt,
  Value<int> msPlayed,
  Value<bool> counted,
  Value<String?> contextType,
  Value<String?> contextId,
  required String deviceId,
  Value<int> rowid,
});
typedef $$HistoryTableUpdateCompanionBuilder = HistoryCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> trackId,
  Value<int> startedAt,
  Value<int> msPlayed,
  Value<bool> counted,
  Value<String?> contextType,
  Value<String?> contextId,
  Value<String> deviceId,
  Value<int> rowid,
});

class $$HistoryTableFilterComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get msPlayed => $composableBuilder(column: $table.msPlayed, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get counted => $composableBuilder(column: $table.counted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contextType => $composableBuilder(column: $table.contextType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contextId => $composableBuilder(column: $table.contextId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => ColumnFilters(column));
}

class $$HistoryTableOrderingComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get msPlayed => $composableBuilder(column: $table.msPlayed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get counted => $composableBuilder(column: $table.counted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contextType => $composableBuilder(column: $table.contextType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contextId => $composableBuilder(column: $table.contextId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => ColumnOrderings(column));
}

class $$HistoryTableAnnotationComposer extends Composer<_$AppDatabase, $HistoryTable> {
  $$HistoryTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get startedAt => $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<int> get msPlayed => $composableBuilder(column: $table.msPlayed, builder: (column) => column);

  GeneratedColumn<bool> get counted => $composableBuilder(column: $table.counted, builder: (column) => column);

  GeneratedColumn<String> get contextType => $composableBuilder(column: $table.contextType, builder: (column) => column);

  GeneratedColumn<String> get contextId => $composableBuilder(column: $table.contextId, builder: (column) => column);

  GeneratedColumn<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => column);
}

class $$HistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HistoryTable,
          HistoryRow,
          $$HistoryTableFilterComposer,
          $$HistoryTableOrderingComposer,
          $$HistoryTableAnnotationComposer,
          $$HistoryTableCreateCompanionBuilder,
          $$HistoryTableUpdateCompanionBuilder,
          (HistoryRow, BaseReferences<_$AppDatabase, $HistoryTable, HistoryRow>),
          HistoryRow,
          PrefetchHooks Function()
        > {
  $$HistoryTableTableManager(_$AppDatabase db, $HistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> trackId = const Value.absent(),
                Value<int> startedAt = const Value.absent(),
                Value<int> msPlayed = const Value.absent(),
                Value<bool> counted = const Value.absent(),
                Value<String?> contextType = const Value.absent(),
                Value<String?> contextId = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryCompanion(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                trackId: trackId,
                startedAt: startedAt,
                msPlayed: msPlayed,
                counted: counted,
                contextType: contextType,
                contextId: contextId,
                deviceId: deviceId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                required String id,
                required String trackId,
                required int startedAt,
                Value<int> msPlayed = const Value.absent(),
                Value<bool> counted = const Value.absent(),
                Value<String?> contextType = const Value.absent(),
                Value<String?> contextId = const Value.absent(),
                required String deviceId,
                Value<int> rowid = const Value.absent(),
              }) => HistoryCompanion.insert(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                id: id,
                trackId: trackId,
                startedAt: startedAt,
                msPlayed: msPlayed,
                counted: counted,
                contextType: contextType,
                contextId: contextId,
                deviceId: deviceId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$HistoryTable, HistoryRow>(table), BaseReferences<_$AppDatabase, $HistoryTable, HistoryRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HistoryTable,
      HistoryRow,
      $$HistoryTableFilterComposer,
      $$HistoryTableOrderingComposer,
      $$HistoryTableAnnotationComposer,
      $$HistoryTableCreateCompanionBuilder,
      $$HistoryTableUpdateCompanionBuilder,
      (HistoryRow, BaseReferences<_$AppDatabase, $HistoryTable, HistoryRow>),
      HistoryRow,
      PrefetchHooks Function()
    >;
typedef $$LyricsEditsTableCreateCompanionBuilder = LyricsEditsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String trackId,
  required String kind,
  required String body,
  Value<int> rowid,
});
typedef $$LyricsEditsTableUpdateCompanionBuilder = LyricsEditsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> trackId,
  Value<String> kind,
  Value<String> body,
  Value<int> rowid,
});

class $$LyricsEditsTableFilterComposer extends Composer<_$AppDatabase, $LyricsEditsTable> {
  $$LyricsEditsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));
}

class $$LyricsEditsTableOrderingComposer extends Composer<_$AppDatabase, $LyricsEditsTable> {
  $$LyricsEditsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));
}

class $$LyricsEditsTableAnnotationComposer extends Composer<_$AppDatabase, $LyricsEditsTable> {
  $$LyricsEditsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);
}

class $$LyricsEditsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LyricsEditsTable,
          LyricsEditRow,
          $$LyricsEditsTableFilterComposer,
          $$LyricsEditsTableOrderingComposer,
          $$LyricsEditsTableAnnotationComposer,
          $$LyricsEditsTableCreateCompanionBuilder,
          $$LyricsEditsTableUpdateCompanionBuilder,
          (LyricsEditRow, BaseReferences<_$AppDatabase, $LyricsEditsTable, LyricsEditRow>),
          LyricsEditRow,
          PrefetchHooks Function()
        > {
  $$LyricsEditsTableTableManager(_$AppDatabase db, $LyricsEditsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LyricsEditsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LyricsEditsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LyricsEditsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> trackId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LyricsEditsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, kind: kind, body: body, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String trackId,
            required String kind,
            required String body,
            Value<int> rowid = const Value.absent(),
          }) => LyricsEditsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, trackId: trackId, kind: kind, body: body, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$LyricsEditsTable, LyricsEditRow>(table), BaseReferences<_$AppDatabase, $LyricsEditsTable, LyricsEditRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LyricsEditsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LyricsEditsTable,
      LyricsEditRow,
      $$LyricsEditsTableFilterComposer,
      $$LyricsEditsTableOrderingComposer,
      $$LyricsEditsTableAnnotationComposer,
      $$LyricsEditsTableCreateCompanionBuilder,
      $$LyricsEditsTableUpdateCompanionBuilder,
      (LyricsEditRow, BaseReferences<_$AppDatabase, $LyricsEditsTable, LyricsEditRow>),
      LyricsEditRow,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String trackId,
  required int positionMs,
  Value<String?> label,
  required int createdAt,
  Value<int> rowid,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> trackId,
  Value<int> positionMs,
  Value<String?> label,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$BookmarksTableFilterComposer extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$BookmarksTableOrderingComposer extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$BookmarksTableAnnotationComposer extends Composer<_$AppDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<String> get label => $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BookmarksTable,
          BookmarkRow,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (BookmarkRow, BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>),
          BookmarkRow,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$AppDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> trackId = const Value.absent(),
            Value<int> positionMs = const Value.absent(),
            Value<String?> label = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => BookmarksCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, trackId: trackId, positionMs: positionMs, label: label, createdAt: createdAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String trackId,
            required int positionMs,
            Value<String?> label = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) => BookmarksCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, trackId: trackId, positionMs: positionMs, label: label, createdAt: createdAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$BookmarksTable, BookmarkRow>(table), BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BookmarksTable,
      BookmarkRow,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (BookmarkRow, BaseReferences<_$AppDatabase, $BookmarksTable, BookmarkRow>),
      BookmarkRow,
      PrefetchHooks Function()
    >;
typedef $$EqPresetsTableCreateCompanionBuilder = EqPresetsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String name,
  required String gainsJson,
  Value<double> preampDb,
  required int createdAt,
  Value<int> rowid,
});
typedef $$EqPresetsTableUpdateCompanionBuilder = EqPresetsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> name,
  Value<String> gainsJson,
  Value<double> preampDb,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$EqPresetsTableFilterComposer extends Composer<_$AppDatabase, $EqPresetsTable> {
  $$EqPresetsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gainsJson => $composableBuilder(column: $table.gainsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get preampDb => $composableBuilder(column: $table.preampDb, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$EqPresetsTableOrderingComposer extends Composer<_$AppDatabase, $EqPresetsTable> {
  $$EqPresetsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gainsJson => $composableBuilder(column: $table.gainsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get preampDb => $composableBuilder(column: $table.preampDb, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$EqPresetsTableAnnotationComposer extends Composer<_$AppDatabase, $EqPresetsTable> {
  $$EqPresetsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get gainsJson => $composableBuilder(column: $table.gainsJson, builder: (column) => column);

  GeneratedColumn<double> get preampDb => $composableBuilder(column: $table.preampDb, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EqPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EqPresetsTable,
          EqPresetRow,
          $$EqPresetsTableFilterComposer,
          $$EqPresetsTableOrderingComposer,
          $$EqPresetsTableAnnotationComposer,
          $$EqPresetsTableCreateCompanionBuilder,
          $$EqPresetsTableUpdateCompanionBuilder,
          (EqPresetRow, BaseReferences<_$AppDatabase, $EqPresetsTable, EqPresetRow>),
          EqPresetRow,
          PrefetchHooks Function()
        > {
  $$EqPresetsTableTableManager(_$AppDatabase db, $EqPresetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$EqPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$EqPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$EqPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> gainsJson = const Value.absent(),
            Value<double> preampDb = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => EqPresetsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, gainsJson: gainsJson, preampDb: preampDb, createdAt: createdAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String name,
            required String gainsJson,
            Value<double> preampDb = const Value.absent(),
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) => EqPresetsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, gainsJson: gainsJson, preampDb: preampDb, createdAt: createdAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$EqPresetsTable, EqPresetRow>(table), BaseReferences<_$AppDatabase, $EqPresetsTable, EqPresetRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EqPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EqPresetsTable,
      EqPresetRow,
      $$EqPresetsTableFilterComposer,
      $$EqPresetsTableOrderingComposer,
      $$EqPresetsTableAnnotationComposer,
      $$EqPresetsTableCreateCompanionBuilder,
      $$EqPresetsTableUpdateCompanionBuilder,
      (EqPresetRow, BaseReferences<_$AppDatabase, $EqPresetsTable, EqPresetRow>),
      EqPresetRow,
      PrefetchHooks Function()
    >;
typedef $$SavedQueuesTableCreateCompanionBuilder = SavedQueuesCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String name,
  required String trackIdsJson,
  required int createdAt,
  Value<int> rowid,
});
typedef $$SavedQueuesTableUpdateCompanionBuilder = SavedQueuesCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> name,
  Value<String> trackIdsJson,
  Value<int> createdAt,
  Value<int> rowid,
});

class $$SavedQueuesTableFilterComposer extends Composer<_$AppDatabase, $SavedQueuesTable> {
  $$SavedQueuesTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$SavedQueuesTableOrderingComposer extends Composer<_$AppDatabase, $SavedQueuesTable> {
  $$SavedQueuesTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedQueuesTableAnnotationComposer extends Composer<_$AppDatabase, $SavedQueuesTable> {
  $$SavedQueuesTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedQueuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedQueuesTable,
          SavedQueueRow,
          $$SavedQueuesTableFilterComposer,
          $$SavedQueuesTableOrderingComposer,
          $$SavedQueuesTableAnnotationComposer,
          $$SavedQueuesTableCreateCompanionBuilder,
          $$SavedQueuesTableUpdateCompanionBuilder,
          (SavedQueueRow, BaseReferences<_$AppDatabase, $SavedQueuesTable, SavedQueueRow>),
          SavedQueueRow,
          PrefetchHooks Function()
        > {
  $$SavedQueuesTableTableManager(_$AppDatabase db, $SavedQueuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedQueuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedQueuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedQueuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> trackIdsJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedQueuesCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, trackIdsJson: trackIdsJson, createdAt: createdAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String name,
            required String trackIdsJson,
            required int createdAt,
            Value<int> rowid = const Value.absent(),
          }) => SavedQueuesCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, trackIdsJson: trackIdsJson, createdAt: createdAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$SavedQueuesTable, SavedQueueRow>(table), BaseReferences<_$AppDatabase, $SavedQueuesTable, SavedQueueRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedQueuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedQueuesTable,
      SavedQueueRow,
      $$SavedQueuesTableFilterComposer,
      $$SavedQueuesTableOrderingComposer,
      $$SavedQueuesTableAnnotationComposer,
      $$SavedQueuesTableCreateCompanionBuilder,
      $$SavedQueuesTableUpdateCompanionBuilder,
      (SavedQueueRow, BaseReferences<_$AppDatabase, $SavedQueuesTable, SavedQueueRow>),
      SavedQueueRow,
      PrefetchHooks Function()
    >;
typedef $$SearchHistoryTableCreateCompanionBuilder = SearchHistoryCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String kind,
  required String value,
  required String label,
  required int at,
  Value<int> rowid,
});
typedef $$SearchHistoryTableUpdateCompanionBuilder = SearchHistoryCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> kind,
  Value<String> value,
  Value<String> label,
  Value<int> at,
  Value<int> rowid,
});

class $$SearchHistoryTableFilterComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));
}

class $$SearchHistoryTableOrderingComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));
}

class $$SearchHistoryTableAnnotationComposer extends Composer<_$AppDatabase, $SearchHistoryTable> {
  $$SearchHistoryTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get label => $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$SearchHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SearchHistoryTable,
          SearchHistoryRow,
          $$SearchHistoryTableFilterComposer,
          $$SearchHistoryTableOrderingComposer,
          $$SearchHistoryTableAnnotationComposer,
          $$SearchHistoryTableCreateCompanionBuilder,
          $$SearchHistoryTableUpdateCompanionBuilder,
          (SearchHistoryRow, BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>),
          SearchHistoryRow,
          PrefetchHooks Function()
        > {
  $$SearchHistoryTableTableManager(_$AppDatabase db, $SearchHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SearchHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SearchHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SearchHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<int> at = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SearchHistoryCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, kind: kind, value: value, label: label, at: at, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String kind,
            required String value,
            required String label,
            required int at,
            Value<int> rowid = const Value.absent(),
          }) => SearchHistoryCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, kind: kind, value: value, label: label, at: at, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$SearchHistoryTable, SearchHistoryRow>(table), BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SearchHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SearchHistoryTable,
      SearchHistoryRow,
      $$SearchHistoryTableFilterComposer,
      $$SearchHistoryTableOrderingComposer,
      $$SearchHistoryTableAnnotationComposer,
      $$SearchHistoryTableCreateCompanionBuilder,
      $$SearchHistoryTableUpdateCompanionBuilder,
      (SearchHistoryRow, BaseReferences<_$AppDatabase, $SearchHistoryTable, SearchHistoryRow>),
      SearchHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$TasteSeedsTableCreateCompanionBuilder = TasteSeedsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String artistId,
  required String name,
  Value<int> rowid,
});
typedef $$TasteSeedsTableUpdateCompanionBuilder = TasteSeedsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> artistId,
  Value<String> name,
  Value<int> rowid,
});

class $$TasteSeedsTableFilterComposer extends Composer<_$AppDatabase, $TasteSeedsTable> {
  $$TasteSeedsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));
}

class $$TasteSeedsTableOrderingComposer extends Composer<_$AppDatabase, $TasteSeedsTable> {
  $$TasteSeedsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));
}

class $$TasteSeedsTableAnnotationComposer extends Composer<_$AppDatabase, $TasteSeedsTable> {
  $$TasteSeedsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get artistId => $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$TasteSeedsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TasteSeedsTable,
          TasteSeedRow,
          $$TasteSeedsTableFilterComposer,
          $$TasteSeedsTableOrderingComposer,
          $$TasteSeedsTableAnnotationComposer,
          $$TasteSeedsTableCreateCompanionBuilder,
          $$TasteSeedsTableUpdateCompanionBuilder,
          (TasteSeedRow, BaseReferences<_$AppDatabase, $TasteSeedsTable, TasteSeedRow>),
          TasteSeedRow,
          PrefetchHooks Function()
        > {
  $$TasteSeedsTableTableManager(_$AppDatabase db, $TasteSeedsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$TasteSeedsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$TasteSeedsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$TasteSeedsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> artistId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => TasteSeedsCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, artistId: artistId, name: name, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String artistId,
            required String name,
            Value<int> rowid = const Value.absent(),
          }) => TasteSeedsCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, artistId: artistId, name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$TasteSeedsTable, TasteSeedRow>(table), BaseReferences<_$AppDatabase, $TasteSeedsTable, TasteSeedRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TasteSeedsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TasteSeedsTable,
      TasteSeedRow,
      $$TasteSeedsTableFilterComposer,
      $$TasteSeedsTableOrderingComposer,
      $$TasteSeedsTableAnnotationComposer,
      $$TasteSeedsTableCreateCompanionBuilder,
      $$TasteSeedsTableUpdateCompanionBuilder,
      (TasteSeedRow, BaseReferences<_$AppDatabase, $TasteSeedsTable, TasteSeedRow>),
      TasteSeedRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsSyncedTableCreateCompanionBuilder = SettingsSyncedCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String key,
  required String valueJson,
  Value<int> rowid,
});
typedef $$SettingsSyncedTableUpdateCompanionBuilder = SettingsSyncedCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> key,
  Value<String> valueJson,
  Value<int> rowid,
});

class $$SettingsSyncedTableFilterComposer extends Composer<_$AppDatabase, $SettingsSyncedTable> {
  $$SettingsSyncedTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => ColumnFilters(column));
}

class $$SettingsSyncedTableOrderingComposer extends Composer<_$AppDatabase, $SettingsSyncedTable> {
  $$SettingsSyncedTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => ColumnOrderings(column));
}

class $$SettingsSyncedTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsSyncedTable> {
  $$SettingsSyncedTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$SettingsSyncedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsSyncedTable,
          SyncedSettingRow,
          $$SettingsSyncedTableFilterComposer,
          $$SettingsSyncedTableOrderingComposer,
          $$SettingsSyncedTableAnnotationComposer,
          $$SettingsSyncedTableCreateCompanionBuilder,
          $$SettingsSyncedTableUpdateCompanionBuilder,
          (SyncedSettingRow, BaseReferences<_$AppDatabase, $SettingsSyncedTable, SyncedSettingRow>),
          SyncedSettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsSyncedTableTableManager(_$AppDatabase db, $SettingsSyncedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsSyncedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsSyncedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsSyncedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> key = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsSyncedCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, key: key, valueJson: valueJson, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String key,
            required String valueJson,
            Value<int> rowid = const Value.absent(),
          }) => SettingsSyncedCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, key: key, valueJson: valueJson, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$SettingsSyncedTable, SyncedSettingRow>(table), BaseReferences<_$AppDatabase, $SettingsSyncedTable, SyncedSettingRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsSyncedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsSyncedTable,
      SyncedSettingRow,
      $$SettingsSyncedTableFilterComposer,
      $$SettingsSyncedTableOrderingComposer,
      $$SettingsSyncedTableAnnotationComposer,
      $$SettingsSyncedTableCreateCompanionBuilder,
      $$SettingsSyncedTableUpdateCompanionBuilder,
      (SyncedSettingRow, BaseReferences<_$AppDatabase, $SettingsSyncedTable, SyncedSettingRow>),
      SyncedSettingRow,
      PrefetchHooks Function()
    >;
typedef $$DevicesTableCreateCompanionBuilder = DevicesCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String id,
  required String name,
  required String platform,
  required String appVersion,
  required int lastSeenAt,
  Value<int> rowid,
});
typedef $$DevicesTableUpdateCompanionBuilder = DevicesCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> id,
  Value<String> name,
  Value<String> platform,
  Value<String> appVersion,
  Value<int> lastSeenAt,
  Value<int> rowid,
});

class $$DevicesTableFilterComposer extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appVersion => $composableBuilder(column: $table.appVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnFilters(column));
}

class $$DevicesTableOrderingComposer extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appVersion => $composableBuilder(column: $table.appVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnOrderings(column));
}

class $$DevicesTableAnnotationComposer extends Composer<_$AppDatabase, $DevicesTable> {
  $$DevicesTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(column: $table.appVersion, builder: (column) => column);

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => column);
}

class $$DevicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DevicesTable,
          DeviceRow,
          $$DevicesTableFilterComposer,
          $$DevicesTableOrderingComposer,
          $$DevicesTableAnnotationComposer,
          $$DevicesTableCreateCompanionBuilder,
          $$DevicesTableUpdateCompanionBuilder,
          (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
          DeviceRow,
          PrefetchHooks Function()
        > {
  $$DevicesTableTableManager(_$AppDatabase db, $DevicesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DevicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DevicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DevicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> platform = const Value.absent(),
            Value<String> appVersion = const Value.absent(),
            Value<int> lastSeenAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => DevicesCompanion(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, platform: platform, appVersion: appVersion, lastSeenAt: lastSeenAt, rowid: rowid),
          createCompanionCallback: ({
            Value<String> hlc = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String> updatedBy = const Value.absent(),
            required String id,
            required String name,
            required String platform,
            required String appVersion,
            required int lastSeenAt,
            Value<int> rowid = const Value.absent(),
          }) => DevicesCompanion.insert(hlc: hlc, deleted: deleted, updatedBy: updatedBy, id: id, name: name, platform: platform, appVersion: appVersion, lastSeenAt: lastSeenAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$DevicesTable, DeviceRow>(table), BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DevicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DevicesTable,
      DeviceRow,
      $$DevicesTableFilterComposer,
      $$DevicesTableOrderingComposer,
      $$DevicesTableAnnotationComposer,
      $$DevicesTableCreateCompanionBuilder,
      $$DevicesTableUpdateCompanionBuilder,
      (DeviceRow, BaseReferences<_$AppDatabase, $DevicesTable, DeviceRow>),
      DeviceRow,
      PrefetchHooks Function()
    >;
typedef $$PlaybackSnapshotsTableCreateCompanionBuilder = PlaybackSnapshotsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  required String deviceId,
  Value<String?> trackId,
  Value<int> positionMs,
  Value<String> queueJson,
  Value<bool> shuffle,
  Value<String> repeat,
  required int at,
  Value<int> rowid,
});
typedef $$PlaybackSnapshotsTableUpdateCompanionBuilder = PlaybackSnapshotsCompanion Function({
  Value<String> hlc,
  Value<bool> deleted,
  Value<String> updatedBy,
  Value<String> deviceId,
  Value<String?> trackId,
  Value<int> positionMs,
  Value<String> queueJson,
  Value<bool> shuffle,
  Value<String> repeat,
  Value<int> at,
  Value<int> rowid,
});

class $$PlaybackSnapshotsTableFilterComposer extends Composer<_$AppDatabase, $PlaybackSnapshotsTable> {
  $$PlaybackSnapshotsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get queueJson => $composableBuilder(column: $table.queueJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get shuffle => $composableBuilder(column: $table.shuffle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get repeat => $composableBuilder(column: $table.repeat, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));
}

class $$PlaybackSnapshotsTableOrderingComposer extends Composer<_$AppDatabase, $PlaybackSnapshotsTable> {
  $$PlaybackSnapshotsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get queueJson => $composableBuilder(column: $table.queueJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get shuffle => $composableBuilder(column: $table.shuffle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get repeat => $composableBuilder(column: $table.repeat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));
}

class $$PlaybackSnapshotsTableAnnotationComposer extends Composer<_$AppDatabase, $PlaybackSnapshotsTable> {
  $$PlaybackSnapshotsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<bool> get deleted => $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get updatedBy => $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<String> get deviceId => $composableBuilder(column: $table.deviceId, builder: (column) => column);

  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<String> get queueJson => $composableBuilder(column: $table.queueJson, builder: (column) => column);

  GeneratedColumn<bool> get shuffle => $composableBuilder(column: $table.shuffle, builder: (column) => column);

  GeneratedColumn<String> get repeat => $composableBuilder(column: $table.repeat, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$PlaybackSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlaybackSnapshotsTable,
          PlaybackSnapshotRow,
          $$PlaybackSnapshotsTableFilterComposer,
          $$PlaybackSnapshotsTableOrderingComposer,
          $$PlaybackSnapshotsTableAnnotationComposer,
          $$PlaybackSnapshotsTableCreateCompanionBuilder,
          $$PlaybackSnapshotsTableUpdateCompanionBuilder,
          (PlaybackSnapshotRow, BaseReferences<_$AppDatabase, $PlaybackSnapshotsTable, PlaybackSnapshotRow>),
          PlaybackSnapshotRow,
          PrefetchHooks Function()
        > {
  $$PlaybackSnapshotsTableTableManager(_$AppDatabase db, $PlaybackSnapshotsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$PlaybackSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$PlaybackSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$PlaybackSnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<String> deviceId = const Value.absent(),
                Value<String?> trackId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<String> queueJson = const Value.absent(),
                Value<bool> shuffle = const Value.absent(),
                Value<String> repeat = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackSnapshotsCompanion(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                deviceId: deviceId,
                trackId: trackId,
                positionMs: positionMs,
                queueJson: queueJson,
                shuffle: shuffle,
                repeat: repeat,
                at: at,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> hlc = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                required String deviceId,
                Value<String?> trackId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<String> queueJson = const Value.absent(),
                Value<bool> shuffle = const Value.absent(),
                Value<String> repeat = const Value.absent(),
                required int at,
                Value<int> rowid = const Value.absent(),
              }) => PlaybackSnapshotsCompanion.insert(
                hlc: hlc,
                deleted: deleted,
                updatedBy: updatedBy,
                deviceId: deviceId,
                trackId: trackId,
                positionMs: positionMs,
                queueJson: queueJson,
                shuffle: shuffle,
                repeat: repeat,
                at: at,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$PlaybackSnapshotsTable, PlaybackSnapshotRow>(table), BaseReferences<_$AppDatabase, $PlaybackSnapshotsTable, PlaybackSnapshotRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaybackSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlaybackSnapshotsTable,
      PlaybackSnapshotRow,
      $$PlaybackSnapshotsTableFilterComposer,
      $$PlaybackSnapshotsTableOrderingComposer,
      $$PlaybackSnapshotsTableAnnotationComposer,
      $$PlaybackSnapshotsTableCreateCompanionBuilder,
      $$PlaybackSnapshotsTableUpdateCompanionBuilder,
      (PlaybackSnapshotRow, BaseReferences<_$AppDatabase, $PlaybackSnapshotsTable, PlaybackSnapshotRow>),
      PlaybackSnapshotRow,
      PrefetchHooks Function()
    >;
typedef $$SettingsDeviceTableCreateCompanionBuilder = SettingsDeviceCompanion Function({required String key, required String valueJson, Value<int> rowid});
typedef $$SettingsDeviceTableUpdateCompanionBuilder = SettingsDeviceCompanion Function({Value<String> key, Value<String> valueJson, Value<int> rowid});

class $$SettingsDeviceTableFilterComposer extends Composer<_$AppDatabase, $SettingsDeviceTable> {
  $$SettingsDeviceTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => ColumnFilters(column));
}

class $$SettingsDeviceTableOrderingComposer extends Composer<_$AppDatabase, $SettingsDeviceTable> {
  $$SettingsDeviceTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => ColumnOrderings(column));
}

class $$SettingsDeviceTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsDeviceTable> {
  $$SettingsDeviceTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson => $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$SettingsDeviceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsDeviceTable,
          DeviceSettingRow,
          $$SettingsDeviceTableFilterComposer,
          $$SettingsDeviceTableOrderingComposer,
          $$SettingsDeviceTableAnnotationComposer,
          $$SettingsDeviceTableCreateCompanionBuilder,
          $$SettingsDeviceTableUpdateCompanionBuilder,
          (DeviceSettingRow, BaseReferences<_$AppDatabase, $SettingsDeviceTable, DeviceSettingRow>),
          DeviceSettingRow,
          PrefetchHooks Function()
        > {
  $$SettingsDeviceTableTableManager(_$AppDatabase db, $SettingsDeviceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsDeviceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsDeviceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsDeviceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<String> key = const Value.absent(), Value<String> valueJson = const Value.absent(), Value<int> rowid = const Value.absent()}) =>
              SettingsDeviceCompanion(key: key, valueJson: valueJson, rowid: rowid),
          createCompanionCallback: ({required String key, required String valueJson, Value<int> rowid = const Value.absent()}) =>
              SettingsDeviceCompanion.insert(key: key, valueJson: valueJson, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$SettingsDeviceTable, DeviceSettingRow>(table), BaseReferences<_$AppDatabase, $SettingsDeviceTable, DeviceSettingRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsDeviceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsDeviceTable,
      DeviceSettingRow,
      $$SettingsDeviceTableFilterComposer,
      $$SettingsDeviceTableOrderingComposer,
      $$SettingsDeviceTableAnnotationComposer,
      $$SettingsDeviceTableCreateCompanionBuilder,
      $$SettingsDeviceTableUpdateCompanionBuilder,
      (DeviceSettingRow, BaseReferences<_$AppDatabase, $SettingsDeviceTable, DeviceSettingRow>),
      DeviceSettingRow,
      PrefetchHooks Function()
    >;
typedef $$DownloadsTableCreateCompanionBuilder = DownloadsCompanion Function({
  required String trackId,
  required String state,
  Value<double> progress,
  Value<int?> bytesTotal,
  Value<int> bytesDone,
  Value<String?> filePath,
  Value<String?> format,
  Value<String> quality,
  Value<String?> errorCode,
  Value<int> retries,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DownloadsTableUpdateCompanionBuilder = DownloadsCompanion Function({
  Value<String> trackId,
  Value<String> state,
  Value<double> progress,
  Value<int?> bytesTotal,
  Value<int> bytesDone,
  Value<String?> filePath,
  Value<String?> format,
  Value<String> quality,
  Value<String?> errorCode,
  Value<int> retries,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

class $$DownloadsTableFilterComposer extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bytesTotal => $composableBuilder(column: $table.bytesTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bytesDone => $composableBuilder(column: $table.bytesDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get format => $composableBuilder(column: $table.format, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quality => $composableBuilder(column: $table.quality, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorCode => $composableBuilder(column: $table.errorCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retries => $composableBuilder(column: $table.retries, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$DownloadsTableOrderingComposer extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bytesTotal => $composableBuilder(column: $table.bytesTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bytesDone => $composableBuilder(column: $table.bytesDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get format => $composableBuilder(column: $table.format, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quality => $composableBuilder(column: $table.quality, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorCode => $composableBuilder(column: $table.errorCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retries => $composableBuilder(column: $table.retries, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$DownloadsTableAnnotationComposer extends Composer<_$AppDatabase, $DownloadsTable> {
  $$DownloadsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<double> get progress => $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<int> get bytesTotal => $composableBuilder(column: $table.bytesTotal, builder: (column) => column);

  GeneratedColumn<int> get bytesDone => $composableBuilder(column: $table.bytesDone, builder: (column) => column);

  GeneratedColumn<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get format => $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<String> get quality => $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<String> get errorCode => $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<int> get retries => $composableBuilder(column: $table.retries, builder: (column) => column);

  GeneratedColumn<int> get createdAt => $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DownloadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadsTable,
          DownloadRow,
          $$DownloadsTableFilterComposer,
          $$DownloadsTableOrderingComposer,
          $$DownloadsTableAnnotationComposer,
          $$DownloadsTableCreateCompanionBuilder,
          $$DownloadsTableUpdateCompanionBuilder,
          (DownloadRow, BaseReferences<_$AppDatabase, $DownloadsTable, DownloadRow>),
          DownloadRow,
          PrefetchHooks Function()
        > {
  $$DownloadsTableTableManager(_$AppDatabase db, $DownloadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$DownloadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$DownloadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$DownloadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> trackId = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<int?> bytesTotal = const Value.absent(),
                Value<int> bytesDone = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<int> retries = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadsCompanion(
                trackId: trackId,
                state: state,
                progress: progress,
                bytesTotal: bytesTotal,
                bytesDone: bytesDone,
                filePath: filePath,
                format: format,
                quality: quality,
                errorCode: errorCode,
                retries: retries,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String trackId,
                required String state,
                Value<double> progress = const Value.absent(),
                Value<int?> bytesTotal = const Value.absent(),
                Value<int> bytesDone = const Value.absent(),
                Value<String?> filePath = const Value.absent(),
                Value<String?> format = const Value.absent(),
                Value<String> quality = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<int> retries = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DownloadsCompanion.insert(
                trackId: trackId,
                state: state,
                progress: progress,
                bytesTotal: bytesTotal,
                bytesDone: bytesDone,
                filePath: filePath,
                format: format,
                quality: quality,
                errorCode: errorCode,
                retries: retries,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$DownloadsTable, DownloadRow>(table), BaseReferences<_$AppDatabase, $DownloadsTable, DownloadRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadsTable,
      DownloadRow,
      $$DownloadsTableFilterComposer,
      $$DownloadsTableOrderingComposer,
      $$DownloadsTableAnnotationComposer,
      $$DownloadsTableCreateCompanionBuilder,
      $$DownloadsTableUpdateCompanionBuilder,
      (DownloadRow, BaseReferences<_$AppDatabase, $DownloadsTable, DownloadRow>),
      DownloadRow,
      PrefetchHooks Function()
    >;
typedef $$StreamCacheTableCreateCompanionBuilder = StreamCacheCompanion Function({
  required String trackId,
  required String filePath,
  required int bytes,
  Value<bool> complete,
  required int lastAccessAt,
  Value<int> rowid,
});
typedef $$StreamCacheTableUpdateCompanionBuilder = StreamCacheCompanion Function({
  Value<String> trackId,
  Value<String> filePath,
  Value<int> bytes,
  Value<bool> complete,
  Value<int> lastAccessAt,
  Value<int> rowid,
});

class $$StreamCacheTableFilterComposer extends Composer<_$AppDatabase, $StreamCacheTable> {
  $$StreamCacheTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bytes => $composableBuilder(column: $table.bytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get complete => $composableBuilder(column: $table.complete, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastAccessAt => $composableBuilder(column: $table.lastAccessAt, builder: (column) => ColumnFilters(column));
}

class $$StreamCacheTableOrderingComposer extends Composer<_$AppDatabase, $StreamCacheTable> {
  $$StreamCacheTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bytes => $composableBuilder(column: $table.bytes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get complete => $composableBuilder(column: $table.complete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastAccessAt => $composableBuilder(column: $table.lastAccessAt, builder: (column) => ColumnOrderings(column));
}

class $$StreamCacheTableAnnotationComposer extends Composer<_$AppDatabase, $StreamCacheTable> {
  $$StreamCacheTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get filePath => $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<int> get bytes => $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<bool> get complete => $composableBuilder(column: $table.complete, builder: (column) => column);

  GeneratedColumn<int> get lastAccessAt => $composableBuilder(column: $table.lastAccessAt, builder: (column) => column);
}

class $$StreamCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StreamCacheTable,
          StreamCacheRow,
          $$StreamCacheTableFilterComposer,
          $$StreamCacheTableOrderingComposer,
          $$StreamCacheTableAnnotationComposer,
          $$StreamCacheTableCreateCompanionBuilder,
          $$StreamCacheTableUpdateCompanionBuilder,
          (StreamCacheRow, BaseReferences<_$AppDatabase, $StreamCacheTable, StreamCacheRow>),
          StreamCacheRow,
          PrefetchHooks Function()
        > {
  $$StreamCacheTableTableManager(_$AppDatabase db, $StreamCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StreamCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StreamCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StreamCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> filePath = const Value.absent(),
            Value<int> bytes = const Value.absent(),
            Value<bool> complete = const Value.absent(),
            Value<int> lastAccessAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StreamCacheCompanion(trackId: trackId, filePath: filePath, bytes: bytes, complete: complete, lastAccessAt: lastAccessAt, rowid: rowid),
          createCompanionCallback: ({
            required String trackId,
            required String filePath,
            required int bytes,
            Value<bool> complete = const Value.absent(),
            required int lastAccessAt,
            Value<int> rowid = const Value.absent(),
          }) => StreamCacheCompanion.insert(trackId: trackId, filePath: filePath, bytes: bytes, complete: complete, lastAccessAt: lastAccessAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$StreamCacheTable, StreamCacheRow>(table), BaseReferences<_$AppDatabase, $StreamCacheTable, StreamCacheRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StreamCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StreamCacheTable,
      StreamCacheRow,
      $$StreamCacheTableFilterComposer,
      $$StreamCacheTableOrderingComposer,
      $$StreamCacheTableAnnotationComposer,
      $$StreamCacheTableCreateCompanionBuilder,
      $$StreamCacheTableUpdateCompanionBuilder,
      (StreamCacheRow, BaseReferences<_$AppDatabase, $StreamCacheTable, StreamCacheRow>),
      StreamCacheRow,
      PrefetchHooks Function()
    >;
typedef $$LyricsCacheTableCreateCompanionBuilder = LyricsCacheCompanion Function({
  required String trackId,
  required String kind,
  Value<String?> body,
  required String provider,
  required int fetchedAt,
  Value<bool> notFound,
  Value<int> rowid,
});
typedef $$LyricsCacheTableUpdateCompanionBuilder = LyricsCacheCompanion Function({
  Value<String> trackId,
  Value<String> kind,
  Value<String?> body,
  Value<String> provider,
  Value<int> fetchedAt,
  Value<bool> notFound,
  Value<int> rowid,
});

class $$LyricsCacheTableFilterComposer extends Composer<_$AppDatabase, $LyricsCacheTable> {
  $$LyricsCacheTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get provider => $composableBuilder(column: $table.provider, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get notFound => $composableBuilder(column: $table.notFound, builder: (column) => ColumnFilters(column));
}

class $$LyricsCacheTableOrderingComposer extends Composer<_$AppDatabase, $LyricsCacheTable> {
  $$LyricsCacheTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get provider => $composableBuilder(column: $table.provider, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get notFound => $composableBuilder(column: $table.notFound, builder: (column) => ColumnOrderings(column));
}

class $$LyricsCacheTableAnnotationComposer extends Composer<_$AppDatabase, $LyricsCacheTable> {
  $$LyricsCacheTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get kind => $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<String> get provider => $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<bool> get notFound => $composableBuilder(column: $table.notFound, builder: (column) => column);
}

class $$LyricsCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LyricsCacheTable,
          LyricsCacheRow,
          $$LyricsCacheTableFilterComposer,
          $$LyricsCacheTableOrderingComposer,
          $$LyricsCacheTableAnnotationComposer,
          $$LyricsCacheTableCreateCompanionBuilder,
          $$LyricsCacheTableUpdateCompanionBuilder,
          (LyricsCacheRow, BaseReferences<_$AppDatabase, $LyricsCacheTable, LyricsCacheRow>),
          LyricsCacheRow,
          PrefetchHooks Function()
        > {
  $$LyricsCacheTableTableManager(_$AppDatabase db, $LyricsCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LyricsCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LyricsCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LyricsCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<String?> body = const Value.absent(),
            Value<String> provider = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<bool> notFound = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LyricsCacheCompanion(trackId: trackId, kind: kind, body: body, provider: provider, fetchedAt: fetchedAt, notFound: notFound, rowid: rowid),
          createCompanionCallback: ({
            required String trackId,
            required String kind,
            Value<String?> body = const Value.absent(),
            required String provider,
            required int fetchedAt,
            Value<bool> notFound = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LyricsCacheCompanion.insert(trackId: trackId, kind: kind, body: body, provider: provider, fetchedAt: fetchedAt, notFound: notFound, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$LyricsCacheTable, LyricsCacheRow>(table), BaseReferences<_$AppDatabase, $LyricsCacheTable, LyricsCacheRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LyricsCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LyricsCacheTable,
      LyricsCacheRow,
      $$LyricsCacheTableFilterComposer,
      $$LyricsCacheTableOrderingComposer,
      $$LyricsCacheTableAnnotationComposer,
      $$LyricsCacheTableCreateCompanionBuilder,
      $$LyricsCacheTableUpdateCompanionBuilder,
      (LyricsCacheRow, BaseReferences<_$AppDatabase, $LyricsCacheTable, LyricsCacheRow>),
      LyricsCacheRow,
      PrefetchHooks Function()
    >;
typedef $$ArtworkPalettesTableCreateCompanionBuilder = ArtworkPalettesCompanion Function({
  required String url,
  required int seedArgb,
  required double chroma,
  required int computedAt,
  Value<int> rowid,
});
typedef $$ArtworkPalettesTableUpdateCompanionBuilder = ArtworkPalettesCompanion Function({Value<String> url, Value<int> seedArgb, Value<double> chroma, Value<int> computedAt, Value<int> rowid});

class $$ArtworkPalettesTableFilterComposer extends Composer<_$AppDatabase, $ArtworkPalettesTable> {
  $$ArtworkPalettesTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seedArgb => $composableBuilder(column: $table.seedArgb, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get chroma => $composableBuilder(column: $table.chroma, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => ColumnFilters(column));
}

class $$ArtworkPalettesTableOrderingComposer extends Composer<_$AppDatabase, $ArtworkPalettesTable> {
  $$ArtworkPalettesTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get url => $composableBuilder(column: $table.url, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seedArgb => $composableBuilder(column: $table.seedArgb, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get chroma => $composableBuilder(column: $table.chroma, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => ColumnOrderings(column));
}

class $$ArtworkPalettesTableAnnotationComposer extends Composer<_$AppDatabase, $ArtworkPalettesTable> {
  $$ArtworkPalettesTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get url => $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get seedArgb => $composableBuilder(column: $table.seedArgb, builder: (column) => column);

  GeneratedColumn<double> get chroma => $composableBuilder(column: $table.chroma, builder: (column) => column);

  GeneratedColumn<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => column);
}

class $$ArtworkPalettesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtworkPalettesTable,
          ArtworkPaletteRow,
          $$ArtworkPalettesTableFilterComposer,
          $$ArtworkPalettesTableOrderingComposer,
          $$ArtworkPalettesTableAnnotationComposer,
          $$ArtworkPalettesTableCreateCompanionBuilder,
          $$ArtworkPalettesTableUpdateCompanionBuilder,
          (ArtworkPaletteRow, BaseReferences<_$AppDatabase, $ArtworkPalettesTable, ArtworkPaletteRow>),
          ArtworkPaletteRow,
          PrefetchHooks Function()
        > {
  $$ArtworkPalettesTableTableManager(_$AppDatabase db, $ArtworkPalettesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ArtworkPalettesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ArtworkPalettesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ArtworkPalettesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> url = const Value.absent(),
            Value<int> seedArgb = const Value.absent(),
            Value<double> chroma = const Value.absent(),
            Value<int> computedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ArtworkPalettesCompanion(url: url, seedArgb: seedArgb, chroma: chroma, computedAt: computedAt, rowid: rowid),
          createCompanionCallback: ({required String url, required int seedArgb, required double chroma, required int computedAt, Value<int> rowid = const Value.absent()}) =>
              ArtworkPalettesCompanion.insert(url: url, seedArgb: seedArgb, chroma: chroma, computedAt: computedAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$ArtworkPalettesTable, ArtworkPaletteRow>(table), BaseReferences<_$AppDatabase, $ArtworkPalettesTable, ArtworkPaletteRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtworkPalettesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtworkPalettesTable,
      ArtworkPaletteRow,
      $$ArtworkPalettesTableFilterComposer,
      $$ArtworkPalettesTableOrderingComposer,
      $$ArtworkPalettesTableAnnotationComposer,
      $$ArtworkPalettesTableCreateCompanionBuilder,
      $$ArtworkPalettesTableUpdateCompanionBuilder,
      (ArtworkPaletteRow, BaseReferences<_$AppDatabase, $ArtworkPalettesTable, ArtworkPaletteRow>),
      ArtworkPaletteRow,
      PrefetchHooks Function()
    >;
typedef $$YtCacheTableCreateCompanionBuilder = YtCacheCompanion Function({required String key, required String json, required int fetchedAt, required int ttlMs, Value<int> rowid});
typedef $$YtCacheTableUpdateCompanionBuilder = YtCacheCompanion Function({Value<String> key, Value<String> json, Value<int> fetchedAt, Value<int> ttlMs, Value<int> rowid});

class $$YtCacheTableFilterComposer extends Composer<_$AppDatabase, $YtCacheTable> {
  $$YtCacheTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ttlMs => $composableBuilder(column: $table.ttlMs, builder: (column) => ColumnFilters(column));
}

class $$YtCacheTableOrderingComposer extends Composer<_$AppDatabase, $YtCacheTable> {
  $$YtCacheTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ttlMs => $composableBuilder(column: $table.ttlMs, builder: (column) => ColumnOrderings(column));
}

class $$YtCacheTableAnnotationComposer extends Composer<_$AppDatabase, $YtCacheTable> {
  $$YtCacheTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get json => $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<int> get ttlMs => $composableBuilder(column: $table.ttlMs, builder: (column) => column);
}

class $$YtCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $YtCacheTable,
          YtCacheRow,
          $$YtCacheTableFilterComposer,
          $$YtCacheTableOrderingComposer,
          $$YtCacheTableAnnotationComposer,
          $$YtCacheTableCreateCompanionBuilder,
          $$YtCacheTableUpdateCompanionBuilder,
          (YtCacheRow, BaseReferences<_$AppDatabase, $YtCacheTable, YtCacheRow>),
          YtCacheRow,
          PrefetchHooks Function()
        > {
  $$YtCacheTableTableManager(_$AppDatabase db, $YtCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$YtCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$YtCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$YtCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<int> ttlMs = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => YtCacheCompanion(key: key, json: json, fetchedAt: fetchedAt, ttlMs: ttlMs, rowid: rowid),
          createCompanionCallback: ({required String key, required String json, required int fetchedAt, required int ttlMs, Value<int> rowid = const Value.absent()}) =>
              YtCacheCompanion.insert(key: key, json: json, fetchedAt: fetchedAt, ttlMs: ttlMs, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$YtCacheTable, YtCacheRow>(table), BaseReferences<_$AppDatabase, $YtCacheTable, YtCacheRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YtCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $YtCacheTable,
      YtCacheRow,
      $$YtCacheTableFilterComposer,
      $$YtCacheTableOrderingComposer,
      $$YtCacheTableAnnotationComposer,
      $$YtCacheTableCreateCompanionBuilder,
      $$YtCacheTableUpdateCompanionBuilder,
      (YtCacheRow, BaseReferences<_$AppDatabase, $YtCacheTable, YtCacheRow>),
      YtCacheRow,
      PrefetchHooks Function()
    >;
typedef $$ResolvedStreamsTableCreateCompanionBuilder = ResolvedStreamsCompanion Function({required String trackId, required String json, required int expiresAt, Value<int> rowid});
typedef $$ResolvedStreamsTableUpdateCompanionBuilder = ResolvedStreamsCompanion Function({Value<String> trackId, Value<String> json, Value<int> expiresAt, Value<int> rowid});

class $$ResolvedStreamsTableFilterComposer extends Composer<_$AppDatabase, $ResolvedStreamsTable> {
  $$ResolvedStreamsTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnFilters(column));
}

class $$ResolvedStreamsTableOrderingComposer extends Composer<_$AppDatabase, $ResolvedStreamsTable> {
  $$ResolvedStreamsTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => ColumnOrderings(column));
}

class $$ResolvedStreamsTableAnnotationComposer extends Composer<_$AppDatabase, $ResolvedStreamsTable> {
  $$ResolvedStreamsTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get json => $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get expiresAt => $composableBuilder(column: $table.expiresAt, builder: (column) => column);
}

class $$ResolvedStreamsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResolvedStreamsTable,
          ResolvedStreamRow,
          $$ResolvedStreamsTableFilterComposer,
          $$ResolvedStreamsTableOrderingComposer,
          $$ResolvedStreamsTableAnnotationComposer,
          $$ResolvedStreamsTableCreateCompanionBuilder,
          $$ResolvedStreamsTableUpdateCompanionBuilder,
          (ResolvedStreamRow, BaseReferences<_$AppDatabase, $ResolvedStreamsTable, ResolvedStreamRow>),
          ResolvedStreamRow,
          PrefetchHooks Function()
        > {
  $$ResolvedStreamsTableTableManager(_$AppDatabase db, $ResolvedStreamsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$ResolvedStreamsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$ResolvedStreamsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$ResolvedStreamsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> expiresAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => ResolvedStreamsCompanion(trackId: trackId, json: json, expiresAt: expiresAt, rowid: rowid),
          createCompanionCallback: ({required String trackId, required String json, required int expiresAt, Value<int> rowid = const Value.absent()}) =>
              ResolvedStreamsCompanion.insert(trackId: trackId, json: json, expiresAt: expiresAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$ResolvedStreamsTable, ResolvedStreamRow>(table), BaseReferences<_$AppDatabase, $ResolvedStreamsTable, ResolvedStreamRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ResolvedStreamsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResolvedStreamsTable,
      ResolvedStreamRow,
      $$ResolvedStreamsTableFilterComposer,
      $$ResolvedStreamsTableOrderingComposer,
      $$ResolvedStreamsTableAnnotationComposer,
      $$ResolvedStreamsTableCreateCompanionBuilder,
      $$ResolvedStreamsTableUpdateCompanionBuilder,
      (ResolvedStreamRow, BaseReferences<_$AppDatabase, $ResolvedStreamsTable, ResolvedStreamRow>),
      ResolvedStreamRow,
      PrefetchHooks Function()
    >;
typedef $$LocalFoldersTableCreateCompanionBuilder = LocalFoldersCompanion Function({required String path, required int addedAt, Value<int?> lastScanAt, Value<int> rowid});
typedef $$LocalFoldersTableUpdateCompanionBuilder = LocalFoldersCompanion Function({Value<String> path, Value<int> addedAt, Value<int?> lastScanAt, Value<int> rowid});

class $$LocalFoldersTableFilterComposer extends Composer<_$AppDatabase, $LocalFoldersTable> {
  $$LocalFoldersTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastScanAt => $composableBuilder(column: $table.lastScanAt, builder: (column) => ColumnFilters(column));
}

class $$LocalFoldersTableOrderingComposer extends Composer<_$AppDatabase, $LocalFoldersTable> {
  $$LocalFoldersTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastScanAt => $composableBuilder(column: $table.lastScanAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalFoldersTableAnnotationComposer extends Composer<_$AppDatabase, $LocalFoldersTable> {
  $$LocalFoldersTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get path => $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get addedAt => $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get lastScanAt => $composableBuilder(column: $table.lastScanAt, builder: (column) => column);
}

class $$LocalFoldersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalFoldersTable,
          LocalFolderRow,
          $$LocalFoldersTableFilterComposer,
          $$LocalFoldersTableOrderingComposer,
          $$LocalFoldersTableAnnotationComposer,
          $$LocalFoldersTableCreateCompanionBuilder,
          $$LocalFoldersTableUpdateCompanionBuilder,
          (LocalFolderRow, BaseReferences<_$AppDatabase, $LocalFoldersTable, LocalFolderRow>),
          LocalFolderRow,
          PrefetchHooks Function()
        > {
  $$LocalFoldersTableTableManager(_$AppDatabase db, $LocalFoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LocalFoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LocalFoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LocalFoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> path = const Value.absent(),
            Value<int> addedAt = const Value.absent(),
            Value<int?> lastScanAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalFoldersCompanion(path: path, addedAt: addedAt, lastScanAt: lastScanAt, rowid: rowid),
          createCompanionCallback: ({required String path, required int addedAt, Value<int?> lastScanAt = const Value.absent(), Value<int> rowid = const Value.absent()}) =>
              LocalFoldersCompanion.insert(path: path, addedAt: addedAt, lastScanAt: lastScanAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$LocalFoldersTable, LocalFolderRow>(table), BaseReferences<_$AppDatabase, $LocalFoldersTable, LocalFolderRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalFoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalFoldersTable,
      LocalFolderRow,
      $$LocalFoldersTableFilterComposer,
      $$LocalFoldersTableOrderingComposer,
      $$LocalFoldersTableAnnotationComposer,
      $$LocalFoldersTableCreateCompanionBuilder,
      $$LocalFoldersTableUpdateCompanionBuilder,
      (LocalFolderRow, BaseReferences<_$AppDatabase, $LocalFoldersTable, LocalFolderRow>),
      LocalFolderRow,
      PrefetchHooks Function()
    >;
typedef $$LocalFilesIndexTableCreateCompanionBuilder = LocalFilesIndexCompanion Function({required String trackId, required String path, required int size, required int mtime, Value<int> rowid});
typedef $$LocalFilesIndexTableUpdateCompanionBuilder = LocalFilesIndexCompanion Function({Value<String> trackId, Value<String> path, Value<int> size, Value<int> mtime, Value<int> rowid});

class $$LocalFilesIndexTableFilterComposer extends Composer<_$AppDatabase, $LocalFilesIndexTable> {
  $$LocalFilesIndexTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get size => $composableBuilder(column: $table.size, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get mtime => $composableBuilder(column: $table.mtime, builder: (column) => ColumnFilters(column));
}

class $$LocalFilesIndexTableOrderingComposer extends Composer<_$AppDatabase, $LocalFilesIndexTable> {
  $$LocalFilesIndexTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get path => $composableBuilder(column: $table.path, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get size => $composableBuilder(column: $table.size, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mtime => $composableBuilder(column: $table.mtime, builder: (column) => ColumnOrderings(column));
}

class $$LocalFilesIndexTableAnnotationComposer extends Composer<_$AppDatabase, $LocalFilesIndexTable> {
  $$LocalFilesIndexTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get trackId => $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get path => $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get size => $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get mtime => $composableBuilder(column: $table.mtime, builder: (column) => column);
}

class $$LocalFilesIndexTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalFilesIndexTable,
          LocalFileRow,
          $$LocalFilesIndexTableFilterComposer,
          $$LocalFilesIndexTableOrderingComposer,
          $$LocalFilesIndexTableAnnotationComposer,
          $$LocalFilesIndexTableCreateCompanionBuilder,
          $$LocalFilesIndexTableUpdateCompanionBuilder,
          (LocalFileRow, BaseReferences<_$AppDatabase, $LocalFilesIndexTable, LocalFileRow>),
          LocalFileRow,
          PrefetchHooks Function()
        > {
  $$LocalFilesIndexTableTableManager(_$AppDatabase db, $LocalFilesIndexTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$LocalFilesIndexTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$LocalFilesIndexTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$LocalFilesIndexTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> path = const Value.absent(),
            Value<int> size = const Value.absent(),
            Value<int> mtime = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalFilesIndexCompanion(trackId: trackId, path: path, size: size, mtime: mtime, rowid: rowid),
          createCompanionCallback: ({required String trackId, required String path, required int size, required int mtime, Value<int> rowid = const Value.absent()}) =>
              LocalFilesIndexCompanion.insert(trackId: trackId, path: path, size: size, mtime: mtime, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$LocalFilesIndexTable, LocalFileRow>(table), BaseReferences<_$AppDatabase, $LocalFilesIndexTable, LocalFileRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalFilesIndexTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalFilesIndexTable,
      LocalFileRow,
      $$LocalFilesIndexTableFilterComposer,
      $$LocalFilesIndexTableOrderingComposer,
      $$LocalFilesIndexTableAnnotationComposer,
      $$LocalFilesIndexTableCreateCompanionBuilder,
      $$LocalFilesIndexTableUpdateCompanionBuilder,
      (LocalFileRow, BaseReferences<_$AppDatabase, $LocalFilesIndexTable, LocalFileRow>),
      LocalFileRow,
      PrefetchHooks Function()
    >;
typedef $$MixesTableCreateCompanionBuilder = MixesCompanion Function({
  required String id,
  required String title,
  Value<String> subtitle,
  required String trackIdsJson,
  required String builtForDate,
  Value<int> rowid,
});
typedef $$MixesTableUpdateCompanionBuilder = MixesCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> subtitle,
  Value<String> trackIdsJson,
  Value<String> builtForDate,
  Value<int> rowid,
});

class $$MixesTableFilterComposer extends Composer<_$AppDatabase, $MixesTable> {
  $$MixesTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subtitle => $composableBuilder(column: $table.subtitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get builtForDate => $composableBuilder(column: $table.builtForDate, builder: (column) => ColumnFilters(column));
}

class $$MixesTableOrderingComposer extends Composer<_$AppDatabase, $MixesTable> {
  $$MixesTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subtitle => $composableBuilder(column: $table.subtitle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get builtForDate => $composableBuilder(column: $table.builtForDate, builder: (column) => ColumnOrderings(column));
}

class $$MixesTableAnnotationComposer extends Composer<_$AppDatabase, $MixesTable> {
  $$MixesTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title => $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get subtitle => $composableBuilder(column: $table.subtitle, builder: (column) => column);

  GeneratedColumn<String> get trackIdsJson => $composableBuilder(column: $table.trackIdsJson, builder: (column) => column);

  GeneratedColumn<String> get builtForDate => $composableBuilder(column: $table.builtForDate, builder: (column) => column);
}

class $$MixesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MixesTable,
          MixRow,
          $$MixesTableFilterComposer,
          $$MixesTableOrderingComposer,
          $$MixesTableAnnotationComposer,
          $$MixesTableCreateCompanionBuilder,
          $$MixesTableUpdateCompanionBuilder,
          (MixRow, BaseReferences<_$AppDatabase, $MixesTable, MixRow>),
          MixRow,
          PrefetchHooks Function()
        > {
  $$MixesTableTableManager(_$AppDatabase db, $MixesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$MixesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$MixesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$MixesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> subtitle = const Value.absent(),
            Value<String> trackIdsJson = const Value.absent(),
            Value<String> builtForDate = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => MixesCompanion(id: id, title: title, subtitle: subtitle, trackIdsJson: trackIdsJson, builtForDate: builtForDate, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String title,
            Value<String> subtitle = const Value.absent(),
            required String trackIdsJson,
            required String builtForDate,
            Value<int> rowid = const Value.absent(),
          }) => MixesCompanion.insert(id: id, title: title, subtitle: subtitle, trackIdsJson: trackIdsJson, builtForDate: builtForDate, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$MixesTable, MixRow>(table), BaseReferences<_$AppDatabase, $MixesTable, MixRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MixesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MixesTable,
      MixRow,
      $$MixesTableFilterComposer,
      $$MixesTableOrderingComposer,
      $$MixesTableAnnotationComposer,
      $$MixesTableCreateCompanionBuilder,
      $$MixesTableUpdateCompanionBuilder,
      (MixRow, BaseReferences<_$AppDatabase, $MixesTable, MixRow>),
      MixRow,
      PrefetchHooks Function()
    >;
typedef $$InsightsCacheTableCreateCompanionBuilder = InsightsCacheCompanion Function({required String period, required String json, required int computedAt, Value<int> rowid});
typedef $$InsightsCacheTableUpdateCompanionBuilder = InsightsCacheCompanion Function({Value<String> period, Value<String> json, Value<int> computedAt, Value<int> rowid});

class $$InsightsCacheTableFilterComposer extends Composer<_$AppDatabase, $InsightsCacheTable> {
  $$InsightsCacheTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get period => $composableBuilder(column: $table.period, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => ColumnFilters(column));
}

class $$InsightsCacheTableOrderingComposer extends Composer<_$AppDatabase, $InsightsCacheTable> {
  $$InsightsCacheTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get period => $composableBuilder(column: $table.period, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => ColumnOrderings(column));
}

class $$InsightsCacheTableAnnotationComposer extends Composer<_$AppDatabase, $InsightsCacheTable> {
  $$InsightsCacheTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get period => $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<String> get json => $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get computedAt => $composableBuilder(column: $table.computedAt, builder: (column) => column);
}

class $$InsightsCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsightsCacheTable,
          InsightsCacheRow,
          $$InsightsCacheTableFilterComposer,
          $$InsightsCacheTableOrderingComposer,
          $$InsightsCacheTableAnnotationComposer,
          $$InsightsCacheTableCreateCompanionBuilder,
          $$InsightsCacheTableUpdateCompanionBuilder,
          (InsightsCacheRow, BaseReferences<_$AppDatabase, $InsightsCacheTable, InsightsCacheRow>),
          InsightsCacheRow,
          PrefetchHooks Function()
        > {
  $$InsightsCacheTableTableManager(_$AppDatabase db, $InsightsCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$InsightsCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$InsightsCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$InsightsCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> period = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> computedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => InsightsCacheCompanion(period: period, json: json, computedAt: computedAt, rowid: rowid),
          createCompanionCallback: ({required String period, required String json, required int computedAt, Value<int> rowid = const Value.absent()}) =>
              InsightsCacheCompanion.insert(period: period, json: json, computedAt: computedAt, rowid: rowid),
          withReferenceMapper: (p0) =>
              p0.map((e) => (e.readTable<$InsightsCacheTable, InsightsCacheRow>(table), BaseReferences<_$AppDatabase, $InsightsCacheTable, InsightsCacheRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InsightsCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsightsCacheTable,
      InsightsCacheRow,
      $$InsightsCacheTableFilterComposer,
      $$InsightsCacheTableOrderingComposer,
      $$InsightsCacheTableAnnotationComposer,
      $$InsightsCacheTableCreateCompanionBuilder,
      $$InsightsCacheTableUpdateCompanionBuilder,
      (InsightsCacheRow, BaseReferences<_$AppDatabase, $InsightsCacheTable, InsightsCacheRow>),
      InsightsCacheRow,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String tableName_,
  required String rowId,
  required String payloadJson,
  required String hlc,
  Value<int> attempts,
  required int enqueuedAt,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> tableName_,
  Value<String> rowId,
  Value<String> payloadJson,
  Value<String> hlc,
  Value<int> attempts,
  Value<int> enqueuedAt,
});

class $$OutboxTableFilterComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rowId => $composableBuilder(column: $table.rowId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get enqueuedAt => $composableBuilder(column: $table.enqueuedAt, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rowId => $composableBuilder(column: $table.rowId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get enqueuedAt => $composableBuilder(column: $table.enqueuedAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<int> get seq => $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => column);

  GeneratedColumn<String> get rowId => $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get hlc => $composableBuilder(column: $table.hlc, builder: (column) => column);

  GeneratedColumn<int> get attempts => $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get enqueuedAt => $composableBuilder(column: $table.enqueuedAt, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutboxTable,
          OutboxRow,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
          OutboxRow,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            Value<String> tableName_ = const Value.absent(),
            Value<String> rowId = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> hlc = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<int> enqueuedAt = const Value.absent(),
          }) => OutboxCompanion(seq: seq, tableName_: tableName_, rowId: rowId, payloadJson: payloadJson, hlc: hlc, attempts: attempts, enqueuedAt: enqueuedAt),
          createCompanionCallback: ({
            Value<int> seq = const Value.absent(),
            required String tableName_,
            required String rowId,
            required String payloadJson,
            required String hlc,
            Value<int> attempts = const Value.absent(),
            required int enqueuedAt,
          }) => OutboxCompanion.insert(seq: seq, tableName_: tableName_, rowId: rowId, payloadJson: payloadJson, hlc: hlc, attempts: attempts, enqueuedAt: enqueuedAt),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$OutboxTable, OutboxRow>(table), BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutboxTable,
      OutboxRow,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
      OutboxRow,
      PrefetchHooks Function()
    >;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({required String tableName_, Value<int> cursor, Value<int?> lastPullAt, Value<int> rowid});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({Value<String> tableName_, Value<int> cursor, Value<int?> lastPullAt, Value<int> rowid});

class $$SyncStateTableFilterComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cursor => $composableBuilder(column: $table.cursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastPullAt => $composableBuilder(column: $table.lastPullAt, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cursor => $composableBuilder(column: $table.cursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastPullAt => $composableBuilder(column: $table.lastPullAt, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get tableName_ => $composableBuilder(column: $table.tableName_, builder: (column) => column);

  GeneratedColumn<int> get cursor => $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<int> get lastPullAt => $composableBuilder(column: $table.lastPullAt, builder: (column) => column);
}

class $$SyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncStateTable,
          SyncStateRow,
          $$SyncStateTableFilterComposer,
          $$SyncStateTableOrderingComposer,
          $$SyncStateTableAnnotationComposer,
          $$SyncStateTableCreateCompanionBuilder,
          $$SyncStateTableUpdateCompanionBuilder,
          (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>),
          SyncStateRow,
          PrefetchHooks Function()
        > {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> tableName_ = const Value.absent(),
            Value<int> cursor = const Value.absent(),
            Value<int?> lastPullAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SyncStateCompanion(tableName_: tableName_, cursor: cursor, lastPullAt: lastPullAt, rowid: rowid),
          createCompanionCallback: ({required String tableName_, Value<int> cursor = const Value.absent(), Value<int?> lastPullAt = const Value.absent(), Value<int> rowid = const Value.absent()}) =>
              SyncStateCompanion.insert(tableName_: tableName_, cursor: cursor, lastPullAt: lastPullAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$SyncStateTable, SyncStateRow>(table), BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncStateTable,
      SyncStateRow,
      $$SyncStateTableFilterComposer,
      $$SyncStateTableOrderingComposer,
      $$SyncStateTableAnnotationComposer,
      $$SyncStateTableCreateCompanionBuilder,
      $$SyncStateTableUpdateCompanionBuilder,
      (SyncStateRow, BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>),
      SyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$KvTableCreateCompanionBuilder = KvCompanion Function({required String key, required String value, Value<int> rowid});
typedef $$KvTableUpdateCompanionBuilder = KvCompanion Function({Value<String> key, Value<String> value, Value<int> rowid});

class $$KvTableFilterComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableFilterComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$KvTableOrderingComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableOrderingComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  ColumnOrderings<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$KvTableAnnotationComposer extends Composer<_$AppDatabase, $KvTable> {
  $$KvTableAnnotationComposer({required super.$db, required super.$table, super.joinBuilder, super.$addJoinBuilderToRootComposer, super.$removeJoinBuilderFromRootComposer});
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$KvTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KvTable,
          KvRow,
          $$KvTableFilterComposer,
          $$KvTableOrderingComposer,
          $$KvTableAnnotationComposer,
          $$KvTableCreateCompanionBuilder,
          $$KvTableUpdateCompanionBuilder,
          (KvRow, BaseReferences<_$AppDatabase, $KvTable, KvRow>),
          KvRow,
          PrefetchHooks Function()
        > {
  $$KvTableTableManager(_$AppDatabase db, $KvTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$KvTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$KvTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$KvTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({Value<String> key = const Value.absent(), Value<String> value = const Value.absent(), Value<int> rowid = const Value.absent()}) =>
              KvCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({required String key, required String value, Value<int> rowid = const Value.absent()}) => KvCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable<$KvTable, KvRow>(table), BaseReferences<_$AppDatabase, $KvTable, KvRow>(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KvTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KvTable,
      KvRow,
      $$KvTableFilterComposer,
      $$KvTableOrderingComposer,
      $$KvTableAnnotationComposer,
      $$KvTableCreateCompanionBuilder,
      $$KvTableUpdateCompanionBuilder,
      (KvRow, BaseReferences<_$AppDatabase, $KvTable, KvRow>),
      KvRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TracksTableTableManager get tracks => $$TracksTableTableManager(_db, _db.tracks);
  $$AlbumsTableTableManager get albums => $$AlbumsTableTableManager(_db, _db.albums);
  $$ArtistsTableTableManager get artists => $$ArtistsTableTableManager(_db, _db.artists);
  $$LikesTableTableManager get likes => $$LikesTableTableManager(_db, _db.likes);
  $$SavedTracksTableTableManager get savedTracks => $$SavedTracksTableTableManager(_db, _db.savedTracks);
  $$SavedAlbumsTableTableManager get savedAlbums => $$SavedAlbumsTableTableManager(_db, _db.savedAlbums);
  $$FollowedArtistsTableTableManager get followedArtists => $$FollowedArtistsTableTableManager(_db, _db.followedArtists);
  $$PlaylistsTableTableManager get playlists => $$PlaylistsTableTableManager(_db, _db.playlists);
  $$PlaylistItemsTableTableManager get playlistItems => $$PlaylistItemsTableTableManager(_db, _db.playlistItems);
  $$HistoryTableTableManager get history => $$HistoryTableTableManager(_db, _db.history);
  $$LyricsEditsTableTableManager get lyricsEdits => $$LyricsEditsTableTableManager(_db, _db.lyricsEdits);
  $$BookmarksTableTableManager get bookmarks => $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$EqPresetsTableTableManager get eqPresets => $$EqPresetsTableTableManager(_db, _db.eqPresets);
  $$SavedQueuesTableTableManager get savedQueues => $$SavedQueuesTableTableManager(_db, _db.savedQueues);
  $$SearchHistoryTableTableManager get searchHistory => $$SearchHistoryTableTableManager(_db, _db.searchHistory);
  $$TasteSeedsTableTableManager get tasteSeeds => $$TasteSeedsTableTableManager(_db, _db.tasteSeeds);
  $$SettingsSyncedTableTableManager get settingsSynced => $$SettingsSyncedTableTableManager(_db, _db.settingsSynced);
  $$DevicesTableTableManager get devices => $$DevicesTableTableManager(_db, _db.devices);
  $$PlaybackSnapshotsTableTableManager get playbackSnapshots => $$PlaybackSnapshotsTableTableManager(_db, _db.playbackSnapshots);
  $$SettingsDeviceTableTableManager get settingsDevice => $$SettingsDeviceTableTableManager(_db, _db.settingsDevice);
  $$DownloadsTableTableManager get downloads => $$DownloadsTableTableManager(_db, _db.downloads);
  $$StreamCacheTableTableManager get streamCache => $$StreamCacheTableTableManager(_db, _db.streamCache);
  $$LyricsCacheTableTableManager get lyricsCache => $$LyricsCacheTableTableManager(_db, _db.lyricsCache);
  $$ArtworkPalettesTableTableManager get artworkPalettes => $$ArtworkPalettesTableTableManager(_db, _db.artworkPalettes);
  $$YtCacheTableTableManager get ytCache => $$YtCacheTableTableManager(_db, _db.ytCache);
  $$ResolvedStreamsTableTableManager get resolvedStreams => $$ResolvedStreamsTableTableManager(_db, _db.resolvedStreams);
  $$LocalFoldersTableTableManager get localFolders => $$LocalFoldersTableTableManager(_db, _db.localFolders);
  $$LocalFilesIndexTableTableManager get localFilesIndex => $$LocalFilesIndexTableTableManager(_db, _db.localFilesIndex);
  $$MixesTableTableManager get mixes => $$MixesTableTableManager(_db, _db.mixes);
  $$InsightsCacheTableTableManager get insightsCache => $$InsightsCacheTableTableManager(_db, _db.insightsCache);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStateTableTableManager get syncState => $$SyncStateTableTableManager(_db, _db.syncState);
  $$KvTableTableManager get kv => $$KvTableTableManager(_db, _db.kv);
}
