import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/create/data/services/local_video_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory supportDirectory;

  setUp(() async {
    supportDirectory = await Directory.systemTemp.createTemp(
      'youtube-clone-video-test-',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'getApplicationSupportDirectory') {
            return supportDirectory.path;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await supportDirectory.exists()) {
      await supportDirectory.delete(recursive: true);
    }
  });

  test(
    'camera video is copied out of cache and can be deleted safely',
    () async {
      final cacheDirectory = await Directory.systemTemp.createTemp(
        'youtube-clone-camera-cache-',
      );
      addTearDown(() async {
        if (await cacheDirectory.exists()) {
          await cacheDirectory.delete(recursive: true);
        }
      });
      final source = File(
        '${cacheDirectory.path}${Platform.pathSeparator}clip.mp4',
      );
      await source.writeAsBytes([0, 1, 2, 3]);

      final savedPath = await persistLocalVideo(source.path);

      expect(savedPath, isNot(source.path));
      expect(await File(savedPath).readAsBytes(), [0, 1, 2, 3]);
      expect(await source.exists(), isTrue);

      await deleteManagedLocalVideo(savedPath);
      expect(await File(savedPath).exists(), isFalse);
      expect(await source.exists(), isTrue);
    },
  );
}
