import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformVideoController({
  required String networkUrl,
  required String? localPath,
}) {
  // image_picker_web trả blob URL trong XFile.path, video_player_web phát được URL này.
  final source = localPath?.isNotEmpty == true ? localPath! : networkUrl;
  return VideoPlayerController.networkUrl(Uri.parse(source));
}
