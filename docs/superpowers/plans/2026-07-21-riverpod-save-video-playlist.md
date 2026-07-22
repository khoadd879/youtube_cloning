# Riverpod Save Video to Playlist Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a YouTube-like local-only flow that saves a video to one or more user-created playlists from Shorts, video details, and video cards.

**Architecture:** Extend the existing `Playlist` value object and `PlaylistNotifier`; do not introduce another provider, repository, service, or package. A single Riverpod-backed modal bottom sheet receives a `Video`, renders playlist membership, and is reused by all three entry points.

**Tech Stack:** Flutter, Dart 3.12.2, flutter_riverpod 2.6.1, shared_preferences 2.3.3, flutter_test.

## Global Constraints

- No backend or account synchronization.
- No Watch Later playlist.
- No repository/service abstraction and no new dependency.
- Persist through the existing `SharedPreferences` playlist storage.
- A video ID appears at most once in a playlist.
- Legacy JSON without `videoIds` must decode as an empty list.
- New playlist names are trimmed and empty names are rejected.
- The workspace is not currently a Git repository; skip commit commands unless Git is initialized before execution.

## File Map

- Modify `lib/models/playlist.dart`: store and serialize playlist video IDs.
- Modify `lib/providers/playlist_notifier.dart`: preserve `videoIds` during rename and toggle membership immutably.
- Create `lib/widgets/save_to_playlist_sheet.dart`: own the reusable Save UI and new-playlist dialog.
- Modify `lib/widgets/video_card.dart`: expose Save through the existing overflow control.
- Modify `lib/screens/video_detail_screen.dart`: connect the existing Save action.
- Modify `lib/screens/shorts_screen.dart`: type Shorts as `Video` and add a Save action.
- Create `test/models/playlist_test.dart`: verify legacy and current JSON behavior.
- Create `test/providers/playlist_notifier_test.dart`: verify add, deduplication, removal, and count updates.
- Create `test/widgets/save_to_playlist_sheet_test.dart`: verify Riverpod-backed checkbox and creation behavior.
- Modify `test/widget_test.dart`: wrap the existing app test with `ProviderScope`.

---

### Task 1: Persist Video Membership in the Playlist Model

**Files:**
- Modify: `lib/models/playlist.dart:3-39`
- Create: `test/models/playlist_test.dart`

**Interfaces:**
- Consumes: existing `Playlist.fromJson(Map<String, dynamic>)` and `Playlist.toJson()`.
- Produces: `Playlist.videoIds` as `List<String>`, defaulting to `const []`.

- [ ] **Step 1: Write failing model tests**

Create `test/models/playlist_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/models/playlist.dart';

void main() {
  test('fromJson defaults legacy videoIds to an empty list', () {
    final playlist = Playlist.fromJson({
      'id': 'pl_001',
      'name': 'Flutter',
      'videoCount': 12,
      'thumbnail': 'thumbnail',
      'channel': 'Khoa Nguyễn',
      'isPrivate': false,
    });

    expect(playlist.videoIds, isEmpty);
    expect(playlist.videoCount, 12);
  });

  test('videoIds survive a JSON round trip', () {
    const playlist = Playlist(
      id: 'pl_001',
      name: 'Flutter',
      videoCount: 2,
      thumbnail: 'thumbnail',
      channel: 'Khoa Nguyễn',
      videoIds: ['video_1', 'video_2'],
    );

    final decoded = Playlist.fromJson(playlist.toJson());

    expect(decoded.videoIds, ['video_1', 'video_2']);
  });
}
```

- [ ] **Step 2: Run the model test and confirm the intended failure**

Run:

```bash
flutter test test/models/playlist_test.dart
```

Expected: compilation fails because `Playlist.videoIds` and the named `videoIds` constructor argument do not exist.

- [ ] **Step 3: Add the minimal model field and JSON compatibility**

Replace `lib/models/playlist.dart` with:

