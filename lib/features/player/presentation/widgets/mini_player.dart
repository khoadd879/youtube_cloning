import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';

/// Mini-player dính đáy màn hình — hiển thị khi user rời VideoDetailScreen
/// nhưng video vẫn đang phát. Tap → mở lại detail. Close → dừng + dispose.
class MiniPlayer extends StatefulWidget {
  final Video video;
  final VideoPlayerController controller;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const MiniPlayer({
    super.key,
    required this.video,
    required this.controller,
    required this.onTap,
    required this.onClose,
  });

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _isPlaying = widget.controller.value.isPlaying;
    widget.controller.addListener(_tick);
  }

  void _tick() {
    if (!mounted) return;
    final p = widget.controller.value.isPlaying;
    if (p != _isPlaying) setState(() => _isPlaying = p);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: InkWell(
        onTap: widget.onTap,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              // Video preview 80x60 (16:12 ratio để fill height)
              SizedBox(
                width: 90,
                height: 60,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    VideoPlayer(widget.controller),
                    if (!_isPlaying)
                      Container(
                        color: Colors.black54,
                        child: const Icon(
                          Icons.play_arrow,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.video.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                    Text(
                      widget.video.channelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade300,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _isPlaying
                        ? widget.controller.pause()
                        : widget.controller.play();
                    _isPlaying = !_isPlaying;
                  });
                },
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
