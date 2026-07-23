enum VideoKind { video, shorts, podcast, music }

/// Chủ đề dùng để lọc video ở màn hình Home.
///
/// Tách chủ đề khỏi [VideoKind] vì một podcast vẫn có thể nói về Flutter,
/// và một video âm nhạc cũng có thể đang phát trực tiếp.
enum VideoTopic {
  flutter,
  music,
  gaming,
  sports,
  live,
  mix,
  news,
  learning,
  podcast,
}

class Video {
  final String id;
  final String title;
  final String description;
  final String channelName;
  final String thumbnailUrl;
  final String channelAvatarUrl;
  final int viewCount;
  final DateTime publishedAt;
  final Duration duration;
  final VideoKind kind;
  final Set<VideoTopic> topics;
  final bool isLive;

  // URL video thật để player phát. Mặc định dùng Big Buck Bunny (public sample).
  final String videoUrl;
  // File do người dùng vừa chọn. Nếu có, player ưu tiên file này hơn videoUrl.
  final String? localVideoPath;

  const Video({
    required this.id,
    required this.title,
    this.description = '',
    required this.channelName,
    required this.thumbnailUrl,
    required this.channelAvatarUrl,
    required this.viewCount,
    required this.publishedAt,
    required this.duration,
    this.kind = VideoKind.video,
    this.topics = const {VideoTopic.learning},
    this.isLive = false,
    this.videoUrl =
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    this.localVideoPath,
  });
}
