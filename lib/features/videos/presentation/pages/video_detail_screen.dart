import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_clone/features/videos/data/fixtures/comments.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/domain/entities/video_history.dart';
import 'package:youtube_clone/features/videos/domain/entities/comment.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/favorite_videos_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:youtube_clone/features/subscriptions/presentation/providers/subscribed_channels_provider.dart';
import 'package:youtube_clone/features/library/presentation/providers/video_collections_provider.dart';
import 'package:youtube_clone/core/utils/format.dart';
import 'package:youtube_clone/core/media/video_controller_factory.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/comments_sheet.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/save_to_playlist_sheet.dart';

class MinimizedVideoPlayback {
  const MinimizedVideoPlayback({required this.video, required this.controller});

  final Video video;
  final VideoPlayerController controller;
}

class VideoDetailScreen extends ConsumerStatefulWidget {
  final Video video;
  final Duration initialPosition;
  final VideoPlayerController? initialController;

  const VideoDetailScreen({
    super.key,
    required this.video,
    this.initialPosition = Duration.zero,
    this.initialController,
  });

  @override
  ConsumerState<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends ConsumerState<VideoDetailScreen>
    with WidgetsBindingObserver {
  late Video _video;
  late VideoPlayerController _controller;
  final ScrollController _scrollController = ScrollController();
  int _controllerGeneration = 0;
  bool _initialized = false;
  bool _hasError = false;
  bool _controlsVisible = true;
  bool _muted = false;
  // Rebuild khi play/pause đổi (controller mặc định không notify UI).
  bool _isPlaying = false;
  bool _resumeAfterLifecycle = false;
  bool _isDisliked = false;
  bool _controllerDisposed = false;
  bool _minimizing = false;
  bool _switchingVideo = false;
  bool _isFullscreen = false;
  bool _titleExpanded = false;
  bool _descriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _video = widget.video;
    final transferredController = widget.initialController;
    if (transferredController != null &&
        transferredController.value.isInitialized) {
      _adoptTransferredController(transferredController);
    } else {
      _initializeVideo(_video, initialPosition: widget.initialPosition);
    }
  }

  void _adoptTransferredController(VideoPlayerController controller) {
    _controller = controller;
    _initialized = true;
    _isPlaying = controller.value.isPlaying;
    _muted = controller.value.volume == 0;
    controller.addListener(_onControllerTick);
    unawaited(controller.setLooping(false));
    if (!controller.value.isPlaying) unawaited(controller.play());
    _scheduleHide();
    ref
        .read(historyProvider.notifier)
        .add(
          VideoHistory(
            video: _video,
            kind: _video.kind,
            watchedAt: DateTime.now(),
          ),
        );
  }

  Future<void> _initializeVideo(
    Video video, {
    Duration initialPosition = Duration.zero,
  }) async {
    final generation = ++_controllerGeneration;
    final controller = createVideoController(video);
    _controller = controller;

    try {
      await controller.initialize();
      if (!mounted || generation != _controllerGeneration) return;

      await controller.setLooping(false);
      if (initialPosition > Duration.zero &&
          initialPosition < controller.value.duration) {
        await controller.seekTo(initialPosition);
      }
      await controller.play();
      if (!mounted || generation != _controllerGeneration) return;

      controller.addListener(_onControllerTick);
      setState(() {
        _initialized = true;
        _isPlaying = true;
      });
      _scheduleHide();
      ref
          .read(historyProvider.notifier)
          .add(
            VideoHistory(
              video: video,
              kind: video.kind,
              watchedAt: DateTime.now(),
            ),
          );
    } catch (error) {
      if (!mounted || generation != _controllerGeneration) return;
      debugPrint('VideoPlayer init error: $error');
      setState(() => _hasError = true);
    }
  }

  @override
  void didUpdateWidget(covariant VideoDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldVideo = oldWidget.video;
    final newVideo = widget.video;
    final sourceChanged =
        oldVideo.id != newVideo.id ||
        oldVideo.videoUrl != newVideo.videoUrl ||
        oldVideo.localVideoPath != newVideo.localVideoPath;
    if (!sourceChanged) return;

    unawaited(_switchVideo(newVideo, initialPosition: widget.initialPosition));
  }

