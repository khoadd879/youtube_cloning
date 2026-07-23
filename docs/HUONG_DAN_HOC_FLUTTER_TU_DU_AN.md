# Học Flutter qua dự án YouTube Clone

Tài liệu này giải thích các kỹ thuật Flutter đang được sử dụng trong dự án,
luồng hoạt động của từng tính năng và những kiến thức bạn có thể học được khi
đọc code. Đây là ứng dụng phục vụ học tập, mô phỏng trải nghiệm YouTube chứ
không phải ứng dụng YouTube chính thức.

## 1. Bức tranh tổng thể

Dự án đang được chia thành các nhóm chính:

```text
lib/
├── data/          Model Video và dữ liệu mẫu
├── models/        Model playlist, comment, notification, draft...
├── repositories/  Đọc dữ liệu từ API và chuyển JSON thành model
├── providers/     Quản lý state và nghiệp vụ bằng Riverpod
├── services/      Làm việc với file video trên từng nền tảng
├── screens/       Các màn hình hoàn chỉnh
├── widgets/       Widget nhỏ có thể tái sử dụng
└── util/          Hàm format và tạo VideoPlayerController
```

Ba luồng dữ liệu quan trọng nhất:

```text
Internet Archive -> Repository -> FutureProvider -> Home/Shorts/Subs
                                                   -> Video detail

Camera/Gallery -> image_picker -> thư mục của ứng dụng -> CreatedContentProvider
                                                        -> Shorts/You/Video detail

Thao tác người dùng -> StateNotifier -> Riverpod cập nhật UI
                                    -> SharedPreferences lưu trạng thái
```

Qua cấu trúc này, bạn học được cách tách **giao diện**, **nghiệp vụ**, **dữ
liệu** và **lưu trữ** thay vì viết tất cả vào một widget.

## 2. Dart model, enum và null safety

File nên đọc: [`lib/features/videos/domain/entities/video.dart`](../lib/features/videos/domain/entities/video.dart)

`Video` là model chung cho Home, Shorts, Subs, playlist, lịch sử và video người
dùng tạo. Khi mọi màn hình cùng sử dụng một model, dữ liệu được truyền nhất quán
và bấm vào video nào sẽ mở đúng video đó.

Các kiến thức Dart được áp dụng:

- `class` để mô tả một đối tượng.
- `enum VideoKind` để phân biệt video thường, Shorts, podcast và music.
- `enum VideoTopic` để phân loại nội dung như Flutter, game, thể thao.
- `Set<VideoTopic>` để một video có thể thuộc nhiều chủ đề nhưng không bị trùng.
- Kiểu nullable như `String? localVideoPath` cho dữ liệu có thể không tồn tại.
- Named parameters và `required` giúp constructor dễ đọc, khó truyền nhầm.
- Dữ liệu state được thay bằng object/list mới thay vì sửa trực tiếp object cũ.

Điểm cần nhớ: `VideoKind` nói về **định dạng**, còn `VideoTopic` nói về **nội
dung**. Một Shorts vẫn có thể thuộc chủ đề Flutter hoặc âm nhạc.

## 3. Widget và cách dựng UI có thể tái sử dụng

Các file nên đọc:

- [`lib/features/videos/presentation/widgets/video_card.dart`](../lib/features/videos/presentation/widgets/video_card.dart)
- [`lib/core/widgets/network_avatar.dart`](../lib/core/widgets/network_avatar.dart)
- [`lib/features/videos/presentation/widgets/comments_sheet.dart`](../lib/features/videos/presentation/widgets/comments_sheet.dart)
- [`lib/features/playlists/presentation/widgets/playlist_tile.dart`](../lib/features/playlists/presentation/widgets/playlist_tile.dart)
- [`lib/features/player/presentation/widgets/mini_player.dart`](../lib/features/player/presentation/widgets/mini_player.dart)

Dự án dùng ba loại widget chính:

- `StatelessWidget`: giao diện chỉ phụ thuộc vào dữ liệu truyền vào.
- `StatefulWidget`: giao diện có state cục bộ như play/pause, filter hoặc
  animation.
