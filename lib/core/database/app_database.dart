import 'package:drift/drift.dart';
import 'package:youtube_clone/core/database/database_connection.dart';

part 'app_database.g.dart';

/// Cache local của feed. `cacheKey` cho phép cùng một video xuất hiện ở nhiều
/// trang/feed mà không đè lẫn nhau.
class CachedVideos extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get id => text()();
  TextColumn get feedKind => text()();
  IntColumn get page => integer()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get channelName => text()();
  TextColumn get thumbnailUrl => text()();
  TextColumn get channelAvatarUrl => text()();
  IntColumn get viewCount => integer()();
  DateTimeColumn get publishedAt => dateTime()();
  IntColumn get durationSeconds => integer()();
  TextColumn get videoKind => text()();
  TextColumn get topicsJson => text()();
  BoolColumn get isLive => boolean().withDefault(const Constant(false))();
  TextColumn get videoUrl => text()();
  TextColumn get localVideoPath => text().nullable()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}

@DriftDatabase(tables: [CachedVideos])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.defaults() : super(openAppDatabase());

  @override
  int get schemaVersion => 1;
}
