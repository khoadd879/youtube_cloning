// Trình duyệt không cho ứng dụng tự chép blob URL vào file system native.
Future<String> persistLocalVideo(String sourcePath) async => sourcePath;

Future<void> deleteManagedLocalVideo(String? filePath) async {}
