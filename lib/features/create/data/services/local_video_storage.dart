import 'package:youtube_clone/features/create/data/services/local_video_storage_stub.dart'
    if (dart.library.io) 'package:youtube_clone/features/create/data/services/local_video_storage_io.dart'
    if (dart.library.js_interop) 'package:youtube_clone/features/create/data/services/local_video_storage_web.dart'
    as platform;

/// Chép video camera/gallery khỏi cache của image_picker vào vùng dữ liệu bền
/// vững của ứng dụng. Trên Web, blob URL được giữ nguyên.
Future<String> persistLocalVideo(String sourcePath) {
  return platform.persistLocalVideo(sourcePath);
}

/// Chỉ xóa file do ứng dụng đã chép vào thư mục managed; không xóa file gốc
/// trong thư viện của người dùng.
Future<void> deleteManagedLocalVideo(String? filePath) {
  return platform.deleteManagedLocalVideo(filePath);
}
