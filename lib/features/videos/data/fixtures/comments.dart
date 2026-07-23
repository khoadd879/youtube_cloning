import 'package:youtube_clone/features/videos/domain/entities/comment.dart';

/// Mock comments dùng cho các Short — cùng pattern với sample_videos.
final List<Comment> kSampleComments = [
  Comment(
    id: 'c1',
    authorName: 'Nguyễn Văn A',
    authorAvatarUrl: 'https://i.pravatar.cc/150?img=11',
    text: 'Video hay quá bro, cảm ơn đã chia sẻ! 🔥',
    likeCount: 234,
    publishedAt: DateTime.now().subtract(const Duration(hours: 2)),
  ),
  Comment(
    id: 'c2',
    authorName: 'Trần Thị B',
    authorAvatarUrl: 'https://i.pravatar.cc/150?img=12',
    text: 'Mình đã xem đi xem lại 3 lần rồi, vẫn chưa chán 😂',
    likeCount: 89,
    publishedAt: DateTime.now().subtract(const Duration(hours: 5)),
  ),
  Comment(
    id: 'c3',
    authorName: 'Lê Hoàng C',
    authorAvatarUrl: 'https://i.pravatar.cc/150?img=13',
    text: 'Ai biết chỗ mua đồ như trong video không ạ?',
    likeCount: 12,
    publishedAt: DateTime.now().subtract(const Duration(hours: 8)),
  ),
  Comment(
    id: 'c4',
    authorName: 'Phạm Minh D',
    authorAvatarUrl: 'https://i.pravatar.cc/150?img=14',
    text: 'Sub kênh này lâu rồi, content luôn chất lượng ❤️',
    likeCount: 567,
    publishedAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  Comment(
    id: 'c5',
    authorName: 'Hoàng Yến E',
    authorAvatarUrl: 'https://i.pravatar.cc/150?img=15',
    text: 'Bạn ơi quay thêm về chủ đề này nha!',
    likeCount: 45,
    publishedAt: DateTime.now().subtract(const Duration(days: 2)),
  ),
];
