import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:youtube_clone/features/subscriptions/data/fixtures/subscribed_channels.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/subscriptions/domain/entities/channel.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';

/// StateNotifier quản lý tập tên kênh đã subscribe.
///
/// [Video] hiện có `channelName` nhưng chưa có `channelId`, vì vậy dùng tên kênh
/// làm khóa thống nhất cho Home, Shorts, Video detail và tab Subscriptions.
class SubscribedChannelsNotifier extends StateNotifier<Set<String>> {
  static const _storageKey = 'subscribed_channel_ids_v1';

  SubscribedChannelsNotifier({Set<String>? initialSubscriptions})
    : super(initialSubscriptions ?? const {}) {
    if (initialSubscriptions == null) _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_storageKey);
    if (list == null) {
      await _save();
      return;
    }

    // Dữ liệu phiên bản cũ lưu channelId (ví dụ `ch_flutter`). Chuyển sang
    // channelName một lần để các màn hình dùng chung đúng một loại khóa.
    final legacySampleNames = {
      for (final channel in kAvailableChannels) channel.name,
    };
    state = {for (final value in list) _channelNameFromStoredValue(value)}
      ..removeWhere(legacySampleNames.contains);
    await _save();
  }

  String _channelNameFromStoredValue(String value) {
    for (final channel in kAvailableChannels) {
      if (channel.id == value) return channel.name;
    }
    return value;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, state.toList());
  }

  /// Đăng ký kênh.
  Future<void> subscribe(String channelName) async {
    state = {...state, channelName};
    await _save();
  }

  /// Hủy đăng ký kênh.
  Future<void> unsubscribe(String channelName) async {
    state = {...state}..remove(channelName);
    await _save();
  }

  /// Toggle: đã sub thì hủy, chưa thì sub.
  Future<void> toggle(String channelName) async {
    if (state.contains(channelName)) {
      await unsubscribe(channelName);
    } else {
      await subscribe(channelName);
    }
  }
}

final subscribedChannelsProvider =
    StateNotifierProvider<SubscribedChannelsNotifier, Set<String>>((ref) {
      return SubscribedChannelsNotifier();
    });

/// Ghép kênh Subscriptions từ chính feed động đang dùng ở Home/Shorts.
/// Vì vậy thumbnail, metadata và URL phát của tile Subs luôn là cùng một video.
final activeSubscribedChannelsProvider = Provider<List<Channel>>((ref) {
  final names = ref.watch(subscribedChannelsProvider);
  final createdVideos = ref.watch(
    createdContentProvider.select((state) => state.videos),
  );
  final homeVideos = ref.watch(homeFeedProvider).asData?.value ?? const [];
  final shortVideos = ref.watch(shortsFeedProvider).asData?.value ?? const [];
  final videosById = <String, Video>{};

  for (final video in [...createdVideos, ...homeVideos, ...shortVideos]) {
    if (names.contains(video.channelName)) videosById[video.id] = video;
  }

  final videosByChannel = <String, List<Video>>{};
  for (final video in videosById.values) {
    videosByChannel.putIfAbsent(video.channelName, () => []).add(video);
  }

  return [
    for (final entry in videosByChannel.entries)
      Channel(
        id: 'feed-${entry.value.first.id}',
        name: entry.key,
        handle: _channelHandle(entry.key),
        avatarUrl: entry.value.first.channelAvatarUrl,
        videos: entry.value
          ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt)),
      ),
  ]..sort((a, b) {
    final aDate = a.videos.first.publishedAt;
    final bDate = b.videos.first.publishedAt;
    return bDate.compareTo(aDate);
  });
});

String _channelHandle(String name) {
  final normalized = name
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  return '@${normalized.isEmpty ? 'channel' : normalized}';
}
