import 'package:youtube_clone/features/feed/domain/repositories/video_repository.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

class GetVideoById {
  const GetVideoById(this._repository);

  final VideoRepository _repository;

  Future<Video?> call(String videoId) {
    return _repository.fetchVideoById(videoId);
  }
}
