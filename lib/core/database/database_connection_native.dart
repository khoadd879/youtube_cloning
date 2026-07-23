import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_flutter/drift_flutter.dart';

QueryExecutor openAppDatabase() {
  // Widget/unit test không có path_provider plugin, vì vậy dùng DB trong RAM.
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return NativeDatabase.memory();
  }

  return driftDatabase(
    name: 'youtube_clone',
    native: const DriftNativeOptions(shareAcrossIsolates: true),
  );
}
