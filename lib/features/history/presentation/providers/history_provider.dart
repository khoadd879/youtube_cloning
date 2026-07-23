import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:youtube_clone/features/history/data/fixtures/sample_history.dart';
import 'package:youtube_clone/features/videos/data/fixtures/sample_videos.dart';
import 'package:youtube_clone/features/subscriptions/data/fixtures/subscribed_channels.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/history/domain/entities/video_history.dart';

/// ========== MODEL PHỤ (chỉ để lưu vào SharedPreferences) ==========
///
/// VideoHistory gốc chứa cả object Video (nặng).
/// Khi lưu local, mình chỉ cần:
///   - videoId: để tra lại trong kSampleVideos
///   - watchedAt: thời điểm xem
///   - kind: để lọc nhanh theo chip
///
/// Khi hiển thị → ghép lại thành VideoHistory đầy đủ.
class _HistoryEntry {
  final String videoId;
  final DateTime watchedAt;
  final VideoKind kind;
  final double progress;
  final Video? videoSnapshot;

  _HistoryEntry({
    required this.videoId,
    required this.watchedAt,
    required this.kind,
    required this.progress,
    required this.videoSnapshot,
  });

  Map<String, dynamic> toJson() => {
    'videoId': videoId,
    'watchedAt': watchedAt.toIso8601String(),
    'kind': kind.name,
    'progress': progress,
    if (videoSnapshot != null) 'video': _videoToJson(videoSnapshot!),
  };

  factory _HistoryEntry.fromJson(Map<String, dynamic> json) => _HistoryEntry(
    videoId: json['videoId'] as String,
    watchedAt: DateTime.parse(json['watchedAt'] as String),
    kind: VideoKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => VideoKind.video,
    ),
    progress: (json['progress'] as num?)?.toDouble() ?? 0,
    videoSnapshot: json['video'] is Map<String, dynamic>
        ? _videoFromJson(json['video'] as Map<String, dynamic>)
        : null,
  );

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
}

/// ========== NOTIFIER ==========

/// StateNotifier quản lý danh sách VideoHistory.
/// `state` là `List VideoHistory` hiện đang hiển thị.
class HistoryNotifier extends StateNotifier<List<VideoHistory>> {
  // Key lưu trong SharedPreferences.
  static const _storageKey = 'history_v1';
  static const _pausedStorageKey = 'history_paused_v1';
  bool _isPaused = false;
  int _localChanges = 0;

  bool get isPaused => _isPaused;

  HistoryNotifier() : super(kSampleHistory) {
    _load();
  }

  // ===== ĐỌC từ SharedPreferences =====
  Future<void> _load() async {
    final revision = _localChanges;
    final prefs = await SharedPreferences.getInstance();
    final storedPaused = prefs.getBool(_pausedStorageKey) ?? false;
    final raw = prefs.getString(_storageKey);
    if (revision != _localChanges) return;
    _isPaused = storedPaused;

    // Chưa có → giữ mock data (kSampleHistory).
    if (raw == null) return;

    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      final entries = list
          .map((e) => _HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();

      // Ghép mỗi entry với Video thật trong kSampleVideos.
      // Nếu video bị xóa khỏi kSampleVideos → bỏ qua.
      final restored = <VideoHistory>[];
      for (final entry in entries) {
        final video = _findVideo(entry.videoId) ?? entry.videoSnapshot;
        if (video == null) continue;
        restored.add(
          VideoHistory(
            video: video,
            kind: entry.kind,
            progress: entry.progress,
            watchedAt: entry.watchedAt,
          ),
        );
      }
      state = restored;
    } catch (_) {
      // Lỗi → giữ mock data.
    }
  }

  // ===== GHI vào SharedPreferences =====
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = state
        .map(
          (h) => _HistoryEntry(
            videoId: h.video.id,
            watchedAt: h.watchedAt,
            kind: h.kind,
            progress: h.progress,
            videoSnapshot: h.video,
          ),
        )
        .toList();
    final raw = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, raw);
    await prefs.setBool(_pausedStorageKey, _isPaused);
  }

  // ===== Helper: tìm video theo id trong kSampleVideos =====
  Video? _findVideo(String id) {
    for (final v in kSampleVideos) {
      if (v.id == id) return v;
    }
    for (final channel in kAvailableChannels) {
      for (final video in channel.videos) {
        if (video.id == id) return video;
      }
    }
    return null;
  }

  // ========== HÀM PUBLIC (UI gọi) ==========

  /// Thêm 1 lượt xem mới (đưa lên đầu danh sách).
  Future<void> add(VideoHistory history) async {
    if (_isPaused) return;
    _localChanges++;
    state = [
      history,
      ...state.where((item) => item.video.id != history.video.id),
    ];
    await _save();
  }

  /// Xóa 1 mục theo videoId.
  Future<void> remove(String videoId) async {
    _localChanges++;
    state = state.where((h) => h.video.id != videoId).toList();
    await _save();
  }

  /// Xóa toàn bộ lịch sử.
  Future<void> clearAll() async {
    _localChanges++;
    state = [];
    await _save();
  }

  Future<void> togglePaused() async {
    _localChanges++;
    _isPaused = !_isPaused;
    // Phát một state mới để các màn hình đang watch cập nhật nhãn/trạng thái.
    state = [...state];
    await _save();
  }
}

/// Provider chứa HistoryNotifier.
/// UI: `ref.watch(historyProvider)` → lấy danh sách VideoHistory
///      `ref.read(historyProvider.notifier).clearAll()` → xóa hết.
final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<VideoHistory>>((ref) {
      return HistoryNotifier();
    });