- `ConsumerWidget`/`ConsumerStatefulWidget`: widget cần đọc và cập nhật
  Riverpod provider.

Các kỹ thuật UI nổi bật:

- `ListView`, `SliverList` và `CustomScrollView` cho danh sách dài.
- `PageView.builder` cuộn dọc từng trang trong Shorts.
- `Stack` và `Positioned` đặt nút điều khiển trên video.
- `showModalBottomSheet` cho Create, comment và lưu vào playlist.
- `AlertDialog`, `SnackBar`, chip lọc và menu dấu ba chấm.
- `TextOverflow.ellipsis` và `maxLines` tránh vỡ giao diện khi tiêu đề dài.
- `ThemeData`, `ColorScheme` và `ThemeMode` hỗ trợ light/dark mode.
- Tách widget nhỏ để code dễ đọc, tái sử dụng và dễ kiểm thử.

## 4. Quản lý state bằng Riverpod

Thư mục nên đọc: [`lib/features`](../lib/features)

Dự án dùng nhiều loại provider vì mỗi loại giải quyết một vấn đề khác nhau:

| Loại | Ví dụ | Mục đích |
|---|---|---|
| `Provider` | `videoCatalogProvider` | Tính dữ liệu từ các state khác |
| `StateProvider` | trang feed, topic đang chọn | State nhỏ và đơn giản |
| `FutureProvider` | Home/Shorts feed | Quản lý dữ liệu bất đồng bộ |
| `StateNotifierProvider` | playlist, history, theme | State có nhiều nghiệp vụ |
| `FutureProvider.family` | tải video theo ID | Nhận tham số cho mỗi yêu cầu |

Những lệnh quan trọng:

```dart
ref.watch(provider);                 // Theo dõi và rebuild khi state đổi
ref.read(provider.notifier);         // Gọi hành động mà không cần watch
ref.invalidate(provider);            // Yêu cầu tải/tính lại dữ liệu
ref.watch(provider.select((s) =>));  // Chỉ rebuild theo phần state cần dùng
```

Ví dụ, màn hình chỉ cần danh sách video đã tạo sẽ dùng `select` để không rebuild
khi danh sách bài viết thay đổi. Đây là một kỹ thuật tối ưu hiệu năng quan trọng.

Bạn cũng có thể học cách cập nhật state bất biến:

```dart
state = {...state, newId};
state = state.where((item) => item.id != deletedId).toList();
```

Việc tạo collection mới giúp Riverpod nhận biết thay đổi và cập nhật UI đúng.

## 5. Gọi API, xử lý JSON và Repository Pattern

Các file nên đọc:

- [`lib/features/feed/data/repositories/video_repository_impl.dart`](../lib/features/feed/data/repositories/video_repository_impl.dart)
- [`lib/features/feed/presentation/providers/feed_providers.dart`](../lib/features/feed/presentation/providers/feed_providers.dart)

Home và Shorts gọi Internet Archive bằng package `http`. Repository chịu trách
nhiệm:

1. Tạo URL truy vấn bằng `Uri.https`.
2. Gửi request có timeout.
3. Kiểm tra HTTP status code.
4. Parse JSON bằng `jsonDecode`.
5. Chọn file MP4 phù hợp và giới hạn kích thước.
6. Chuyển dữ liệu thô thành `Video`.
7. Ném `HomeFeedException` có thông báo dễ hiểu khi thất bại.

`FutureProvider` chuyển kết quả này thành `AsyncValue<List<Video>>`. UI có thể
xử lý rõ ba trạng thái `loading`, `data` và `error`, đồng thời dùng
`RefreshIndicator` để tải lại.

Kỹ thuật đáng chú ý là inject `http.Client` vào repository. Trong ứng dụng thật,
cách này giúp thay client giả khi viết unit test và đóng client bằng
`ref.onDispose` để tránh rò rỉ tài nguyên.

## 6. Mở đúng video được bấm

Các file nên đọc:

- [`lib/features/player/presentation/widgets/mini_player_scope.dart`](../lib/features/player/presentation/widgets/mini_player_scope.dart)
- [`lib/features/shell/presentation/pages/root_screen.dart`](../lib/features/shell/presentation/pages/root_screen.dart)
- [`lib/features/videos/presentation/pages/video_detail_screen.dart`](../lib/features/videos/presentation/pages/video_detail_screen.dart)

