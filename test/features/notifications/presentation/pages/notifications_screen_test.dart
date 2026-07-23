import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';
import 'package:youtube_clone/features/notifications/presentation/pages/notifications_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('tapping a notification marks it read and opens its video', (
    tester,
  ) async {
    final video = kSampleVideos.firstWhere(
      (item) => item.kind == VideoKind.video,
    );
    Video? openedVideo;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          subscribedChannelsProvider.overrideWith(
            (ref) => SubscribedChannelsNotifier(
              initialSubscriptions: {video.channelName},
            ),
          ),
          homeFeedProvider.overrideWith((ref) async => [video]),
          shortsFeedProvider.overrideWith((ref) async => const <Video>[]),
        ],
        child: MaterialApp(
          home: NotificationsScreen(
            onOpenVideo: (selected) async => openedVideo = selected,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa đọc (1)'), findsOneWidget);
    expect(find.text('${video.channelName} đã đăng video mới'), findsOneWidget);

    await tester.tap(find.text('${video.channelName} đã đăng video mới'));
    await tester.pumpAndSettle();

    expect(openedVideo?.id, video.id);
    expect(find.text('Chưa đọc (0)'), findsOneWidget);
  });
}