  Future<void> _switchVideo(
    Video video, {
    Duration initialPosition = Duration.zero,
  }) async {
    if (_minimizing || _switchingVideo) return;
    _switchingVideo = true;
    final previousController = _controller;
    _controllerGeneration++;
    _controllerDisposed = true;
    previousController.removeListener(_onControllerTick);
    setState(() {
      _video = video;
      _initialized = false;
      _hasError = false;
      _controlsVisible = true;
      _isPlaying = false;
      _resumeAfterLifecycle = false;
      _muted = false;
      _isDisliked = false;
      _titleExpanded = false;
      _descriptionExpanded = false;
    });
    if (_scrollController.hasClients) {
      unawaited(
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        ),
      );
    }
    try {
      if (previousController.value.isInitialized) {
        await previousController.pause();
      }
      await previousController.dispose().timeout(const Duration(seconds: 3));
    } catch (error) {
      debugPrint('Video detail switch dispose error: $error');
    }
    if (!mounted) return;
    _controllerDisposed = false;
    await _initializeVideo(video, initialPosition: initialPosition);
    _switchingVideo = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_initialized) return;
    if (state == AppLifecycleState.resumed) {
      if (_resumeAfterLifecycle) _controller.play();
      _resumeAfterLifecycle = false;
      return;
    }
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      _resumeAfterLifecycle = _controller.value.isPlaying;
      _controller.pause();
    }
  }

  void _onControllerTick() {
    if (!mounted) return;
    final playing = _controller.value.isPlaying;
    if (playing != _isPlaying) {
      setState(() => _isPlaying = playing);
    }
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  void _scheduleHide() {
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      if (_isPlaying && _controlsVisible) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _seekRelative(int seconds) {
    final pos = _controller.value.position;
    final dur = _controller.value.duration;
    final next = pos + Duration(seconds: seconds);
    _controller.seekTo(
      next < Duration.zero ? Duration.zero : (next > dur ? dur : next),
    );
    setState(() {});
  }

  void _togglePlay() {
    setState(() {
      _isPlaying ? _controller.pause() : _controller.play();
      _isPlaying = !_isPlaying;
    });
    if (_controlsVisible) _scheduleHide();
  }

  void _toggleMute() {
    setState(() {
      _muted = !_muted;
      _controller.setVolume(_muted ? 0 : 1);
    });
  }

  Future<void> _enterFullscreen() async {
    if (_isFullscreen) return;
    setState(() {
      _isFullscreen = true;
      _controlsVisible = true;
    });
    try {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } catch (error) {
      debugPrint('Enter fullscreen error: $error');
    }
    if (mounted && _initialized) _scheduleHide();
  }

  Future<void> _exitFullscreen() async {
    if (!_isFullscreen) return;
    setState(() {
      _isFullscreen = false;
      _controlsVisible = true;
    });
    await _restoreSystemUi();
    if (mounted && _initialized) _scheduleHide();
  }

  Future<void> _restoreSystemUi() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await SystemChrome.setPreferredOrientations(const []);
    } catch (error) {
      debugPrint('Restore system UI error: $error');
    }
  }

  void _minimizePlayer() {
    if (_minimizing) return;
    final controller = _controller;
    _controllerGeneration++;
    _controllerDisposed = true;
    controller.removeListener(_onControllerTick);

    // Nếu video chưa initialize xong thì đóng ngay, không giữ người dùng chờ
    // dispose. Chỉ controller đã sẵn sàng mới có thể chuyển sang mini-player.
    if (!_initialized || !controller.value.isInitialized) {
      _minimizing = true;
      unawaited(controller.dispose());
      Navigator.pop(context);
      return;
    }

    setState(() {
      _minimizing = true;
      _controlsVisible = false;
    });
    Navigator.pop(
      context,
      MinimizedVideoPlayback(video: _video, controller: controller),
    );
  }

  Future<void> _retryPlayer() async {
    if (_minimizing) return;
    final previousController = _controller;
    _controllerGeneration++;
    _controllerDisposed = true;
    previousController.removeListener(_onControllerTick);
    setState(() {
      _initialized = false;
      _hasError = false;
      _controlsVisible = true;
      _isPlaying = false;
    });
    try {
      await previousController.dispose();
    } catch (error) {
      debugPrint('Video detail retry dispose error: $error');
    }
    if (!mounted) return;
    _controllerDisposed = false;
    await _initializeVideo(_video);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_isFullscreen) unawaited(_restoreSystemUi());
    _scrollController.dispose();
    _controllerGeneration++;
    if (!_controllerDisposed) {
      _controller.removeListener(_onControllerTick);
      unawaited(_controller.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (_isFullscreen) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) unawaited(_exitFullscreen());
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: _buildPlayer(context, fullscreen: true),
        ),
      );
    }
    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final contentWidth = constraints.maxWidth > 760
                ? 760.0
                : constraints.maxWidth;
            return Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: contentWidth,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPlayer(context),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitle(),
                            const SizedBox(height: 8),
                            _buildStats(),
                            const SizedBox(height: 16),
                            _buildChannelRow(),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildActionBar(),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            _buildDescription(context),
                            const SizedBox(height: 12),
                            _buildCommentsPreview(context),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _buildRelatedVideos(context),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionCard({required Widget child, VoidCallback? onTap}) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }

  Widget _playerCircleButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.58),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        iconSize: 20,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        icon: Icon(icon, color: Colors.white),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildPlayerError() {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 24),
            const SizedBox(height: 4),
            const Text(
              'Không thể phát video',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 1),
            const Text(
              'File có thể bị hỏng hoặc codec chưa được hỗ trợ.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 12),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                minimumSize: const Size(0, 34),
                visualDensity: VisualDensity.compact,
              ),
              onPressed: _retryPlayer,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayer(BuildContext context, {bool fullscreen = false}) {
    final player = AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: Colors.black),
          Positioned.fill(
            child: Image.network(
              _video.thumbnailUrl,
              key: ValueKey('detail-thumbnail-${_video.id}'),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(color: Colors.black),
            ),
          ),
          if (_initialized)
            VideoPlayer(
              _controller,
              key: ValueKey('detail-player-${_video.id}'),
            )
          else if (_minimizing)
            const SizedBox.shrink()
          else if (_hasError)
            _buildPlayerError()
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          if (_initialized)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleControls,
              ),
            ),
          if (_initialized && _controlsVisible) ...[
            // Dim overlay để controls nổi
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                color: Colors.black26,
              ),
            ),
            // Play/Pause lớn giữa
            Center(
              child: Material(
                color: Colors.black54,
                shape: const CircleBorder(),
                child: IconButton(
                  iconSize: 56,
                  icon: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                  ),
                  onPressed: _togglePlay,
                ),
              ),
            ),
            // Bottom controls
            Positioned(left: 0, right: 0, bottom: 0, child: _buildBottomBar()),
          ],
          // Luôn cho phép quay lại/thu nhỏ, kể cả khi video còn đang tải.
          Positioned(
            top: 8,
            left: 8,
            child: _playerCircleButton(
              icon: fullscreen
                  ? Icons.fullscreen_exit
                  : Icons.keyboard_arrow_down,
              tooltip: fullscreen
                  ? 'Thoát toàn màn hình'
                  : 'Thu nhỏ trình phát',
              onPressed: fullscreen
                  ? _exitFullscreen
                  : (_minimizing ? null : _minimizePlayer),
            ),
          ),
          if (_controlsVisible)
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_initialized && !fullscreen) ...[
                    KeyedSubtree(
                      key: const ValueKey('fullscreen-toggle'),
                      child: _playerCircleButton(
                        icon: Icons.fullscreen,
                        tooltip: 'Toàn màn hình',
                        onPressed: _enterFullscreen,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _playerCircleButton(
                    icon: Icons.share_outlined,
                    tooltip: 'Chia sẻ video',
                    onPressed: _shareVideo,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    if (!fullscreen) return player;
    return ColoredBox(
      color: Colors.black,
      child: Center(child: player),
    );
  }

  Widget _buildBottomBar() {
    final value = _controller.value;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black87],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VideoProgressIndicator(
            _controller,
            allowScrubbing: true,
            padding: const EdgeInsets.symmetric(vertical: 8),
            colors: const VideoProgressColors(
              playedColor: Colors.red,
              bufferedColor: Colors.white24,
              backgroundColor: Colors.white10,
            ),
          ),
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.replay_10, color: Colors.white),
                onPressed: () => _seekRelative(-10),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: _togglePlay,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.forward_10, color: Colors.white),
                onPressed: () => _seekRelative(10),
              ),
              const Spacer(),
              Text(
                '${Format.compactDuration(value.position)} / ${Format.compactDuration(value.duration)}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  _muted ? Icons.volume_off : Icons.volume_up,
                  color: Colors.white,
                ),
                onPressed: _toggleMute,
              ),
              IconButton(
                key: const ValueKey('fullscreen-toggle'),
                tooltip: 'Toàn màn hình',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.fullscreen, color: Colors.white),
                onPressed: _enterFullscreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            _video.title,
            maxLines: _titleExpanded ? null : 2,
            overflow: _titleExpanded ? null : TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.25,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: _titleExpanded ? 'Thu gọn tiêu đề' : 'Mở rộng tiêu đề',
          visualDensity: VisualDensity.compact,
          onPressed: () => setState(() => _titleExpanded = !_titleExpanded),
          icon: Icon(
            _titleExpanded ? Icons.expand_less : Icons.expand_more,
            size: 22,
          ),
        ),
      ],
    );
  }

  Widget _buildChannelRow() {
    final isSubscribed = ref.watch(
      subscribedChannelsProvider.select(
        (ids) => ids.contains(_video.channelName),
      ),
    );
    final colors = Theme.of(context).colorScheme;
    final channelNotificationsEnabled = ref.watch(
      notificationsProvider.select(
        (state) => state.notificationsEnabledFor(_video.channelName),
      ),
    );
    final subscriberCount = (_video.viewCount * 0.12)
        .round()
        .clamp(1200, 2400000)
        .toInt();
    return Row(
      children: [
        NetworkAvatar(
          url: _video.channelAvatarUrl,
          radius: 22,
          semanticLabel: _video.channelName,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _video.channelName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${Format.compactNumber(subscriberCount)} người đăng ký',
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            backgroundColor: isSubscribed
                ? colors.surfaceContainerHighest
                : colors.onSurface,
            foregroundColor: isSubscribed ? colors.onSurface : colors.surface,
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          onPressed: () => ref
              .read(subscribedChannelsProvider.notifier)
              .toggle(_video.channelName),
          child: Text(isSubscribed ? 'Subscribed' : 'Subscribe'),
        ),
        if (isSubscribed) ...[
          const SizedBox(width: 2),
          IconButton(
            tooltip: 'Cài đặt thông báo',
            onPressed: () async {
              final enabled = await ref
                  .read(notificationsProvider.notifier)
                  .toggleChannelNotifications(_video.channelName);
              if (!mounted) return;
              _showMessage(
                enabled
                    ? 'Đã bật thông báo cho kênh.'
                    : 'Đã tắt thông báo cho kênh.',
              );
            },
            icon: Icon(
              channelNotificationsEnabled
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
              size: 21,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStats() {
    final colors = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          '${Format.compactNumber(_video.viewCount)} lượt xem  •  '
          '${Format.timeAgo(_video.publishedAt)}',
          style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
        ),
        if (_video.isLive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: colors.error,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'TRỰC TIẾP',
              style: TextStyle(
                color: colors.onError,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionBar() {
    final isLiked = ref.watch(
      favoriteVideosProvider.select((ids) => ids.contains(_video.id)),
    );
    final isDownloaded = ref.watch(
      downloadedVideosProvider.select((ids) => ids.contains(_video.id)),
    );
    final likeCount = (_video.viewCount * 0.08)
        .round()
        .clamp(1, 999999999)
        .toInt();
    return SizedBox(
      height: 44,
      child: ListView(
        key: const ValueKey('video-action-bar'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildAction(
            isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
            isLiked ? 'Đã thích' : Format.compactNumber(likeCount),
            selected: isLiked,
            onTap: () {
              if (_isDisliked) setState(() => _isDisliked = false);
              ref.read(favoriteVideosProvider.notifier).toggle(_video.id);
            },
          ),
          _buildActionGap(),
          _buildAction(
            _isDisliked ? Icons.thumb_down : Icons.thumb_down_outlined,
            _isDisliked ? 'Đã chọn' : 'Không thích',
            selected: _isDisliked,
            onTap: () {
              if (isLiked) {
                ref.read(favoriteVideosProvider.notifier).toggle(_video.id);
              }
              setState(() => _isDisliked = !_isDisliked);
            },
          ),
          _buildActionGap(),
          _buildAction(
            Icons.chat_bubble_outline,
            Format.compactNumber(kSampleComments.length),
            onTap: () => _openComments(context),
          ),
          _buildActionGap(),
          _buildAction(Icons.share_outlined, 'Chia sẻ', onTap: _shareVideo),
          _buildActionGap(),
          _buildAction(
            isDownloaded ? Icons.download_done : Icons.download_outlined,
            isDownloaded ? 'Đã tải' : 'Tải xuống',
            selected: isDownloaded,
            onTap: () => _toggleDownload(isDownloaded),
          ),
          _buildActionGap(),
          _buildAction(
            Icons.bookmark_add_outlined,
            'Lưu',
            onTap: () => showSaveToPlaylistSheet(context, _video),
          ),
        ],
      ),
    );
  }

  Widget _buildActionGap() => const SizedBox(width: 8);

  Future<void> _shareVideo() async {
    final shareLink = _video.localVideoPath == null
        ? _video.videoUrl
        : 'youtube-clone://video/${Uri.encodeComponent(_video.id)}';
    try {
      await Clipboard.setData(ClipboardData(text: shareLink));
      if (mounted) _showMessage('Đã sao chép liên kết video.');
    } catch (_) {
      if (mounted) _showMessage('Không thể sao chép liên kết.');
    }
  }

  Future<void> _toggleDownload(bool wasDownloaded) async {
    await ref.read(downloadedVideosProvider.notifier).toggle(_video.id);
    if (!mounted) return;
    _showMessage(
      wasDownloaded
          ? 'Đã xóa khỏi nội dung tải xuống.'
          : 'Đã đánh dấu video để xem trong mục tải xuống.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
      );
  }

  void _openComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => CommentsSheet(comments: kSampleComments),
    );
  }

  Widget _buildCommentsPreview(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final preview = kSampleComments.isEmpty ? null : kSampleComments.first;
    return _sectionCard(
      onTap: () => _openComments(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Bình luận',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 6),
              Text(
                Format.compactNumber(kSampleComments.length),
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
              const Spacer(),
              const Icon(Icons.unfold_more, size: 19),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              NetworkAvatar(
                url: _video.channelAvatarUrl,
                radius: 15,
                semanticLabel: _video.channelName,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 36,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outlineVariant),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Thêm bình luận...',
                    style: TextStyle(
                      fontSize: 13,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: colors.outlineVariant),
          if (preview != null) ...[
            const SizedBox(height: 4),
            _inlineComment(preview),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                'Chưa có bình luận nào. Hãy là người đầu tiên bình luận.',
                style: TextStyle(fontSize: 13, color: colors.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }

  Widget _inlineComment(Comment comment) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NetworkAvatar(
            url: comment.authorAvatarUrl,
            radius: 16,
            semanticLabel: comment.authorName,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        comment.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      Format.timeAgo(comment.publishedAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  comment.text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
          Icon(
            Icons.thumb_up_outlined,
            size: 14,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            '${comment.likeCount}',
            style: TextStyle(fontSize: 11, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildAction(
    IconData icon,
    String label, {
    VoidCallback? onTap,
    bool selected = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.primaryContainer : colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: selected ? colors.primary : colors.onSurface,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? colors.primary : colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDescription(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final savedDescription = _video.description.trim();
    final description = savedDescription.isNotEmpty
        ? savedDescription
        : '${_video.title}\n\n'
              'Video được đăng bởi ${_video.channelName}. '
              'Cảm ơn bạn đã theo dõi. Hãy thích video và đăng ký kênh nếu bạn '
              'muốn xem thêm những nội dung tương tự.';
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mô tả',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            '${Format.compactNumber(_video.viewCount)} lượt xem  •  '
            '${_formattedDate(_video.publishedAt)}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: Text(
              description,
              maxLines: _descriptionExpanded ? null : 3,
              overflow: _descriptionExpanded ? null : TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 14, height: 1.45),
            ),
          ),
          if (_video.topics.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final topic in _video.topics.take(3))
                  Text(
                    '#${_topicLabel(topic)}',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 4),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(48, 36),
              ),
              onPressed: () =>
                  setState(() => _descriptionExpanded = !_descriptionExpanded),
              child: Text(_descriptionExpanded ? 'Ẩn bớt' : 'Xem thêm'),
            ),
          ),
        ],
      ),
    );
  }

  String _formattedDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  String _topicLabel(VideoTopic topic) => switch (topic) {
    VideoTopic.flutter => 'Flutter',
    VideoTopic.music => 'ÂmNhạc',
    VideoTopic.gaming => 'Gaming',
    VideoTopic.sports => 'ThểThao',
    VideoTopic.live => 'TrựcTiếp',
    VideoTopic.mix => 'Mix',
    VideoTopic.news => 'TinTức',
    VideoTopic.learning => 'HọcTập',
    VideoTopic.podcast => 'Podcast',
  };

  Widget _buildRelatedVideos(BuildContext context) {
    final createdVideos = ref.watch(
      createdContentProvider.select((state) => state.videos),
    );
    final remoteVideos = ref.watch(homeFeedProvider).asData?.value ?? const [];
    final candidates = [...createdVideos, ...remoteVideos];

    // Chỉ dùng feed động hiện tại; không đọc lại kSampleVideos hardcode.
    final others = [
      for (final v in candidates)
        if (v.id != _video.id && v.channelName == _video.channelName) v,
    ];
    final fallback = [
      for (final v in candidates)
        if (v.id != _video.id && !others.contains(v)) v,
    ];
    final related = [...others, ...fallback].take(5).toList();
    if (related.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Row(
            children: [
              const Text(
                'Up next',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                'Đề xuất cho bạn',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        ...related.map((v) => _relatedVideoTile(v, context)),
      ],
    );
  }

  Widget _relatedVideoTile(Video v, BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _switchingVideo ? null : () => _switchVideo(v),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        v.thumbnailUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: colors.surfaceContainerHighest,
                          child: Icon(
                            Icons.ondemand_video_outlined,
                            color: colors.onSurfaceVariant,
                            size: 36,
                          ),
                        ),
                      ),
                      if (v.isLive)
                        Positioned(
                          left: 8,
                          bottom: 8,
                          child: _thumbnailBadge('TRỰC TIẾP', Colors.red),
                        )
                      else
                        Positioned(
                          right: 8,
                          bottom: 8,
                          child: _thumbnailBadge(
                            Format.compactDuration(v.duration),
                            Colors.black87,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NetworkAvatar(
                    url: v.channelAvatarUrl,
                    radius: 18,
                    semanticLabel: v.channelName,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          v.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.28,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${v.channelName}  •  '
                          '${Format.compactNumber(v.viewCount)} lượt xem  •  '
                          '${Format.timeAgo(v.publishedAt)}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Thêm tùy chọn',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _showMessage('Đã mở tùy chọn video.'),
                    icon: const Icon(Icons.more_vert, size: 20),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _thumbnailBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
