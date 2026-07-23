import 'package:youtube_clone/features/feed/domain/repositories/video_repository.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

class GetFeedVideos {
  const GetFeedVideos(this._repository);

  final VideoRepository _repository;

  Future<List<Video>> call({
    int page = 1,
    int rows = 18,
    VideoKind kind = VideoKind.video,
  }) {
    return _repository.fetchVideos(page: page, rows: rows, kind: kind);
  }
}
