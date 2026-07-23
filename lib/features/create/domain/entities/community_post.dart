import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.text,
    required this.imagePath,
    required this.visibility,
    required this.publishedAt,
  });

  final String id;
  final String text;
  final String? imagePath;
  final ContentVisibility visibility;
  final DateTime publishedAt;
}
