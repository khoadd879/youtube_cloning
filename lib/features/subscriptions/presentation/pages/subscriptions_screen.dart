import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/subscriptions/domain/entities/channel.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/features/player/presentation/widgets/mini_player_scope.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/save_to_playlist_sheet.dart';

enum _SubFilter { all, today, watched, unwatched }

enum _SubscriptionVideoAction { save, notInterested }

class SubscriptionsScreen extends ConsumerStatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  ConsumerState<SubscriptionsScreen> createState() =>
      _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends ConsumerState<SubscriptionsScreen> {
  _SubFilter _filter = _SubFilter.all;
  // null = xem tất cả kênh; khác null = lọc theo kênh đang chọn.
  Channel? _channelFilter;
  final Set<String> _hiddenVideoIds = {};

  List<Video> _applyFilter(List<Video> all, Set<String> watchedVideoIds) {
    final byChannel = _channelFilter == null
        ? all
        : all
              .where((video) => video.channelName == _channelFilter!.name)
              .toList();
    switch (_filter) {
      case _SubFilter.today:
        return byChannel.where((video) => _isToday(video.publishedAt)).toList();
      case _SubFilter.watched:
        return byChannel
            .where((video) => watchedVideoIds.contains(video.id))
            .toList();
      case _SubFilter.unwatched:
        return byChannel
            .where((video) => !watchedVideoIds.contains(video.id))
            .toList();
      case _SubFilter.all:
        return byChannel;
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();
    return local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
  }

  Future<void> _refreshFeed() async {
    ref.invalidate(homeFeedProvider);
    ref.invalidate(shortsFeedProvider);
    try {
      await Future.wait([
        ref.read(homeFeedProvider.future),
        ref.read(shortsFeedProvider.future),
      ]);
    } catch (_) {
      // Trạng thái lỗi được hiển thị ngay trong màn hình.
    }
  }

  @override
  Widget build(BuildContext context) {
    final channels = ref.watch(activeSubscribedChannelsProvider);
    final subscribedNames = ref.watch(subscribedChannelsProvider);
    final homeFeed = ref.watch(homeFeedProvider);
    final shortsFeed = ref.watch(shortsFeedProvider);
    final watchedVideoIds = ref.watch(
      historyProvider.select(
        (history) => history.map((item) => item.video.id).toSet(),
      ),
    );
    if (_channelFilter != null &&
        !channels.any((channel) => channel.name == _channelFilter!.name)) {
      _channelFilter = null;
    }

    if (channels.isEmpty) {
      if (homeFeed.isLoading || shortsFeed.isLoading) {
        return const SafeArea(
          child: Center(
            child: CircularProgressIndicator(color: Color(0xFFFF0033)),
          ),
        );
      }

      final error = homeFeed.error ?? shortsFeed.error;
      if (error != null) {
        return SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 44),
                  const SizedBox(height: 12),
                  Text('$error', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _refreshFeed,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      return SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              subscribedNames.isEmpty
                  ? 'Bạn chưa đăng ký kênh nào.\nHãy đăng ký một kênh từ Home hoặc Shorts.'
                  : 'Chưa có video mới từ các kênh bạn đăng ký.\nHãy kéo xuống để làm mới feed.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final feedVideos = [
      for (final channel in channels)
        for (final video in channel.videos)
          if (!_hiddenVideoIds.contains(video.id)) video,
    ]..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
    final visible = _applyFilter(feedVideos, watchedVideoIds);

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: const Color(0xFFFF0033),
        onRefresh: _refreshFeed,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _buildChannelStrip(channels, watchedVideoIds),
            ),
            const SliverToBoxAdapter(child: Divider(height: 1)),
            SliverPersistentHeader(
              pinned: true,
              delegate: _FilterChipsHeader(
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
            ),
            if (visible.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      'Không có video trong bộ lọc này',
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.grey.shade400
                            : Colors.grey,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final video = visible[index];
                  return _SubscriptionVideoTile(
                    video: video,
                    watched: watchedVideoIds.contains(video.id),
                    onTap: () => MiniPlayerScope.of(context)(video),
                    onAction: (action) {
                      switch (action) {
                        case _SubscriptionVideoAction.save:
                          showSaveToPlaylistSheet(context, video);
                        case _SubscriptionVideoAction.notInterested:
                          setState(() => _hiddenVideoIds.add(video.id));
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChannelStrip(
    List<Channel> channels,
    Set<String> watchedVideoIds,
  ) {
    return SizedBox(
      height: 96,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: channels.length,
        itemBuilder: (context, index) {
          final Channel ch = channels[index];
          final isSelected = _channelFilter?.name == ch.name;
          final hasUnwatched = ch.videos.any(
            (video) => !watchedVideoIds.contains(video.id),
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: InkWell(
              onTap: () => setState(() {
                _channelFilter = isSelected ? null : ch;
              }),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: isSelected
                              ? (Theme.of(context).brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black)
                              : null,
                          child: CircleAvatar(
                            radius: isSelected ? 24 : 26,
                            child: NetworkAvatar(
                              url: ch.avatarUrl,
                              radius: isSelected ? 24 : 26,
                              semanticLabel: ch.name,
                            ),
                          ),
                        ),
                        if (hasUnwatched)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 16,
                              height: 16,
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      Theme.of(context).brightness ==
                                          Brightness.dark
                                      ? Colors.black
                                      : Colors.white,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 72,
                    child: Text(
                      ch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilterChipsHeader extends SliverPersistentHeaderDelegate {
  final _SubFilter selected;
  final ValueChanged<_SubFilter> onSelected;
  _FilterChipsHeader({required this.selected, required this.onSelected});

  static const _options = [
    (_SubFilter.all, 'Tất cả'),
    (_SubFilter.today, 'Hôm nay'),
    (_SubFilter.watched, 'Đã xem'),
    (_SubFilter.unwatched, 'Chưa xem'),
  ];

  @override
  double get minExtent => 48;
  @override
  double get maxExtent => 48;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.black
          : Colors.white,
      alignment: Alignment.center,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (value, label) = _options[i];
          final isSelected = value == selected;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final selectedBg = isDark ? Colors.white : Colors.black;
          final selectedFg = isDark ? Colors.black : Colors.white;
          final unselectedBg = isDark
              ? Colors.grey.shade800
              : Colors.grey.shade100;
          final unselectedFg = isDark ? Colors.white : Colors.black;
          return Center(
            child: ChoiceChip(
              label: Text(label, textAlign: TextAlign.center),
              selected: isSelected,
              onSelected: (_) => onSelected(value),
              selectedColor: selectedBg,
              backgroundColor: unselectedBg,
              labelStyle: TextStyle(
                color: isSelected ? selectedFg : unselectedFg,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(
                  color: isSelected
                      ? selectedBg
                      : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                ),
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _FilterChipsHeader oldDelegate) =>
      oldDelegate.selected != selected;
}

class _SubscriptionVideoTile extends StatelessWidget {
  final Video video;
  final bool watched;
  final VoidCallback onTap;
  final ValueChanged<_SubscriptionVideoAction> onAction;
  const _SubscriptionVideoTile({
    required this.video,
    required this.watched,
    required this.onTap,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = watched
        ? (isDark ? Colors.grey.shade500 : Colors.grey.shade600)
        : (isDark ? Colors.white : Colors.black);
    final metaColor = isDark ? Colors.grey.shade400 : Colors.grey.shade700;
    final placeholderColor = isDark
        ? Colors.grey.shade800
        : Colors.grey.shade200;
    final placeholderErrColor = isDark
        ? Colors.grey.shade700
        : Colors.grey.shade300;

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  video.thumbnailUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (c, child, p) =>
                      p == null ? child : Container(color: placeholderColor),
                  errorBuilder: (c, e, s) =>
                      Container(color: placeholderErrColor),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      Format.compactDuration(video.duration),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                // Progress bar nếu đã xem một phần
                if (watched)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(height: 3, color: Colors.red),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NetworkAvatar(
                  url: video.channelAvatarUrl,
                  radius: 16,
                  semanticLabel: video.channelName,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.3,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${video.channelName} • ${Format.compactNumber(video.viewCount)} lượt xem • ${Format.timeAgo(video.publishedAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: metaColor),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<_SubscriptionVideoAction>(
                  tooltip: 'Tùy chọn video',
                  icon: Icon(Icons.more_vert, size: 20, color: metaColor),
                  onSelected: onAction,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _SubscriptionVideoAction.save,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.bookmark_outline),
                        title: Text('Lưu vào danh sách phát'),
                      ),
                    ),
                    PopupMenuItem(
                      value: _SubscriptionVideoAction.notInterested,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.not_interested_outlined),
                        title: Text('Không quan tâm'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
