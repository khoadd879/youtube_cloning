import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/community_post.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/create/data/services/local_video_storage.dart';

class CreatedContentState {
  const CreatedContentState({this.videos = const [], this.posts = const []});

  final List<Video> videos;
  final List<CommunityPost> posts;

  CreatedContentState copyWith({
    List<Video>? videos,
    List<CommunityPost>? posts,
  }) {
    return CreatedContentState(
      videos: videos ?? this.videos,
      posts: posts ?? this.posts,
    );
  }
}

class CreatedContentNotifier extends StateNotifier<CreatedContentState> {
  CreatedContentNotifier() : super(const CreatedContentState()) {
    _load();
  }

  static const _storageKey = 'created_content_v1';
  int _localChanges = 0;

  Future<void> _load() async {
    final revision = _localChanges;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || revision != _localChanges) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      state = CreatedContentState(
        videos: [
          for (final item in json['videos'] as List<dynamic>? ?? const [])
            _videoFromJson(item as Map<String, dynamic>),
        ],
        posts: [
          for (final item in json['posts'] as List<dynamic>? ?? const [])
            _postFromJson(item as Map<String, dynamic>),
        ],
      );
    } catch (_) {
      // Giữ state hiện tại nếu dữ liệu local cũ/hỏng.
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'videos': state.videos.map(_videoToJson).toList(),
        'posts': state.posts.map(_postToJson).toList(),
      }),
    );
  }

  Video publishVideo(VideoDraft draft) {
    final now = DateTime.now();
    final video = Video(
      id: 'created-${now.microsecondsSinceEpoch}',
      title: draft.title,
      description: draft.description,
      channelName: 'Khoa Nguyễn',
      thumbnailUrl:
          'https://picsum.photos/seed/created-${now.microsecondsSinceEpoch}/960/540',
      channelAvatarUrl: 'https://picsum.photos/seed/me/120/120',
      viewCount: 0,
      publishedAt: now,
      duration: draft.duration,
      kind: draft.kind,
      topics: draft.topics,
      localVideoPath: draft.sourcePath.isEmpty ? null : draft.sourcePath,
    );
    _localChanges++;
    state = state.copyWith(videos: [video, ...state.videos]);
    unawaited(_save());
    return video;
  }

  Video publishLiveReplay(LiveSessionDraft draft) {
    return publishVideo(
      VideoDraft(
        title: 'Phát lại: ${draft.title}',
        description: 'Phiên phát trực tiếp đã kết thúc.',
        sourcePath: '',
        kind: VideoKind.video,
        topics: const {VideoTopic.live},
        duration: draft.duration,
        visibility: draft.visibility,
      ),
    );
  }

  /// Xóa video do người dùng tạo và dọn file managed tương ứng.
  Future<bool> removeVideo(String videoId) async {
    final matches = state.videos.where((video) => video.id == videoId);
    if (matches.isEmpty) return false;
    final video = matches.first;
    _localChanges++;
    state = state.copyWith(
      videos: state.videos.where((item) => item.id != videoId).toList(),
    );
    await _save();
    try {
      await deleteManagedLocalVideo(video.localVideoPath);
    } catch (_) {
      // Metadata vẫn phải được xóa kể cả khi hệ điều hành đã xóa file cache.
    }
    return true;
  }

  CommunityPost publishPost(CommunityPostDraft draft) {
    final now = DateTime.now();
    final post = CommunityPost(
      id: 'post-${now.microsecondsSinceEpoch}',
      text: draft.text,
      imagePath: draft.imagePath,
      visibility: draft.visibility,
      publishedAt: now,
    );
    _localChanges++;
    state = state.copyWith(posts: [post, ...state.posts]);
    unawaited(_save());
    return post;
  }

  static Map<String, dynamic> _videoToJson(Video video) => {
    'id': video.id,
    'title': video.title,
    'description': video.description,
    'channelName': video.channelName,
    'thumbnailUrl': video.thumbnailUrl,
    'channelAvatarUrl': video.channelAvatarUrl,
    'viewCount': video.viewCount,
    'publishedAt': video.publishedAt.toIso8601String(),
    'durationSeconds': video.duration.inSeconds,
    'kind': video.kind.name,
    'topics': video.topics.map((topic) => topic.name).toList(),
    'isLive': video.isLive,
    'videoUrl': video.videoUrl,
    'localVideoPath': video.localVideoPath,
  };

  static Video _videoFromJson(Map<String, dynamic> json) => Video(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String? ?? '',
    channelName: json['channelName'] as String,
    thumbnailUrl: json['thumbnailUrl'] as String,
    channelAvatarUrl: json['channelAvatarUrl'] as String,
    viewCount: json['viewCount'] as int? ?? 0,
    publishedAt: DateTime.parse(json['publishedAt'] as String),
    duration: Duration(seconds: json['durationSeconds'] as int? ?? 0),
    kind: VideoKind.values.firstWhere(
      (kind) => kind.name == json['kind'],
      orElse: () => VideoKind.video,
    ),
    topics: {
      for (final name in json['topics'] as List<dynamic>? ?? const [])
        VideoTopic.values.firstWhere(
          (topic) => topic.name == name,
          orElse: () => VideoTopic.learning,
        ),
    },
    isLive: json['isLive'] as bool? ?? false,
    videoUrl:
        json['videoUrl'] as String? ??
        'https://flutter.github.io/assets-for-api-docs/assets/videos/bee.mp4',
    localVideoPath: json['localVideoPath'] as String?,
  );

  static Map<String, dynamic> _postToJson(CommunityPost post) => {
    'id': post.id,
    'text': post.text,
    'imagePath': post.imagePath,
    'visibility': post.visibility.name,
    'publishedAt': post.publishedAt.toIso8601String(),
  };

  static CommunityPost _postFromJson(Map<String, dynamic> json) =>
      CommunityPost(
        id: json['id'] as String,
        text: json['text'] as String,
        imagePath: json['imagePath'] as String?,
        visibility: ContentVisibility.values.firstWhere(
          (visibility) => visibility.name == json['visibility'],
          orElse: () => ContentVisibility.private,
        ),
        publishedAt: DateTime.parse(json['publishedAt'] as String),
      );
}

final createdContentProvider =
    StateNotifierProvider<CreatedContentNotifier, CreatedContentState>((ref) {
      return CreatedContentNotifier();
    });
