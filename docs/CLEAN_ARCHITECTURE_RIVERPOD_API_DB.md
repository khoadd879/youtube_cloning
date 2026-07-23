# Học Clean Architecture, API, Riverpod và DB từ dự án

## 1. Vì sao chia theo feature

Mỗi feature gom code thay đổi cùng nhau vào một chỗ. Khi sửa playlist, bạn vào
`features/playlists`; khi sửa feed, bạn vào `features/feed`. Bên trong feature
mới chia thành ba layer:

```text
presentation → domain ← data
```

- `presentation`: screen, widget, Riverpod provider.
- `domain`: entity, repository contract, use case; không import Flutter, HTTP
  hoặc Drift.
- `data`: gọi API/DB, map dữ liệu và implement contract của domain.

Quy tắc quan trọng nhất: domain không biết UI và hạ tầng.

## 2. Đọc luồng Home theo thứ tự

1. `features/feed/presentation/pages/home_screen.dart`
2. `features/feed/presentation/providers/feed_providers.dart`
3. `features/feed/domain/usecases/get_feed_videos.dart`
4. `features/feed/domain/repositories/video_repository.dart`
5. `features/feed/data/repositories/video_repository_impl.dart`
6. `features/feed/data/datasources/archive_video_remote_data_source.dart`
7. `features/feed/data/datasources/video_cache_local_data_source.dart`
8. `core/network/api_client.dart`
9. `core/database/app_database.dart`

Khi UI watch `homeFeedProvider`, Riverpod tạo dependency theo chuỗi:

```text
homeFeedProvider
  └── GetFeedVideos
      └── VideoRepository
          ├── ArchiveVideoRemoteDataSource
          │   └── ApiClient
          │       └── http.Client
          └── DriftVideoLocalDataSource
              └── AppDatabase
```

Provider không chứa logic parse JSON hay SQL. Nó chỉ lắp dependency và quản lý
vòng đời: đóng HTTP client, đóng DB, rebuild khi số trang thay đổi.

## 3. Cách quản lý API

`ApiClient` chịu trách nhiệm chung:

- header mặc định;
- timeout;
- kiểm tra HTTP status;
- decode JSON;
- chuyển lỗi kỹ thuật thành `AppException`.

Data source chỉ biết endpoint và JSON của dịch vụ cụ thể. Repository quyết định
chiến lược dữ liệu. Nhờ vậy khi đổi Internet Archive sang backend riêng, UI và
use case không cần đổi.

API key không đặt trực tiếp trong source. Có thể dùng:

```bash
flutter run --dart-define=API_BASE_URL=https://api.example.com
```

Với secret thật, mobile app không thể giữ kín tuyệt đối; hãy đặt secret ở
backend và để app gọi backend của bạn.

## 4. Cách DB đang hoạt động

Drift chạy trên SQLite và sinh code type-safe từ table `CachedVideos`.

Chiến lược hiện tại là network-first:

```text
Có mạng: API → entity → lưu SQLite → trả UI
Mất mạng: API lỗi → đọc SQLite → trả UI
```

Sau khi sửa schema:

```bash
dart run build_runner build
```

Khi tăng `schemaVersion`, cần thêm migration trước khi phát hành bản cập nhật.
Đọc tài liệu migration chính thức của Drift:
<https://drift.simonbinder.eu/migrations/>

Phân biệt nơi lưu:

- SharedPreferences: theme, boolean, vài chuỗi/ID nhỏ.
- Drift: danh sách lớn, relation, filter/sort, cache offline, migration.
- File system: video/image binary; DB chỉ lưu path và metadata.

## 5. Bài tập Riverpod nên làm tiếp

1. Override `videoRepositoryProvider` bằng fake repository trong test.
2. Thêm provider hiển thị thời điểm cache gần nhất.
3. Đổi `homeFeedProvider` thành `AsyncNotifier` để gom refresh và pagination.
4. Chuyển search history từ SharedPreferences sang một table Drift.
5. Thêm DAO và migration khi database có từ ba table trở lên.

Không gọi `ref.watch` trong callback nút bấm; dùng `ref.read`. Dùng `watch` trong
`build` khi UI cần rebuild theo state.

## 6. Checklist thêm feature mới

Ví dụ feature `likes`:

```text
features/likes/
├── data/
│   ├── datasources/likes_local_data_source.dart
│   └── repositories/likes_repository_impl.dart
├── domain/
│   ├── repositories/likes_repository.dart
│   └── usecases/toggle_like.dart
└── presentation/
    ├── providers/likes_provider.dart
    └── widgets/like_button.dart
```

Chỉ tạo use case khi nó diễn tả một hành động nghiệp vụ. Không cần tạo class
trung gian chỉ để đổi tên một dòng code.
