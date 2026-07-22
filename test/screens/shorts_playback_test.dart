import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/app.dart';
import 'package:youtube_clone/data/sample_videos.dart';
import 'package:youtube_clone/data/video.dart';
import 'package:youtube_clone/providers/home_feed_provider.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Shorts exposes playback controls and working share action', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          shortsFeedProvider.overrideWith(
            (ref) async => kSampleVideos
                .where((video) => video.kind == VideoKind.shorts)
                .toList(),
          ),
        ],
        child: const YoutubeCloneApp(),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Shorts'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Âm thanh'), findsOneWidget);
    expect(find.text('Chia sẻ'), findsOneWidget);
    expect(find.text('Lưu'), findsOneWidget);

    await tester.tap(find.text('Chia sẻ'));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Đã sao chép liên kết video.'), findsOneWidget);
  });
}
