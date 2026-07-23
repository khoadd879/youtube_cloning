import 'package:flutter/material.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/video_card.dart';

class VideoCollectionScreen extends StatefulWidget {
  const VideoCollectionScreen({
    super.key,
    required this.title,
    required this.videos,
    required this.onOpenVideo,
    this.onDeleteVideo,
    this.emptyMessage = 'Chưa có video trong mục này.',
  });

  final String title;
  final List<Video> videos;
  final Future<void> Function(Video) onOpenVideo;
  final Future<bool> Function(Video)? onDeleteVideo;
  final String emptyMessage;

  @override
  State<VideoCollectionScreen> createState() => _VideoCollectionScreenState();
}

class _VideoCollectionScreenState extends State<VideoCollectionScreen> {
  final Set<String> _removedVideoIds = {};

  @override
  Widget build(BuildContext context) {
    final videos = widget.videos
        .where((video) => !_removedVideoIds.contains(video.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: videos.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(widget.emptyMessage, textAlign: TextAlign.center),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 12, bottom: 24),
              itemCount: videos.length,
              itemBuilder: (_, index) {
                final video = videos[index];
                return VideoCard(
                  video: video,
                  onOpenVideo: widget.onOpenVideo,
                  onDelete: widget.onDeleteVideo == null
                      ? null
                      : () async {
                          final deleted = await widget.onDeleteVideo!(video);
                          if (deleted && mounted) {
                            setState(() => _removedVideoIds.add(video.id));
                          }
                        },
                );
              },
            ),
    );
  }
}
