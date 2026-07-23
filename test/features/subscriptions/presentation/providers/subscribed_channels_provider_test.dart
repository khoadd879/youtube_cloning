import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/subscriptions/data/fixtures/subscribed_channels.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('new users start without fake subscriptions', () async {
    final notifier = SubscribedChannelsNotifier();
    await pumpEventQueue();

    expect(notifier.state, isEmpty);
    notifier.dispose();
  });

  test('legacy sample subscriptions are removed', () async {
    SharedPreferences.setMockInitialValues({
      'subscribed_channel_ids_v1': ['ch_flutter', 'ch_cook'],
    });
    final notifier = SubscribedChannelsNotifier();
    await pumpEventQueue();

    expect(notifier.state, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('subscribed_channel_ids_v1'), isEmpty);
    notifier.dispose();
  });

  test(
    'subscribing a Home channel adds it to the active channel feed',
    () async {
      final container = ProviderContainer(
        overrides: [
          homeFeedProvider.overrideWith((ref) async => kSampleVideos),
          shortsFeedProvider.overrideWith((ref) async => const []),
        ],
      );
      addTearDown(container.dispose);
      final notifier = container.read(subscribedChannelsProvider.notifier);
      await pumpEventQueue();

      await notifier.subscribe('Flutter VN');
      await container.read(homeFeedProvider.future);

      final active = container.read(activeSubscribedChannelsProvider);
      expect(active.map((channel) => channel.name), contains('Flutter VN'));
      expect(
        active
            .firstWhere((channel) => channel.name == 'Flutter VN')
            .videos
            .map((video) => video.id),
        contains('flutter-01'),
      );
    },
  );

  test('subscription sample videos have distinct playback sources', () {
    final videos = [
      for (final channel in kSubscribedChannels) ...channel.videos,
    ];

    expect(videos, hasLength(14));
    expect(videos.map((video) => video.videoUrl).toSet(), hasLength(14));
  });
}
