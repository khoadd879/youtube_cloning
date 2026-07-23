import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// StateNotifier quản lý lịch sử tìm kiếm.
/// State là List String các từ khóa, mới nhất ở đầu, tối đa 20 từ.
class SearchHistoryNotifier extends StateNotifier<List<String>> {
  static const _storageKey = 'search_history_v1';
  static const _maxItems = 20;

  SearchHistoryNotifier() : super([]) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_storageKey);
    if (list == null) return;
    state = list;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, state);
  }

  /// Thêm 1 từ khóa mới (đưa lên đầu, bỏ trùng).
  Future<void> add(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    state = [
      trimmed,
      ...state.where((s) => s.toLowerCase() != trimmed.toLowerCase()),
    ];
    if (state.length > _maxItems) {
      state = state.take(_maxItems).toList();
    }
    await _save();
  }

  /// Xóa 1 từ khóa.
  Future<void> remove(String query) async {
    state = state.where((s) => s != query).toList();
    await _save();
  }

  /// Xóa hết.
  Future<void> clear() async {
    state = [];
    await _save();
  }
}

final searchHistoryProvider =
    StateNotifierProvider<SearchHistoryNotifier, List<String>>((ref) {
      return SearchHistoryNotifier();
    });
