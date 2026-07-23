import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';

// Danh sách playlist mẫu.
// Biến `k` đầu (kPlaylists) theo convention trong repo này (xem kSubscribedChannels).
final List<Playlist> kPlaylists = [
  Playlist(
    id: 'pl_001',
    name: 'Nhạc chill buổi tối',
    videoCount: 3,
    thumbnail: 'https://picsum.photos/seed/playlist1/640/360',
    channel: 'Khoa Nguyễn',
    videoIds: ['music-01', 'music-02', 'music-03'],
  ),
  Playlist(
    id: 'pl_002',
    name: 'Flutter tutorial cho người mới',
    videoCount: 5,
    thumbnail: 'https://picsum.photos/seed/playlist2/640/360',
    channel: 'Khoa Nguyễn',
    videoIds: [
      'flutter-01',
      'dart-01',
      'flutter-02',
      'flutter-03',
      'flutter-04',
    ],
  ),
  Playlist(
    id: 'pl_003',
    name: 'Coffe house acoustic',
    videoCount: 3,
    thumbnail: 'https://picsum.photos/seed/playlist3/640/360',
    channel: 'Khoa Nguyễn',
    videoIds: ['music-02', 'music-03', 'mix-01'],
    isPrivate: true, // 1 cái riêng tư để demo icon khóa
  ),
  Playlist(
    id: 'pl_004',
    name: 'Lập trình Dart nâng cao',
    videoCount: 2,
    thumbnail: 'https://picsum.photos/seed/playlist4/640/360',
    channel: 'Khoa Nguyễn',
    videoIds: ['dart-01', 'flutter-03'],
  ),
];
