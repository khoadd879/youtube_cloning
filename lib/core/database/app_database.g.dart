// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedVideosTable extends CachedVideos
    with TableInfo<$CachedVideosTable, CachedVideo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedVideosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cacheKeyMeta = const VerificationMeta(
    'cacheKey',
  );
  @override
  late final GeneratedColumn<String> cacheKey = GeneratedColumn<String>(
    'cache_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _feedKindMeta = const VerificationMeta(
    'feedKind',
  );
  @override
  late final GeneratedColumn<String> feedKind = GeneratedColumn<String>(
    'feed_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _channelNameMeta = const VerificationMeta(
    'channelName',
  );
  @override
  late final GeneratedColumn<String> channelName = GeneratedColumn<String>(
    'channel_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailUrlMeta = const VerificationMeta(
    'thumbnailUrl',
  );
  @override
  late final GeneratedColumn<String> thumbnailUrl = GeneratedColumn<String>(
    'thumbnail_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _channelAvatarUrlMeta = const VerificationMeta(
    'channelAvatarUrl',
  );
  @override
  late final GeneratedColumn<String> channelAvatarUrl = GeneratedColumn<String>(
    'channel_avatar_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _viewCountMeta = const VerificationMeta(
    'viewCount',
  );
  @override
  late final GeneratedColumn<int> viewCount = GeneratedColumn<int>(
    'view_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publishedAtMeta = const VerificationMeta(
    'publishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> publishedAt = GeneratedColumn<DateTime>(
    'published_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _videoKindMeta = const VerificationMeta(
    'videoKind',
  );
  @override
  late final GeneratedColumn<String> videoKind = GeneratedColumn<String>(
    'video_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _topicsJsonMeta = const VerificationMeta(
    'topicsJson',
  );
  @override
  late final GeneratedColumn<String> topicsJson = GeneratedColumn<String>(
    'topics_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLiveMeta = const VerificationMeta('isLive');
  @override
  late final GeneratedColumn<bool> isLive = GeneratedColumn<bool>(
    'is_live',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_live" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _videoUrlMeta = const VerificationMeta(
    'videoUrl',
  );
  @override
  late final GeneratedColumn<String> videoUrl = GeneratedColumn<String>(
    'video_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localVideoPathMeta = const VerificationMeta(
    'localVideoPath',
  );
  @override
  late final GeneratedColumn<String> localVideoPath = GeneratedColumn<String>(
    'local_video_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [
    cacheKey,
    id,
    feedKind,
    page,
    title,
    description,
    channelName,
    thumbnailUrl,
    channelAvatarUrl,
    viewCount,
    publishedAt,
    durationSeconds,
    videoKind,
    topicsJson,
    isLive,
    videoUrl,
    localVideoPath,
    cachedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedVideo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cache_key')) {
      context.handle(
        _cacheKeyMeta,
        cacheKey.isAcceptableOrUnknown(data['cache_key']!, _cacheKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_cacheKeyMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('feed_kind')) {
      context.handle(
        _feedKindMeta,
        feedKind.isAcceptableOrUnknown(data['feed_kind']!, _feedKindMeta),
      );
    } else if (isInserting) {
      context.missing(_feedKindMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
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
    if (data.containsKey('channel_name')) {
      context.handle(
        _channelNameMeta,
        channelName.isAcceptableOrUnknown(
          data['channel_name']!,
          _channelNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_channelNameMeta);
    }
    if (data.containsKey('thumbnail_url')) {
      context.handle(
        _thumbnailUrlMeta,
        thumbnailUrl.isAcceptableOrUnknown(
          data['thumbnail_url']!,
          _thumbnailUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_thumbnailUrlMeta);
    }
    if (data.containsKey('channel_avatar_url')) {
      context.handle(
        _channelAvatarUrlMeta,
        channelAvatarUrl.isAcceptableOrUnknown(
          data['channel_avatar_url']!,
          _channelAvatarUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_channelAvatarUrlMeta);
    }
    if (data.containsKey('view_count')) {
      context.handle(
        _viewCountMeta,
        viewCount.isAcceptableOrUnknown(data['view_count']!, _viewCountMeta),
      );
    } else if (isInserting) {
      context.missing(_viewCountMeta);
    }
    if (data.containsKey('published_at')) {
      context.handle(
        _publishedAtMeta,
        publishedAt.isAcceptableOrUnknown(
          data['published_at']!,
          _publishedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publishedAtMeta);
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationSecondsMeta);
    }
    if (data.containsKey('video_kind')) {
      context.handle(
        _videoKindMeta,
        videoKind.isAcceptableOrUnknown(data['video_kind']!, _videoKindMeta),
      );
    } else if (isInserting) {
      context.missing(_videoKindMeta);
    }
    if (data.containsKey('topics_json')) {
      context.handle(
        _topicsJsonMeta,
        topicsJson.isAcceptableOrUnknown(data['topics_json']!, _topicsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_topicsJsonMeta);
    }
    if (data.containsKey('is_live')) {
      context.handle(
        _isLiveMeta,
        isLive.isAcceptableOrUnknown(data['is_live']!, _isLiveMeta),
      );
    }
    if (data.containsKey('video_url')) {
      context.handle(
        _videoUrlMeta,
        videoUrl.isAcceptableOrUnknown(data['video_url']!, _videoUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_videoUrlMeta);
    }
    if (data.containsKey('local_video_path')) {
      context.handle(
        _localVideoPathMeta,
        localVideoPath.isAcceptableOrUnknown(
          data['local_video_path']!,
          _localVideoPathMeta,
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cacheKey};
  @override
  CachedVideo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedVideo(
      cacheKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cache_key'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      feedKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feed_kind'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      channelName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_name'],
      )!,
      thumbnailUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_url'],
      )!,
      channelAvatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}channel_avatar_url'],
      )!,
      viewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}view_count'],
      )!,
      publishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}published_at'],
      )!,
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      videoKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_kind'],
      )!,
      topicsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}topics_json'],
      )!,
      isLive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_live'],
      )!,
      videoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_url'],
      )!,
      localVideoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_video_path'],
      ),
      cachedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cached_at'],
      )!,
    );
  }

  @override
  $CachedVideosTable createAlias(String alias) {
    return $CachedVideosTable(attachedDatabase, alias);
  }
}

