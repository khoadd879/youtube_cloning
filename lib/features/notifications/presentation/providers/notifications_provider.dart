import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/notifications/domain/entities/app_notification.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';

class NotificationState {
  const NotificationState({
    this.readIds = const {},
    this.dismissedIds = const {},
    this.mutedChannels = const {},
  });

  final Set<String> readIds;
  final Set<String> dismissedIds;
  final Set<String> mutedChannels;

  NotificationState copyWith({
    Set<String>? readIds,
    Set<String>? dismissedIds,
    Set<String>? mutedChannels,
  }) {
    return NotificationState(
      readIds: readIds ?? this.readIds,
      dismissedIds: dismissedIds ?? this.dismissedIds,
      mutedChannels: mutedChannels ?? this.mutedChannels,
    );
  }

  bool isRead(String notificationId) => readIds.contains(notificationId);

  bool notificationsEnabledFor(String channelName) =>
      !mutedChannels.contains(channelName);
}

class NotificationsNotifier extends StateNotifier<NotificationState> {
  NotificationsNotifier() : super(const NotificationState()) {
    _load();
  }

  static const _readStorageKey = 'notification_read_ids_v1';
  static const _dismissedStorageKey = 'notification_dismissed_ids_v1';
  static const _mutedChannelsStorageKey = 'notification_muted_channels_v1';
  int _localChanges = 0;

  Future<void> _load() async {
    final revision = _localChanges;
    final preferences = await SharedPreferences.getInstance();
    if (revision != _localChanges) return;
    state = NotificationState(
      readIds: (preferences.getStringList(_readStorageKey) ?? const []).toSet(),
      dismissedIds:
          (preferences.getStringList(_dismissedStorageKey) ?? const []).toSet(),
      mutedChannels:
          (preferences.getStringList(_mutedChannelsStorageKey) ?? const [])
              .toSet(),
    );
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setStringList(_readStorageKey, state.readIds.toList()),
      preferences.setStringList(
        _dismissedStorageKey,
        state.dismissedIds.toList(),
      ),
      preferences.setStringList(
        _mutedChannelsStorageKey,
        state.mutedChannels.toList(),
      ),
    ]);
  }

  Future<void> markRead(String notificationId) async {
    if (state.readIds.contains(notificationId)) return;
    _localChanges++;
    state = state.copyWith(readIds: {...state.readIds, notificationId});
    await _save();
  }

  Future<void> markUnread(String notificationId) async {
    if (!state.readIds.contains(notificationId)) return;
    _localChanges++;
    state = state.copyWith(readIds: {...state.readIds}..remove(notificationId));
    await _save();
  }

  Future<void> markAllRead(Iterable<String> notificationIds) async {
    final updated = {...state.readIds, ...notificationIds};
    if (updated.length == state.readIds.length) return;
    _localChanges++;
    state = state.copyWith(readIds: updated);
    await _save();
  }

  Future<void> dismiss(String notificationId) async {
    if (state.dismissedIds.contains(notificationId)) return;
    _localChanges++;
    state = state.copyWith(
      dismissedIds: {...state.dismissedIds, notificationId},
    );
    await _save();
  }

  Future<bool> toggleChannelNotifications(String channelName) async {
    _localChanges++;
    final mutedChannels = {...state.mutedChannels};
    final enabled = mutedChannels.remove(channelName);
    if (!enabled) mutedChannels.add(channelName);
    state = state.copyWith(mutedChannels: mutedChannels);
    await _save();
    return enabled;
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, NotificationState>((ref) {
      return NotificationsNotifier();
    });

final appNotificationsProvider = Provider<List<AppNotification>>((ref) {
  final channels = ref.watch(activeSubscribedChannelsProvider);
  final settings = ref.watch(notificationsProvider);
  final notifications = <AppNotification>[];

  for (final channel in channels) {
    if (!settings.notificationsEnabledFor(channel.name)) continue;
    for (final video in channel.videos) {
      final id = 'new-video-${video.id}';
      if (settings.dismissedIds.contains(id)) continue;
      notifications.add(
        AppNotification(
          id: id,
          type: AppNotificationType.newVideo,
          title: '${video.channelName} đã đăng video mới',
          message: video.title,
          createdAt: video.publishedAt,
          video: video,
        ),
      );
    }
  }

  notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return notifications.take(40).toList(growable: false);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(appNotificationsProvider);
  final readIds = ref.watch(
    notificationsProvider.select((state) => state.readIds),
  );
  return notifications
      .where((notification) => !readIds.contains(notification.id))
      .length;
});
