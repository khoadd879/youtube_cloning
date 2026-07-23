import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/library/presentation/providers/favorite_videos_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_collections_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/features/player/presentation/widgets/mini_player_scope.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/save_to_playlist_sheet.dart';

class VideoCard extends ConsumerWidget {
  const VideoCard({
    super.key,
    required this.video,
    this.onOpenVideo,
    this.onDelete,
  });

  final Video video;
  final Future<void> Function(Video)? onOpenVideo;
  final Future<void> Function()? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(
      favoriteVideosProvider.select((ids) => ids.contains(video.id)),
    );
    final isInWatchLater = ref.watch(
      watchLaterProvider.select((ids) => ids.contains(video.id)),
    );
    final theme = Theme.of(context);
    final metaColor = theme.colorScheme.onSurfaceVariant;

    return RepaintBoundary(
      child: InkWell(
        onTap: () => (onOpenVideo ?? MiniPlayerScope.of(context)).call(video),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _VideoThumbnail(video: video),
              const SizedBox(height: 11),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NetworkAvatar(
                    url: video.channelAvatarUrl,
                    radius: 21,
                    semanticLabel: video.channelName,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _metadata,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.3,
                            color: metaColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 2),
                  IconButton(
                    tooltip: isFavorite
                        ? 'Bỏ khỏi video yêu thích'
                        : 'Thêm vào video yêu thích',
                    onPressed: () => ref
                        .read(favoriteVideosProvider.notifier)
                        .toggle(video.id),
                    icon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        key: ValueKey(isFavorite),
                        color: isFavorite ? const Color(0xFFFF0033) : metaColor,
                        size: 21,
                      ),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  PopupMenuButton<_VideoMenuAction>(
                    tooltip: 'Tùy chọn video',
                    position: PopupMenuPosition.under,
                    icon: Icon(Icons.more_vert, size: 21, color: metaColor),
                    onSelected: (action) async {
                      switch (action) {
                        case _VideoMenuAction.saveToPlaylist:
                          showSaveToPlaylistSheet(context, video);
                        case _VideoMenuAction.watchLater:
                          await ref
                              .read(watchLaterProvider.notifier)
                              .toggle(video.id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  isInWatchLater
                                      ? 'Đã xóa khỏi Xem sau.'
                                      : 'Đã thêm vào Xem sau.',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                        case _VideoMenuAction.delete:
                          await onDelete?.call();
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: _VideoMenuAction.saveToPlaylist,
                        child: Row(
                          children: [
                            Icon(Icons.bookmark_outline),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Lưu vào danh sách phát',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: _VideoMenuAction.watchLater,
                        child: Row(
                          children: [
                            Icon(
                              isInWatchLater
                                  ? Icons.watch_later
                                  : Icons.watch_later_outlined,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isInWatchLater
                                    ? 'Xóa khỏi Xem sau'
                                    : 'Lưu vào Xem sau',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (onDelete != null)
                        const PopupMenuItem(
                          value: _VideoMenuAction.delete,
                          child: Row(
                            children: [
                              Icon(Icons.delete_outline, color: Colors.red),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Xóa video',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _metadata {
    if (video.isLive) {
      return '${video.channelName} • ${Format.compactNumber(video.viewCount)} người đang xem';
    }
    return '${video.channelName} • ${Format.compactNumber(video.viewCount)} lượt xem';
  }
}

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.video});

  final Video video;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final placeholder = isDark ? Colors.grey.shade900 : Colors.grey.shade200;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              video.thumbnailUrl,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, _) => AnimatedOpacity(
                opacity: frame == null ? 0 : 1,
                duration: const Duration(milliseconds: 280),
                child: child,
              ),
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return ColoredBox(
                  color: placeholder,
                  child: Center(
                    child: SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDark ? Colors.white38 : Colors.black26,
                      ),
                    ),
                  ),
                );
              },
              errorBuilder: (_, _, _) => ColoredBox(
                color: placeholder,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 38,
                  color: isDark ? Colors.white38 : Colors.black26,
                ),
              ),
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: video.isLive
                  ? const _LiveBadge()
                  : _DurationBadge(duration: video.duration),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationBadge extends StatelessWidget {
  const _DurationBadge({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        Format.compactDuration(duration),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFE00020),
        borderRadius: BorderRadius.circular(5),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.sensors, color: Colors.white, size: 13),
          SizedBox(width: 3),
          Text(
            'TRỰC TIẾP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

enum _VideoMenuAction { saveToPlaylist, watchLater, delete }
