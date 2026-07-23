import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Một kênh đã sub — chứa danh sách video của riêng kênh đó.
class Channel {
  final String id;
  final String name;
  final String avatarUrl;
  final String handle;
  final List<Video> videos;

  Channel({
    required this.id,
    required this.name,
    required this.avatarUrl,
    required this.handle,
    required this.videos,
  });
}
