import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// StateNotifier quản lý danh sách videoId đã yêu thích.
/// State là `Set String` các videoId — Set để kiểm tra nhanh và không trùng.
class FavoriteVideosNotifier extends StateNotifier<Set<String>> {
  static const _storageKey = 'favorite_video_ids_v1';

  FavoriteVideosNotifier() : super({}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_storageKey);
    if (list == null) return;
    state = list.toSet();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, state.toList());
  }

  /// Toggle: đã thích thì bỏ, chưa thì thêm.
  Future<void> toggle(String videoId) async {
    state = state.contains(videoId)
        ? (state.toSet()..remove(videoId))
        : {...state, videoId};
    await _save();
  }

  /// Thêm vào yêu thích.
  Future<void> add(String videoId) async {
    state = {...state, videoId};
    await _save();
  }

  /// Bỏ khỏi yêu thích.
  Future<void> remove(String videoId) async {
    state = state.toSet()..remove(videoId);
    await _save();
  }

  /// Xóa hết.
  Future<void> clear() async {
    state = {};
    await _save();
  }
}

final favoriteVideosProvider =
    StateNotifierProvider<FavoriteVideosNotifier, Set<String>>((ref) {
      return FavoriteVideosNotifier();
    });
