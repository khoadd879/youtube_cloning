import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('publishing a Short stores it at the beginning of the video feed', () {
    final notifier = CreatedContentNotifier();
    final video = notifier.publishVideo(
      const VideoDraft(
        title: 'Short đầu tiên',
        description: 'Demo',
        sourcePath: '/tmp/short.mp4',
        kind: VideoKind.shorts,
        topics: {VideoTopic.mix},
        duration: Duration(seconds: 30),
        visibility: ContentVisibility.public,
      ),
    );

    expect(video.kind, VideoKind.shorts);
    expect(video.description, 'Demo');
    expect(video.localVideoPath, '/tmp/short.mp4');
    expect(notifier.state.videos.single.id, video.id);
    expect(notifier.state.videos.single.title, 'Short đầu tiên');
  });

  test('publishing a community post stores text and visibility', () {
    final notifier = CreatedContentNotifier();
    notifier.publishPost(
      const CommunityPostDraft(
        text: 'Xin chào cộng đồng',
        imagePath: null,
        visibility: ContentVisibility.unlisted,
      ),
    );

    expect(notifier.state.posts.single.text, 'Xin chào cộng đồng');
    expect(notifier.state.posts.single.visibility, ContentVisibility.unlisted);
  });

  test('removing a created video updates persisted state', () async {
    final notifier = CreatedContentNotifier();
    final video = notifier.publishVideo(
      const VideoDraft(
        title: 'Video cần xóa',
        description: '',
        sourcePath: '',
        kind: VideoKind.video,
        topics: {VideoTopic.mix},
        duration: Duration(seconds: 20),
        visibility: ContentVisibility.private,
      ),
    );

    expect(await notifier.removeVideo(video.id), isTrue);
    expect(notifier.state.videos, isEmpty);
    expect(await notifier.removeVideo(video.id), isFalse);

    final restored = CreatedContentNotifier();
    await pumpEventQueue();
    expect(restored.state.videos, isEmpty);
    notifier.dispose();
    restored.dispose();
  });

  test('an ended live session becomes a replay video', () {
    final notifier = CreatedContentNotifier();
    notifier.publishLiveReplay(
      const LiveSessionDraft(
        title: 'Code Flutter',
        duration: Duration(minutes: 12),
        visibility: ContentVisibility.public,
      ),
    );

    final replay = notifier.state.videos.single;
    expect(replay.title, 'Phát lại: Code Flutter');
    expect(replay.topics, contains(VideoTopic.live));
    expect(replay.duration, const Duration(minutes: 12));
  });
}
