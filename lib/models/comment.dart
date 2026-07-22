/// Model cho comment — giống Video, immutable + factory constructor.
class Comment {
  final String id;
  final String authorName;
  final String authorAvatarUrl;
  final String text;
  final int likeCount;
  final DateTime publishedAt;

  Comment({
    required this.id,
    required this.authorName,
    required this.authorAvatarUrl,
    required this.text,
    required this.likeCount,
    required this.publishedAt,
  });
}
