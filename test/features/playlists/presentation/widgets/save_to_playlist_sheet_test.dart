import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/save_to_playlist_sheet.dart';

final video = Video(
  id: 'video_1',
  title: 'Flutter Riverpod',
  channelName: 'Khoa Nguyễn',
  thumbnailUrl: 'thumbnail',
  channelAvatarUrl: 'avatar',
  viewCount: 1,
  publishedAt: DateTime(2026),
  duration: Duration(minutes: 1),
);

Widget testApp(PlaylistNotifier notifier) {
  return ProviderScope(
    overrides: [playlistProvider.overrideWith((ref) => notifier)],
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showSaveToPlaylistSheet(context, video),
            child: const Text('Mở lưu'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('checking a playlist toggles Riverpod membership', (
    tester,
  ) async {
    final notifier = PlaylistNotifier(
      initialPlaylists: const [
        Playlist(
          id: 'pl_001',
          name: 'Học Flutter',
          videoCount: 0,
          thumbnail: 'thumbnail',
          channel: 'Khoa Nguyễn',
        ),
      ],
    );
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Lưu video vào…'), findsOneWidget);

    await tester.tap(find.text('Học Flutter'));
    await tester.pumpAndSettle();

    expect(notifier.state.single.videoIds, ['video_1']);
    expect(notifier.state.single.savedVideos.single.id, 'video_1');
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
  });

  testWidgets('tapping twice removes the video again', (tester) async {
    final notifier = PlaylistNotifier(
      initialPlaylists: const [
        Playlist(
          id: 'pl_001',
          name: 'Học Flutter',
          videoCount: 0,
          thumbnail: 'thumbnail',
          channel: 'Khoa Nguyễn',
        ),
      ],
    );
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();

    // ON
    await tester.tap(find.text('Học Flutter'));
    await tester.pumpAndSettle();
    expect(notifier.state.single.videoIds, ['video_1']);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );

    // OFF
    await tester.tap(find.text('Học Flutter'));
    await tester.pumpAndSettle();
    expect(notifier.state.single.videoIds, isEmpty);
    expect(notifier.state.single.savedVideos, isEmpty);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
  });

  testWidgets('new playlist contains the current video', (tester) async {
    final notifier = PlaylistNotifier(initialPlaylists: const []);
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Danh sách phát mới'));
    // pump, không pumpAndSettle: spinner trên nút đang chạy vô hạn.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), '  Riverpod  ');
    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();

    expect(notifier.state.single.name, 'Riverpod');
    expect(notifier.state.single.videoIds, ['video_1']);
    expect(notifier.state.single.videoCount, 1);
    expect(notifier.state.single.savedVideos.single.videoUrl, video.videoUrl);
    // (5) channel lấy từ video, không hardcoded.
    expect(notifier.state.single.channel, 'Khoa Nguyễn');
  });

  testWidgets('rapid double-tap does not open two create dialogs', (
    tester,
  ) async {
    final notifier = PlaylistNotifier(initialPlaylists: const []);
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();

    // Tap nút tạo 3 lần liên tiếp — chỉ 1 dialog được mở.
    final createBtn = find.text('Danh sách phát mới');
    await tester.tap(createBtn);
    await tester.pump();
    await tester.tap(createBtn, warnIfMissed: false);
    await tester.pump();
    await tester.tap(createBtn, warnIfMissed: false);
    // pump (không settle) vì spinner vẫn đang animate.
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Tạo danh sách phát mới'), findsOneWidget);
  });
}
