import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/favorite_videos_provider.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_catalog_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_collections_provider.dart';
import 'package:youtube_clone/features/history/presentation/pages/history_screen.dart';
import 'package:youtube_clone/features/playlists/presentation/pages/playlist_screen.dart';
import 'package:youtube_clone/features/playlists/presentation/pages/playlist_detail_screen.dart';
import 'package:youtube_clone/features/library/presentation/pages/video_collection_screen.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/features/player/presentation/widgets/mini_player_scope.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';

class AccountScreen extends ConsumerWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lấy danh sách videoId yêu thích.
    final favIds = ref.watch(favoriteVideosProvider);
    final createdState = ref.watch(createdContentProvider);
    final history = ref.watch(historyProvider);
    final playlists = ref.watch(playlistProvider);
    final catalog = ref.watch(videoCatalogProvider);
    final watchLaterIds = ref.watch(watchLaterProvider);
    final downloadedIds = ref.watch(downloadedVideosProvider);
    final favVideos = videosForIds(favIds, catalog);
    final watchLaterVideos = videosForIds(watchLaterIds, catalog);
    final downloadedVideos = videosForIds(downloadedIds, catalog);
    final openVideo = MiniPlayerScope.of(context);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final metaColor = isDark ? Colors.grey.shade400 : Colors.grey.shade700;

    return SafeArea(
      bottom: false,
      child: ListView(
        children: [
          const SizedBox(height: 16),
          // Avatar tròn lớn + tên + email — giống tab "You" trong YT mobile
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                const NetworkAvatar(
                  url: 'https://picsum.photos/seed/me/200',
                  radius: 28,
                  semanticLabel: 'Khoa Nguyễn',
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Khoa Nguyễn',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@khoa_nguyen',
                        style: TextStyle(fontSize: 12, color: metaColor),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _openCollection(
                          context,
                          title: 'Video của bạn',
                          videos: createdState.videos,
                          onOpenVideo: openVideo,
                          onDeleteVideo: (video) =>
                              _deleteCreatedVideo(context, ref, video),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            'Xem kênh của bạn',
                            style: TextStyle(
                              fontSize: 13,
                              color: metaColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Mã QR của kênh',
                  icon: const Icon(Icons.qr_code),
                  onPressed: () => _showChannelQr(context),
                ),
                IconButton(
                  tooltip: 'Chuyển tài khoản',
                  icon: const Icon(Icons.switch_account),
                  onPressed: () => _showAccountSwitcher(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),

          // Section: Lịch sử xem — bấm header → mở HistoryScreen.
          _SectionHeader(
            title: 'Lịch sử xem',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoryScreen(onOpenVideo: openVideo),
              ),
            ),
          ),
          if (history.isEmpty)
            const _EmptySectionMessage('Chưa có lịch sử xem.')
          else
            _HorizontalVideoStrip(
              videos: history.map((item) => item.video).take(8).toList(),
              onOpenVideo: openVideo,
              thumbnailBorderRadius: 12,
            ),
          const SizedBox(height: 8),

          if (createdState.posts.isNotEmpty) ...[
            const _SectionHeader(title: 'Bài đăng của bạn'),
            ...createdState.posts.map(
              (post) => _CommunityPostCard(
                text: post.text,
                hasImage: post.imagePath != null,
                visibility: post.visibility.label,
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Section playlist dạng carousel giống tab You của YouTube.
          _PlaylistSectionHeader(
            onViewAll: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlaylistScreen(onOpenVideo: openVideo),
              ),
            ),
            onCreate: () => _createPlaylist(context, ref),
          ),
          _HorizontalPlaylistStrip(
            playlists: playlists.take(8).toList(),
            catalog: catalog,
            onCreate: () => _createPlaylist(context, ref),
            onOpen: (playlist) => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlaylistDetailScreen(
                  playlistId: playlist.id,
                  onOpenVideo: openVideo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ============ VIDEO ĐÃ THÍCH (dùng favorite provider) ============
          _SectionHeader(
            title: 'Video đã thích',
            onTap: () => _openCollection(
              context,
              title: 'Video đã thích',
              videos: favVideos,
              onOpenVideo: openVideo,
            ),
          ),
          if (favVideos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(
                'Chưa có video yêu thích. Bấm ♥ trên video để thêm.',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
            )
          else
            _HorizontalVideoStrip(
              videos: favVideos.take(8).toList(),
              onOpenVideo: openVideo,
            ),
          const SizedBox(height: 8),

          const Divider(height: 24, indent: 16, endIndent: 16),

          // Các action còn lại — vẫn có icon, không chevron.
          _ActionRow(
            icon: Icons.video_library_outlined,
            label: 'Video của bạn',
            showArrow: false,
            onTap: () => _openCollection(
              context,
              title: 'Video của bạn',
              videos: createdState.videos,
              onOpenVideo: openVideo,
              onDeleteVideo: (video) =>
                  _deleteCreatedVideo(context, ref, video),
            ),
          ),
          _ActionRow(
            icon: Icons.watch_later_outlined,
            label: 'Xem sau',
            showArrow: false,
            onTap: () => _openCollection(
              context,
              title: 'Xem sau',
              videos: watchLaterVideos,
              onOpenVideo: openVideo,
              emptyMessage:
                  'Chưa có video Xem sau. Hãy mở menu ⋮ trên video để thêm.',
            ),
          ),
          _ActionRow(
            icon: Icons.thumb_up_outlined,
            label: 'Video đã thích',
            showArrow: false,
            onTap: () => _openCollection(
              context,
              title: 'Video đã thích',
              videos: favVideos,
              onOpenVideo: openVideo,
            ),
          ),
          _ActionRow(
            icon: Icons.download_outlined,
            label: 'Tệp đã tải xuống',
            showArrow: false,
            onTap: () => _openCollection(
              context,
              title: 'Tệp đã tải xuống',
              videos: downloadedVideos,
              onOpenVideo: openVideo,
              emptyMessage: 'Chưa có video được đánh dấu tải xuống.',
            ),
          ),
        ],
      ),
    );
  }

  void _openCollection(
    BuildContext context, {
    required String title,
    required List<Video> videos,
    required Future<void> Function(Video) onOpenVideo,
    Future<bool> Function(Video)? onDeleteVideo,
    String emptyMessage = 'Chưa có video trong mục này.',
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VideoCollectionScreen(
          title: title,
          videos: videos,
          onOpenVideo: onOpenVideo,
          onDeleteVideo: onDeleteVideo,
          emptyMessage: emptyMessage,
        ),
      ),
    );
  }

  Future<bool> _deleteCreatedVideo(
    BuildContext context,
    WidgetRef ref,
    Video video,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa video?'),
        content: Text(
          '"${video.title}" sẽ bị xóa khỏi Video của bạn, lịch sử, '
          'Xem sau và các playlist. Hành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return false;

    await MiniPlayerScope.stopVideo(context, video.id);
    final deleted = await ref
        .read(createdContentProvider.notifier)
        .removeVideo(video.id);
    if (!deleted) return false;
    await Future.wait([
      ref.read(historyProvider.notifier).remove(video.id),
      ref.read(favoriteVideosProvider.notifier).remove(video.id),
      ref.read(watchLaterProvider.notifier).remove(video.id),
      ref.read(downloadedVideosProvider.notifier).remove(video.id),
      ref.read(playlistProvider.notifier).removeVideoEverywhere(video.id),
    ]);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Đã xóa video và dữ liệu liên quan.')),
        );
    }
    return true;
  }

  Future<void> _createPlaylist(BuildContext context, WidgetRef ref) async {
    final playlist = await showDialog<Playlist>(
      context: context,
      builder: (_) => const _CreatePlaylistDialog(),
    );
    if (playlist == null) return;
    await ref.read(playlistProvider.notifier).add(playlist);
  }

  void _showChannelQr(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const AlertDialog(
        title: Text('Kênh của bạn'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_2, size: 180),
            SizedBox(height: 12),
            Text('@khoa_nguyen'),
          ],
        ),
      ),
    );
  }

  void _showAccountSwitcher(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListTile(
          leading: const NetworkAvatar(
            url: 'https://picsum.photos/seed/me/200',
            radius: 22,
          ),
          title: const Text('Khoa Nguyễn'),
          subtitle: const Text('@khoa_nguyen · Tài khoản hiện tại'),
          trailing: const Icon(Icons.check_circle),
          onTap: () => Navigator.pop(sheetContext),
        ),
      ),
    );
  }
}

