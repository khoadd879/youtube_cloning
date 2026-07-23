import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/app/app.dart';
import 'package:youtube_clone/features/subscriptions/data/fixtures/subscribed_channels.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';

ProviderScope _testApp() {
  final subscriptionVideos = [
    for (final channel in kSubscribedChannels) ...channel.videos,
  ];
  return ProviderScope(
    overrides: [
      homeFeedProvider.overrideWith((ref) async => subscriptionVideos),
      shortsFeedProvider.overrideWith((ref) async => const []),
      subscribedChannelsProvider.overrideWith(
        (ref) => SubscribedChannelsNotifier(
          initialSubscriptions: {
            for (final channel in kSubscribedChannels) channel.name,
          },
        ),
      ),
    ],
    child: const YoutubeCloneApp(),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Subs filters by channel and opens the selected video', (
    tester,
  ) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Subs'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flutter Tips VN'));
    await tester.pumpAndSettle();
    expect(find.text('Widget cơ bản mà dân Flutter phải biết'), findsOneWidget);
    expect(find.text('Phở bò chuẩn vị Hà Nội tại nhà'), findsNothing);

    final flutterVideo = find.text('Widget cơ bản mà dân Flutter phải biết');
    await tester.ensureVisible(flutterVideo);
    await tester.pumpAndSettle();
    await tester.tap(flutterVideo);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('detail-thumbnail-f1')), findsOneWidget);
    expect(find.text('Subscribed'), findsOneWidget);
  });

  testWidgets('unsubscribing removes the channel from Subs', (tester) async {
    await tester.pumpWidget(_testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Subs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Flutter Tips VN'));
    await tester.pumpAndSettle();
    final flutterVideo = find.text('Widget cơ bản mà dân Flutter phải biết');
    await tester.ensureVisible(flutterVideo);
    await tester.pumpAndSettle();
    await tester.tap(flutterVideo);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Subscribed'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Flutter Tips VN'), findsNothing);
    expect(find.text('Widget cơ bản mà dân Flutter phải biết'), findsNothing);
  });
}
