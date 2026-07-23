import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:youtube_clone/app/app.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/feed/presentation/pages/home_screen.dart';

void main() {
  testWidgets('Tapping a video pushes the detail screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeFeedProvider.overrideWith((ref) async => kSampleVideos),
        ],
        child: const YoutubeCloneApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-music')));
    await tester.pumpAndSettle();
    expect(find.text('Âm nhạc'), findsWidgets);

    // Chỉ kéo feed Home; app còn có nhiều Scrollable ngang và tab ẩn.
    final homeFeed = find.descendant(
      of: find.byType(HomeScreen),
      matching: find.byType(RefreshIndicator),
    );
    await tester.scrollUntilVisible(
      find.text('Lo-fi beats to study and relax to'),
      100,
      scrollable: find.descendant(
        of: homeFeed,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Lo-fi beats to study and relax to'));
    await tester.pumpAndSettle();

    expect(find.text('Subscribe'), findsOneWidget);
    expect(find.text('Up next'), findsOneWidget);
    expect(find.text('Mô tả'), findsOneWidget);
    expect(find.text('Bình luận'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('detail-thumbnail-music-01')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('fullscreen-toggle')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.fullscreen_exit), findsOneWidget);
    await tester.tap(find.byIcon(Icons.fullscreen_exit));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('detail-thumbnail-music-01')),
      findsOneWidget,
    );

    await tester.drag(
      find.byKey(const ValueKey('video-action-bar')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Chia sẻ'), findsOneWidget);

    final expandDescription = find.text('Xem thêm');
    await tester.ensureVisible(expandDescription);
    await tester.pumpAndSettle();
    await tester.tap(expandDescription);
    await tester.pumpAndSettle();
    expect(find.text('Ẩn bớt'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final relatedVideo = find.text(
      'Hướng dẫn Flutter cơ bản cho người mới bắt đầu',
    );
    await tester.ensureVisible(relatedVideo);
    await tester.pumpAndSettle();
    await tester.tap(relatedVideo);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('detail-thumbnail-flutter-01')),
      findsOneWidget,
    );
  });
}
