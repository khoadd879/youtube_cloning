import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/domain/entities/video_history.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_collections_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('created posts and videos survive a notifier restart', () async {
    final first = CreatedContentNotifier();
    final video = first.publishVideo(
      const VideoDraft(
        title: 'Video được lưu',
        description: 'Mô tả',
        sourcePath: '/tmp/saved.mp4',
        kind: VideoKind.video,
        topics: {VideoTopic.learning},
        duration: Duration(minutes: 2),
        visibility: ContentVisibility.public,
      ),
    );
    first.publishPost(
      const CommunityPostDraft(
        text: 'Bài đăng được lưu',
        imagePath: null,
        visibility: ContentVisibility.unlisted,
      ),
    );
    await pumpEventQueue();

    final restored = CreatedContentNotifier();
    await pumpEventQueue();

    expect(restored.state.videos.single.id, video.id);
    expect(restored.state.posts.single.text, 'Bài đăng được lưu');
    first.dispose();
    restored.dispose();
  });

  test('history preserves progress and dynamic video snapshots', () async {
    final first = HistoryNotifier();
    final dynamicVideo = Video(
      id: 'dynamic-video',
      title: 'Video động',
      channelName: 'Khoa Nguyễn',
      thumbnailUrl: 'thumb',
      channelAvatarUrl: 'avatar',
      viewCount: 0,
      publishedAt: DateTime(2026, 7, 22),
      duration: Duration(minutes: 3),
    );
    await first.add(
      VideoHistory(
        video: dynamicVideo,
        kind: VideoKind.video,
        progress: 0.64,
        watchedAt: DateTime(2026, 7, 22, 10),
      ),
    );

    final restored = HistoryNotifier();
    await pumpEventQueue();

    final item = restored.state.firstWhere(
      (history) => history.video.id == dynamicVideo.id,
    );
    expect(item.progress, 0.64);
    expect(item.video.title, 'Video động');
    first.dispose();
    restored.dispose();
  });

  test('paused history ignores new watch events', () async {
    final notifier = HistoryNotifier();
    await pumpEventQueue();
    final before = notifier.state.length;
    await notifier.togglePaused();
    await notifier.add(
      VideoHistory(
        video: notifier.state.first.video,
        kind: VideoKind.video,
        watchedAt: DateTime.now(),
      ),
    );

    expect(notifier.state, hasLength(before));
    notifier.dispose();
  });

  test('Watch later and downloads persist their video ids', () async {
    final watchLater = VideoIdCollectionNotifier('test_watch_later');
    await pumpEventQueue();
    await watchLater.add('video-1');

    final restored = VideoIdCollectionNotifier('test_watch_later');
    await pumpEventQueue();
    expect(restored.state, {'video-1'});
    watchLater.dispose();
    restored.dispose();
  });
}
