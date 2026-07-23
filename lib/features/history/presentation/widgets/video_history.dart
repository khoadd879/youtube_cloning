import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/domain/entities/video_history.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';

class VideoHistoryView extends ConsumerWidget {
  final VideoHistory item;
  final Future<void> Function(Video) onOpenVideo;
  const VideoHistoryView({
    super.key,
    required this.item,
    required this.onOpenVideo,
  });

  Video get _video => item.video;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => onOpenVideo(_video),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 160,
              child: _Thumb(video: _video, progress: item.progress),
            ),
            const SizedBox(width: 12),
            Expanded(child: _Meta(item: item)),
            // Nút xóa mục này khỏi lịch sử.
            IconButton(
              icon: Icon(
                Icons.close,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                size: 20,
              ),
              tooltip: 'Xóa khỏi lịch sử',
              onPressed: () {
                ref.read(historyProvider.notifier).remove(_video.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final Video video;
  final double progress;
  const _Thumb({required this.video, required this.progress});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              video.thumbnailUrl,
              fit: BoxFit.cover,
              loadingBuilder: (c, child, p) =>
                  p == null ? child : Container(color: Colors.grey.shade200),
              errorBuilder: (c, e, s) => Container(color: Colors.grey.shade300),
            ),
          ),
          // duration ở góc phải dưới
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              color: Colors.black.withValues(alpha: 0.75),
              child: Text(
                Format.compactDuration(video.duration),
                style: const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
          // progress bar đỏ dưới thumb (chỉ khi progress > 0)
          if (progress > 0)
            Align(
              alignment: Alignment.bottomCenter,
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                minHeight: 3,
                backgroundColor: Colors.transparent,
                valueColor: const AlwaysStoppedAnimation(Colors.red),
              ),
            ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  final VideoHistory item;
  const _Meta({required this.item});

  @override
  Widget build(BuildContext context) {
    final v = item.video;
    final metaColor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          v.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onSurface,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          v.channelName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 12, color: metaColor),
        ),
        Text(
          '${Format.compactNumber(v.viewCount)} lượt xem',
          maxLines: 1,
          style: TextStyle(fontSize: 12, color: metaColor),
        ),
        // Hiện % nếu có progress (giống "0:23 / 5:00")
        if (item.progress > 0) ...[
          const SizedBox(height: 2),
          Text(
            '${item.progressLabel} • đã xem ${item.progressPercent}%',
            maxLines: 1,
            style: TextStyle(fontSize: 11, color: metaColor),
          ),
        ],
      ],
    );
  }
}
