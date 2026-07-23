import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:youtube_clone/features/playlists/data/fixtures/playlists.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/playlists/domain/entities/playlist.dart';

/// StateNotifier = class quản lý state cho 1 provider.
/// `state` là dữ liệu hiện tại. Khi gán `state = ...` → mọi widget watch sẽ rebuild.
///
/// Ở đây state là `List<Playlist>`.
class PlaylistNotifier extends StateNotifier<List<Playlist>> {
  // Key lưu trong SharedPreferences — đặt tên rõ ràng để tránh đụng key khác.
  static const _storageKey = 'playlists_v1';

  PlaylistNotifier({List<Playlist>? initialPlaylists})
    : super(initialPlaylists ?? kPlaylists) {
    // Khi khởi tạo → load data từ SharedPreferences.
    // Nếu chưa có thì giữ nguyên mock data (kPlaylists).
    if (initialPlaylists == null) _load();
  }

  // ========== ĐỌC từ SharedPreferences ==========
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);

    // Chưa có dữ liệu → giữ mock data (đã set ở super).
    if (raw == null) return;

    try {
      final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
      state = list
          .map((e) => Playlist.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      // JSON lỗi → giữ mock data, không crash app.
    }
  }

  // ========== GHI vào SharedPreferences ==========
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(state.map((p) => p.toJson()).toList());
    await prefs.setString(_storageKey, raw);
  }

  // ========== HÀM PUBLIC để UI gọi ==========

  /// Thêm playlist mới. UI sẽ tự rebuild.
  Future<void> add(Playlist playlist) async {
    state = [...state, playlist];
    await _save();
  }

  /// Xóa playlist theo id.
  Future<void> remove(String id) async {
    state = state.where((p) => p.id != id).toList();
    await _save();
  }

  /// Cập nhật tên playlist (ví dụ đổi tên).
  Future<void> rename(String id, String newName) async {
    state = [
      for (final p in state)
        if (p.id == id)
          Playlist(
            id: p.id,
            name: newName,
            videoCount: p.videoCount,
            thumbnail: p.thumbnail,
            channel: p.channel,
            isPrivate: p.isPrivate,
            videoIds: p.videoIds,
            savedVideos: p.savedVideos,
          )
        else
          p,
    ];
    await _save();
  }

  /// Thêm video nếu chưa có, bỏ video nếu đã có.
  Future<void> toggleVideo(
    String playlistId,
    String videoId, {
    Video? video,
  }) async {
    final index = state.indexWhere((playlist) => playlist.id == playlistId);
    if (index == -1) return;

    final playlist = state[index];
    final isRemoving = playlist.videoIds.contains(videoId);
    final videoIds = isRemoving
        ? playlist.videoIds.where((id) => id != videoId).toList()
        : [...playlist.videoIds, videoId];
    final savedVideos = isRemoving
        ? playlist.savedVideos.where((item) => item.id != videoId).toList()
        : video == null
        ? playlist.savedVideos
        : [...playlist.savedVideos.where((item) => item.id != videoId), video];
    final updated = Playlist(
      id: playlist.id,
      name: playlist.name,
      videoCount: videoIds.length,
      thumbnail: !isRemoving && video != null
          ? video.thumbnailUrl
          : savedVideos.isNotEmpty
          ? savedVideos.first.thumbnailUrl
          : playlist.thumbnail,
      channel: playlist.channel,
      isPrivate: playlist.isPrivate,
      videoIds: videoIds,
      savedVideos: savedVideos,
    );

    state = [...state]..[index] = updated;
    await _save();
  }

  /// Dọn video đã bị chủ kênh xóa khỏi tất cả playlist.
  Future<void> removeVideoEverywhere(String videoId) async {
    var changed = false;
    final updated = <Playlist>[];
    for (final playlist in state) {
      if (!playlist.videoIds.contains(videoId) &&
          !playlist.savedVideos.any((video) => video.id == videoId)) {
        updated.add(playlist);
        continue;
      }
      changed = true;
      final videoIds = playlist.videoIds.where((id) => id != videoId).toList();
      final savedVideos = playlist.savedVideos
          .where((video) => video.id != videoId)
          .toList();
      updated.add(
        Playlist(
          id: playlist.id,
          name: playlist.name,
          videoCount: videoIds.length,
          thumbnail: savedVideos.isEmpty
              ? playlist.thumbnail
              : savedVideos.first.thumbnailUrl,
          channel: playlist.channel,
          isPrivate: playlist.isPrivate,
          videoIds: videoIds,
          savedVideos: savedVideos,
        ),
      );
    }
    if (!changed) return;
    state = updated;
    await _save();
  }
}

/// Provider = "hộp" chứa PlaylistNotifier.
/// UI dùng `ref.watch(playlistProvider)` để lấy danh sách playlist.
final playlistProvider =
    StateNotifierProvider<PlaylistNotifier, List<Playlist>>((ref) {
      return PlaylistNotifier();
    });
