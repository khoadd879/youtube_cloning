import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/domain/entities/video_history.dart';
import 'package:youtube_clone/features/history/presentation/providers/history_provider.dart';
import 'package:youtube_clone/features/search/presentation/pages/search_screen.dart';
import 'package:youtube_clone/features/history/presentation/widgets/video_history.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, required this.onOpenVideo});

  final Future<void> Function(Video) onOpenVideo;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  // `null` = "Tất cả" — hiển thị tất cả kind.
  VideoKind? _selected;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  static const _chips = <(String, VideoKind?)>[
    ('Tất cả', null),
    ('Video', VideoKind.video),
    ('Shorts', VideoKind.shorts),
    ('Podcast', VideoKind.podcast),
    ('Âm nhạc', VideoKind.music),
  ];

  // Lấy data từ Notifier + lọc theo chip.
  // ref.watch: tự rebuild khi state đổi (thêm/xóa lịch sử).
  List<VideoHistory> _filtered(List<VideoHistory> all) {
    final query = _query.trim().toLowerCase();
    return all.where((item) {
      final matchesKind = _selected == null || item.kind == _selected;
      final matchesQuery =
          query.isEmpty ||
          item.video.title.toLowerCase().contains(query) ||
          item.video.channelName.toLowerCase().contains(query);
      return matchesKind && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ========== HÀM TIỆN ÍCH ==========

  /// Hiện dialog xác nhận xóa toàn bộ lịch sử.
  Future<void> _confirmClearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa toàn bộ lịch sử?'),
        content: const Text('Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    // Gọi Notifier.clearAll() — UI tự rebuild + lưu SharedPreferences.
    await ref.read(historyProvider.notifier).clearAll();
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(historyProvider);
    final filtered = _filtered(history);
    final historyPaused = ref.read(historyProvider.notifier).isPaused;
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
              final selected = await showMenu<_HistoryMenuAction>(
                context: context,
                position: RelativeRect.fromLTRB(
                  MediaQuery.of(context).size.width - 56,
                  kToolbarHeight,
                  8,
                  0,
                ),
                items: [
                  _menuItem(
                    _HistoryMenuAction.pause,
                    historyPaused
                        ? 'Tiếp tục lưu lịch sử xem'
                        : 'Tạm dừng lịch sử xem',
                  ),
                  _menuItem(
                    _HistoryMenuAction.clear,
                    'Xóa toàn bộ lịch sử xem',
                  ),
                  _menuItem(
                    _HistoryMenuAction.manage,
                    'Quản lý tất cả lịch sử',
                  ),
                  _menuItem(_HistoryMenuAction.tv, 'Xem trên TV'),
                  _menuItem(_HistoryMenuAction.help, 'Trợ giúp & phản hồi'),
                ],
              );
              if (!mounted || selected == null) return;

              switch (selected) {
                case _HistoryMenuAction.pause:
                  await ref.read(historyProvider.notifier).togglePaused();
                  if (mounted) {
                    _showMessage(
                      historyPaused
                          ? 'Đã tiếp tục lưu lịch sử xem.'
                          : 'Đã tạm dừng lịch sử xem.',
                    );
                  }
                case _HistoryMenuAction.clear:
                  await _confirmClearAll();
                case _HistoryMenuAction.manage:
                  _showMessage(
                    'Bạn đang có ${history.length} video trong lịch sử.',
                  );
                case _HistoryMenuAction.tv:
                  _showMessage('Chưa tìm thấy TV nào trong cùng mạng.');
                case _HistoryMenuAction.help:
                  _showMessage('Hãy gửi phản hồi từ trang dự án.');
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
                'Video đã xem',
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
                    hintText: 'Tìm kiếm trong lịch sử xem',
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
                    selectedColor: Colors.black,
                    backgroundColor: Colors.grey.shade200,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : Colors.black,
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
              child: filtered.isEmpty
                  ? const Center(child: Text('Không tìm thấy video phù hợp.'))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, i) => VideoHistoryView(
                        item: filtered[i],
                        onOpenVideo: widget.onOpenVideo,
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

enum _HistoryMenuAction { pause, clear, manage, tv, help }

PopupMenuEntry<_HistoryMenuAction> _menuItem(
  _HistoryMenuAction value,
  String label,
) {
  return PopupMenuItem<_HistoryMenuAction>(
    value: value,
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Text(label, style: const TextStyle(fontSize: 14)),
  );
}
