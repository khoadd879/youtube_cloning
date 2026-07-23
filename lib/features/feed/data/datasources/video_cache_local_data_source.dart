import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:youtube_clone/core/database/app_database.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

abstract interface class VideoLocalDataSource {
  Future<List<Video>> readFeed({required int page, required VideoKind kind});

  Future<Video?> readVideoById(String videoId);

  Future<void> replaceFeed({
    required int page,
    required VideoKind kind,
    required List<Video> videos,
  });
}

class DriftVideoLocalDataSource implements VideoLocalDataSource {
  const DriftVideoLocalDataSource(this._database);

  final AppDatabase _database;

  @override
  Future<List<Video>> readFeed({
    required int page,
    required VideoKind kind,
  }) async {
    final query = _database.select(_database.cachedVideos)
      ..where((row) => row.page.equals(page) & row.feedKind.equals(kind.name))
      ..orderBy([(row) => OrderingTerm.asc(row.cacheKey)]);
    final rows = await query.get();
    return rows.map(_fromRow).toList(growable: false);
  }

  @override
  Future<Video?> readVideoById(String videoId) async {
    final query = _database.select(_database.cachedVideos)
      ..where((row) => row.id.equals(videoId))
      ..orderBy([(row) => OrderingTerm.desc(row.cachedAt)])
      ..limit(1);
    return (await query.getSingleOrNull())?.let(_fromRow);
  }

  @override
  Future<void> replaceFeed({
    required int page,
    required VideoKind kind,
    required List<Video> videos,
  }) {
    return _database.transaction(() async {
      await (_database.delete(_database.cachedVideos)..where(
            (row) => row.page.equals(page) & row.feedKind.equals(kind.name),
          ))
          .go();
      await _database.batch((batch) {
        batch.insertAll(_database.cachedVideos, [
          for (var index = 0; index < videos.length; index++)
            _toCompanion(
              videos[index],
              page: page,
              feedKind: kind,
              index: index,
            ),
        ], mode: InsertMode.insertOrReplace);
      });
    });
  }

  CachedVideosCompanion _toCompanion(
    Video video, {
    required int page,
    required VideoKind feedKind,
    required int index,
  }) {
    return CachedVideosCompanion.insert(
      cacheKey: '${feedKind.name}:$page:${index.toString().padLeft(4, '0')}',
      id: video.id,
      feedKind: feedKind.name,
      page: page,
      title: video.title,
      description: Value(video.description),
      channelName: video.channelName,
      thumbnailUrl: video.thumbnailUrl,
      channelAvatarUrl: video.channelAvatarUrl,
      viewCount: video.viewCount,
      publishedAt: video.publishedAt,
      durationSeconds: video.duration.inSeconds,
      videoKind: video.kind.name,
      topicsJson: jsonEncode(video.topics.map((topic) => topic.name).toList()),
      isLive: Value(video.isLive),
      videoUrl: video.videoUrl,
      localVideoPath: Value(video.localVideoPath),
      cachedAt: DateTime.now(),
    );
  }

  Video _fromRow(CachedVideo row) {
    final topicNames = (jsonDecode(row.topicsJson) as List<dynamic>)
        .whereType<String>();
    return Video(
      id: row.id,
      title: row.title,
      description: row.description,
      channelName: row.channelName,
      thumbnailUrl: row.thumbnailUrl,
      channelAvatarUrl: row.channelAvatarUrl,
      viewCount: row.viewCount,
      publishedAt: row.publishedAt,
      duration: Duration(seconds: row.durationSeconds),
      kind: VideoKind.values.byName(row.videoKind),
      topics: {
        for (final name in topicNames)
          VideoTopic.values.firstWhere(
            (topic) => topic.name == name,
            orElse: () => VideoTopic.mix,
          ),
      },
      isLive: row.isLive,
      videoUrl: row.videoUrl,
      localVideoPath: row.localVideoPath,
    );
  }
}

extension<T> on T {
  R let<R>(R Function(T value) transform) => transform(this);
}