Card không tự chọn một URL hardcode. Nó truyền chính object `Video` của card qua
callback:

```text
VideoCard(video A)
  -> onTap(video A)
  -> RootScreen._openVideoDetail(video A)
  -> VideoDetailScreen(video: video A)
  -> createVideoController(video A)
```

`MiniPlayerScope` là một `InheritedWidget` cung cấp callback mở video cho các
màn hình con mà không phải truyền callback qua quá nhiều tầng widget. Đây là
một ví dụ thực tế về chia sẻ hành vi xuống widget tree.

`ValueKey(video.id)` giúp Flutter nhận diện đúng widget khi danh sách thay đổi.
Model `Video` chứa cả metadata và nguồn phát, vì vậy tiêu đề, thumbnail và video
detail luôn đi cùng một object.

## 7. Video player, lifecycle và mini-player không tải lại

Các file nên đọc:

- [`lib/core/media/video_controller_factory.dart`](../lib/core/media/video_controller_factory.dart)
- [`lib/features/videos/presentation/pages/video_detail_screen.dart`](../lib/features/videos/presentation/pages/video_detail_screen.dart)
- [`lib/features/player/presentation/widgets/mini_player.dart`](../lib/features/player/presentation/widgets/mini_player.dart)

`video_player` cần được quản lý cẩn thận vì controller giữ decoder và tài nguyên
native. Luồng cơ bản là:

```dart
final controller = createVideoController(video);
await controller.initialize();
await controller.play();
// ...
await controller.dispose();
```

Các kỹ thuật đang có trong dự án:

- Chọn controller mạng hoặc file local tùy nguồn của `Video`.
- Hiển thị loading/error/retry trong khi khởi tạo.
- Play, pause, mute, seek tiến/lùi và thanh tiến trình.
- `WidgetsBindingObserver` tạm dừng khi app về background.
- Fullscreen bằng `SystemChrome`, đổi orientation và ẩn system UI.
- Hủy listener và `dispose()` để tránh memory leak.
- Dùng biến generation để bỏ qua kết quả async cũ khi người dùng đổi video nhanh.
- Chỉ tạo player cho Shorts đang active và pause khi đổi trang/tab.

Khi thu nhỏ video detail, dự án **chuyển cùng một
`VideoPlayerController`** sang mini-player. Khi mở lại, controller đó được
chuyển ngược vào detail. Việc handoff này giữ nguyên decoder, texture, vị trí
phát và tránh tải lại video từ đầu. Trước khi dispose controller, code chờ widget
rời cây bằng `WidgetsBinding.instance.endOfFrame` để giảm lỗi native decoder.

Đây là phần tốt để học về ownership tài nguyên: tại một thời điểm chỉ detail
hoặc mini-player sở hữu controller, không để cả hai cùng dispose nó.

## 8. Shorts

File nên đọc: [`lib/features/feed/presentation/pages/shorts_screen.dart`](../lib/features/feed/presentation/pages/shorts_screen.dart)

Shorts dùng `PageView.builder` theo chiều dọc. Mỗi item nhận `isActive`, vì vậy
chỉ video đang nhìn thấy mới phát. Khi item không active, app pause controller;
khi màn hình Shorts không còn visible, âm thanh cũng được dừng.

Bạn có thể học:

- Điều khiển video theo vị trí hiện tại của `PageView`.
- Kết hợp gesture tap, double tap và animation thả tim.
- Loop video, mute, comment bottom sheet, share và subscribe.
- Đồng bộ phát video với lifecycle của app.
- Trộn video Shorts người dùng tạo với feed mạng.

## 9. Create và quản lý file local

Các file nên đọc:

