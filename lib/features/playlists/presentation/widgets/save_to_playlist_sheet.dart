import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';

/// Bottom-sheet để chọn / tạo playlist để lưu video hiện tại.
Future<void> showSaveToPlaylistSheet(BuildContext context, Video video) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SaveToPlaylistSheet(video: video),
  );
}

class SaveToPlaylistSheet extends ConsumerStatefulWidget {
  final Video video;

  const SaveToPlaylistSheet({super.key, required this.video});

  @override
  ConsumerState<SaveToPlaylistSheet> createState() =>
      _SaveToPlaylistSheetState();
}

class _SaveToPlaylistSheetState extends ConsumerState<SaveToPlaylistSheet> {
  // Chống mở nhiều dialog create cùng lúc (double-tap / spam).
  bool _isCreating = false;

  Future<void> _createPlaylist() async {
    if (_isCreating) return;
    setState(() => _isCreating = true);

    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NewPlaylistDialog(),
    );

    if (!mounted) return;

    if (name != null && name.isNotEmpty) {
      final id = 'pl_${DateTime.now().microsecondsSinceEpoch}';
      await ref
          .read(playlistProvider.notifier)
          .add(
            Playlist(
              id: id,
              name: name,
              videoCount: 1,
              thumbnail: widget.video.thumbnailUrl,
              channel: widget.video.channelName,
              videoIds: [widget.video.id],
              savedVideos: [widget.video],
            ),
          );
    }

    if (mounted) setState(() => _isCreating = false);
  }

  @override
  Widget build(BuildContext context) {
    final playlists = ref.watch(playlistProvider);

    // Chiều cao cố định cho danh sách → tránh overflow khi bàn phím bật /
    // khi có nhiều playlist. Phần còn lại (header + nút) co lại tự nhiên.
    const double listHeight = 360;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Lưu video vào…',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: listHeight,
              child: ListView.builder(
                itemCount: playlists.length,
                itemBuilder: (context, index) {
                  final playlist = playlists[index];
                  return CheckboxListTile(
                    value: playlist.videoIds.contains(widget.video.id),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(playlist.name),
                    subtitle: Text(
                      '${playlist.actualVideoCount} video'
                      '${playlist.isPrivate ? ' · Riêng tư' : ''}',
                    ),
                    onChanged: (_) => ref
                        .read(playlistProvider.notifier)
                        .toggleVideo(
                          playlist.id,
                          widget.video.id,
                          video: widget.video,
                        ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  // Disable khi đang tạo → chống double-tap re-entrant.
                  onPressed: _isCreating ? null : _createPlaylist,
                  icon: _isCreating
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: const Text('Danh sách phát mới'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog Stateful riêng sở hữu TextEditingController → dispose đúng chuẩn
/// trong State.dispose, không cần workaround addPostFrameCallback.
class _NewPlaylistDialog extends StatefulWidget {
  const _NewPlaylistDialog();

  @override
  State<_NewPlaylistDialog> createState() => _NewPlaylistDialogState();
}

class _NewPlaylistDialogState extends State<_NewPlaylistDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tạo danh sách phát mới'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(hintText: 'Nhập tên playlist'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        TextButton(onPressed: _submit, child: const Text('Tạo')),
      ],
    );
  }
}
