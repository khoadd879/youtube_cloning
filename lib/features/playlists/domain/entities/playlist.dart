import 'package:youtube_clone/features/videos/domain/entities/video.dart';

// Model = "khuôn" để mô tả 1 playlist.
// toJson/fromJson: dùng khi lưu vào SharedPreferences (chỉ hỗ trợ String).
class Playlist {
  final String id;
  final String name;
  final int videoCount;
  final String thumbnail;
  final String channel;
  final bool isPrivate;
  final List<String> videoIds;
  final List<Video> savedVideos;

  const Playlist({
    required this.id,
    required this.name,
    required this.videoCount,
    required this.thumbnail,
    required this.channel,
    this.isPrivate = false,
    this.videoIds = const [],
    this.savedVideos = const [],
  });

  /// Số lượng thật dựa trên các ID có thể mở, không dùng số mock cũ để vẽ UI.
  int get actualVideoCount => videoIds.length;

  // Chuyển object → Map để có thể jsonEncode.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'videoCount': videoCount,
    'thumbnail': thumbnail,
    'channel': channel,
    'isPrivate': isPrivate,
    'videoIds': videoIds,
    'savedVideos': savedVideos.map(_videoToJson).toList(),
  };

  // Từ Map → object. Dùng khi đọc từ SharedPreferences.
  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
    id: json['id'] as String,
    name: json['name'] as String,
    videoCount: json['videoCount'] as int,
    thumbnail: json['thumbnail'] as String,
    channel: json['channel'] as String,
    isPrivate: json['isPrivate'] as bool? ?? false,
    videoIds: List<String>.from(json['videoIds'] as List<dynamic>? ?? const []),
    savedVideos: [
      for (final item in json['savedVideos'] as List<dynamic>? ?? const [])
        _videoFromJson(item as Map<String, dynamic>),
    ],
  );

  static Map<String, dynamic> _videoToJson(Video video) => {
    'id': video.id,
    'title': video.title,
    'description': video.description,
    'channelName': video.channelName,
    'thumbnailUrl': video.thumbnailUrl,
    'channelAvatarUrl': video.channelAvatarUrl,
    'viewCount': video.viewCount,
    'publishedAt': video.publishedAt.toIso8601String(),
    'durationSeconds': video.duration.inSeconds,
    'kind': video.kind.name,
    'topics': video.topics.map((topic) => topic.name).toList(),
    'isLive': video.isLive,
    'videoUrl': video.videoUrl,
    'localVideoPath': video.localVideoPath,
  };

  static Video _videoFromJson(Map<String, dynamic> json) => Video(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    channelName: json['channelName'] as String,
    thumbnailUrl: json['thumbnailUrl'] as String,
    channelAvatarUrl: json['channelAvatarUrl'] as String,
    viewCount: json['viewCount'] as int? ?? 0,
    publishedAt: DateTime.parse(json['publishedAt'] as String),
    duration: Duration(seconds: json['durationSeconds'] as int? ?? 0),
    kind: VideoKind.values.firstWhere(
      (kind) => kind.name == json['kind'],
      orElse: () => VideoKind.video,
    ),
    topics: {
      for (final name in json['topics'] as List<dynamic>? ?? const [])
        VideoTopic.values.firstWhere(
          (topic) => topic.name == name,
          orElse: () => VideoTopic.learning,
        ),
    },
    isLive: json['isLive'] as bool? ?? false,
    videoUrl:
        json['videoUrl'] as String? ??
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    localVideoPath: json['localVideoPath'] as String?,
  );
}
