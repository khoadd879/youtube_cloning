import 'package:youtube_clone/features/history/domain/entities/video_history.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

DateTime _today() => DateTime.now();
DateTime _daysAgo(int n) => DateTime.now().subtract(Duration(days: n));

/// Helper: lấy video theo index, an toàn khi list ngắn (wrap-around).
Video _v(int i) => kSampleVideos[i % kSampleVideos.length];

final List<VideoHistory> kSampleHistory = [
  VideoHistory(
    video: _v(0),
    kind: _v(0).kind,
    progress: 0.62,
    watchedAt: _today(),
  ),
  VideoHistory(
    video: _v(16),
    kind: _v(16).kind,
    progress: 0.3,
    watchedAt: _today().subtract(const Duration(hours: 4)),
  ),
  VideoHistory(
    video: _v(6),
    kind: _v(6).kind,
    progress: 0.95,
    watchedAt: _daysAgo(1),
  ),
  VideoHistory(
    video: _v(3),
    kind: _v(3).kind,
    progress: 0.05,
    watchedAt: _daysAgo(2),
  ),
  VideoHistory(
    video: _v(1),
    kind: _v(1).kind,
    progress: 0.7,
    watchedAt: _daysAgo(5),
  ),
];
