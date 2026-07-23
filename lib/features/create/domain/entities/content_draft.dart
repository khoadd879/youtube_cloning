import 'package:youtube_clone/features/videos/domain/entities/video.dart';

enum ContentVisibility { public, unlisted, private }

extension ContentVisibilityLabel on ContentVisibility {
  String get label => switch (this) {
    ContentVisibility.public => 'Công khai',
    ContentVisibility.unlisted => 'Không công khai',
    ContentVisibility.private => 'Riêng tư',
  };
}

class VideoDraft {
  const VideoDraft({
    required this.title,
    required this.description,
    required this.sourcePath,
    required this.kind,
    required this.topics,
    required this.duration,
    required this.visibility,
  });

  final String title;
  final String description;
  final String sourcePath;
  final VideoKind kind;
  final Set<VideoTopic> topics;
  final Duration duration;
  final ContentVisibility visibility;
}

class CommunityPostDraft {
  const CommunityPostDraft({
    required this.text,
    required this.imagePath,
    required this.visibility,
  });

  final String text;
  final String? imagePath;
  final ContentVisibility visibility;
}

class LiveSessionDraft {
  const LiveSessionDraft({
    required this.title,
    required this.duration,
    required this.visibility,
  });

  final String title;
  final Duration duration;
  final ContentVisibility visibility;
}
