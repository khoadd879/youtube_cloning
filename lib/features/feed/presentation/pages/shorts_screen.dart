import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_clone/features/videos/data/fixtures/comments.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/core/media/video_controller_factory.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/comments_sheet.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/save_to_playlist_sheet.dart';

class ShortsScreen extends ConsumerStatefulWidget {
  const ShortsScreen({super.key, this.isVisible = true});

  /// IndexedStack vẫn giữ widget sống khi đổi tab; cờ này giúp dừng âm thanh.
  final bool isVisible;

  @override
  ConsumerState<ShortsScreen> createState() => _ShortsScreenState();
}

class _ShortsScreenState extends ConsumerState<ShortsScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final createdVideos = ref.watch(
      createdContentProvider.select((state) => state.videos),
    );
    final remoteFeed = ref.watch(shortsFeedProvider);
    final shorts = [
      ...createdVideos.where((video) => video.kind == VideoKind.shorts),
      ...?remoteFeed.asData?.value,
    ];

    if (shorts.isEmpty) {
      return remoteFeed.when(
        data: (_) => const Center(child: Text('Chưa có video ngắn.')),
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFFF0033)),
        ),
        error: (error, _) => _ShortsLoadError(
          message: '$error',
          onRetry: () => ref.invalidate(shortsFeedProvider),
        ),
      );
    }

    return PageView.builder(
      scrollDirection: Axis.vertical,
      itemCount: shorts.length,
      onPageChanged: (index) => setState(() => _currentIndex = index),
      itemBuilder: (context, index) {
        final video = shorts[index];
        return _ShortVideoItem(
          key: ValueKey(video.id),
          video: video,
          isActive: widget.isVisible && index == _currentIndex,
        );
      },
    );
  }
}

class _ShortVideoItem extends ConsumerStatefulWidget {
  const _ShortVideoItem({
    super.key,
    required this.video,
    required this.isActive,
  });

  final Video video;
  final bool isActive;

  @override
  ConsumerState<_ShortVideoItem> createState() => _ShortVideoItemState();
}