```dart
// Model = "khuôn" để mô tả 1 playlist.
// toJson/fromJson: dùng khi lưu vào SharedPreferences (chỉ hỗ trợ String).
class Playlist {
  final String id;
  final String name;
  final int videoCount;
  final String thumbnail;
  final String channel;
  final bool isPrivate;
  final List<String> videoIds;

  const Playlist({
    required this.id,
    required this.name,
    required this.videoCount,
    required this.thumbnail,
    required this.channel,
    this.isPrivate = false,
    this.videoIds = const [],
  });

  // Chuyển object → Map để có thể jsonEncode.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'videoCount': videoCount,
        'thumbnail': thumbnail,
        'channel': channel,
        'isPrivate': isPrivate,
        'videoIds': videoIds,
      };

  // Từ Map → object. Dùng khi đọc từ SharedPreferences.
  factory Playlist.fromJson(Map<String, dynamic> json) => Playlist(
        id: json['id'] as String,
        name: json['name'] as String,
        videoCount: json['videoCount'] as int,
        thumbnail: json['thumbnail'] as String,
        channel: json['channel'] as String,
        isPrivate: json['isPrivate'] as bool? ?? false,
        videoIds: List<String>.from(
          json['videoIds'] as List<dynamic>? ?? const [],
        ),
      );
}
```

- [ ] **Step 4: Run the model tests**

Run:

```bash
flutter test test/models/playlist_test.dart
```

Expected: both tests pass.

- [ ] **Step 5: Record the checkpoint**

If Git has been initialized, run:

```bash
git add lib/models/playlist.dart test/models/playlist_test.dart
git commit -m "feat: store playlist video ids"
```

Otherwise, note that Task 1 passed and continue without committing.

---

### Task 2: Toggle Playlist Membership in Riverpod

**Files:**
- Modify: `lib/providers/playlist_notifier.dart:13-77`
- Create: `test/providers/playlist_notifier_test.dart`

**Interfaces:**
- Consumes: `Playlist.videoIds` from Task 1 and existing `_save()` persistence.
- Produces: `PlaylistNotifier({List<Playlist>? initialPlaylists})` and `Future<void> toggleVideo(String playlistId, String videoId)`.

- [ ] **Step 1: Write the failing notifier test**

Create `test/providers/playlist_notifier_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/models/playlist.dart';
import 'package:youtube_clone/providers/playlist_notifier.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('toggleVideo adds once, prevents duplicates, then removes', () async {
    const playlist = Playlist(
      id: 'pl_001',
      name: 'Flutter',
      videoCount: 0,
      thumbnail: 'thumbnail',
      channel: 'Khoa Nguyễn',
    );
    final notifier = PlaylistNotifier(initialPlaylists: [playlist]);

    await notifier.toggleVideo('pl_001', 'video_1');
    expect(notifier.state.single.videoIds, ['video_1']);
    expect(notifier.state.single.videoCount, 1);

    await notifier.toggleVideo('pl_001', 'video_1');
    expect(notifier.state.single.videoIds, isEmpty);
    expect(notifier.state.single.videoCount, 0);
  });

  test('toggleVideo ignores an unknown playlist', () async {
    final notifier = PlaylistNotifier(initialPlaylists: const []);

    await notifier.toggleVideo('missing', 'video_1');

    expect(notifier.state, isEmpty);
  });
}
```

The first add/remove cycle proves both uniqueness and removal: a second toggle removes the only stored ID instead of creating a duplicate.

- [ ] **Step 2: Run the notifier test and confirm the intended failure**

Run:

```bash
flutter test test/providers/playlist_notifier_test.dart
```

Expected: compilation fails because `initialPlaylists` and `toggleVideo` do not exist.

- [ ] **Step 3: Make notifier construction deterministic for tests**

Change the constructor in `lib/providers/playlist_notifier.dart` to:

```dart
PlaylistNotifier({List<Playlist>? initialPlaylists})
    : super(initialPlaylists ?? kPlaylists) {
  if (initialPlaylists == null) _load();
}
```

This preserves production loading while avoiding an asynchronous `_load()` race in unit tests.

- [ ] **Step 4: Preserve membership when renaming**

Add `videoIds: p.videoIds` to the existing replacement object in `rename`:

```dart
Playlist(
  id: p.id,
  name: newName,
  videoCount: p.videoCount,
  thumbnail: p.thumbnail,
  channel: p.channel,
  isPrivate: p.isPrivate,
  videoIds: p.videoIds,
)
```