- [`lib/features/create/presentation/pages/create_screen.dart`](../lib/features/create/presentation/pages/create_screen.dart)
- [`lib/features/create/presentation/pages/upload_screen.dart`](../lib/features/create/presentation/pages/upload_screen.dart)
- [`lib/features/create/presentation/pages/create_short_screen.dart`](../lib/features/create/presentation/pages/create_short_screen.dart)
- [`lib/features/create/presentation/pages/create_post_screen.dart`](../lib/features/create/presentation/pages/create_post_screen.dart)
- [`lib/features/create/presentation/pages/live_setup_screen.dart`](../lib/features/create/presentation/pages/live_setup_screen.dart)
- [`lib/features/create/presentation/providers/created_content_provider.dart`](../lib/features/create/presentation/providers/created_content_provider.dart)
- [`lib/features/create/data/services/local_video_storage_io.dart`](../lib/features/create/data/services/local_video_storage_io.dart)

Nút Create mở bottom sheet và trả về một action. Mỗi màn hình nhập dữ liệu trả
về một draft qua `Navigator.pop(context, draft)`. `create_screen.dart` nhận draft,
kiểm tra dữ liệu rồi publish vào provider.

Video từ camera/gallery ban đầu thường nằm trong thư mục cache của
`image_picker`. Cache có thể bị hệ điều hành xóa, nên app sao chép file vào thư
mục managed do `path_provider` cung cấp trước khi lưu metadata. Khi người dùng
xóa video, app xóa cả metadata và file managed tương ứng.

Service dùng **conditional import/export** để chọn implementation phù hợp:

- Mobile/desktop dùng `dart:io` để copy/delete file.
- Web dùng implementation riêng vì trình duyệt không có `dart:io`.
- Stub giúp code vẫn biên dịch trên nền tảng không được hỗ trợ.

Đây là kiến thức quan trọng khi viết Flutter đa nền tảng.

## 10. Lưu dữ liệu bằng SharedPreferences

Playlist, lịch sử, đăng ký kênh, thông báo, theme, tìm kiếm và nội dung đã tạo
được lưu bằng `shared_preferences`.

Hai cách lưu đang được dùng:

- Dữ liệu đơn giản: `StringList`, `bool` hoặc `String`.
- Dữ liệu phức tạp: model -> `Map<String, dynamic>` -> `jsonEncode` -> String.

Khi đọc lại, app dùng `jsonDecode` và tạo model từ JSON. Các storage key có hậu
tố phiên bản như `_v1`; đây là nền tảng để migration dữ liệu sau này.

Trong `CreatedContentNotifier`, biến revision ngăn kết quả load cũ ghi đè lên
thay đổi mới của người dùng nếu thao tác xảy ra trước khi load async hoàn tất.

Giới hạn cần nhớ: SharedPreferences phù hợp với demo và dữ liệu nhỏ. Ứng dụng
production có nhiều bản ghi nên dùng SQLite/Drift/Isar hoặc backend.

## 11. Playlist và danh mục video

Các file nên đọc:

- [`lib/features/playlists/presentation/providers/playlist_provider.dart`](../lib/features/playlists/presentation/providers/playlist_provider.dart)
- [`lib/features/library/presentation/providers/video_catalog_provider.dart`](../lib/features/library/presentation/providers/video_catalog_provider.dart)
- [`lib/features/playlists/presentation/pages/playlist_detail_screen.dart`](../lib/features/playlists/presentation/pages/playlist_detail_screen.dart)

Playlist lưu cả `videoIds` và snapshot `savedVideos`:

- ID dùng để kiểm tra video có nằm trong playlist hay không.
- Snapshot giữ title, thumbnail và URL ngay cả khi video không còn ở trang feed
  hiện tại.
- Với ID Internet Archive cũ chưa có snapshot, app có thể tải lại metadata theo
  ID bằng `FutureProvider.family`.

`videoCatalogProvider` gộp video tạo bởi người dùng, Home, Shorts, dữ liệu mẫu và
kênh subscriptions thành một catalog theo ID. Dùng `Map<String, Video>` giúp
loại ID trùng và tra cứu nhanh hơn việc quét nhiều danh sách ở mọi màn hình.

Khi xóa video do người dùng tạo, logic còn dọn video đó khỏi history, watch
later, favorite và tất cả playlist để tránh hiển thị số lượng “ảo”.

## 12. Subscriptions

Các file nên đọc:

