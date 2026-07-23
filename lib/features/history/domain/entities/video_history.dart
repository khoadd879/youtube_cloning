import 'package:youtube_clone/features/videos/domain/entities/video.dart';

class VideoHistory {
  final Video video;
  final double progress;
  final DateTime watchedAt;
  final VideoKind kind;
  const VideoHistory({
    required this.video,
    required this.kind,
    this.progress = 0,
    required this.watchedAt,
  });

  String get progressLabel {
    if (progress <= 0) return '';
    final total = video.duration.inSeconds;
    final cur = (total * progress).round();
    final m = cur ~/ 60;
    final s = cur % 60;
    return '$m:${s.toString().padLeft(2, '0')} / '
        '${video.duration.inMinutes}:${(video.duration.inSeconds % 60).toString().padLeft(2, '0')}';
  }

  int get progressPercent => (progress * 100).round();

  @override
  String toString() =>
      'VideoHistory(video: $video, progress: $progress, watchedAt: $watchedAt)';
}
