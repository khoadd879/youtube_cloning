import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Contract của domain. Tầng domain không biết dữ liệu đến từ HTTP hay SQLite.
abstract interface class VideoRepository {
  Future<List<Video>> fetchVideos({
    int page = 1,
    int rows = 18,
    VideoKind kind = VideoKind.video,
  });

  Future<Video?> fetchVideoById(String videoId);
}
