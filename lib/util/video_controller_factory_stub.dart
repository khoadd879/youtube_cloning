import 'package:video_player/video_player.dart';

VideoPlayerController createPlatformVideoController({
  required String networkUrl,
  required String? localPath,
}) {
  final source = localPath?.isNotEmpty == true ? localPath! : networkUrl;
  return VideoPlayerController.networkUrl(Uri.parse(source));
}
