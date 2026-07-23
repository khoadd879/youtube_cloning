import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/subscriptions/domain/entities/channel.dart';

/// Kênh #1 — Flutter tips
final Channel _flutterChannel = Channel(
  id: 'ch_flutter',
  name: 'Flutter Tips VN',
  handle: '@flutter_tips_vn',
  avatarUrl: 'https://picsum.photos/seed/flutter/200',
  videos: [
    Video(
      id: 'f1',
      title: 'Widget cơ bản mà dân Flutter phải biết',
      channelName: 'Flutter Tips VN',
      channelAvatarUrl: 'https://picsum.photos/seed/flutter/200',
      thumbnailUrl: 'https://picsum.photos/seed/flutter1/640/360',
      viewCount: 125000,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      duration: const Duration(minutes: 12, seconds: 34),
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    ),
    Video(
      id: 'f2',
      title: 'StatefulWidget vs StatelessWidget — khi nào dùng cái nào',
      channelName: 'Flutter Tips VN',
      channelAvatarUrl: 'https://picsum.photos/seed/flutter/200',
      thumbnailUrl: 'https://picsum.photos/seed/flutter2/640/360',
      viewCount: 89000,
      publishedAt: DateTime.now().subtract(const Duration(days: 3)),
      duration: const Duration(minutes: 8, seconds: 15),
      videoUrl:
          'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4',
    ),
    Video(
      id: 'f3',
      title: 'IndexedStack giữ state xuyên suốt các tab',
      channelName: 'Flutter Tips VN',
      channelAvatarUrl: 'https://picsum.photos/seed/flutter/200',
      thumbnailUrl: 'https://picsum.photos/seed/flutter3/640/360',
      viewCount: 45000,
      publishedAt: DateTime.now().subtract(const Duration(days: 7)),
      duration: const Duration(minutes: 15, seconds: 2),
      videoUrl:
          'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4',
    ),
  ],
);

/// Kênh #2 — Cooking
final Channel _cookingChannel = Channel(
  id: 'ch_cook',
  name: 'Nấu Ăn Mỗi Ngày',
  handle: '@nau_an_moi_ngay',
  avatarUrl: 'https://picsum.photos/seed/cook/200',
  videos: [
    Video(
      id: 'c1',
      title: 'Phở bò chuẩn vị Hà Nội tại nhà',
      channelName: 'Nấu Ăn Mỗi Ngày',
      channelAvatarUrl: 'https://picsum.photos/seed/cook/200',
      thumbnailUrl: 'https://picsum.photos/seed/cook1/640/360',
      viewCount: 340000,
      publishedAt: DateTime.now().subtract(const Duration(hours: 12)),
      duration: const Duration(minutes: 22, seconds: 10),
      videoUrl:
          'https://interactive-examples.mdn.mozilla.net/media/cc0-videos/friday.mp4',
    ),
    Video(
      id: 'c2',
      title: 'Bún chả Hà Nội — công thức gia truyền',
      channelName: 'Nấu Ăn Mỗi Ngày',
      channelAvatarUrl: 'https://picsum.photos/seed/cook/200',
      thumbnailUrl: 'https://picsum.photos/seed/cook2/640/360',
      viewCount: 156000,
      publishedAt: DateTime.now().subtract(const Duration(days: 2)),
      duration: const Duration(minutes: 18, seconds: 45),
      videoUrl: 'https://www.w3schools.com/html/mov_bbb.mp4',
    ),
  ],
);

/// Kênh #3 — Tech review
final Channel _techChannel = Channel(
  id: 'ch_tech',
  name: 'Tech Review VN',
  handle: '@techreview_vn',
  avatarUrl: 'https://picsum.photos/seed/tech/200',
  videos: [
    Video(
      id: 't1',
      title: 'Đánh giá MacBook M4 Pro sau 1 tháng sử dụng',
      channelName: 'Tech Review VN',
      channelAvatarUrl: 'https://picsum.photos/seed/tech/200',
      thumbnailUrl: 'https://picsum.photos/seed/tech1/640/360',
      viewCount: 567000,
      publishedAt: DateTime.now().subtract(const Duration(hours: 6)),
      duration: const Duration(minutes: 25, seconds: 30),
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-5s.mp4',
    ),
    Video(
      id: 't2',
      title: 'iPhone 16 Pro Max có đáng để nâng cấp?',
      channelName: 'Tech Review VN',
      channelAvatarUrl: 'https://picsum.photos/seed/tech/200',
      thumbnailUrl: 'https://picsum.photos/seed/tech2/640/360',
      viewCount: 890000,
      publishedAt: DateTime.now().subtract(const Duration(days: 4)),
      duration: const Duration(minutes: 14, seconds: 22),
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-10s.mp4',
    ),
    Video(
      id: 't3',
      title: 'So sánh AirPods Pro 2 vs Sony WF-1000XM5',
      channelName: 'Tech Review VN',
      channelAvatarUrl: 'https://picsum.photos/seed/tech/200',
      thumbnailUrl: 'https://picsum.photos/seed/tech3/640/360',
      viewCount: 234000,
      publishedAt: DateTime.now().subtract(const Duration(days: 10)),
      duration: const Duration(minutes: 11, seconds: 8),
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-15s.mp4',
    ),
    Video(
      id: 't4',
      title: 'Trên tay Galaxy S25 Ultra — flagship Android đáng mua?',
      channelName: 'Tech Review VN',
      channelAvatarUrl: 'https://picsum.photos/seed/tech/200',
      thumbnailUrl: 'https://picsum.photos/seed/tech4/640/360',
      viewCount: 412000,
      publishedAt: DateTime.now().subtract(const Duration(days: 14)),
      duration: const Duration(minutes: 19, seconds: 56),
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-20s.mp4',
    ),
  ],
);

