import 'package:flutter/material.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';

// Widget hiển thị 1 playlist dạng dòng (ảnh trái + text phải).
// StatelessWidget = không có state, chỉ nhận data rồi vẽ.
class PlaylistTile extends ConsumerWidget {
  final Playlist playlist; // data truyền vào
  final VoidCallback? onTap; // hàm chạy khi bấm vào card (optional)

  const PlaylistTile({super.key, required this.playlist, this.onTap});

  /// Hiện dialog nhập tên mới. Trả về tên mới (hoặc null nếu hủy).
  Future<String?> _showRenameDialog(BuildContext context) async {
    final controller = TextEditingController(text: playlist.name);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi tên playlist'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nhập tên mới'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Lấy theme để biết đang sáng hay tối.
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Các màu phụ thuộc theme — tính 1 lần để dùng nhiều chỗ.
    final titleColor = isDark ? Colors.white : Colors.black;
    final metaColor = isDark ? Colors.grey.shade400 : Colors.grey.shade700;
    final placeholderColor = isDark
        ? Colors.grey.shade700
        : Colors.grey.shade300;

    return InkWell(
      // InkWell giúp card có hiệu ứng gợn sóng khi bấm (ripple).
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ============ ẢNH BÌA TRÁI ============
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                playlist.thumbnail,
                width: 160,
                height: 90,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 160,
                  height: 90,
                  color: placeholderColor,
                  child: Icon(
                    Icons.playlist_play,
                    color: isDark ? Colors.white70 : Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // ============ TEXT PHẢI ============
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Tên playlist - 2 dòng max, đậm
                  Text(
                    playlist.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Tên kênh
                  Text(
                    playlist.channel,
                    style: TextStyle(fontSize: 12, color: metaColor),
                  ),
                  const SizedBox(height: 2),
                  // Số video + biểu tượng riêng tư
                  Row(
                    children: [
                      Text(
                        '${playlist.actualVideoCount} video',
                        style: TextStyle(fontSize: 12, color: metaColor),
                      ),
                      if (playlist.isPrivate) ...[
                        const SizedBox(width: 4),
                        Text('·', style: TextStyle(color: metaColor)),
                        const SizedBox(width: 4),
                        Icon(Icons.lock, size: 12, color: metaColor),
                        const SizedBox(width: 2),
                        Text(
                          'Riêng tư',
                          style: TextStyle(fontSize: 12, color: metaColor),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // ============ NÚT 3 CHẤM (PopupMenuButton tự đặt vị trí) ============
            PopupMenuButton<_PlaylistTileMenuAction>(
              icon: Icon(
                Icons.more_vert,
                color: isDark ? Colors.white70 : Colors.black54,
                size: 20,
              ),
              // Vị trí popup: ngay dưới nút (mặc định của PopupMenuButton).
              position: PopupMenuPosition.under,
              // Hiện menu khi bấm — trả về action được chọn (hoặc null nếu hủy).
              onSelected: (action) async {
                if (action == _PlaylistTileMenuAction.rename) {
                  // 1. Hiện dialog hỏi tên mới.
                  final newName = await _showRenameDialog(context);
                  if (newName == null || newName.isEmpty) return;
                  // 2. Gọi Notifier đổi tên.
                  ref
                      .read(playlistProvider.notifier)
                      .rename(playlist.id, newName);
                } else if (action == _PlaylistTileMenuAction.delete) {
                  ref.read(playlistProvider.notifier).remove(playlist.id);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: _PlaylistTileMenuAction.rename,
                  child: Text('Đổi tên'),
                ),
                const PopupMenuItem(
                  value: _PlaylistTileMenuAction.delete,
                  child: Text('Xóa'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

enum _PlaylistTileMenuAction { rename, delete }
