import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:youtube_clone/features/settings/presentation/providers/theme_provider.dart';
import 'package:youtube_clone/features/create/presentation/pages/create_screen.dart';
import 'package:youtube_clone/features/library/presentation/pages/account_screen.dart';
import 'package:youtube_clone/features/feed/presentation/pages/home_screen.dart';
import 'package:youtube_clone/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:youtube_clone/features/search/presentation/pages/search_screen.dart';
import 'package:youtube_clone/features/feed/presentation/pages/shorts_screen.dart';
import 'package:youtube_clone/features/subscriptions/presentation/pages/subscriptions_screen.dart';
import 'package:youtube_clone/features/videos/presentation/pages/video_detail_screen.dart';
import 'package:youtube_clone/features/shell/presentation/widgets/app_drawer.dart';
import 'package:youtube_clone/features/player/presentation/widgets/mini_player.dart';
import 'package:youtube_clone/features/player/presentation/widgets/mini_player_scope.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';

class RootScreen extends ConsumerStatefulWidget {
  const RootScreen({super.key});

  @override
  ConsumerState<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends ConsumerState<RootScreen> {
  int _selectedIndex = 0;
  // Mini-player state
  VideoPlayerController? _miniController;
  Video? _miniVideo;
  bool _createSheetOpen = false;
  bool _openingVideo = false;

  bool get _hasAppBar =>
      _selectedIndex == 0 || _selectedIndex == 3 || _selectedIndex == 4;

  List<Widget> get _screens => [
    const HomeScreen(),
    ShortsScreen(isVisible: _selectedIndex == 1 && !_createSheetOpen),
    const SizedBox.shrink(),
    const SubscriptionsScreen(),
    const AccountScreen(),
  ];

  void _onDestinationSelected(int index) {
    // Nút dấu cộng của YouTube là action mở sheet, không chuyển sang một tab.
    if (index == 2) {
      _openCreateSheet();
      return;
    }
    if (index == 1) _miniController?.pause();
    setState(() => _selectedIndex = index);
  }

  Future<void> _openCreateSheet() async {
    setState(() => _createSheetOpen = true);
    await showCreateSheet(context, ref);
    if (mounted) setState(() => _createSheetOpen = false);
  }

  Future<void> _openNotifications() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => NotificationsScreen(onOpenVideo: _openVideoDetail),
      ),
    );
  }

  void _handleDrawerAction(AppDrawerAction action) {
    switch (action) {
      case AppDrawerAction.music:
      case AppDrawerAction.youtubeMusic:
        _openHomeTopic(VideoTopic.music);
      case AppDrawerAction.gaming:
        _openHomeTopic(VideoTopic.gaming);
      case AppDrawerAction.news:
        _openHomeTopic(VideoTopic.news);
      case AppDrawerAction.sports:
        _openHomeTopic(VideoTopic.sports);
      case AppDrawerAction.kids:
        _openHomeTopic(VideoTopic.learning);
      case AppDrawerAction.memberships:
        _onDestinationSelected(3);
        _showMessage('Quản lý các kênh bạn theo dõi trong mục Subs.');
      case AppDrawerAction.studio:
        _onDestinationSelected(4);
        _showMessage('Bạn có thể quản lý video đã tạo trong mục You.');
      case AppDrawerAction.premium:
        unawaited(_showPremiumInfo());
    }
  }

  void _openHomeTopic(VideoTopic topic) {
    ref.read(homeSelectedTopicProvider.notifier).state = topic;
    _onDestinationSelected(0);
  }

  Future<void> _showPremiumInfo() async {
    final startTrial = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.workspace_premium_outlined, size: 36),
        title: const Text('YouTube Premium'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Trải nghiệm xem video không quảng cáo trong bản demo.'),
            SizedBox(height: 12),
            Text('• Phát video trong nền'),
            Text('• Nội dung tải xuống'),
            Text('• Truy cập YouTube Music'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Dùng thử'),
          ),
        ],
      ),
    );
    if (startTrial == true && mounted) {
      _showMessage('Đã kích hoạt trải nghiệm Premium trong bản demo.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openVideoDetail(
    Video video, {
    Duration initialPosition = Duration.zero,
    VideoPlayerController? transferredController,
  }) async {
    if (_openingVideo) return;
    _openingVideo = true;
    if (transferredController != null &&
        identical(transferredController, _miniController)) {
      // Bỏ MiniPlayer khỏi cây widget nhưng giữ nguyên controller/texture để
      // chuyển thẳng lên màn hình chi tiết, không phải tải video lại.
      setState(() {
        _miniController = null;
        _miniVideo = null;
      });
      await WidgetsBinding.instance.endOfFrame;
    } else {
      await _closeMiniPlayer();
    }
    if (!mounted) {
      if (transferredController != null) {
        await transferredController.dispose();
      }
      _openingVideo = false;
      return;
    }
    // 1. MỞ FULL SCREEN trước (đúng YouTube: bấm video → full).
    final minimized = await Navigator.push<MinimizedVideoPlayback>(
      context,
      // Dùng PageRouteBuilder để custom animation:
      // push: trượt từ dưới lên (đúng YouTube khi mở video).
      // pop:  trượt xuống dưới (đúng YouTube khi bấm nút thu nhỏ).
      _buildVideoDetailRoute(
        video,
        initialPosition: initialPosition,
        initialController: transferredController,
      ),
    );

    // 2. Khi pop về:
    //    - poppedVideo == null  → user bấm back/đóng → KHÔNG hiện mini.
    //    - poppedVideo != null  → user bấm nút thu nhỏ → TẠO mini-player.
    if (minimized == null || !mounted) {
      _openingVideo = false;
      return;
    }

    final controller = minimized.controller;
    if (!controller.value.isInitialized) {
      unawaited(controller.dispose());
      _openingVideo = false;
      return;
    }

    setState(() {
      _miniVideo = minimized.video;
      _miniController = controller;
    });
    _openingVideo = false;

    try {
      await controller.setLooping(true);
      if (!controller.value.isPlaying) await controller.play();
    } catch (e) {
      debugPrint('Mini-player handoff error: $e');
      if (mounted && identical(_miniController, controller)) {
        await _closeMiniPlayer();
      } else {
        await controller.dispose();
      }
    }
  }

  Future<void> _closeMiniPlayer() async {
    final controller = _miniController;
    if (controller == null) return;
    setState(() {
      _miniController = null;
      _miniVideo = null;
    });
    // Đợi MiniPlayer rời widget tree rồi mới hủy texture/decoder native.
    await WidgetsBinding.instance.endOfFrame;
    try {
      if (controller.value.isInitialized) await controller.pause();
      await controller.dispose();
    } catch (error) {
      debugPrint('Mini-player dispose error: $error');
    }
  }

  /// PageRoute trượt từ dưới lên khi mở, trượt xuống khi đóng.
  /// Giống animation mở/đóng video của YouTube thật.
  PageRouteBuilder<MinimizedVideoPlayback> _buildVideoDetailRoute(
    Video video, {
    required Duration initialPosition,
    VideoPlayerController? initialController,
  }) {
    return PageRouteBuilder<MinimizedVideoPlayback>(
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (_, _, _) => VideoDetailScreen(
        key: ValueKey('video-detail-${video.id}'),
        video: video,
        initialPosition: initialPosition,
        initialController: initialController,
      ),
      transitionsBuilder: (_, animation, _, child) {
        // animation: 0 → 1 khi push, 1 → 0 khi pop.
        // Dùng Slide để:
        //   - push: trượt từ offset (0, 1) → (0, 0) (từ dưới lên).
        //   - pop:  trượt ngược lại (0, 0) → (0, 1) (xuống dưới).
        final offset =
            Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );
        return SlideTransition(position: offset, child: child);
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    // Lấy theme hiện tại để hiện icon phù hợp.
    final themeMode = ref.watch(themeProvider);
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);

    return AppBar(
      automaticallyImplyLeading: false,
      titleSpacing: 12,
      title: Row(
        children: [
          InkWell(
            onTap: () => Scaffold.of(context).openDrawer(),
            borderRadius: BorderRadius.circular(4),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/youtube_logo.png',
                    height: 28,
                    width: 28,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'YouTube',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Expanded(child: SizedBox()),

          IconButton(
            tooltip: 'Thông báo',
            icon: Badge(
              isLabelVisible: unreadNotifications > 0,
              label: Text(
                unreadNotifications > 99 ? '99+' : '$unreadNotifications',
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: _openNotifications,
          ),
          IconButton(
            icon: Icon(
              themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
            ),
            tooltip: 'Đổi theme',
            onPressed: () {
              ref.read(themeProvider.notifier).toggle();
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchScreen(onOpenVideo: _openVideoDetail),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    final controller = _miniController;
    if (controller != null) unawaited(controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Inject _openVideoDetail vào HomeScreen + SubscriptionsScreen thông qua
    // callback — đơn giản nhất là dùng InheritedWidget hoặc callback prop.
    // Để tránh sửa cấu trúc hiện tại, dùng Navigator.push từ các screen
    // (đang có sẵn) — khi pop về, mini-player không tự động có.
    // → Cách đơn giản: mọi screen bấm video → push VideoDetailScreen +
    // RootScreen theo dõi route bằng cách lắng nghe didPop.
    return Scaffold(
      drawer: AppDrawer(onSelected: _handleDrawerAction),
      appBar: _hasAppBar ? _buildAppBar() : null,
      body: Stack(
        children: [
          // Wrap IndexedStack trong scope để VideoCard / Subs tile gọi
          // _openVideoDetail qua MiniPlayerScope.of(context)(video).
          MiniPlayerScope(
            onOpenVideo: _openVideoDetail,
            onStopVideo: (videoId) async {
              if (_miniVideo?.id == videoId) await _closeMiniPlayer();
            },
            child: IndexedStack(index: _selectedIndex, children: _screens),
          ),
          if (_miniController != null && _miniVideo != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: MiniPlayer(
                video: _miniVideo!,
                controller: _miniController!,
                onTap: () {
                  final video = _miniVideo;
                  final position = _miniController?.value.position;
                  if (video != null) {
                    _openVideoDetail(
                      video,
                      initialPosition: position ?? Duration.zero,
                      transferredController: _miniController,
                    );
                  }
                },
                onClose: () => unawaited(_closeMiniPlayer()),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF0F0F0F)
            : Colors.white,
        elevation: 0,
        indicatorColor: Colors.transparent,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.play_circle_outline),
            selectedIcon: Icon(Icons.play_circle_filled),
            label: 'Shorts',
          ),
          const NavigationDestination(
            icon: Icon(Icons.add_circle_outline, size: 34),
            selectedIcon: Icon(Icons.add_circle_outline, size: 34),
            label: 'Create',
          ),
          const NavigationDestination(
            icon: Icon(Icons.subscriptions_outlined),
            selectedIcon: Icon(Icons.subscriptions),
            label: 'Subs',
          ),
          // Tab You: icon = avatar user giống YouTube mobile thật.
          // selectedIcon thêm ring xanh dương để phân biệt trạng thái chọn.
          NavigationDestination(
            icon: const NetworkAvatar(
              url: 'https://picsum.photos/seed/me/200',
              radius: 16,
            ),
            selectedIcon: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : Colors.black,
                  width: 1,
                ),
              ),
              child: const NetworkAvatar(
                url: 'https://picsum.photos/seed/me/200',
                radius: 14,
              ),
            ),
            label: 'You',
          ),
        ],
      ),
    );
  }
}