/// Kênh #4 — Travel
final Channel _travelChannel = Channel(
  id: 'ch_travel',
  name: 'Đi Đâu Hôm Nay',
  handle: '@di_dau_hom_nay',
  avatarUrl: 'https://picsum.photos/seed/travel/200',
  videos: [
    Video(
      id: 'tr1',
      title: 'Sapa 3 ngày 2 đêm — lịch trình chi tiết cho người mới',
      channelName: 'Đi Đâu Hôm Nay',
      channelAvatarUrl: 'https://picsum.photos/seed/travel/200',
      thumbnailUrl: 'https://picsum.photos/seed/travel1/640/360',
      viewCount: 678000,
      publishedAt: DateTime.now().subtract(const Duration(days: 5)),
      duration: const Duration(minutes: 28, seconds: 12),
      videoUrl: 'https://samplelib.com/lib/preview/mp4/sample-30s.mp4',
    ),
    Video(
      id: 'tr2',
      title: 'Phú Quốc — top 10 điểm phải đến',
      channelName: 'Đi Đâu Hôm Nay',
      channelAvatarUrl: 'https://picsum.photos/seed/travel/200',
      thumbnailUrl: 'https://picsum.photos/seed/travel2/640/360',
      viewCount: 234000,
      publishedAt: DateTime.now().subtract(const Duration(days: 8)),
      duration: const Duration(minutes: 16, seconds: 40),
      videoUrl:
          'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4',
    ),
  ],
);

/// Kênh #5 — Music
final Channel _musicChannel = Channel(
  id: 'ch_music',
  name: 'Nhạc Acoustic Việt',
  handle: '@nhac_acoustic_vn',
  avatarUrl: 'https://picsum.photos/seed/music/200',
  videos: [
    Video(
      id: 'm1',
      title: 'Top 10 bản cover hay nhất 2026',
      channelName: 'Nhạc Acoustic Việt',
      channelAvatarUrl: 'https://picsum.photos/seed/music/200',
      thumbnailUrl: 'https://picsum.photos/seed/music1/640/360',
      viewCount: 1200000,
      publishedAt: DateTime.now().subtract(const Duration(days: 1)),
      duration: const Duration(minutes: 35, seconds: 20),
      videoUrl:
          'https://test-videos.co.uk/vids/sintel/mp4/h264/360/Sintel_360_10s_1MB.mp4',
    ),
  ],
);

/// Kênh #6 — Gaming
final Channel _gamingChannel = Channel(
  id: 'ch_gaming',
  name: 'Gaming VN',
  handle: '@gaming_vn',
  avatarUrl: 'https://picsum.photos/seed/gaming/200',
  videos: [
    Video(
      id: 'g1',
      title: 'Black Myth Wukong — boss khó nhất và cách qua',
      channelName: 'Gaming VN',
      channelAvatarUrl: 'https://picsum.photos/seed/gaming/200',
      thumbnailUrl: 'https://picsum.photos/seed/gaming1/640/360',
      viewCount: 456000,
      publishedAt: DateTime.now().subtract(const Duration(hours: 18)),
      duration: const Duration(minutes: 20, seconds: 15),
      videoUrl:
          'https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4',
    ),
    Video(
      id: 'g2',
      title: 'Top game indie hay nhất 2026',
      channelName: 'Gaming VN',
      channelAvatarUrl: 'https://picsum.photos/seed/gaming/200',
      thumbnailUrl: 'https://picsum.photos/seed/gaming2/640/360',
      viewCount: 189000,
      publishedAt: DateTime.now().subtract(const Duration(days: 6)),
      duration: const Duration(minutes: 13, seconds: 28),
      videoUrl: 'https://filesamples.com/samples/video/mp4/sample_640x360.mp4',
    ),
  ],
);

/// Các kênh user đang sub — strip + feed đều đọc từ đây.
final List<Channel> kSubscribedChannels = [
  _flutterChannel,
  _cookingChannel,
  _techChannel,
  _travelChannel,
  _musicChannel,
  _gamingChannel,
];

/// Danh mục kênh có thể đăng ký trong toàn app.
///
/// Sáu kênh bên trên là subscription mặc định. Các kênh xuất hiện trong feed
/// Home/Shorts cũng được ghép vào đây để khi người dùng bấm Đăng ký, chúng có
/// thể xuất hiện thật trong tab Subscriptions.
final List<Channel> kAvailableChannels = _buildAvailableChannels();

List<Channel> _buildAvailableChannels() {
  final sampleVideosByChannel = <String, List<Video>>{};
  for (final video in kSampleVideos) {
    sampleVideosByChannel.putIfAbsent(video.channelName, () => []).add(video);
  }

  final result = <Channel>[
    for (final channel in kSubscribedChannels)
      Channel(
        id: channel.id,
        name: channel.name,
        handle: channel.handle,
        avatarUrl: channel.avatarUrl,
        videos: [
          ...channel.videos,
          ...?sampleVideosByChannel.remove(channel.name),
        ],
      ),
  ];

  for (final entry in sampleVideosByChannel.entries) {
    final videos = entry.value;
    result.add(
      Channel(
        id: 'sample-${videos.first.id}',
        name: entry.key,
        handle: '@${entry.key.toLowerCase().replaceAll(' ', '_')}',
        avatarUrl: videos.first.channelAvatarUrl,
        videos: videos,
      ),
    );
  }
  return result;
}
