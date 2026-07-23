import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('read, dismissed and channel notification state is persisted', () async {
    final notifier = NotificationsNotifier();

    await notifier.markRead('notification-1');
    await notifier.dismiss('notification-2');
    final enabled = await notifier.toggleChannelNotifications('Flutter Dev');

    expect(enabled, isFalse);
    expect(notifier.state.isRead('notification-1'), isTrue);
    expect(notifier.state.dismissedIds, contains('notification-2'));
    expect(notifier.state.notificationsEnabledFor('Flutter Dev'), isFalse);

    final restored = NotificationsNotifier();
    await pumpEventQueue();
    expect(restored.state.isRead('notification-1'), isTrue);
    expect(restored.state.dismissedIds, contains('notification-2'));
    expect(restored.state.notificationsEnabledFor('Flutter Dev'), isFalse);

    notifier.dispose();
    restored.dispose();
  });

  test(
    'notifications and unread count come from subscribed channel videos',
    () async {
      final video = kSampleVideos.firstWhere(
        (item) => item.kind == VideoKind.video,
      );
      final container = ProviderContainer(
        overrides: [
          subscribedChannelsProvider.overrideWith(
            (ref) => SubscribedChannelsNotifier(
              initialSubscriptions: {video.channelName},
            ),
          ),
          homeFeedProvider.overrideWith((ref) async => [video]),
          shortsFeedProvider.overrideWith((ref) async => const <Video>[]),
        ],
      );
      addTearDown(container.dispose);

      await container.read(homeFeedProvider.future);
      final notifications = container.read(appNotificationsProvider);

      expect(notifications, hasLength(1));
      expect(notifications.single.video.id, video.id);
      expect(container.read(unreadNotificationCountProvider), 1);

      await container
          .read(notificationsProvider.notifier)
          .markRead(notifications.single.id);
      expect(container.read(unreadNotificationCountProvider), 0);
    },
  );
}
