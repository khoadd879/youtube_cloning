import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/feed/presentation/providers/feed_providers.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/video_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _filters = <(String, VideoTopic?)>[
    ('Tất cả', null),
    ('Âm nhạc', VideoTopic.music),
    ('Trò chơi', VideoTopic.gaming),
    ('Thể thao', VideoTopic.sports),
    ('Trực tiếp', VideoTopic.live),
    ('Kết hợp', VideoTopic.mix),
    ('Tin tức', VideoTopic.news),
    ('Học tập', VideoTopic.learning),
    ('Podcasts', VideoTopic.podcast),
  ];

  List<Video> _visibleVideos(List<Video> feed, VideoTopic? topic) {
    if (topic == null) return feed;
    return feed.where((video) => video.topics.contains(topic)).toList();
  }

  Future<void> _refreshFeed() async {
    final pageNotifier = ref.read(homeFeedPageProvider.notifier);
    pageNotifier.state = pageNotifier.state >= 50 ? 1 : pageNotifier.state + 1;
    await ref.read(homeFeedProvider.future);
  }

  String _selectedLabel(VideoTopic? topic) =>
      _filters.firstWhere((filter) => filter.$2 == topic).$1;

  @override
  Widget build(BuildContext context) {
    final createdVideos = ref.watch(
      createdContentProvider.select((state) => state.videos),
    );
    final remoteFeed = ref.watch(homeFeedProvider);
    final selectedTopic = ref.watch(homeSelectedTopicProvider);
    return Column(
      children: [
        _buildChipBar(selectedTopic),
        const Divider(height: 1),
        Expanded(
          child: _buildFeedBody(remoteFeed, createdVideos, selectedTopic),
        ),
      ],
    );
  }

  Widget _buildFeedBody(
    AsyncValue<List<Video>> remoteFeed,
    List<Video> createdVideos,
    VideoTopic? selectedTopic,
  ) {
    final remoteVideos = remoteFeed.asData?.value;
    if (remoteVideos != null || createdVideos.isNotEmpty) {
      final videos = _visibleVideos([
        ...createdVideos,
        ...?remoteVideos,
      ], selectedTopic);
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: RefreshIndicator(
          key: ValueKey((selectedTopic, ref.watch(homeFeedPageProvider))),
          color: const Color(0xFFFF0033),
          onRefresh: _refreshFeed,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 4, bottom: 20),
            itemCount: videos.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return _FeedHeader(
                  label: _selectedLabel(selectedTopic),
                  videoCount: videos.length,
                );
              }
              return VideoCard(video: videos[index - 1]);
            },
          ),
        ),
      );
    }

    return remoteFeed.when(
      data: (_) => const Center(child: Text('Chưa có video trong Home.')),
      loading: () => const Center(
        child: CircularProgressIndicator(color: Color(0xFFFF0033)),
      ),
      error: (error, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 44),
              const SizedBox(height: 12),
              Text('$error', textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => ref.invalidate(homeFeedProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChipBar(VideoTopic? selectedTopic) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _filters.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Material(
              color: isDark ? const Color(0xFF272727) : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => Scaffold.of(context).openDrawer(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 11),
                  child: Icon(Icons.explore_outlined, size: 21),
                ),
              ),
            );
          }

          final filter = _filters[index - 1];
          final isSelected = filter.$2 == selectedTopic;
          return ChoiceChip(
            label: Text(filter.$1),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) =>
                ref.read(homeSelectedTopicProvider.notifier).state = filter.$2,
            selectedColor: isDark ? Colors.white : Colors.black,
            backgroundColor: isDark
                ? const Color(0xFF272727)
                : Colors.grey.shade100,
            side: BorderSide(
              color: isSelected
                  ? Colors.transparent
                  : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            labelStyle: TextStyle(
              color: isSelected ? (isDark ? Colors.black : Colors.white) : null,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          );
        },
      ),
    );
  }
}

class _FeedHeader extends StatelessWidget {
  const _FeedHeader({required this.label, required this.videoCount});

  final String label;
  final int videoCount;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label == 'Tất cả' ? 'Đề xuất cho bạn' : label,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            '$videoCount video',
            style: TextStyle(color: color, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
