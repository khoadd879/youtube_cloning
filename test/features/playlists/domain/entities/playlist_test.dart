import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';

void main() {
  test('fromJson defaults legacy videoIds to an empty list', () {
    final playlist = Playlist.fromJson({
      'id': 'pl_001',
      'name': 'Flutter',
      'videoCount': 12,
      'thumbnail': 'thumbnail',
      'channel': 'Khoa Nguyễn',
      'isPrivate': false,
    });

    expect(playlist.videoIds, isEmpty);
    expect(playlist.videoCount, 12);
  });

  test('videoIds survive a JSON round trip', () {
    const playlist = Playlist(
      id: 'pl_001',
      name: 'Flutter',
      videoCount: 2,
      thumbnail: 'thumbnail',
      channel: 'Khoa Nguyễn',
      videoIds: ['video_1', 'video_2'],
    );

    final decoded = Playlist.fromJson(playlist.toJson());

    expect(decoded.videoIds, ['video_1', 'video_2']);
  });

  test('saved video metadata survives a JSON round trip', () {
    final video = Video(
      id: 'archive-demo',
      title: 'Video động đã lưu',
      channelName: 'Khoa Nguyễn',
      thumbnailUrl: 'https://example.com/thumb.jpg',
      channelAvatarUrl: 'https://example.com/avatar.jpg',
      viewCount: 12,
      publishedAt: DateTime(2026, 7, 22),
      duration: const Duration(seconds: 42),
      videoUrl: 'https://example.com/video.mp4',
    );
    final playlist = Playlist(
      id: 'pl_dynamic',
      name: 'Đã lưu',
      videoCount: 1,
      thumbnail: video.thumbnailUrl,
      channel: video.channelName,
      videoIds: [video.id],
      savedVideos: [video],
    );

    final decoded = Playlist.fromJson(playlist.toJson());

    expect(decoded.savedVideos.single.id, video.id);
    expect(decoded.savedVideos.single.videoUrl, video.videoUrl);
    expect(decoded.actualVideoCount, 1);
  });
}
