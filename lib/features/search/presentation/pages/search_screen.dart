import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/search/presentation/providers/search_history_provider.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/video_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.onOpenVideo});

  final Future<void> Function(Video)? onOpenVideo;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Video> _results(List<Video> videos) {
    if (_query.trim().isEmpty) return const [];
    final q = _query.toLowerCase();
    return videos
        .where(
          (v) =>
              v.title.toLowerCase().contains(q) ||
              v.channelName.toLowerCase().contains(q),
        )
        .toList();
  }

  /// Lưu query vào lịch sử tìm kiếm (provider).
  /// Gọi khi user bấm Enter hoặc chọn suggestion.
  void _commitSearch(String q) {
    ref.read(searchHistoryProvider.notifier).add(q);
  }

  @override
  Widget build(BuildContext context) {
    final createdVideos = ref.watch(
      createdContentProvider.select((state) => state.videos),
    );
    final remoteVideos = ref.watch(homeFeedProvider).asData?.value ?? const [];
    final results = _results([...createdVideos, ...remoteVideos]);
    final hasQuery = _query.trim().isNotEmpty;
    final theme = Theme.of(context);

    // Lấy lịch sử tìm kiếm từ provider — watch để tự rebuild.
    final recentList = ref.watch(searchHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        titleTextStyle: TextStyle(
          fontSize: 18,
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.normal,
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
          // Bấm Enter → lưu vào lịch sử.
          onSubmitted: (v) => _commitSearch(v),
          style: TextStyle(fontSize: 18, color: theme.colorScheme.onSurface),
          decoration: InputDecoration(
            hintText: 'Tìm kiếm trên YouTube',
            hintStyle: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
              fontWeight: FontWeight.normal,
            ),
            border: InputBorder.none,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () {
                      _controller.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic_none),
            tooltip: 'Tìm kiếm bằng giọng nói',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tính năng giọng nói sẽ được bổ sung sau'),
                duration: Duration(seconds: 1),
              ),
            ),
          ),
        ],
      ),
      body: !hasQuery
          ? _buildEmptyState(recentList)
          : results.isEmpty
          ? const Center(child: Text('Không tìm thấy kết quả'))
          : ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, i) =>
                  VideoCard(video: results[i], onOpenVideo: widget.onOpenVideo),
            ),
    );
  }

  Widget _buildEmptyState(List<String> recentList) {
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Đã tìm gần đây',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              if (recentList.isNotEmpty)
                TextButton(
                  onPressed: () =>
                      ref.read(searchHistoryProvider.notifier).clear(),
                  child: const Text('Xóa hết'),
                ),
            ],
          ),
        ),
        if (recentList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Chưa có lịch sử tìm kiếm.',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recentList
                  .map(
                    (r) => InputChip(
                      label: Text(r),
                      onDeleted: () =>
                          ref.read(searchHistoryProvider.notifier).remove(r),
                      onPressed: () {
                        _controller.text = r;
                        setState(() => _query = r);
                      },
                    ),
                  )
                  .toList(),
            ),
          ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            'Khám phá',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.4,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            _trendingTile('Âm nhạc', Colors.pink, Icons.music_note),
            _trendingTile('Trò chơi', Colors.blue, Icons.sports_esports),
            _trendingTile('Tin tức', Colors.orange, Icons.newspaper),
            _trendingTile('Flutter', Colors.teal, Icons.flutter_dash),
          ],
        ),
      ],
    );
  }

  Widget _trendingTile(String label, Color color, IconData icon) {
    return Semantics(
      button: true,
      label: 'Tìm kiếm $label',
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          _controller.text = label;
          _commitSearch(label);
          setState(() => _query = label);
        },
        child: Container(
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                bottom: -8,
                child: Icon(icon, size: 64, color: Colors.white24),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
