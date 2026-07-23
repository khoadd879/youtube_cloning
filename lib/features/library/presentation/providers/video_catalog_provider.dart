import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/subscriptions/data/fixtures/subscribed_channels.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';

/// Danh mục video dùng chung để các màn hình You có thể đổi videoId thành
/// object [Video], kể cả video Home, Shorts, Subs và video người dùng đã tạo.
final videoCatalogProvider = Provider<List<Video>>((ref) {
  final createdVideos = ref.watch(
    createdContentProvider.select((state) => state.videos),
  );
  final homeVideos = ref.watch(homeFeedProvider).asData?.value ?? const [];
  final shortVideos = ref.watch(shortsFeedProvider).asData?.value ?? const [];
  final byId = <String, Video>{};

  for (final video in createdVideos) {
    byId[video.id] = video;
  }
  for (final video in homeVideos) {
    byId.putIfAbsent(video.id, () => video);
  }
  for (final video in shortVideos) {
    byId.putIfAbsent(video.id, () => video);
  }
  for (final video in kSampleVideos) {
    byId.putIfAbsent(video.id, () => video);
  }
  for (final channel in kAvailableChannels) {
    for (final video in channel.videos) {
      byId.putIfAbsent(video.id, () => video);
    }
  }
  return byId.values.toList(growable: false);
});

List<Video> videosForIds(Iterable<String> ids, List<Video> catalog) {
  final byId = {for (final video in catalog) video.id: video};
  return ids.map((id) => byId[id]).whereType<Video>().toList();
}
