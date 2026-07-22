import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:youtube_clone/data/video.dart';
import 'package:youtube_clone/repositories/home_video_repository.dart';

final homeVideoRepositoryProvider = Provider<HomeVideoRepository>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return HomeVideoRepository(client: client);
});

final homeFeedPageProvider = StateProvider<int>((ref) => 1);

/// Bộ lọc Home dùng chung cho chip và các mục Khám phá trong Drawer.
final homeSelectedTopicProvider = StateProvider<VideoTopic?>((ref) => null);

final homeFeedProvider = FutureProvider<List<Video>>((ref) {
  final repository = ref.watch(homeVideoRepositoryProvider);
  final page = ref.watch(homeFeedPageProvider);
  return repository.fetchVideos(page: page);
});

/// Shorts có trang tải riêng để đổi video không làm Home nhảy sang trang khác.
final shortsFeedPageProvider = StateProvider<int>((ref) => 1);

final shortsFeedProvider = FutureProvider<List<Video>>((ref) {
  final repository = ref.watch(homeVideoRepositoryProvider);
  final page = ref.watch(shortsFeedPageProvider);
  return repository.fetchVideos(page: page, rows: 24, kind: VideoKind.shorts);
});

/// Khôi phục metadata cho video Archive cũ đã lưu trong playlist nhưng không
/// còn xuất hiện ở trang feed hiện tại.
final archiveVideoByIdProvider = FutureProvider.family<Video?, String>((
  ref,
  videoId,
) {
  return ref.watch(homeVideoRepositoryProvider).fetchVideoById(videoId);
});
