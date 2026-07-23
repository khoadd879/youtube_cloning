import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_clone/core/database/app_database.dart';
import 'package:youtube_clone/core/network/api_client.dart';
import 'package:youtube_clone/features/feed/data/datasources/archive_video_remote_data_source.dart';
import 'package:youtube_clone/features/feed/data/datasources/video_cache_local_data_source.dart';
import 'package:youtube_clone/features/feed/data/repositories/video_repository_impl.dart';
import 'package:youtube_clone/features/feed/domain/repositories/video_repository.dart';
import 'package:youtube_clone/features/feed/domain/usecases/get_feed_videos.dart';
import 'package:youtube_clone/features/feed/domain/usecases/get_video_by_id.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Infrastructure providers: nơi duy nhất khởi tạo dependency thật.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(httpClientProvider));
});

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.defaults();
  ref.onDispose(database.close);
  return database;
});

final videoRemoteDataSourceProvider = Provider<VideoRemoteDataSource>((ref) {
  return ArchiveVideoRemoteDataSource(ref.watch(apiClientProvider));
});

final videoLocalDataSourceProvider = Provider<VideoLocalDataSource>((ref) {
  return DriftVideoLocalDataSource(ref.watch(appDatabaseProvider));
});

/// Domain provider. Presentation chỉ phụ thuộc contract [VideoRepository].
final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepositoryImpl(
    remote: ref.watch(videoRemoteDataSourceProvider),
    local: ref.watch(videoLocalDataSourceProvider),
  );
});

// Tên cũ được giữ làm alias để các override ở test/feature khác không bị vỡ.
final homeVideoRepositoryProvider = videoRepositoryProvider;

final getFeedVideosProvider = Provider<GetFeedVideos>((ref) {
  return GetFeedVideos(ref.watch(videoRepositoryProvider));
});

final getVideoByIdProvider = Provider<GetVideoById>((ref) {
  return GetVideoById(ref.watch(videoRepositoryProvider));
});

final homeFeedPageProvider = StateProvider<int>((ref) => 1);

/// Bộ lọc Home dùng chung cho chip và các mục Khám phá trong Drawer.
final homeSelectedTopicProvider = StateProvider<VideoTopic?>((ref) => null);

final homeFeedProvider = FutureProvider<List<Video>>((ref) {
  final getFeedVideos = ref.watch(getFeedVideosProvider);
  final page = ref.watch(homeFeedPageProvider);
  return getFeedVideos(page: page);
});

/// Shorts có trang tải riêng để đổi video không làm Home nhảy sang trang khác.
final shortsFeedPageProvider = StateProvider<int>((ref) => 1);

final shortsFeedProvider = FutureProvider<List<Video>>((ref) {
  final getFeedVideos = ref.watch(getFeedVideosProvider);
  final page = ref.watch(shortsFeedPageProvider);
  return getFeedVideos(page: page, rows: 24, kind: VideoKind.shorts);
});

/// Khôi phục metadata cho video Archive cũ đã lưu trong playlist nhưng không
/// còn xuất hiện ở trang feed hiện tại.
final archiveVideoByIdProvider = FutureProvider.family<Video?, String>((
  ref,
  videoId,
) {
  return ref.watch(getVideoByIdProvider)(videoId);
});
