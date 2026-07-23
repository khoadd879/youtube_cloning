import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_catalog_provider.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/video_card.dart';

class PlaylistDetailScreen extends ConsumerWidget {
  const PlaylistDetailScreen({
    super.key,
    required this.playlistId,
    required this.onOpenVideo,
  });

  final String playlistId;
  final Future<void> Function(Video) onOpenVideo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistProvider);
    final matches = playlists.where((item) => item.id == playlistId);
    if (matches.isEmpty) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: Text('Playlist không còn tồn tại.')),
        ),
      );
    }

    final playlist = matches.first;
    final catalog = ref.watch(videoCatalogProvider);
    final videosById = <String, Video>{
      for (final video in catalog) video.id: video,
      for (final video in playlist.savedVideos) video.id: video,
    };
    var isRecovering = false;
    Object? recoveryError;

    for (final id in playlist.videoIds) {
      if (videosById.containsKey(id) || !id.startsWith('archive-')) continue;
      final remoteVideo = ref.watch(archiveVideoByIdProvider(id));
      remoteVideo.when(
        data: (video) {
          if (video != null) videosById[id] = video;
        },
        loading: () => isRecovering = true,
        error: (error, _) => recoveryError ??= error,
      );
    }
    final videos = playlist.videoIds
        .map((id) => videosById[id])
        .whereType<Video>()
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(playlist.name)),
      body: _buildBody(
        ref,
        videoIds: playlist.videoIds,
        videos: videos,
        isRecovering: isRecovering,
        recoveryError: recoveryError,
      ),
    );
  }

  Widget _buildBody(
    WidgetRef ref, {
    required List<String> videoIds,
    required List<Video> videos,
    required bool isRecovering,
    required Object? recoveryError,
  }) {
    if (videoIds.isEmpty) {
      return const _PlaylistMessage(
        icon: Icons.playlist_add_outlined,
        message: 'Playlist này chưa có video. Hãy lưu video để xem tại đây.',
      );
    }

    if (videos.isEmpty && isRecovering) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFFF0033)),
            SizedBox(height: 14),
            Text('Đang tải lại video đã lưu…'),
          ],
        ),
      );
    }

    if (videos.isEmpty && recoveryError != null) {
      return _PlaylistMessage(
        icon: Icons.cloud_off_outlined,
        message: 'Không thể tải lại video đã lưu. Hãy kiểm tra kết nối mạng.',
        action: FilledButton.icon(
          onPressed: () {
            for (final id in videoIds.where(
              (id) => id.startsWith('archive-'),
            )) {
              ref.invalidate(archiveVideoByIdProvider(id));
            }
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Thử lại'),
        ),
      );
    }

    if (videos.isEmpty) {
      return const _PlaylistMessage(
        icon: Icons.video_library_outlined,
        message:
            'Không tìm thấy dữ liệu của video đã lưu. Hãy xóa video khỏi playlist rồi lưu lại.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: videos.length + (isRecovering ? 1 : 0),
      itemBuilder: (_, index) {
        if (isRecovering && index == 0) {
          return const LinearProgressIndicator(
            minHeight: 2,
            color: Color(0xFFFF0033),
          );
        }
        final videoIndex = index - (isRecovering ? 1 : 0);
        return VideoCard(video: videos[videoIndex], onOpenVideo: onOpenVideo);
      },
    );
  }
}

class _PlaylistMessage extends StatelessWidget {
  const _PlaylistMessage({
    required this.icon,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
