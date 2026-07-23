import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/core/media/video_controller_factory.dart';

Video buildVideo({String? localPath}) {
  return Video(
    id: 'test',
    title: 'Test video',
    channelName: 'Test channel',
    thumbnailUrl: 'thumbnail',
    channelAvatarUrl: 'avatar',
    viewCount: 0,
    publishedAt: DateTime(2026),
    duration: const Duration(seconds: 10),
    videoUrl: 'https://example.com/video.mp4',
    localVideoPath: localPath,
  );
}

void main() {
  test('network videos create a network controller', () {
    final controller = createVideoController(buildVideo());
    expect(controller.dataSourceType.name, 'network');
  });

  test('picked videos create a file controller on native platforms', () {
    final controller = createVideoController(
      buildVideo(localPath: '/tmp/short.mp4'),
    );
    expect(controller.dataSourceType.name, 'file');
  });
}