- [`lib/features/subscriptions/presentation/providers/subscribed_channels_provider.dart`](../lib/features/subscriptions/presentation/providers/subscribed_channels_provider.dart)
- [`lib/features/subscriptions/presentation/pages/subscriptions_screen.dart`](../lib/features/subscriptions/presentation/pages/subscriptions_screen.dart)

Subscriptions không có một danh sách video hardcode độc lập. Provider lấy tên
kênh mà người dùng đã subscribe, sau đó nhóm các video của Home và Shorts thành
`Channel`. Màn hình Subs chỉ hiển thị video thuộc các kênh đó.

Các chức năng gồm:

- Subscribe/unsubscribe từ detail hoặc Shorts.
- Lọc theo kênh.
- Lọc tất cả, hôm nay, đã xem và chưa xem.
- Xác định “đã xem” từ history provider.
- Kéo xuống để tải lại Home và Shorts.
- Ẩn tạm video không quan tâm.

Phần này minh họa **derived state**: dữ liệu UI được tính từ nhiều provider thay
vì lưu một bản sao thứ hai dễ bị sai lệch.

## 13. Notification

Các file nên đọc:

- [`lib/features/notifications/presentation/providers/notifications_provider.dart`](../lib/features/notifications/presentation/providers/notifications_provider.dart)
- [`lib/features/notifications/presentation/pages/notifications_screen.dart`](../lib/features/notifications/presentation/pages/notifications_screen.dart)

Thông báo được tạo từ video mới của các kênh đang đăng ký. State riêng chỉ lưu
những thứ người dùng thay đổi: ID đã đọc, ID đã ẩn và kênh đã tắt thông báo.

Bạn có thể học:

- Tạo một provider từ nhiều provider khác.
- Tính unread count thay vì tự tăng/giảm một biến dễ sai.
- Đánh dấu đã đọc/chưa đọc, đọc tất cả và xóa thông báo.
- Lưu trạng thái giữa các lần mở app.
- Mở đúng video từ notification bằng cách truyền object `Video`.

## 14. Comment và số lượng comment

Các file nên đọc:

- [`lib/features/videos/data/fixtures/comments.dart`](../lib/features/videos/data/fixtures/comments.dart)
- [`lib/features/videos/presentation/widgets/comments_sheet.dart`](../lib/features/videos/presentation/widgets/comments_sheet.dart)
- [`lib/features/videos/presentation/pages/video_detail_screen.dart`](../lib/features/videos/presentation/pages/video_detail_screen.dart)

UI không viết cố định một số như `120 bình luận`. Số đang hiển thị được tính từ:

```dart
kSampleComments.length
```

và được format bằng `Format.compactNumber`. `ListView.builder` cũng dùng chính
`comments.length`, nên tiêu đề và số item luôn khớp nhau.

Giới hạn hiện tại: danh sách comment vẫn là dữ liệu mẫu dùng chung, chưa phải
comment riêng tải từ server cho từng video. Bài tập nâng cấp phù hợp là tạo
`CommentsRepository` và `FutureProvider.family(videoId)`.

## 15. Navigation và trải nghiệm giống YouTube

File nên đọc: [`lib/features/shell/presentation/pages/root_screen.dart`](../lib/features/shell/presentation/pages/root_screen.dart)

Ứng dụng kết hợp nhiều kiểu navigation:

- Thanh điều hướng dưới đổi Home, Shorts, Subs và You.
- Nút dấu cộng là action mở Create sheet, không phải một tab cố định.
- `Navigator.push` mở Search, Notification và Video detail thành trang riêng.
- Video detail dùng `PageRouteBuilder` để trượt từ dưới lên.
- Khi thu nhỏ, route trả một object `MinimizedVideoPlayback` về RootScreen.
- Drawer đổi topic của Home hoặc điều hướng sang khu vực liên quan.

Điểm quan trọng là phân biệt **state của tab** với **route mới**. `IndexedStack`
giữ state của các tab, còn `Navigator` phù hợp với màn hình có nút Back.

## 16. Loading, error và các tình huống bất đồng bộ

Một ứng dụng mạng không chỉ có trạng thái thành công. Trong dự án, bạn có thể
học cách xử lý:

