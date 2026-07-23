import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  // ProviderScope = widget cha chứa tất cả providers.
  // Bắt buộc phải bọc runApp, nếu không ref.watch/read sẽ lỗi.
  runApp(const ProviderScope(child: YoutubeCloneApp()));
}
