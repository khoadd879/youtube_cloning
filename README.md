# YouTube Clone bằng Flutter

Dự án học Flutter mô phỏng các luồng chính của YouTube: Home, tìm kiếm,
Shorts, subscriptions, video detail, mini-player, history và playlist.

## Chạy dự án

```bash
flutter pub get
flutter run
```

Kiểm tra code trước khi chạy:

```bash
flutter analyze
flutter test
```

Sau khi sửa table Drift, sinh lại code:

```bash
dart run build_runner build
```

## Kiến trúc

Dự án dùng **feature-first**; feature `feed` là mẫu Clean Architecture đầy đủ
để các feature còn lại được chuyển dần khi nghiệp vụ lớn hơn:

```text
lib/
├── app/                         # MaterialApp, cấu hình cấp ứng dụng
├── core/                        # DB, network, error, utility dùng chung
└── features/
    └── <feature>/
        ├── data/                # API/DB data source, repository implementation
        ├── domain/              # Entity, repository contract, use case
        └── presentation/        # Riverpod provider, screen, widget
```

Luồng Home hoàn chỉnh:

```text
Screen → Riverpod → Use case → Repository contract
                            → Repository implementation
                            → API data source + Drift cache
```

API thành công sẽ cập nhật SQLite cache. Khi mất mạng, repository trả lại feed
đã cache. SharedPreferences vẫn phù hợp với state nhỏ như theme hoặc một danh
sách ID; dữ liệu cần query, migration và cache có cấu trúc dùng Drift.

Xem hướng dẫn chi tiết tại
[`docs/CLEAN_ARCHITECTURE_RIVERPOD_API_DB.md`](docs/CLEAN_ARCHITECTURE_RIVERPOD_API_DB.md).

## Nguồn video động

Home tải metadata và file MP4 động từ Internet Archive, không đọc
`kSampleVideos`. Thumbnail, tiêu đề và URL phát đều đến từ cùng một item nên
bấm card nào sẽ phát đúng video của card đó. Kéo xuống để làm mới sang trang dữ
liệu tiếp theo; không cần API key.

Shorts dùng một feed Internet Archive riêng dành cho short films. Subscriptions
nhóm các video động Home/Shorts theo kênh đã đăng ký nên khi bấm vào tile sẽ mở
đúng nguồn phát đó. `kSampleVideos` chỉ còn làm dữ liệu học tập ngoại tuyến cho
playlist, lịch sử ban đầu và kiểm thử.

Subs bắt đầu trống và chỉ hiện kênh sau khi người dùng bấm **Subscribe** ở màn
hình chi tiết hoặc Shorts. Playlist lưu cả ID lẫn snapshot metadata của video;
playlist cũ chỉ có ID Archive sẽ tự tải lại metadata khi được mở.

Video quay/chọn qua Create được chép khỏi cache tạm của `image_picker` vào thư
mục dữ liệu managed của ứng dụng trước khi xuất hiện trong feed. Trong **You →
Video của bạn**, menu `⋮` có thể xóa video; thao tác này cũng dọn lịch sử, Xem
sau, yêu thích, playlist và file managed tương ứng.

`VideoKind` mô tả định dạng (video, Shorts, podcast, music), còn `VideoTopic`
mô tả nội dung (Flutter, âm nhạc, trò chơi...). Hai khái niệm được tách riêng vì
một podcast vẫn có thể nói về Flutter.

## Lấy dữ liệu thật từ YouTube

Hướng phát triển phù hợp là tạo `YoutubeVideoRepository` trả về `List<Video>`,
sau đó thay nguồn local mà không đổi các widget:

1. Tạo Google Cloud project, bật YouTube Data API v3 và tạo credentials theo
   [hướng dẫn chính thức](https://developers.google.com/youtube/v3/getting-started).
2. Gọi [`search.list`](https://developers.google.com/youtube/v3/docs/search/list)
   với `part=snippet`, `type=video`, `maxResults` và lưu `nextPageToken` để tải
   trang tiếp theo.
3. Gọi [`videos.list`](https://developers.google.com/youtube/v3/docs/videos/list)
   theo các video ID để lấy thêm `statistics` và `contentDetails` như lượt xem,
   thời lượng.
4. Map JSON về model `Video`, quản lý loading/error/pagination bằng Riverpod.

Không commit API key vào Git. `--dart-define` tiện cho lúc học nhưng key vẫn có
thể bị trích từ ứng dụng client; bản production nên giới hạn key chặt chẽ hoặc
gọi qua backend của bạn. API có quota, vì vậy nên cache kết quả và tránh gọi lại
mỗi lần widget rebuild.

YouTube Data API trả metadata, không trả một URL MP4 để `video_player` phát trực
tiếp. Khi tích hợp thật, dùng cách phát được YouTube hỗ trợ hoặc mở URL YouTube;
không bóc tách stream URL. Đồng thời cần tuân thủ
[YouTube API Services Developer Policies](https://developers.google.com/youtube/terms/developer-policies).

## Các file nên đọc khi học

- `lib/features/videos/domain/entities/video.dart`: entity và enum.
- `lib/core/network/api_client.dart`: quản lý HTTP, timeout và lỗi API.
- `lib/core/database/app_database.dart`: schema SQLite bằng Drift.
- `lib/features/feed/data/repositories/video_repository_impl.dart`: phối hợp
  API và DB cache.
- `lib/features/feed/presentation/providers/feed_providers.dart`: dependency
  injection và async state bằng Riverpod.
- `lib/features/feed/presentation/pages/home_screen.dart`: render state.
