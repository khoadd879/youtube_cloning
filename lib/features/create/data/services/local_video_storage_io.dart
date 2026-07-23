import 'dart:io';

import 'package:path_provider/path_provider.dart';

const _managedFolderName = 'created_videos';

Future<Directory> _managedDirectory() async {
  final support = await getApplicationSupportDirectory();
  final directory = Directory(
    '${support.path}${Platform.pathSeparator}$_managedFolderName',
  );
  if (!await directory.exists()) await directory.create(recursive: true);
  return directory;
}

Future<String> persistLocalVideo(String sourcePath) async {
  if (sourcePath.trim().isEmpty) return sourcePath;
  final source = File(sourcePath);
  if (!await source.exists()) {
    throw const FileSystemException('Không tìm thấy file video vừa chọn.');
  }
  if (await source.length() == 0) {
    throw const FileSystemException('File video vừa chọn đang trống.');
  }

  final directory = await _managedDirectory();
  final managedPrefix = '${directory.absolute.path}${Platform.pathSeparator}';
  if (source.absolute.path.startsWith(managedPrefix)) return source.path;

  final sourceName = source.uri.pathSegments.isEmpty
      ? ''
      : source.uri.pathSegments.last;
  final dot = sourceName.lastIndexOf('.');
  final rawExtension = dot >= 0 ? sourceName.substring(dot).toLowerCase() : '';
  final extension = RegExp(r'^\.[a-z0-9]{1,8}$').hasMatch(rawExtension)
      ? rawExtension
      : '.mp4';
  final destination = File(
    '$managedPrefix${DateTime.now().microsecondsSinceEpoch}$extension',
  );
  final copied = await source.copy(destination.path);
  if (!await copied.exists() || await copied.length() == 0) {
    throw const FileSystemException('Không thể lưu bản sao video.');
  }
  return copied.path;
}

Future<void> deleteManagedLocalVideo(String? filePath) async {
  if (filePath == null || filePath.trim().isEmpty) return;
  final directory = await _managedDirectory();
  final managedPrefix = '${directory.absolute.path}${Platform.pathSeparator}';
  final file = File(filePath);
  if (!file.absolute.path.startsWith(managedPrefix)) return;
  if (await file.exists()) await file.delete();
}
