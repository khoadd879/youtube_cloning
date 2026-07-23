import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/notifications/domain/entities/app_notification.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';

enum _NotificationFilter { all, unread }

enum _NotificationAction { markRead, markUnread, dismiss }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key, required this.onOpenVideo});

  final Future<void> Function(Video video) onOpenVideo;

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  _NotificationFilter _filter = _NotificationFilter.all;

  Future<void> _refresh() async {
    ref.invalidate(homeFeedProvider);
    ref.invalidate(shortsFeedProvider);
    try {
      await Future.wait([
        ref.read(homeFeedProvider.future),
        ref.read(shortsFeedProvider.future),
      ]);
    } catch (_) {
      // Hai feed tự hiển thị lại trạng thái mới khi người dùng quay về.
    }
  }

  Future<void> _openNotification(AppNotification notification) async {
    await ref.read(notificationsProvider.notifier).markRead(notification.id);
    if (!mounted) return;
    await widget.onOpenVideo(notification.video);
  }

  Future<void> _handleAction(
    AppNotification notification,
    _NotificationAction action,
  ) async {
    final notifier = ref.read(notificationsProvider.notifier);
    switch (action) {
      case _NotificationAction.markRead:
        await notifier.markRead(notification.id);
      case _NotificationAction.markUnread:
        await notifier.markUnread(notification.id);
      case _NotificationAction.dismiss:
        await notifier.dismiss(notification.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(appNotificationsProvider);
    final notificationState = ref.watch(notificationsProvider);
    final subscribedChannels = ref.watch(subscribedChannelsProvider);
    final homeFeed = ref.watch(homeFeedProvider);
    final shortsFeed = ref.watch(shortsFeedProvider);
    final unreadCount = notifications
        .where((item) => !notificationState.isRead(item.id))
        .length;
    final visible = _filter == _NotificationFilter.unread
        ? notifications
              .where((item) => !notificationState.isRead(item.id))
              .toList()
        : notifications;
    final feedLoading =
        subscribedChannels.isNotEmpty &&
        notifications.isEmpty &&
        (homeFeed.isLoading || shortsFeed.isLoading);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thông báo',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          if (unreadCount > 0)
            IconButton(
              tooltip: 'Đánh dấu tất cả là đã đọc',
              onPressed: () => ref
                  .read(notificationsProvider.notifier)
                  .markAllRead(notifications.map((item) => item.id)),
              icon: const Icon(Icons.done_all),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(unreadCount),
          const Divider(height: 1),
          Expanded(
            child: feedLoading
                ? const Center(child: CircularProgressIndicator())
                : visible.isEmpty
                ? _buildEmptyState(
                    hasSubscriptions: subscribedChannels.isNotEmpty,
                    showingUnread: _filter == _NotificationFilter.unread,
                  )
                : RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: visible.length,
                      itemBuilder: (context, index) {
                        final notification = visible[index];
                        return _NotificationTile(
                          key: ValueKey(notification.id),
                          notification: notification,
                          isRead: notificationState.isRead(notification.id),
                          onTap: () => _openNotification(notification),
                          onDismissed: () => ref
                              .read(notificationsProvider.notifier)
                              .dismiss(notification.id),
                          onAction: (action) =>
                              _handleAction(notification, action),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(int unreadCount) {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          ChoiceChip(
            label: const Text('Tất cả'),
            selected: _filter == _NotificationFilter.all,
            onSelected: (_) =>
                setState(() => _filter = _NotificationFilter.all),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: Text('Chưa đọc ($unreadCount)'),
            selected: _filter == _NotificationFilter.unread,
            onSelected: (_) =>
                setState(() => _filter = _NotificationFilter.unread),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required bool hasSubscriptions,
    required bool showingUnread,
  }) {
    final colors = Theme.of(context).colorScheme;
    final message = showingUnread
        ? 'Bạn đã đọc tất cả thông báo.'
        : hasSubscriptions
        ? 'Chưa có thông báo mới từ các kênh bạn theo dõi.'
        : 'Đăng ký một kênh để nhận thông báo video mới tại đây.';
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.58,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        showingUnread
                            ? Icons.done_all
                            : Icons.notifications_none,
                        size: 36,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    super.key,
    required this.notification,
    required this.isRead,
    required this.onTap,
    required this.onDismissed,
    required this.onAction,
  });

  final AppNotification notification;
  final bool isRead;
  final VoidCallback onTap;
  final VoidCallback onDismissed;
  final ValueChanged<_NotificationAction> onAction;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('dismiss-${notification.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed(),
      background: ColoredBox(
        color: colors.errorContainer,
        child: Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Icon(Icons.delete_outline, color: colors.onErrorContainer),
          ),
        ),
      ),
      child: Material(
        color: isRead
            ? colors.surface
            : colors.primaryContainer.withValues(alpha: 0.22),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 44,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      NetworkAvatar(
                        url: notification.video.channelAvatarUrl,
                        radius: 20,
                        semanticLabel: notification.video.channelName,
                      ),
                      if (!isRead)
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.surface,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.3,
                          fontWeight: isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        notification.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        Format.timeAgo(notification.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    notification.video.thumbnailUrl,
                    width: 104,
                    height: 59,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: colors.surfaceContainerHighest,
                      child: SizedBox(
                        width: 104,
                        height: 59,
                        child: Icon(
                          Icons.ondemand_video_outlined,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                PopupMenuButton<_NotificationAction>(
                  tooltip: 'Tùy chọn thông báo',
                  onSelected: onAction,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: isRead
                          ? _NotificationAction.markUnread
                          : _NotificationAction.markRead,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(
                          isRead ? Icons.mark_email_unread : Icons.done,
                        ),
                        title: Text(
                          isRead ? 'Đánh dấu chưa đọc' : 'Đánh dấu đã đọc',
                        ),
                      ),
                    ),
                    const PopupMenuItem(
                      value: _NotificationAction.dismiss,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.notifications_off_outlined),
                        title: Text('Ẩn thông báo này'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