class CachedVideo extends DataClass implements Insertable<CachedVideo> {
  final String cacheKey;
  final String id;
  final String feedKind;
  final int page;
  final String title;
  final String description;
  final String channelName;
  final String thumbnailUrl;
  final String channelAvatarUrl;
  final int viewCount;
  final DateTime publishedAt;
  final int durationSeconds;
  final String videoKind;
  final String topicsJson;
  final bool isLive;
  final String videoUrl;
  final String? localVideoPath;
  final DateTime cachedAt;
  const CachedVideo({
    required this.cacheKey,
    required this.id,
    required this.feedKind,
    required this.page,
    required this.title,
    required this.description,
    required this.channelName,
    required this.thumbnailUrl,
    required this.channelAvatarUrl,
    required this.viewCount,
    required this.publishedAt,
    required this.durationSeconds,
    required this.videoKind,
    required this.topicsJson,
    required this.isLive,
    required this.videoUrl,
    this.localVideoPath,
    required this.cachedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cache_key'] = Variable<String>(cacheKey);
    map['id'] = Variable<String>(id);
    map['feed_kind'] = Variable<String>(feedKind);
    map['page'] = Variable<int>(page);
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['channel_name'] = Variable<String>(channelName);
    map['thumbnail_url'] = Variable<String>(thumbnailUrl);
    map['channel_avatar_url'] = Variable<String>(channelAvatarUrl);
    map['view_count'] = Variable<int>(viewCount);
    map['published_at'] = Variable<DateTime>(publishedAt);
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['video_kind'] = Variable<String>(videoKind);
    map['topics_json'] = Variable<String>(topicsJson);
    map['is_live'] = Variable<bool>(isLive);
    map['video_url'] = Variable<String>(videoUrl);
    if (!nullToAbsent || localVideoPath != null) {
      map['local_video_path'] = Variable<String>(localVideoPath);
    }
    map['cached_at'] = Variable<DateTime>(cachedAt);
    return map;
  }

  CachedVideosCompanion toCompanion(bool nullToAbsent) {
    return CachedVideosCompanion(
      cacheKey: Value(cacheKey),
      id: Value(id),
      feedKind: Value(feedKind),
      page: Value(page),
      title: Value(title),
      description: Value(description),
      channelName: Value(channelName),
      thumbnailUrl: Value(thumbnailUrl),
      channelAvatarUrl: Value(channelAvatarUrl),
      viewCount: Value(viewCount),
      publishedAt: Value(publishedAt),
      durationSeconds: Value(durationSeconds),
      videoKind: Value(videoKind),
      topicsJson: Value(topicsJson),
      isLive: Value(isLive),
      videoUrl: Value(videoUrl),
      localVideoPath: localVideoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(localVideoPath),
      cachedAt: Value(cachedAt),
    );
  }

  factory CachedVideo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedVideo(
      cacheKey: serializer.fromJson<String>(json['cacheKey']),
      id: serializer.fromJson<String>(json['id']),
      feedKind: serializer.fromJson<String>(json['feedKind']),
      page: serializer.fromJson<int>(json['page']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      channelName: serializer.fromJson<String>(json['channelName']),
      thumbnailUrl: serializer.fromJson<String>(json['thumbnailUrl']),
      channelAvatarUrl: serializer.fromJson<String>(json['channelAvatarUrl']),
      viewCount: serializer.fromJson<int>(json['viewCount']),
      publishedAt: serializer.fromJson<DateTime>(json['publishedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      videoKind: serializer.fromJson<String>(json['videoKind']),
      topicsJson: serializer.fromJson<String>(json['topicsJson']),
      isLive: serializer.fromJson<bool>(json['isLive']),
      videoUrl: serializer.fromJson<String>(json['videoUrl']),
      localVideoPath: serializer.fromJson<String?>(json['localVideoPath']),
      cachedAt: serializer.fromJson<DateTime>(json['cachedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cacheKey': serializer.toJson<String>(cacheKey),
      'id': serializer.toJson<String>(id),
      'feedKind': serializer.toJson<String>(feedKind),
      'page': serializer.toJson<int>(page),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'channelName': serializer.toJson<String>(channelName),
      'thumbnailUrl': serializer.toJson<String>(thumbnailUrl),
      'channelAvatarUrl': serializer.toJson<String>(channelAvatarUrl),
      'viewCount': serializer.toJson<int>(viewCount),
      'publishedAt': serializer.toJson<DateTime>(publishedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'videoKind': serializer.toJson<String>(videoKind),
      'topicsJson': serializer.toJson<String>(topicsJson),
      'isLive': serializer.toJson<bool>(isLive),
      'videoUrl': serializer.toJson<String>(videoUrl),
      'localVideoPath': serializer.toJson<String?>(localVideoPath),
      'cachedAt': serializer.toJson<DateTime>(cachedAt),
    };
  }

  CachedVideo copyWith({
    String? cacheKey,
    String? id,
    String? feedKind,
    int? page,
    String? title,
    String? description,
    String? channelName,
    String? thumbnailUrl,
    String? channelAvatarUrl,
    int? viewCount,
    DateTime? publishedAt,
    int? durationSeconds,
    String? videoKind,
    String? topicsJson,
    bool? isLive,
    String? videoUrl,
    Value<String?> localVideoPath = const Value.absent(),
    DateTime? cachedAt,
  }) => CachedVideo(
    cacheKey: cacheKey ?? this.cacheKey,
    id: id ?? this.id,
    feedKind: feedKind ?? this.feedKind,
    page: page ?? this.page,
    title: title ?? this.title,
    description: description ?? this.description,
    channelName: channelName ?? this.channelName,
    thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
    channelAvatarUrl: channelAvatarUrl ?? this.channelAvatarUrl,
    viewCount: viewCount ?? this.viewCount,
    publishedAt: publishedAt ?? this.publishedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    videoKind: videoKind ?? this.videoKind,
    topicsJson: topicsJson ?? this.topicsJson,
    isLive: isLive ?? this.isLive,
    videoUrl: videoUrl ?? this.videoUrl,
    localVideoPath: localVideoPath.present
        ? localVideoPath.value
        : this.localVideoPath,
    cachedAt: cachedAt ?? this.cachedAt,
  );
  CachedVideo copyWithCompanion(CachedVideosCompanion data) {
    return CachedVideo(
      cacheKey: data.cacheKey.present ? data.cacheKey.value : this.cacheKey,
      id: data.id.present ? data.id.value : this.id,
      feedKind: data.feedKind.present ? data.feedKind.value : this.feedKind,
      page: data.page.present ? data.page.value : this.page,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      channelName: data.channelName.present
          ? data.channelName.value
          : this.channelName,
      thumbnailUrl: data.thumbnailUrl.present
          ? data.thumbnailUrl.value
          : this.thumbnailUrl,
      channelAvatarUrl: data.channelAvatarUrl.present
          ? data.channelAvatarUrl.value
          : this.channelAvatarUrl,
      viewCount: data.viewCount.present ? data.viewCount.value : this.viewCount,
      publishedAt: data.publishedAt.present
          ? data.publishedAt.value
          : this.publishedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      videoKind: data.videoKind.present ? data.videoKind.value : this.videoKind,
      topicsJson: data.topicsJson.present
          ? data.topicsJson.value
          : this.topicsJson,
      isLive: data.isLive.present ? data.isLive.value : this.isLive,
      videoUrl: data.videoUrl.present ? data.videoUrl.value : this.videoUrl,
      localVideoPath: data.localVideoPath.present
          ? data.localVideoPath.value
          : this.localVideoPath,
      cachedAt: data.cachedAt.present ? data.cachedAt.value : this.cachedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedVideo(')
          ..write('cacheKey: $cacheKey, ')
          ..write('id: $id, ')
          ..write('feedKind: $feedKind, ')
          ..write('page: $page, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('channelName: $channelName, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('channelAvatarUrl: $channelAvatarUrl, ')
          ..write('viewCount: $viewCount, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('videoKind: $videoKind, ')
          ..write('topicsJson: $topicsJson, ')
          ..write('isLive: $isLive, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('localVideoPath: $localVideoPath, ')
          ..write('cachedAt: $cachedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    cacheKey,
    id,
    feedKind,
    page,
    title,
    description,
    channelName,
    thumbnailUrl,
    channelAvatarUrl,
    viewCount,
    publishedAt,
    durationSeconds,
    videoKind,
    topicsJson,
    isLive,
    videoUrl,
    localVideoPath,
    cachedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedVideo &&
          other.cacheKey == this.cacheKey &&
          other.id == this.id &&
          other.feedKind == this.feedKind &&
          other.page == this.page &&
          other.title == this.title &&
          other.description == this.description &&
          other.channelName == this.channelName &&
          other.thumbnailUrl == this.thumbnailUrl &&
          other.channelAvatarUrl == this.channelAvatarUrl &&
          other.viewCount == this.viewCount &&
          other.publishedAt == this.publishedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.videoKind == this.videoKind &&
          other.topicsJson == this.topicsJson &&
          other.isLive == this.isLive &&
          other.videoUrl == this.videoUrl &&
          other.localVideoPath == this.localVideoPath &&
          other.cachedAt == this.cachedAt);
}

class CachedVideosCompanion extends UpdateCompanion<CachedVideo> {
  final Value<String> cacheKey;
  final Value<String> id;
  final Value<String> feedKind;
  final Value<int> page;
  final Value<String> title;
  final Value<String> description;
  final Value<String> channelName;
  final Value<String> thumbnailUrl;
  final Value<String> channelAvatarUrl;
  final Value<int> viewCount;
  final Value<DateTime> publishedAt;
  final Value<int> durationSeconds;
  final Value<String> videoKind;
  final Value<String> topicsJson;
  final Value<bool> isLive;
  final Value<String> videoUrl;
  final Value<String?> localVideoPath;
  final Value<DateTime> cachedAt;
  final Value<int> rowid;
  const CachedVideosCompanion({
    this.cacheKey = const Value.absent(),
    this.id = const Value.absent(),
    this.feedKind = const Value.absent(),
    this.page = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.channelName = const Value.absent(),
    this.thumbnailUrl = const Value.absent(),
    this.channelAvatarUrl = const Value.absent(),
    this.viewCount = const Value.absent(),
    this.publishedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.videoKind = const Value.absent(),
    this.topicsJson = const Value.absent(),
    this.isLive = const Value.absent(),
    this.videoUrl = const Value.absent(),
    this.localVideoPath = const Value.absent(),
    this.cachedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedVideosCompanion.insert({
    required String cacheKey,
    required String id,
    required String feedKind,
    required int page,
    required String title,
    this.description = const Value.absent(),
    required String channelName,
    required String thumbnailUrl,
    required String channelAvatarUrl,
    required int viewCount,
    required DateTime publishedAt,
    required int durationSeconds,
    required String videoKind,
    required String topicsJson,
    this.isLive = const Value.absent(),
    required String videoUrl,
    this.localVideoPath = const Value.absent(),
    required DateTime cachedAt,
    this.rowid = const Value.absent(),
  }) : cacheKey = Value(cacheKey),
       id = Value(id),
       feedKind = Value(feedKind),
       page = Value(page),
       title = Value(title),
       channelName = Value(channelName),
       thumbnailUrl = Value(thumbnailUrl),
       channelAvatarUrl = Value(channelAvatarUrl),
       viewCount = Value(viewCount),
       publishedAt = Value(publishedAt),
       durationSeconds = Value(durationSeconds),
       videoKind = Value(videoKind),
       topicsJson = Value(topicsJson),
       videoUrl = Value(videoUrl),
       cachedAt = Value(cachedAt);
  static Insertable<CachedVideo> custom({
    Expression<String>? cacheKey,
    Expression<String>? id,
    Expression<String>? feedKind,
    Expression<int>? page,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? channelName,
    Expression<String>? thumbnailUrl,
    Expression<String>? channelAvatarUrl,
    Expression<int>? viewCount,
    Expression<DateTime>? publishedAt,
    Expression<int>? durationSeconds,
    Expression<String>? videoKind,
    Expression<String>? topicsJson,
    Expression<bool>? isLive,
    Expression<String>? videoUrl,
    Expression<String>? localVideoPath,
    Expression<DateTime>? cachedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cacheKey != null) 'cache_key': cacheKey,
      if (id != null) 'id': id,
      if (feedKind != null) 'feed_kind': feedKind,
      if (page != null) 'page': page,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (channelName != null) 'channel_name': channelName,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      if (channelAvatarUrl != null) 'channel_avatar_url': channelAvatarUrl,
      if (viewCount != null) 'view_count': viewCount,
      if (publishedAt != null) 'published_at': publishedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (videoKind != null) 'video_kind': videoKind,
      if (topicsJson != null) 'topics_json': topicsJson,
      if (isLive != null) 'is_live': isLive,
      if (videoUrl != null) 'video_url': videoUrl,
      if (localVideoPath != null) 'local_video_path': localVideoPath,
      if (cachedAt != null) 'cached_at': cachedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedVideosCompanion copyWith({
    Value<String>? cacheKey,
    Value<String>? id,
    Value<String>? feedKind,
    Value<int>? page,
    Value<String>? title,
    Value<String>? description,
    Value<String>? channelName,
    Value<String>? thumbnailUrl,
    Value<String>? channelAvatarUrl,
    Value<int>? viewCount,
    Value<DateTime>? publishedAt,
    Value<int>? durationSeconds,
    Value<String>? videoKind,
    Value<String>? topicsJson,
    Value<bool>? isLive,
    Value<String>? videoUrl,
    Value<String?>? localVideoPath,
    Value<DateTime>? cachedAt,
    Value<int>? rowid,
  }) {
    return CachedVideosCompanion(
      cacheKey: cacheKey ?? this.cacheKey,
      id: id ?? this.id,
      feedKind: feedKind ?? this.feedKind,
      page: page ?? this.page,
      title: title ?? this.title,
      description: description ?? this.description,
      channelName: channelName ?? this.channelName,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      channelAvatarUrl: channelAvatarUrl ?? this.channelAvatarUrl,
      viewCount: viewCount ?? this.viewCount,
      publishedAt: publishedAt ?? this.publishedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      videoKind: videoKind ?? this.videoKind,
      topicsJson: topicsJson ?? this.topicsJson,
      isLive: isLive ?? this.isLive,
      videoUrl: videoUrl ?? this.videoUrl,
      localVideoPath: localVideoPath ?? this.localVideoPath,
      cachedAt: cachedAt ?? this.cachedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cacheKey.present) {
      map['cache_key'] = Variable<String>(cacheKey.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (feedKind.present) {
      map['feed_kind'] = Variable<String>(feedKind.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (channelName.present) {
      map['channel_name'] = Variable<String>(channelName.value);
    }
    if (thumbnailUrl.present) {
      map['thumbnail_url'] = Variable<String>(thumbnailUrl.value);
    }
    if (channelAvatarUrl.present) {
      map['channel_avatar_url'] = Variable<String>(channelAvatarUrl.value);
    }
    if (viewCount.present) {
      map['view_count'] = Variable<int>(viewCount.value);
    }
    if (publishedAt.present) {
      map['published_at'] = Variable<DateTime>(publishedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (videoKind.present) {
      map['video_kind'] = Variable<String>(videoKind.value);
    }
    if (topicsJson.present) {
      map['topics_json'] = Variable<String>(topicsJson.value);
    }
    if (isLive.present) {
      map['is_live'] = Variable<bool>(isLive.value);
    }
    if (videoUrl.present) {
      map['video_url'] = Variable<String>(videoUrl.value);
    }
    if (localVideoPath.present) {
      map['local_video_path'] = Variable<String>(localVideoPath.value);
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
    return (StringBuffer('CachedVideosCompanion(')
          ..write('cacheKey: $cacheKey, ')
          ..write('id: $id, ')
          ..write('feedKind: $feedKind, ')
          ..write('page: $page, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('channelName: $channelName, ')
          ..write('thumbnailUrl: $thumbnailUrl, ')
          ..write('channelAvatarUrl: $channelAvatarUrl, ')
          ..write('viewCount: $viewCount, ')
          ..write('publishedAt: $publishedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('videoKind: $videoKind, ')
          ..write('topicsJson: $topicsJson, ')
          ..write('isLive: $isLive, ')
          ..write('videoUrl: $videoUrl, ')
          ..write('localVideoPath: $localVideoPath, ')
          ..write('cachedAt: $cachedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedVideosTable cachedVideos = $CachedVideosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedVideos];
}

typedef $$CachedVideosTableCreateCompanionBuilder =
    CachedVideosCompanion Function({
      required String cacheKey,
      required String id,
      required String feedKind,
      required int page,
      required String title,
      Value<String> description,
      required String channelName,
      required String thumbnailUrl,
      required String channelAvatarUrl,
      required int viewCount,
      required DateTime publishedAt,
      required int durationSeconds,
      required String videoKind,
      required String topicsJson,
      Value<bool> isLive,
      required String videoUrl,
      Value<String?> localVideoPath,
      required DateTime cachedAt,
      Value<int> rowid,
    });
typedef $$CachedVideosTableUpdateCompanionBuilder =
    CachedVideosCompanion Function({
      Value<String> cacheKey,
      Value<String> id,
      Value<String> feedKind,
      Value<int> page,
      Value<String> title,
      Value<String> description,
      Value<String> channelName,
      Value<String> thumbnailUrl,
      Value<String> channelAvatarUrl,
      Value<int> viewCount,
      Value<DateTime> publishedAt,
      Value<int> durationSeconds,
      Value<String> videoKind,
      Value<String> topicsJson,
      Value<bool> isLive,
      Value<String> videoUrl,
      Value<String?> localVideoPath,
      Value<DateTime> cachedAt,
      Value<int> rowid,
    });

class $$CachedVideosTableFilterComposer
    extends Composer<_$AppDatabase, $CachedVideosTable> {
  $$CachedVideosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feedKind => $composableBuilder(
    column: $table.feedKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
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

  ColumnFilters<String> get channelName => $composableBuilder(
    column: $table.channelName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get channelAvatarUrl => $composableBuilder(
    column: $table.channelAvatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get viewCount => $composableBuilder(
    column: $table.viewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoKind => $composableBuilder(
    column: $table.videoKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topicsJson => $composableBuilder(
    column: $table.topicsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localVideoPath => $composableBuilder(
    column: $table.localVideoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedVideosTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedVideosTable> {
  $$CachedVideosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cacheKey => $composableBuilder(
    column: $table.cacheKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feedKind => $composableBuilder(
    column: $table.feedKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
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

  ColumnOrderings<String> get channelName => $composableBuilder(
    column: $table.channelName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get channelAvatarUrl => $composableBuilder(
    column: $table.channelAvatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get viewCount => $composableBuilder(
    column: $table.viewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoKind => $composableBuilder(
    column: $table.videoKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topicsJson => $composableBuilder(
    column: $table.topicsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLive => $composableBuilder(
    column: $table.isLive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get videoUrl => $composableBuilder(
    column: $table.videoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localVideoPath => $composableBuilder(
    column: $table.localVideoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cachedAt => $composableBuilder(
    column: $table.cachedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedVideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedVideosTable> {
  $$CachedVideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cacheKey =>
      $composableBuilder(column: $table.cacheKey, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get feedKind =>
      $composableBuilder(column: $table.feedKind, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channelName => $composableBuilder(
    column: $table.channelName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailUrl => $composableBuilder(
    column: $table.thumbnailUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get channelAvatarUrl => $composableBuilder(
    column: $table.channelAvatarUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get viewCount =>
      $composableBuilder(column: $table.viewCount, builder: (column) => column);

  GeneratedColumn<DateTime> get publishedAt => $composableBuilder(
    column: $table.publishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get videoKind =>
      $composableBuilder(column: $table.videoKind, builder: (column) => column);

  GeneratedColumn<String> get topicsJson => $composableBuilder(
    column: $table.topicsJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLive =>
      $composableBuilder(column: $table.isLive, builder: (column) => column);

  GeneratedColumn<String> get videoUrl =>
      $composableBuilder(column: $table.videoUrl, builder: (column) => column);

  GeneratedColumn<String> get localVideoPath => $composableBuilder(
    column: $table.localVideoPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get cachedAt =>
      $composableBuilder(column: $table.cachedAt, builder: (column) => column);
}

class $$CachedVideosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedVideosTable,
          CachedVideo,
          $$CachedVideosTableFilterComposer,
          $$CachedVideosTableOrderingComposer,
          $$CachedVideosTableAnnotationComposer,
          $$CachedVideosTableCreateCompanionBuilder,
          $$CachedVideosTableUpdateCompanionBuilder,
          (
            CachedVideo,
            BaseReferences<_$AppDatabase, $CachedVideosTable, CachedVideo>,
          ),
          CachedVideo,
          PrefetchHooks Function()
        > {
  $$CachedVideosTableTableManager(_$AppDatabase db, $CachedVideosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedVideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedVideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedVideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cacheKey = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> feedKind = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> channelName = const Value.absent(),
                Value<String> thumbnailUrl = const Value.absent(),
                Value<String> channelAvatarUrl = const Value.absent(),
                Value<int> viewCount = const Value.absent(),
                Value<DateTime> publishedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<String> videoKind = const Value.absent(),
                Value<String> topicsJson = const Value.absent(),
                Value<bool> isLive = const Value.absent(),
                Value<String> videoUrl = const Value.absent(),
                Value<String?> localVideoPath = const Value.absent(),
                Value<DateTime> cachedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedVideosCompanion(
                cacheKey: cacheKey,
                id: id,
                feedKind: feedKind,
                page: page,
                title: title,
                description: description,
                channelName: channelName,
                thumbnailUrl: thumbnailUrl,
                channelAvatarUrl: channelAvatarUrl,
                viewCount: viewCount,
                publishedAt: publishedAt,
                durationSeconds: durationSeconds,
                videoKind: videoKind,
                topicsJson: topicsJson,
                isLive: isLive,
                videoUrl: videoUrl,
                localVideoPath: localVideoPath,
                cachedAt: cachedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cacheKey,
                required String id,
                required String feedKind,
                required int page,
                required String title,
                Value<String> description = const Value.absent(),
                required String channelName,
                required String thumbnailUrl,
                required String channelAvatarUrl,
                required int viewCount,
                required DateTime publishedAt,
                required int durationSeconds,
                required String videoKind,
                required String topicsJson,
                Value<bool> isLive = const Value.absent(),
                required String videoUrl,
                Value<String?> localVideoPath = const Value.absent(),
                required DateTime cachedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedVideosCompanion.insert(
                cacheKey: cacheKey,
                id: id,
                feedKind: feedKind,
                page: page,
                title: title,
                description: description,
                channelName: channelName,
                thumbnailUrl: thumbnailUrl,
                channelAvatarUrl: channelAvatarUrl,
                viewCount: viewCount,
                publishedAt: publishedAt,
                durationSeconds: durationSeconds,
                videoKind: videoKind,
                topicsJson: topicsJson,
                isLive: isLive,
                videoUrl: videoUrl,
                localVideoPath: localVideoPath,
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

typedef $$CachedVideosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedVideosTable,
      CachedVideo,
      $$CachedVideosTableFilterComposer,
      $$CachedVideosTableOrderingComposer,
      $$CachedVideosTableAnnotationComposer,
      $$CachedVideosTableCreateCompanionBuilder,
      $$CachedVideosTableUpdateCompanionBuilder,
      (
        CachedVideo,
        BaseReferences<_$AppDatabase, $CachedVideosTable, CachedVideo>,
      ),
      CachedVideo,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedVideosTableTableManager get cachedVideos =>
      $$CachedVideosTableTableManager(_db, _db.cachedVideos);
}