- [ ] **Step 5: Add the minimal toggle operation**

Add this method below `rename` in `PlaylistNotifier`:

```dart
/// Thêm video nếu chưa có, bỏ video nếu đã có.
Future<void> toggleVideo(String playlistId, String videoId) async {
  final index = state.indexWhere((playlist) => playlist.id == playlistId);
  if (index == -1) return;

  final playlist = state[index];
  final videoIds = playlist.videoIds.contains(videoId)
      ? playlist.videoIds.where((id) => id != videoId).toList()
      : [...playlist.videoIds, videoId];
  final updated = Playlist(
    id: playlist.id,
    name: playlist.name,
    videoCount: videoIds.length,
    thumbnail: playlist.thumbnail,
    channel: playlist.channel,
    isPrivate: playlist.isPrivate,
    videoIds: videoIds,
  );

  state = [...state]..[index] = updated;
  await _save();
}
```

- [ ] **Step 6: Run model and notifier tests**

Run:

```bash
flutter test test/models/playlist_test.dart test/providers/playlist_notifier_test.dart
```

Expected: all four tests pass.

- [ ] **Step 7: Record the checkpoint**

If Git has been initialized, run:

```bash
git add lib/providers/playlist_notifier.dart test/providers/playlist_notifier_test.dart
git commit -m "feat: toggle videos in playlists"
```

Otherwise, note that Task 2 passed and continue.

---

### Task 3: Build the Shared Save Bottom Sheet

**Files:**
- Create: `lib/widgets/save_to_playlist_sheet.dart`
- Create: `test/widgets/save_to_playlist_sheet_test.dart`

**Interfaces:**
- Consumes: `playlistProvider`, `PlaylistNotifier.add`, `PlaylistNotifier.toggleVideo`, and a `Video`.
- Produces: `Future<void> showSaveToPlaylistSheet(BuildContext context, Video video)` and `SaveToPlaylistSheet({required Video video})`.

- [ ] **Step 1: Write the failing widget tests**

Create `test/widgets/save_to_playlist_sheet_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/data/video.dart';
import 'package:youtube_clone/models/playlist.dart';
import 'package:youtube_clone/providers/playlist_notifier.dart';
import 'package:youtube_clone/widgets/save_to_playlist_sheet.dart';

final video = Video(
  id: 'video_1',
  title: 'Flutter Riverpod',
  channelName: 'Khoa Nguyễn',
  thumbnailUrl: 'thumbnail',
  channelAvatarUrl: 'avatar',
  viewCount: 1,
  publishedAt: DateTime(2026),
  duration: Duration(minutes: 1),
);

Widget testApp(PlaylistNotifier notifier) {
  return ProviderScope(
    overrides: [
      playlistProvider.overrideWith((ref) => notifier),
    ],
    child: MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showSaveToPlaylistSheet(context, video),
            child: const Text('Mở lưu'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('checking a playlist toggles Riverpod membership', (tester) async {
    final notifier = PlaylistNotifier(
      initialPlaylists: const [
        Playlist(
          id: 'pl_001',
          name: 'Học Flutter',
          videoCount: 0,
          thumbnail: 'thumbnail',
          channel: 'Khoa Nguyễn',
        ),
      ],
    );
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Lưu video vào…'), findsOneWidget);

    await tester.tap(find.text('Học Flutter'));
    await tester.pump();

    expect(notifier.state.single.videoIds, ['video_1']);
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
  });

  testWidgets('new playlist contains the current video', (tester) async {
    final notifier = PlaylistNotifier(initialPlaylists: const []);
    await tester.pumpWidget(testApp(notifier));

    await tester.tap(find.text('Mở lưu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Danh sách phát mới'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  Riverpod  ');
    await tester.tap(find.text('Tạo'));
    await tester.pumpAndSettle();

    expect(notifier.state.single.name, 'Riverpod');
    expect(notifier.state.single.videoIds, ['video_1']);
    expect(notifier.state.single.videoCount, 1);
  });
}
```

- [ ] **Step 2: Run the widget test and confirm the intended failure**

Run:

```bash
flutter test test/widgets/save_to_playlist_sheet_test.dart
```

Expected: compilation fails because `save_to_playlist_sheet.dart` and its public function do not exist.

