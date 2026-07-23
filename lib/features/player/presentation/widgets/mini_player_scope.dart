import 'package:flutter/material.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Inject RootScreen._openVideoDetail vào mọi descendant để
/// VideoCard / SubscriptionsVideoTile mở video đồng nhất (auto-show mini-player).
class MiniPlayerScope extends InheritedWidget {
  final Future<void> Function(Video) onOpenVideo;
  final Future<void> Function(String videoId) onStopVideo;

  const MiniPlayerScope({
    super.key,
    required this.onOpenVideo,
    required this.onStopVideo,
    required super.child,
  });

  static Future<void> Function(Video) of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MiniPlayerScope>();
    assert(scope != null, 'MiniPlayerScope.of() called with no scope above');
    return scope!.onOpenVideo;
  }

  static Future<void> stopVideo(BuildContext context, String videoId) {
    final scope = context.dependOnInheritedWidgetOfExactType<MiniPlayerScope>();
    assert(scope != null, 'MiniPlayerScope.stopVideo() has no scope above');
    return scope!.onStopVideo(videoId);
  }

  @override
  bool updateShouldNotify(MiniPlayerScope oldWidget) =>
      oldWidget.onOpenVideo != onOpenVideo ||
      oldWidget.onStopVideo != onStopVideo;
}
