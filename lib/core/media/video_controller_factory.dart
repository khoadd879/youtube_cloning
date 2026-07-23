import 'package:video_player/video_player.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/core/media/video_controller_factory_stub.dart'
    if (dart.library.io) 'package:youtube_clone/core/media/video_controller_factory_io.dart'
    if (dart.library.js_interop) 'package:youtube_clone/core/media/video_controller_factory_web.dart'
    as platform;

VideoPlayerController createVideoController(Video video) {
  return platform.createPlatformVideoController(
    networkUrl: video.videoUrl,
    localPath: video.localVideoPath,
  );
}