- [ ] **Step 3: Implement the shared bottom sheet**

Create `lib/widgets/save_to_playlist_sheet.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/data/video.dart';
import 'package:youtube_clone/models/playlist.dart';
import 'package:youtube_clone/providers/playlist_notifier.dart';

Future<void> showSaveToPlaylistSheet(BuildContext context, Video video) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => SaveToPlaylistSheet(video: video),
  );
}

class SaveToPlaylistSheet extends ConsumerWidget {
  final Video video;

  const SaveToPlaylistSheet({super.key, required this.video});

  Future<void> _createPlaylist(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tạo danh sách phát mới'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Nhập tên playlist'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text.trim(),
            ),
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (name == null || name.isEmpty) return;
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    await ref.read(playlistProvider.notifier).add(
          Playlist(
            id: 'pl_$timestamp',
            name: name,
            videoCount: 1,
            thumbnail: video.thumbnailUrl,
            channel: 'Khoa Nguyễn',
            videoIds: [video.id],
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 8, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Lưu video vào…',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Đóng',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final playlist in playlists)
                CheckboxListTile(
                  value: playlist.videoIds.contains(video.id),
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(playlist.name),
                  subtitle: Text(
                    '${playlist.videoCount} video'
                    '${playlist.isPrivate ? ' · Riêng tư' : ''}',
                  ),
                  onChanged: (_) => ref
                      .read(playlistProvider.notifier)
                      .toggleVideo(playlist.id, video.id),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _createPlaylist(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Danh sách phát mới'),
            ),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 4: Run the bottom-sheet tests**

Run:

```bash
flutter test test/widgets/save_to_playlist_sheet_test.dart
```

Expected: both tests pass; checkbox state rebuilds from Riverpod and the created name is trimmed.

- [ ] **Step 5: Run formatter on the new files**

Run:

```bash
dart format lib/widgets/save_to_playlist_sheet.dart test/widgets/save_to_playlist_sheet_test.dart
```

Expected: formatter exits successfully and reports zero or two formatted files.

- [ ] **Step 6: Record the checkpoint**

If Git has been initialized, run:

```bash
git add lib/widgets/save_to_playlist_sheet.dart test/widgets/save_to_playlist_sheet_test.dart
git commit -m "feat: add save to playlist sheet"
```

Otherwise, note that Task 3 passed and continue.

---

### Task 4: Connect All Three Video Entry Points

**Files:**
- Modify: `lib/widgets/video_card.dart:1-7,123-132`
- Modify: `lib/screens/video_detail_screen.dart:1-8,329-344`
- Modify: `lib/screens/shorts_screen.dart:1-7,26-28,147-171`

**Interfaces:**
- Consumes: `showSaveToPlaylistSheet(BuildContext context, Video video)` from Task 3.
- Produces: a visible Save action in Shorts, a working detail Save action, and a video-card overflow Save item.

- [ ] **Step 1: Connect the video detail Save action**

Add this import to `lib/screens/video_detail_screen.dart`:

```dart
import 'package:youtube_clone/widgets/save_to_playlist_sheet.dart';
```

Replace the existing Save action with:

```dart
_buildAction(
  Icons.bookmark_outline,
  'Save',
  onTap: () => showSaveToPlaylistSheet(context, widget.video),
),
```

- [ ] **Step 2: Give Shorts a concrete `Video` type**

Add these imports to `lib/screens/shorts_screen.dart`:

```dart
import 'package:youtube_clone/data/video.dart';
import 'package:youtube_clone/widgets/save_to_playlist_sheet.dart';
```

Replace:

```dart
final dynamic video;
```

with:

```dart
final Video video;
```

- [ ] **Step 3: Add Save to the Shorts action column**

After the Share button in `lib/screens/shorts_screen.dart`, add:

```dart
const SizedBox(height: 16),
_shortButton(
  icon: Icons.bookmark_outline,
  label: 'Save',
  onTap: () => showSaveToPlaylistSheet(context, widget.video),
),
```

- [ ] **Step 4: Convert the video-card overflow icon into a one-item menu**

Add this import to `lib/widgets/video_card.dart`:

```dart
import 'package:youtube_clone/widgets/save_to_playlist_sheet.dart';
```

Replace the empty `IconButton` at lines 123-132 with:

```dart
PopupMenuButton<_VideoMenuAction>(
  icon: Icon(Icons.more_vert, size: 20, color: metaColor),
  tooltip: 'Tùy chọn video',
  position: PopupMenuPosition.under,
  onSelected: (action) {
    if (action == _VideoMenuAction.saveToPlaylist) {
      showSaveToPlaylistSheet(context, video);
    }
  },
  itemBuilder: (_) => const [
    PopupMenuItem(
      value: _VideoMenuAction.saveToPlaylist,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.bookmark_outline),
        title: Text('Lưu vào danh sách phát'),
      ),
    ),
  ],
),
```

Add this enum after `VideoCard`:

```dart
enum _VideoMenuAction { saveToPlaylist }
```

- [ ] **Step 5: Format all three integration files**

Run:

```bash
dart format lib/widgets/video_card.dart lib/screens/video_detail_screen.dart lib/screens/shorts_screen.dart
```

Expected: formatter exits successfully.

- [ ] **Step 6: Run focused tests after integration**

Run:

```bash
flutter test test/models/playlist_test.dart test/providers/playlist_notifier_test.dart test/widgets/save_to_playlist_sheet_test.dart
```

Expected: all focused tests pass and all three modified screens compile as part of analysis in Task 5.

- [ ] **Step 7: Record the checkpoint**

If Git has been initialized, run:

```bash
git add lib/widgets/video_card.dart lib/screens/video_detail_screen.dart lib/screens/shorts_screen.dart
git commit -m "feat: expose save on video surfaces"
```

Otherwise, note that Task 4 passed and continue.

---

### Task 5: Repair the Existing Riverpod Test Harness and Verify the App

**Files:**
- Modify: `test/widget_test.dart:1-25`

**Interfaces:**
- Consumes: the app's existing `ProviderScope` requirement.
- Produces: a valid test harness for `YoutubeCloneApp` and final static/test verification.

- [ ] **Step 1: Add Riverpod to the existing widget test harness**

Add this import to `test/widget_test.dart`:

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
```

