import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/data/sample_videos.dart';
import 'package:youtube_clone/data/video.dart';

void main() {
  final shorts = kSampleVideos
      .where((video) => video.kind == VideoKind.shorts)
      .toList();

  test('the sample feed contains twelve different Shorts', () {
    expect(shorts, hasLength(12));
    expect(shorts.map((video) => video.id).toSet(), hasLength(12));
    expect(shorts.map((video) => video.videoUrl).toSet(), hasLength(12));
  });

  test('sample Shorts respect the sixty-second duration limit', () {
    expect(
      shorts.every((video) => video.duration <= const Duration(seconds: 60)),
      isTrue,
    );
  });

  test('regular sample videos do not all reuse one playback source', () {
    final regularVideos = kSampleVideos
        .where((video) => video.kind != VideoKind.shorts)
        .toList();

    expect(
      regularVideos.map((video) => video.videoUrl).toSet().length,
      greaterThan(10),
    );
  });
}