- Loading indicator trong lúc gọi API hoặc khởi tạo player.
- Error message và nút Retry.
- Timeout request mạng.
- Kiểm tra `mounted` sau mỗi `await` trước khi gọi `setState`.
- `try/catch/finally` để UI không bị kẹt ở trạng thái đang xử lý.
- `unawaited` cho tác vụ nền có chủ ý.
- Hủy controller/listener trong `dispose`.
- Chống người dùng mở hai video cùng lúc bằng cờ `_openingVideo`.

Đây là các kỹ thuật giúp tránh lỗi phổ biến như “setState called after dispose”,
âm thanh vẫn phát sau khi rời màn hình hoặc hai request ghi đè nhau.

## 17. Testing

Thư mục nên đọc: [`test`](../test)

Dự án có cả widget test và unit test cho provider, repository, service và các
màn hình. Một vài điều bạn có thể học:

- `ProviderScope` để chạy widget có Riverpod trong test.
- Override dependency/provider để test không phụ thuộc mạng thật.
- `pumpWidget`, `pump` và `pumpAndSettle` để mô phỏng frame UI.
- `find.text`, `find.byIcon` và `tester.tap` để kiểm tra hành vi người dùng.
- Unit test cho parse dữ liệu, playlist và local storage.

Chạy kiểm tra bằng:

```bash
flutter analyze
flutter test
```

## 18. Thứ tự học đề xuất

Nếu bạn mới học Flutter, hãy đọc và tự sửa theo thứ tự sau:

1. `data/video.dart`: hiểu class, enum và constructor.
2. `widgets/video_card.dart`: hiểu widget tree và truyền dữ liệu.
3. `screens/home_screen.dart`: hiểu list, filter và `AsyncValue`.
4. `providers/home_feed_provider.dart`: hiểu các loại provider cơ bản.
5. `features/feed/data/repositories/video_repository_impl.dart`: hiểu cách
   repository phối hợp API và DB.
6. `screens/video_detail_screen.dart`: hiểu stateful widget và controller.
7. `screens/shorts_screen.dart`: hiểu PageView, lifecycle và animation.
8. `providers/playlist_notifier.dart`: hiểu StateNotifier và persistence.
9. `screens/create_screen.dart`: hiểu Navigator trả kết quả và file local.
10. Đọc test tương ứng rồi tự viết thêm một test cho thay đổi của bạn.

## 19. Các bài tập nâng cấp để tự học

1. Tạo comment riêng cho từng `videoId` và cho phép thêm comment mới.
2. Thay SharedPreferences bằng Drift/SQLite rồi migration dữ liệu cũ.
3. Thêm pagination thật: nối trang mới vào feed thay vì thay toàn bộ trang.
4. Cache response và thumbnail để giảm tải mạng.
5. Thêm đăng nhập và backend riêng cho playlist, lịch sử, subscribe.
6. Tạo upload progress và xử lý hủy upload.
7. Viết test kiểm tra handoff controller giữa detail và mini-player.
8. Tạo deep link mở thẳng một video bằng ID.
9. Thêm accessibility label, kiểm tra font lớn và màn hình nhỏ.
10. Dùng DevTools đo rebuild, memory và FPS của Shorts.

Mỗi bài tập nên đi theo vòng lặp: viết yêu cầu nhỏ, xác định model/state, viết
test, triển khai UI và cuối cùng chạy `flutter analyze` cùng `flutter test`.

## 20. Những giới hạn hiện tại của bản demo

- Video mạng đến từ Internet Archive, không phải YouTube API.
- Video mẫu dùng các MP4 công khai; title/thumbnail minh họa có thể không khớp
  nội dung file MP4.
- Comment chưa có backend và vẫn là danh sách mẫu dùng chung.
- Like/share/download/live chủ yếu mô phỏng UX, chưa kết nối dịch vụ thật.
- SharedPreferences chỉ phù hợp với lượng dữ liệu nhỏ.
- Chưa có authentication, upload server, đồng bộ nhiều thiết bị hoặc phân quyền.

Biết rõ giới hạn giúp bạn phân biệt kỹ thuật Flutter phía client với những phần
cần backend, database, authentication và hạ tầng media trong sản phẩm thật.