Replace:

```dart
await tester.pumpWidget(const YoutubeCloneApp());
```

with:

```dart
await tester.pumpWidget(
  const ProviderScope(child: YoutubeCloneApp()),
);
```

- [ ] **Step 2: Format every changed Dart file**

Run:

```bash
dart format lib/models/playlist.dart lib/providers/playlist_notifier.dart lib/widgets/save_to_playlist_sheet.dart lib/widgets/video_card.dart lib/screens/video_detail_screen.dart lib/screens/shorts_screen.dart test/models/playlist_test.dart test/providers/playlist_notifier_test.dart test/widgets/save_to_playlist_sheet_test.dart test/widget_test.dart
```

Expected: formatter exits with code 0.

- [ ] **Step 3: Run static analysis**

Run:

```bash
flutter analyze
```

Expected: `No issues found!`. Fix only diagnostics introduced by this feature; do not perform unrelated refactors.

- [ ] **Step 4: Run the complete test suite**

Run:

```bash
flutter test
```

Expected: all tests pass. If the pre-existing navigation/video-player widget test fails for an unrelated platform-plugin reason, report that exact failure separately; do not hide it or weaken the new provider/widget tests.

- [ ] **Step 5: Manually verify the three UI paths**

Run:

```bash
flutter run
```

Verify:

1. Shorts → Save opens **“Lưu video vào…”**.
2. Video detail → Save opens the same sheet.
3. Video card → three-dot menu → **“Lưu vào danh sách phát”** opens the same sheet.
4. Selecting two playlists checks both rows.
5. Closing and reopening the sheet retains both checks.
6. Creating a non-empty playlist adds the current video immediately.
7. Entering only spaces creates no playlist.
8. Restarting the app retains local membership through `SharedPreferences`.

Expected: all eight checks succeed without a backend.

- [ ] **Step 6: Record the final checkpoint**

If Git has been initialized, run:

```bash
git add lib test
git commit -m "test: verify playlist save flow"
```

Otherwise, report the changed files plus `flutter analyze` and `flutter test` results without claiming a commit.
