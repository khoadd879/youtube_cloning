import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/app/app.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';
import 'package:youtube_clone/features/history/presentation/pages/history_screen.dart';
import 'package:youtube_clone/features/playlists/presentation/pages/playlist_detail_screen.dart';
import 'package:youtube_clone/features/playlists/presentation/pages/playlist_screen.dart';
import 'package:youtube_clone/features/library/presentation/pages/video_collection_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('You shows real history, playlists and channel QR', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();

    expect(
      find.text('Hướng dẫn Flutter cơ bản cho người mới bắt đầu'),
      findsOneWidget,
    );
    expect(find.text('Nhạc chill buổi tối'), findsOneWidget);
    expect(find.text('Danh sách mới'), findsOneWidget);
    expect(find.text('Xem tất cả'), findsOneWidget);

    await tester.tap(find.byTooltip('Mã QR của kênh'));
    await tester.pumpAndSettle();
    expect(find.text('@khoa_nguyen'), findsWidgets);
  });

  testWidgets('You creates a playlist from the redesigned carousel', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistProvider.overrideWith(
            (ref) => PlaylistNotifier(initialPlaylists: const []),
          ),
        ],
        child: const YoutubeCloneApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tạo danh sách phát'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Video Flutter hay');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Tạo'));
    await tester.pumpAndSettle();

    expect(find.text('Video Flutter hay'), findsOneWidget);
  });

  testWidgets('saved dynamic video remains visible inside its playlist', (
    tester,
  ) async {
    final savedVideo = Video(
      id: 'archive-saved-video',
      title: 'Video động vẫn mở được',
      channelName: 'Archive Creator',
      thumbnailUrl: 'https://example.com/thumb.jpg',
      channelAvatarUrl: 'https://example.com/avatar.jpg',
      viewCount: 10,
      publishedAt: DateTime(2026, 7, 22),
      duration: const Duration(minutes: 2),
      videoUrl: 'https://example.com/video.mp4',
    );
    final notifier = PlaylistNotifier(
      initialPlaylists: [
        Playlist(
          id: 'dynamic-playlist',
          name: 'Video đã lưu',
          videoCount: 1,
          thumbnail: savedVideo.thumbnailUrl,
          channel: savedVideo.channelName,
          videoIds: [savedVideo.id],
          savedVideos: [savedVideo],
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          playlistProvider.overrideWith((ref) => notifier),
          homeFeedProvider.overrideWith((ref) async => const []),
          shortsFeedProvider.overrideWith((ref) async => const []),
        ],
        child: const YoutubeCloneApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();

    final playlistCard = find.text('Video đã lưu');
    await tester.ensureVisible(playlistCard);
    await tester.pumpAndSettle();
    await tester.tap(playlistCard);
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    expect(find.text('Video động vẫn mở được'), findsOneWidget);
  });

  testWidgets('You can permanently delete a created video', (tester) async {
    final created = CreatedContentNotifier();
    created.publishVideo(
      const VideoDraft(
        title: 'Video tự quay cần xóa',
        description: '',
        sourcePath: '',
        kind: VideoKind.video,
        topics: {VideoTopic.mix},
        duration: Duration(seconds: 20),
        visibility: ContentVisibility.private,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          createdContentProvider.overrideWith((ref) => created),
          homeFeedProvider.overrideWith((ref) async => const []),
          shortsFeedProvider.overrideWith((ref) async => const []),
        ],
        child: const YoutubeCloneApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem kênh của bạn'));
    await tester.pumpAndSettle();
    expect(find.byType(VideoCollectionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('Tùy chọn video'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Xóa video'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(created.state.videos, isEmpty);
    expect(find.text('Video tự quay cần xóa'), findsNothing);
    expect(find.text('Chưa có video trong mục này.'), findsOneWidget);
  });

  testWidgets('History search opens a video without losing navigation scope', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lịch sử xem'));
    await tester.pumpAndSettle();
    expect(find.byType(HistoryScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Flutter cơ bản');
    await tester.pumpAndSettle();
    final result = find.text('Hướng dẫn Flutter cơ bản cho người mới bắt đầu');
    expect(result, findsOneWidget);
    await tester.tap(result);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('detail-thumbnail-flutter-01')),
      findsOneWidget,
    );
  });

  testWidgets('Playlist search opens its saved videos', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Danh sách phát'));
    await tester.pumpAndSettle();
    expect(find.byType(PlaylistScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Flutter tutorial');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter tutorial cho người mới'));
    await tester.pumpAndSettle();

    expect(find.byType(PlaylistDetailScreen), findsOneWidget);
    expect(
      find.text('Hướng dẫn Flutter cơ bản cho người mới bắt đầu'),
      findsOneWidget,
    );
  });
}
