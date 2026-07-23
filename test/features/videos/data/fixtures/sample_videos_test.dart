import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

void main() {
  final shorts = kSampleVideos
      .where((video) => video.kind == VideoKind.shorts)
      .toList();

  test('the sample feed contains twenty different Shorts', () {
    expect(shorts, hasLength(20));
    expect(shorts.map((video) => video.id).toSet(), hasLength(20));
    expect(shorts.map((video) => video.videoUrl).toSet(), hasLength(20));
  });

  test('all sample videos have a unique id', () {
    expect(kSampleVideos, hasLength(48));
    expect(
      kSampleVideos.map((video) => video.id).toSet(),
      hasLength(kSampleVideos.length),
    );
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
