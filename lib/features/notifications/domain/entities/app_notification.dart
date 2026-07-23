import 'package:youtube_clone/features/videos/domain/entities/video.dart';

enum AppNotificationType { newVideo }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.video,
  });

  final String id;
  final AppNotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final Video video;
}
