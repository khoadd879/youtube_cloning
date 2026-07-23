import 'package:youtube_clone/features/feed/data/datasources/archive_video_remote_data_source.dart';
import 'package:youtube_clone/features/feed/data/datasources/video_cache_local_data_source.dart';
import 'package:youtube_clone/features/feed/domain/repositories/video_repository.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Repository phối hợp API và DB theo chiến lược network-first:
/// API thành công -> cập nhật cache; API lỗi -> trả cache nếu có.
class VideoRepositoryImpl implements VideoRepository {
  const VideoRepositoryImpl({required this.remote, required this.local});

  final VideoRemoteDataSource remote;
  final VideoLocalDataSource local;

  @override
  Future<List<Video>> fetchVideos({
    int page = 1,
    int rows = 18,
    VideoKind kind = VideoKind.video,
  }) async {
    late final List<Video> videos;
    try {
      videos = await remote.fetchVideos(page: page, rows: rows, kind: kind);
    } catch (_) {
      final cached = await local.readFeed(page: page, kind: kind);
      if (cached.isNotEmpty) return cached;
      rethrow;
    }

    // Cache là tối ưu offline; lỗi ghi cache không được làm mất dữ liệu API
    // vừa tải thành công.
    try {
      await local.replaceFeed(page: page, kind: kind, videos: videos);
    } catch (_) {
      // Lần tải tiếp theo vẫn có thể thử ghi lại.
    }
    return videos;
  }

  @override
  Future<Video?> fetchVideoById(String videoId) async {
    try {
      return await remote.fetchVideoById(videoId) ??
          await local.readVideoById(videoId);
    } catch (_) {
      final cached = await local.readVideoById(videoId);
      if (cached != null) return cached;
      rethrow;
    }
  }
}