class _ShortVideoItemState extends ConsumerState<_ShortVideoItem>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  VideoPlayerController? _controller;
  late final AnimationController _heartController;
  late final Animation<double> _heartAnimation;

  late int _likeCount;
  bool _isLiked = false;
  bool _showHeart = false;
  bool _initialized = false;
  bool _hasPlaybackError = false;
  bool _isPlaying = false;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _likeCount = (widget.video.viewCount * 0.1).round();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _heartAnimation = CurvedAnimation(
      parent: _heartController,
      curve: Curves.easeOut,
    );
    if (widget.isActive) _initializePlayer();
  }

  @override
  void didUpdateWidget(covariant _ShortVideoItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.id != widget.video.id) {
      _disposeVideoController();
      _initialized = false;
      _hasPlaybackError = false;
      _initializePlayer();
      return;
    }
    if (oldWidget.isActive != widget.isActive) {
      if (widget.isActive && _controller == null) {
        _initializePlayer();
      } else {
        _syncPlayback();
      }
    }
  }

  Future<void> _initializePlayer() async {
    final controller = createVideoController(widget.video);
    _controller = controller;
    try {
      await controller.initialize();
      if (!mounted || controller != _controller) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(_muted ? 0 : 1);
      controller.addListener(_onPlayerChanged);
      setState(() => _initialized = true);
      await _syncPlayback();
    } catch (error) {
      debugPrint('Shorts player init error: $error');
      if (mounted && controller == _controller) {
        setState(() => _hasPlaybackError = true);
      }
    }
  }

  Future<void> _syncPlayback() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    if (widget.isActive) {
      await controller.play();
    } else {
      await controller.pause();
    }
  }

  void _onPlayerChanged() {
    final playing = _controller?.value.isPlaying ?? false;
    if (mounted && playing != _isPlaying) {
      setState(() => _isPlaying = playing);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncPlayback();
    } else if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _controller?.pause();
    }
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    controller.value.isPlaying ? controller.pause() : controller.play();
  }

  void _toggleMute() {
    final controller = _controller;
    if (controller == null) return;
    setState(() => _muted = !_muted);
    controller.setVolume(_muted ? 0 : 1);
  }

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
      _likeCount += _isLiked ? 1 : -1;
    });
  }

  void _onDoubleTap() {
    if (!_isLiked) _toggleLike();
    setState(() => _showHeart = true);
    _heartController.forward(from: 0).then((_) {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  Future<void> _toggleSubscribe() async {
    await ref
        .read(subscribedChannelsProvider.notifier)
        .toggle(widget.video.channelName);
  }

  Future<void> _share() async {
    _showMessage('Đã sao chép liên kết video.');
    try {
      await Clipboard.setData(ClipboardData(text: widget.video.videoUrl));
    } catch (_) {
      if (mounted) _showMessage('Không thể sao chép liên kết.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
      );
  }

  void _openComments() {
    _controller?.pause();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => CommentsSheet(comments: kSampleComments),
    ).whenComplete(_syncPlayback);
  }

  void _disposeVideoController() {
    final controller = _controller;
    if (controller == null) return;
    controller.removeListener(_onPlayerChanged);
    controller.dispose();
    _controller = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeVideoController();
    _heartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSubscribed = ref.watch(
      subscribedChannelsProvider.select(
        (ids) => ids.contains(widget.video.channelName),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _togglePlayback,
      onDoubleTap: _onDoubleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildVideoSurface(),
          const _ShortGradient(),
          if (_initialized && !_isPlaying)
            const Center(
              child: Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 76,
              ),
            ),
          if (_hasPlaybackError)
            const Positioned(
              top: 18,
              left: 16,
              child: _StatusBadge(
                icon: Icons.wifi_off_outlined,
                label: 'Không thể phát video',
              ),
            ),
          Positioned(
            right: 8,
            bottom: 76,
            child: Column(
              children: [
                _shortButton(
                  icon: _muted ? Icons.volume_off : Icons.volume_up,
                  label: _muted ? 'Tắt tiếng' : 'Âm thanh',
                  onTap: _toggleMute,
                ),
                const SizedBox(height: 10),
                _shortButton(
                  icon: _isLiked ? Icons.favorite : Icons.favorite_outline,
                  label: Format.compactNumber(_likeCount),
                  color: _isLiked ? const Color(0xFFFF1744) : Colors.white,
                  onTap: _toggleLike,
                ),
                const SizedBox(height: 10),
                _shortButton(
                  icon: Icons.chat_bubble_outline,
                  label: Format.compactNumber(kSampleComments.length),
                  onTap: _openComments,
                ),
                const SizedBox(height: 10),
                _shortButton(
                  icon: Icons.share_outlined,
                  label: 'Chia sẻ',
                  onTap: _share,
                ),
                const SizedBox(height: 10),
                _shortButton(
                  icon: Icons.bookmark_outline,
                  label: 'Lưu',
                  onTap: () => showSaveToPlaylistSheet(context, widget.video),
                ),
              ],
            ),
          ),
          if (_showHeart)
            IgnorePointer(
              child: Center(
                child: AnimatedBuilder(
                  animation: _heartAnimation,
                  builder: (_, _) {
                    final value = _heartAnimation.value;
                    return Opacity(
                      opacity: (1 - value).clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: 0.8 + value * 0.7,
                        child: const Icon(
                          Icons.favorite,
                          color: Color(0xFFFF1744),
                          size: 120,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          Positioned(
            left: 12,
            right: 78,
            bottom: 26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    NetworkAvatar(
                      url: widget.video.channelAvatarUrl,
                      radius: 15,
                      semanticLabel: widget.video.channelName,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.video.channelName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _toggleSubscribe,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSubscribed ? Colors.white24 : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isSubscribed ? 'Đã đăng ký' : 'Đăng ký',
                          style: TextStyle(
                            color: isSubscribed ? Colors.white : Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  widget.video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, height: 1.3),
                ),
                const SizedBox(height: 4),
                Text(
                  '${Format.compactNumber(widget.video.viewCount)} lượt xem',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          if (_initialized)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                _controller!,
                allowScrubbing: true,
                padding: EdgeInsets.zero,
                colors: const VideoProgressColors(
                  playedColor: Colors.white,
                  bufferedColor: Colors.white38,
                  backgroundColor: Colors.white12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildVideoSurface() {
    final controller = _controller;
    if (_initialized && controller != null) {
      final size = controller.value.size;
      return ColoredBox(
        color: Colors.black,
        child: FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: size.width,
            height: size.height,
            child: VideoPlayer(controller),
          ),
        ),
      );
    }
    return Image.network(
      widget.video.thumbnailUrl,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : const ColoredBox(color: Colors.black),
      errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
    );
  }

  Widget _shortButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 54, minHeight: 52),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 3),
            SizedBox(
              width: 62,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortsLoadError extends StatelessWidget {
  const _ShortsLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 44),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortGradient extends StatelessWidget {
  const _ShortGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
          stops: [0.52, 1],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 17),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
