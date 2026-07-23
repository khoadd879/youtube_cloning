import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/presentation/providers/playlist_provider.dart';
import 'package:youtube_clone/features/playlists/presentation/pages/playlist_detail_screen.dart';
import 'package:youtube_clone/features/search/presentation/pages/search_screen.dart';
import 'package:youtube_clone/features/playlists/presentation/widgets/playlist_tile.dart';

class PlaylistScreen extends ConsumerStatefulWidget {
  const PlaylistScreen({super.key, required this.onOpenVideo});

  final Future<void> Function(Video) onOpenVideo;

  @override
  ConsumerState<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends ConsumerState<PlaylistScreen> {
  // `null` = "Tất cả". Khác null = lọc theo trạng thái riêng tư / công khai.
  bool? _selected;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _sortAscending = false;

  static const _chips = <(String, bool?)>[
    ('Tất cả', null),
    ('Công khai', false),
    ('Riêng tư', true),
  ];

  List<Playlist> get _filtered {
    // ref.watch: tự rebuild khi state playlist đổi (thêm/xóa/sửa).
    final all = ref.watch(playlistProvider);
    final byVisibility = _selected == null
        ? all
        : all.where((p) => p.isPrivate == _selected).toList();
    final query = _query.trim().toLowerCase();
    final result = byVisibility
        .where((playlist) => playlist.name.toLowerCase().contains(query))
        .toList();
    if (_sortAscending) {
      result.sort((a, b) => a.name.compareTo(b.name));
    }
    return result;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========== HÀM TIỆN ÍCH ==========

  /// Hiện dialog nhập tên playlist mới.
  /// Bấm "Tạo" → gọi Notifier.add() → UI tự rebuild + lưu SharedPreferences.
  Future<void> _showCreateDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tạo danh sách phát mới'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nhập tên playlist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Tạo'),
          ),
        ],
      ),
    );

    if (name == null || name.isEmpty) return;

    // ref.read: lấy Notifier 1 lần để gọi .add().
    // Không dùng watch ở đây vì ta chỉ muốn GỌI hàm, không cần rebuild.
    final newPlaylist = Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      videoCount: 0,
      thumbnail:
          'https://picsum.photos/seed/${DateTime.now().millisecondsSinceEpoch}/640/360',
      channel: 'Khoa Nguyễn',
    );
    await ref.read(playlistProvider.notifier).add(newPlaylist);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, size: 20),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(onOpenVideo: widget.onOpenVideo),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, size: 20),
            onPressed: () async {
              final selected = await showMenu<_PlaylistMenuAction>(
                context: context,
                position: RelativeRect.fromLTRB(
                  MediaQuery.of(context).size.width - 56,
                  kToolbarHeight,
                  8,
                  0,
                ),
                items: [
                  _menuItem(
                    _PlaylistMenuAction.newPlaylist,
                    'Tạo danh sách phát mới',
                  ),
                  _menuItem(_PlaylistMenuAction.sort, 'Sắp xếp'),
                  _menuItem(_PlaylistMenuAction.help, 'Trợ giúp & phản hồi'),
                ],
              );
              if (!mounted || selected == null) return;
              switch (selected) {
                case _PlaylistMenuAction.newPlaylist:
                  await _showCreateDialog();
                case _PlaylistMenuAction.sort:
                  setState(() => _sortAscending = !_sortAscending);
                  _showMessage(
                    _sortAscending
                        ? 'Đang sắp xếp theo tên A–Z.'
                        : 'Đã dùng thứ tự mặc định.',
                  );
                case _PlaylistMenuAction.help:
                  _showMessage(
                    'Bạn có thể tạo, đổi tên hoặc xóa playlist tại đây.',
                  );
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Builder(
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'Danh sách phát',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
              child: Container(
                decoration: BoxDecoration(color: Colors.grey.shade200),
                child: TextField(
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm danh sách phát',
                    hintStyle: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 20,
                      color: Colors.grey.shade700,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _chips.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final (label, kind) = _chips[i];
                  final selected = _selected == kind;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) {
                      setState(() {
                        _selected = kind;
                      });
                    },
                    selectedColor: Theme.of(context).colorScheme.onSurface,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    labelStyle: TextStyle(
                      color: selected
                          ? Theme.of(context).colorScheme.surface
                          : Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                    showCheckmark: false,
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _filtered.isEmpty
                  ? const Center(
                      child: Text('Không tìm thấy playlist phù hợp.'),
                    )
                  : ListView.builder(
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => PlaylistTile(
                        playlist: _filtered[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlaylistDetailScreen(
                              playlistId: _filtered[i].id,
                              onOpenVideo: widget.onOpenVideo,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }
}

enum _PlaylistMenuAction { newPlaylist, sort, help }

PopupMenuEntry<_PlaylistMenuAction> _menuItem(
  _PlaylistMenuAction value,
  String label,
) {
  return PopupMenuItem<_PlaylistMenuAction>(
    value: value,
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Text(label, style: const TextStyle(fontSize: 14)),
  );
}
