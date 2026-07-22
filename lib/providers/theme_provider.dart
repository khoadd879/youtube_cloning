import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Quản lý theme (sáng/tối) của toàn app.
/// Lưu vào SharedPreferences để giữ qua các lần mở app.
class ThemeNotifier extends StateNotifier<ThemeMode> {
  static const _storageKey = 'theme_mode_v1';

  ThemeNotifier() : super(ThemeMode.light) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return;
    state = ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.light,
    );
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, state.name);
  }

  /// Đổi theme: light ↔ dark.
  Future<void> toggle() async {
    state = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _save();
  }
}

/// Provider theme. UI dùng:
///   ref.watch(themeProvider)            → lấy ThemeMode hiện tại
///   ref.read(themeProvider.notifier).toggle() → đổi theme
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  return ThemeNotifier();
});