class _CreatePlaylistDialog extends StatefulWidget {
  const _CreatePlaylistDialog();

  @override
  State<_CreatePlaylistDialog> createState() => _CreatePlaylistDialogState();
}

class _CreatePlaylistDialogState extends State<_CreatePlaylistDialog> {
  final _controller = TextEditingController();
  bool _isPrivate = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _create() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final now = DateTime.now().microsecondsSinceEpoch;
    Navigator.pop(
      context,
      Playlist(
        id: 'playlist-$now',
        name: name,
        videoCount: 0,
        thumbnail: 'https://picsum.photos/seed/playlist-$now/640/360',
        channel: 'Khoa Nguyễn',
        isPrivate: _isPrivate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Danh sách phát mới'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Tên',
                hintText: 'Thêm tên danh sách phát',
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _create(),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<bool>(
              initialValue: _isPrivate,
              decoration: const InputDecoration(labelText: 'Quyền riêng tư'),
              items: const [
                DropdownMenuItem(
                  value: false,
                  child: Row(
                    children: [
                      Icon(Icons.public, size: 19),
                      SizedBox(width: 10),
                      Text('Công khai'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: true,
                  child: Row(
                    children: [
                      Icon(Icons.lock_outline, size: 19),
                      SizedBox(width: 10),
                      Text('Riêng tư'),
                    ],
                  ),
                ),
              ],
              onChanged: (value) => setState(() {
                _isPrivate = value ?? false;
              }),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _controller.text.trim().isEmpty ? null : _create,
          child: const Text('Tạo'),
        ),
      ],
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  const _CommunityPostCard({
    required this.text,
    required this.hasImage,
    required this.visibility,
  });

  final String text;
  final bool hasImage;
  final String visibility;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const NetworkAvatar(
                url: 'https://picsum.photos/seed/me/120/120',
                radius: 17,
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Khoa Nguyễn',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                visibility,
                style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
              ),
            ],
          ),
          if (text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(text, style: const TextStyle(height: 1.4)),
          ],
          if (hasImage) ...[
            const SizedBox(height: 12),
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Icon(Icons.image_outlined, size: 42)),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                Icons.thumb_up_outlined,
                size: 19,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 18),
              Icon(
                Icons.comment_outlined,
                size: 19,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;

  /// `false` để ẩn chevron sát chữ (vd hành động kích hoạt nhanh / toggle).
  final bool showArrow;
  final VoidCallback onTap;
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: textColor),
            const SizedBox(width: 16),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  if (showArrow)
                    Icon(Icons.chevron_right, size: 18, color: textColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiêu đề section dạng YouTube mobile — chữ đậm + chevron ngay sau chữ,
/// cả row là 1 nút bấm. Dùng Row + Icon + Text thường cho dễ control khoảng cách.
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;
  const _SectionHeader({required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 0),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: textColor,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: textColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Carousel video ngang — card ~160×120 (thumbnail + title 2 dòng).
class _HorizontalVideoStrip extends StatelessWidget {
  final List<Video> videos;
  final Future<void> Function(Video) onOpenVideo;
  final double thumbnailBorderRadius;

  const _HorizontalVideoStrip({
    required this.videos,
    required this.onOpenVideo,
    this.thumbnailBorderRadius = 0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: videos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final v = videos[i];
          return GestureDetector(
            onTap: () => onOpenVideo(v),
            child: SizedBox(
              width: 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  AspectRatio(
                    aspectRatio: 16 / 9,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        thumbnailBorderRadius,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            v.thumbnailUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (c, child, p) => p == null
                                ? child
                                : Container(color: Colors.grey.shade200),
                            errorBuilder: (c, e, s) =>
                                Container(color: Colors.grey.shade300),
                          ),
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.75),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                Format.compactDuration(v.duration),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    v.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                      color: Theme.of(context).colorScheme.onSurface,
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

class _PlaylistSectionHeader extends StatelessWidget {
  const _PlaylistSectionHeader({
    required this.onViewAll,
    required this.onCreate,
  });

  final VoidCallback onViewAll;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  'Danh sách phát',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Tạo danh sách phát',
            onPressed: onCreate,
            icon: const Icon(Icons.add, size: 22),
          ),
          OutlinedButton(
            onPressed: onViewAll,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.onSurface,
              padding: const EdgeInsets.symmetric(horizontal: 13),
              minimumSize: const Size(0, 34),
              side: BorderSide(color: colors.outlineVariant),
              shape: const StadiumBorder(),
            ),
            child: const Text('Xem tất cả', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _HorizontalPlaylistStrip extends StatelessWidget {
  const _HorizontalPlaylistStrip({
    required this.playlists,
    required this.catalog,
    required this.onOpen,
    required this.onCreate,
  });

  final List<Playlist> playlists;
  final List<Video> catalog;
  final ValueChanged<Playlist> onOpen;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 174,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: playlists.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          if (index == 0) return _NewPlaylistCard(onTap: onCreate);
          final playlist = playlists[index - 1];
          final savedVideos = videosForIds(playlist.videoIds, [
            ...catalog,
            ...playlist.savedVideos,
          ]);
          final thumbnail = savedVideos.isEmpty
              ? playlist.thumbnail
              : savedVideos.first.thumbnailUrl;
          final count = playlist.actualVideoCount;
          return InkWell(
            onTap: () => onOpen(playlist),
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 176,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PlaylistThumbnail(imageUrl: thumbnail, videoCount: count),
                  const SizedBox(height: 7),
                  Text(
                    playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (playlist.isPrivate) ...[
                        Icon(
                          Icons.lock_outline,
                          size: 12,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          '${playlist.channel} • $count video',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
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

class _PlaylistThumbnail extends StatelessWidget {
  const _PlaylistThumbnail({required this.imageUrl, required this.videoCount});

  final String imageUrl;
  final int videoCount;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      width: 176,
      height: 105,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            left: 14,
            right: 14,
            height: 90,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            top: 5,
            left: 7,
            right: 7,
            height: 92,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 94,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, progress) => progress == null
                        ? child
                        : ColoredBox(color: colors.surfaceContainerHighest),
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: colors.surfaceContainerHighest,
                      child: const Icon(Icons.playlist_play, size: 38),
                    ),
                  ),
                  Positioned(
                    right: 7,
                    bottom: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.playlist_play,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '$videoCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NewPlaylistCard extends StatelessWidget {
  const _NewPlaylistCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 112,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 105,
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Center(
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colors.onSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, color: colors.surface, size: 27),
                ),
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Danh sách mới',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 3),
            Text(
              'Tạo và lưu video',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySectionMessage extends StatelessWidget {
  const _EmptySectionMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
