import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggleVideo adds once, prevents duplicates, then removes', () async {
    const playlist = Playlist(
      id: 'pl_001',
      name: 'Flutter',
      videoCount: 0,
      thumbnail: 'thumbnail',
      channel: 'Khoa Nguyễn',
    );
    final notifier = PlaylistNotifier(initialPlaylists: [playlist]);

    await notifier.toggleVideo('pl_001', 'video_1');
    expect(notifier.state.single.videoIds, ['video_1']);
    expect(notifier.state.single.videoCount, 1);

    await notifier.toggleVideo('pl_001', 'video_1');
    expect(notifier.state.single.videoIds, isEmpty);
    expect(notifier.state.single.videoCount, 0);
  });

  test('toggleVideo ignores an unknown playlist', () async {
    final notifier = PlaylistNotifier(initialPlaylists: const []);

    await notifier.toggleVideo('missing', 'video_1');

    expect(notifier.state, isEmpty);
  });

  test('removeVideoEverywhere cleans ids and saved snapshots', () async {
    final video = Video(
      id: 'created-1',
      title: 'Video của tôi',
      channelName: 'Khoa Nguyễn',
      thumbnailUrl: 'thumb',
      channelAvatarUrl: 'avatar',
      viewCount: 0,
      publishedAt: DateTime(2026),
      duration: const Duration(seconds: 20),
    );
    final notifier = PlaylistNotifier(
      initialPlaylists: [
        Playlist(
          id: 'pl_created',
          name: 'Của tôi',
          videoCount: 1,
          thumbnail: video.thumbnailUrl,
          channel: video.channelName,
          videoIds: [video.id],
          savedVideos: [video],
        ),
      ],
    );

    await notifier.removeVideoEverywhere(video.id);

    expect(notifier.state.single.videoIds, isEmpty);
    expect(notifier.state.single.savedVideos, isEmpty);
    expect(notifier.state.single.videoCount, 0);
  });
}
