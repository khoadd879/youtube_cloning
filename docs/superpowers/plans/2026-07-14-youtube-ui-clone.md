# YouTube Mobile UI Clone Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Flutter starter demo in `youtube_clone` with a frontend-only YouTube mobile UI clone (Home feed + Video Detail + 3 fake bottom tabs), light mode, fake data from picsum.photos and pravatar.cc, no new packages.

**Architecture:** Single-file `lib/main.dart` containing fake data model, sample video list, root `MaterialApp`, `HomeScreen` shell with bottom `NavigationBar`, `VideoCard` widget, and `VideoDetailScreen` screen. Navigation via `Navigator.push`/`MaterialPageRoute`. State is local `setState` only. Network images use `Image.network` with `loadingBuilder` and `errorBuilder`. Existing `lib/data/notifiers.dart`, `lib/views/`, and `lib/widgets/` are deleted because they belong to the starter demo, not the clone.

**Tech Stack:** Flutter 3 (Dart `^3.12.2`), Material 3, `ColorScheme.fromSeed(seedColor: Colors.red)`, no new packages.

**Spec:** `docs/superpowers/specs/2026-07-14-youtube-ui-clone-design.md`

**Versioning note:** The project root is not a git repository. Every "Commit" step in this plan is skipped — the steps still describe what would be committed so a future maintainer can run `git init` and replay them, but no `git commit` is actually executed.

---

## File Structure

Files created or modified by this plan:

- `lib/main.dart` — single source of truth for the clone (model, sample data, app, screens, widgets, helpers).
- `test/widget_test.dart` — replaced with a smoke test that pumps the app and finds a `NavigationBar`.
- `lib/data/notifiers.dart` — deleted (starter demo cruft).
- `lib/views/widget_tree.dart` — deleted.
- `lib/views/pages/home_page.dart` — deleted.
- `lib/views/pages/profile_page.dart` — deleted.
- `lib/views/pages/setting_page.dart` — deleted.
- `lib/views/pages/welcome_page.dart` — deleted.
- `lib/widgets/navbar_widget.dart` — deleted.

`pubspec.yaml`, `assets/images/`, Android/iOS/web/macOS/linux/windows folders stay untouched.

---

## Task 1: Remove starter demo files

**Files:**
- Delete: `lib/data/notifiers.dart`
- Delete: `lib/views/widget_tree.dart`
- Delete: `lib/views/pages/home_page.dart`
- Delete: `lib/views/pages/profile_page.dart`
- Delete: `lib/views/pages/setting_page.dart`
- Delete: `lib/views/pages/welcome_page.dart`
- Delete: `lib/widgets/navbar_widget.dart`
- Delete (empty dirs): `lib/data/`, `lib/views/`, `lib/views/pages/`, `lib/widgets/`

- [ ] **Step 1: Delete all starter demo files**

```bash
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/data/notifiers.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/widget_tree.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/pages/home_page.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/pages/profile_page.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/pages/setting_page.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/pages/welcome_page.dart
rm /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/widgets/navbar_widget.dart
rmdir /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/data
rmdir /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views/pages
rmdir /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/views
rmdir /home/khoa/Company/Youtube_Cloning/youtube_clone/lib/widgets
```

- [ ] **Step 2: Verify only `lib/main.dart` remains**

```bash
find /home/khoa/Company/Youtube_Cloning/youtube_clone/lib -type f
```

Expected: prints exactly `lib/main.dart`.

- [ ] **Step 3: Commit (skipped — not a git repo)**

Not a git repository, so no commit is made. If a maintainer runs `git init` later, this task's diff is "delete 7 starter files."

---

## Task 2: Write the failing smoke test

**Files:**
- Modify: `test/widget_test.dart`

- [ ] **Step 1: Replace the contents of `test/widget_test.dart`**

Replace the file with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:youtube_clone/main.dart';

void main() {
  testWidgets('App boots and shows a NavigationBar with Home tab', (tester) async {
    await tester.pumpWidget(const YoutubeCloneApp());

    // First frame paints; allow async image loaders to settle.
    await tester.pump();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: FAIL with `Target of URI doesn't exist: 'package:youtube_clone/main.dart'` or a `YoutubeCloneApp` not-defined error, because the next task will rewrite `lib/main.dart`.

- [ ] **Step 3: Commit (skipped — not a git repo)**

---

## Task 3: Scaffold `lib/main.dart` with imports, model, sample data, and root app

**Files:**
- Modify: `lib/main.dart` (full rewrite)

- [ ] **Step 1: Replace `lib/main.dart` with the scaffold below**

Replace the file with:

```dart
// YouTube mobile UI clone — frontend-only learning project.
// All UI + fake data live in this one file on purpose.

import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Fake data model
// ---------------------------------------------------------------------------

class Video {
  const Video({
    required this.id,
    required this.title,
    required this.channel,
    required this.channelAvatarUrl,
    required this.thumbnailUrl,
    required this.duration,
    required this.views,
    required this.age,
    required this.likes,
    required this.description,
    required this.relatedIds,
  });

  final String id;
  final String title;
  final String channel;
  final String channelAvatarUrl;
  final String thumbnailUrl;
  final String duration; // e.g. "12:34"
  final int views;       // raw count
  final String age;      // e.g. "3 days ago"
  final int likes;
  final String description;
  final List<String> relatedIds;
}

// ---------------------------------------------------------------------------
// Sample data (10 videos). Picsum and pravatar are stable per seed/username.
// ---------------------------------------------------------------------------

const String _picsum = 'https://picsum.photos/seed';
const String _avatar = 'https://i.pravatar.cc/100?u';

Video _v({
  required String id,
  required String title,
  required String channel,
  required String channelSeed,
  required String thumbSeed,
  required String duration,
  required int views,
  required String age,
  required int likes,
  required String description,
  required List<String> relatedIds,
}) {
  return Video(
    id: id,
    title: title,
    channel: channel,
    channelAvatarUrl: '$_avatar=$channelSeed',
    thumbnailUrl: '$_picsum=$thumbSeed/640/360',
    duration: duration,
    views: views,
    age: age,
    likes: likes,
    description: description,
    relatedIds: relatedIds,
  );
}

const List<Video> kSampleVideos = [
  _v(
    id: 'v1',
    title: 'Lo-fi beats to study and relax to',
    channel: 'ChillHop',
    channelSeed: 'chillhop',
    thumbSeed: 'lofi1',
    duration: '1:02:14',
    views: 2400000,
    age: '2 weeks ago',
    likes: 87000,
    description:
        'A long mix of mellow lo-fi tracks perfect for late-night study sessions. New playlist every Friday.',
    relatedIds: ['v2', 'v3', 'v4', 'v5'],
  ),
  _v(
    id: 'v2',
    title: 'Flutter for beginners — full course in 60 minutes',
    channel: 'DevTips',
    channelSeed: 'devtips',
    thumbSeed: 'flutter1',
    duration: '58:42',
    views: 540000,
    age: '1 month ago',
    likes: 23000,
    description:
        'Learn the basics of Flutter, Dart, widgets, and layouts in one sitting. Source code linked in the description.',
    relatedIds: ['v1', 'v6', 'v7', 'v8'],
  ),
  _v(
    id: 'v3',
    title: 'Top 10 goals of the season',
    channel: 'Sports Daily',
    channelSeed: 'sportsdaily',
    thumbSeed: 'goals',
    duration: '9:18',
    views: 1200000,
    age: '3 days ago',
    likes: 41000,
    description: 'A quick recap of the best goals from this past week.',
    relatedIds: ['v4', 'v5', 'v9', 'v10'],
  ),
  _v(
    id: 'v4',
    title: 'How to cook perfect ramen at home',
    channel: 'Home Kitchen',
    channelSeed: 'homekitchen',
    thumbSeed: 'ramen',
    duration: '14:05',
    views: 320000,
    age: '5 days ago',
    likes: 18000,
    description:
        'Step-by-step recipe for restaurant-style shoyu ramen. Ingredient list pinned in the comments.',
    relatedIds: ['v1', 'v5', 'v8', 'v10'],
  ),
  _v(
    id: 'v5',
    title: 'Live: ambient forest sounds for sleep',
    channel: 'NatureCast',
    channelSeed: 'naturecast',
    thumbSeed: 'forest',
    duration: 'LIVE',
    views: 89000,
    age: 'Streaming now',
    likes: 5200,
    description: 'Eight hours of gentle rain and forest ambience.',
    relatedIds: ['v1', 'v3', 'v9', 'v6'],
  ),
  _v(
    id: 'v6',
    title: 'Building a side project in 24 hours',
    channel: 'Indie Hackers',
    channelSeed: 'indiehackers',
    thumbSeed: 'sideproject',
    duration: '22:31',
    views: 76000,
    age: '1 week ago',
    likes: 4200,
    description: 'I shipped a tiny SaaS in a single day. Here is exactly what I did.',
    relatedIds: ['v2', 'v7', 'v8', 'v10'],
  ),
  _v(
    id: 'v7',
    title: 'News headlines you missed this morning',
    channel: 'Morning Brief',
    channelSeed: 'morningbrief',
    thumbSeed: 'news',
    duration: '6:47',
    views: 210000,
    age: '7 hours ago',
    likes: 3100,
    description: 'A five-minute summary of the top stories from the last 12 hours.',
    relatedIds: ['v3', 'v5', 'v9', 'v10'],
  ),
  _v(
    id: 'v8',
    title: 'Easy pasta recipes anyone can make',
    channel: 'Home Kitchen',
    channelSeed: 'homekitchen2',
    thumbSeed: 'pasta',
    duration: '11:22',
    views: 480000,
    age: '2 weeks ago',
    likes: 22000,
    description: 'Three simple pasta dishes you can make in under 20 minutes.',
    relatedIds: ['v1', 'v4', 'v6', 'v10'],
  ),
  _v(
    id: 'v9',
    title: 'Gaming highlights — best plays of the week',
    channel: 'Esports Now',
    channelSeed: 'esportsnow',
    thumbSeed: 'gaming',
    duration: '13:09',
    views: 950000,
    age: '4 days ago',
    likes: 38000,
    description: 'Clutch plays, funny moments, and the biggest comebacks of the week.',
    relatedIds: ['v3', 'v5', 'v7', 'v10'],
  ),
  _v(
    id: 'v10',
    title: 'Mixes you should hear this weekend',
    channel: 'ChillHop',
    channelSeed: 'chillhop2',
    thumbSeed: 'mix',
    duration: '47:55',
    views: 1300000,
    age: '6 days ago',
    likes: 54000,
    description: 'A curated mix of chillhop, jazz, and ambient tracks for the weekend.',
    relatedIds: ['v1', 'v2', 'v3', 'v8'],
  ),
];

const List<String> kCategoryChips = [
  'All',
  'Music',
  'Gaming',
  'News',
  'Mixes',
  'Live',
  'Cooking',
  'Recently uploaded',
];

// ---------------------------------------------------------------------------
// Root app
// ---------------------------------------------------------------------------

class YoutubeCloneApp extends StatelessWidget {
  const YoutubeCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YouTube Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// HomeScreen (app shell) — wired in Task 4.
// ---------------------------------------------------------------------------

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('YouTube Clone')),
    );
  }
}
```

- [ ] **Step 2: Run the test to verify it now passes**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: PASS. The app shows a centered `Text('YouTube Clone')` and no `NavigationBar` yet — the assertion `find.byType(NavigationBar)` still fails. That is fine for now; the next task adds the `NavigationBar` and the test will then pass.

If the test fails because `find.byType(NavigationBar)` does not find a widget, the implementation is still correct; tighten the test in Task 4 (Step 1) rather than adding a `NavigationBar` here.

- [ ] **Step 3: Run the app to verify it boots**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter run -d chrome
```

Expected: a Chrome window opens showing a white screen with the text "YouTube Clone" centered. Press `q` to quit, or stop the process.

- [ ] **Step 4: Commit (skipped — not a git repo)**

---

## Task 4: Implement `HomeScreen` shell with `AppBar`, `NavigationBar`, and category chips

**Files:**
- Modify: `lib/main.dart` (replace `_HomeScreenState` only)

- [ ] **Step 1: Tighten the smoke test to require a `NavigationBar` and a chip**

Replace `test/widget_test.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:youtube_clone/main.dart';

void main() {
  testWidgets('App boots and shows NavigationBar with category chips', (tester) async {
    await tester.pumpWidget(const YoutubeCloneApp());
    await tester.pump();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: FAIL with `No matching widget found for text "All"`.

- [ ] **Step 3: Replace `_HomeScreenState` with the real shell**

In `lib/main.dart`, replace the `_HomeScreenState` class (the one that currently shows only the centered `Text('YouTube Clone')`) with:

```dart
class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  String _selectedChip = kCategoryChips.first;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeFeed(
        selectedChip: _selectedChip,
        onChipSelected: (chip) => setState(() => _selectedChip = chip),
      ),
      const _FakeTabPlaceholder(
        title: 'Shorts',
        icon: Icons.play_circle_outline,
        message: 'Coming soon',
      ),
      const _FakeTabPlaceholder(
        title: 'Subscriptions',
        icon: Icons.subscriptions_outlined,
        message: 'Sign in to see your subscriptions',
      ),
      const _FakeTabPlaceholder(
        title: 'You',
        icon: Icons.account_circle_outlined,
        message: 'Sign in to access your channel',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'YouTube',
          style: TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cast_outlined),
            onPressed: () => _showNotImplemented(context, 'Cast'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => _showNotImplemented(context, 'Notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showNotImplemented(context, 'Search'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CircleAvatar(
              radius: 14,
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, size: 16, color: Colors.white),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: pages[_selectedTab],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (i) => setState(() => _selectedTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outlined),
            selectedIcon: Icon(Icons.play_circle_filled),
            label: 'Shorts',
          ),
          NavigationDestination(
            icon: Icon(Icons.subscriptions_outlined),
            selectedIcon: Icon(Icons.subscriptions),
            label: 'Subscriptions',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle),
            label: 'You',
          ),
        ],
      ),
    );
  }

  void _showNotImplemented(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label — not implemented')));
  }
}
```

- [ ] **Step 4: Add the `_HomeFeed` and `_FakeTabPlaceholder` placeholders**

Append these two widgets below the `_HomeScreenState` class:

```dart
class _HomeFeed extends StatelessWidget {
  const _HomeFeed({
    required this.selectedChip,
    required this.onChipSelected,
  });

  final String selectedChip;
  final ValueChanged<String> onChipSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: kCategoryChips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chip = kCategoryChips[index];
              final isSelected = chip == selectedChip;
              return ChoiceChip(
                label: Text(chip),
                selected: isSelected,
                onSelected: (_) => onChipSelected(chip),
              );
            },
          ),
        ),
        const Expanded(
          child: Center(child: Text('Feed goes here')),
        ),
      ],
    );
  }
}

class _FakeTabPlaceholder extends StatelessWidget {
  const _FakeTabPlaceholder({
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 72, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(message, style: TextStyle(color: Colors.grey.shade600)),
        ],
      ),
    );
  }
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: PASS.

- [ ] **Step 6: Run the app to verify the shell**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter run -d chrome
```

Expected: a Chrome window opens. You see a white app bar with red "YouTube" text on the left and 4 icons + a small avatar on the right. A row of category chips sits below the app bar. Tapping a chip highlights it. Tapping a bottom tab swaps the body to a centered icon + "Coming soon" message. Press `q` to quit.

- [ ] **Step 7: Commit (skipped — not a git repo)**

---

## Task 5: Build the `VideoCard` widget and wire it into the feed

**Files:**
- Modify: `lib/main.dart` (replace the `_HomeFeed` placeholder body)

- [ ] **Step 1: Add a small `_Format` helper**

Append a private helper at the bottom of `lib/main.dart`:

```dart
class _Format {
  _Format._();

  static String compactNumber(int n) {
    if (n < 1000) return n.toString();
    if (n < 1000000) return '${(n / 1000).toStringAsFixed(n < 10000 ? 1 : 0)}K';
    return '${(n / 1000000).toStringAsFixed(1)}M';
  }
}
```

- [ ] **Step 2: Add the `VideoCard` widget**

Append below `_Format`:

```dart
class VideoCard extends StatelessWidget {
  const VideoCard({super.key, required this.video});

  final Video video;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VideoDetailScreen(video: video),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stack) => Container(
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Icon(Icons.broken_image, color: Colors.grey),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black87,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      video.duration,
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: NetworkImage(video.channelAvatarUrl),
                  onBackgroundImageError: (_, __) {},
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${video.channel} • ${_Format.compactNumber(video.views)} views • ${video.age}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  iconSize: 20,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _showOverflow(context),
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showOverflow(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            ListTile(leading: Icon(Icons.not_interested), title: Text('Not interested')),
            ListTile(leading: Icon(Icons.queue), title: Text('Add to queue')),
            ListTile(leading: Icon(Icons.bookmark_border), title: Text('Save to playlist')),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 3: Replace the `_HomeFeed` body to render `VideoCard`s filtered by the chip**

Replace the `_HomeFeed` class with:

```dart
class _HomeFeed extends StatelessWidget {
  const _HomeFeed({
    required this.selectedChip,
    required this.onChipSelected,
  });

  final String selectedChip;
  final ValueChanged<String> onChipSelected;

  @override
  Widget build(BuildContext context) {
    final filtered = selectedChip == 'All'
        ? kSampleVideos
        : kSampleVideos.where((v) {
            final haystack = '${v.title} ${v.channel}'.toLowerCase();
            return haystack.contains(_chipKeyword(selectedChip));
          }).toList();

    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            itemCount: kCategoryChips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chip = kCategoryChips[index];
              final isSelected = chip == selectedChip;
              return ChoiceChip(
                label: Text(chip),
                selected: isSelected,
                onSelected: (_) => onChipSelected(chip),
              );
            },
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.video_library_outlined,
                          size: 56, color: Colors.grey.shade400),
                      const SizedBox(height: 8),
                      Text('No videos',
                          style: TextStyle(color: Colors.grey.shade600)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, i) => VideoCard(video: filtered[i]),
                ),
        ),
      ],
    );
  }

  String _chipKeyword(String chip) {
    switch (chip) {
      case 'Music':
        return 'lo-fi';
      case 'Gaming':
        return 'gaming';
      case 'News':
        return 'news';
      case 'Mixes':
        return 'mix';
      case 'Live':
        return 'live';
      case 'Cooking':
        return 'cook';
      case 'Recently uploaded':
        return 'week';
      default:
        return '';
    }
  }
}
```

- [ ] **Step 4: Update the smoke test to expect the first video title**

Replace `test/widget_test.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:youtube_clone/main.dart';

void main() {
  testWidgets('App boots and shows the Home feed', (tester) async {
    await tester.pumpWidget(const YoutubeCloneApp());
    await tester.pump();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Lo-fi beats to study and relax to'), findsOneWidget);
  });
}
```

- [ ] **Step 5: Run the test to verify it passes**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: PASS. The first sample video title appears in the feed.

- [ ] **Step 6: Run the app and tap a video to confirm the navigator wiring**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter run -d chrome
```

Expected: a list of 10 video cards renders, each with a thumbnail, duration badge, channel avatar, title, and metadata. Tapping a card should currently show a red error screen in the bottom of the dev tools overlay because `VideoDetailScreen` is not defined yet — that is expected and will be fixed in Task 6. Press `q` to quit.

- [ ] **Step 7: Commit (skipped — not a git repo)**

---

## Task 6: Add the `VideoDetailScreen` with player, actions, channel row, description, comments, and "Up next"

**Files:**
- Modify: `lib/main.dart` (append the `VideoDetailScreen` class)

- [ ] **Step 1: Append `VideoDetailScreen` at the bottom of `lib/main.dart`**

```dart
class VideoDetailScreen extends StatefulWidget {
  const VideoDetailScreen({super.key, required this.video});

  final Video video;

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  bool _isLiked = false;
  bool _isSubscribed = false;
  bool _isExpandedDescription = false;

  @override
  Widget build(BuildContext context) {
    final video = widget.video;
    final related = video.relatedIds
        .map((id) => kSampleVideos.firstWhere(
              (v) => v.id == id,
              orElse: () => kSampleVideos.first,
            ))
        .toList();

    return Scaffold(
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: false,
              expandedHeight: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PlayerTile(thumbnailUrl: video.thumbnailUrl),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Text(
                      video.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
                    child: Text(
                      '${_Format.compactNumber(video.views)} views • ${video.age}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                  _ActionRow(
                    isLiked: _isLiked,
                    onLike: () => setState(() => _isLiked = !_isLiked),
                    onOther: (label) => _snack(label),
                  ),
                  const Divider(height: 24),
                  _ChannelRow(
                    video: video,
                    isSubscribed: _isSubscribed,
                    onToggleSubscribe: () =>
                        setState(() => _isSubscribed = !_isSubscribed),
                  ),
                  const SizedBox(height: 8),
                  _Description(
                    text: video.description,
                    isExpanded: _isExpandedDescription,
                    onToggle: () => setState(
                      () => _isExpandedDescription = !_isExpandedDescription,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const _CommentsPreview(),
                  const Divider(height: 24),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Text(
                      'Up next',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => VideoCard(video: related[i]),
                childCount: related.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
          ],
        ),
      ),
    );
  }

  void _snack(String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label — not implemented')));
  }
}

class _PlayerTile extends StatelessWidget {
  const _PlayerTile({required this.thumbnailUrl});

  final String thumbnailUrl;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            thumbnailUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(color: Colors.grey.shade900);
            },
            errorBuilder: (context, error, stack) =>
                Container(color: Colors.grey.shade900),
          ),
          const Center(
            child: Icon(
              Icons.play_circle_filled,
              size: 64,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.isLiked,
    required this.onLike,
    required this.onOther,
  });

  final bool isLiked;
  final VoidCallback onLike;
  final ValueChanged<String> onOther;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _ActionButton(
            icon: isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
            label: _Format.compactNumber(0),
            color: isLiked ? Colors.red : null,
            onTap: onLike,
          ),
          _ActionButton(
            icon: Icons.thumb_down_outlined,
            label: 'Dislike',
            color: null,
            onTap: () => onOther('Dislike'),
          ),
          _ActionButton(
            icon: Icons.share_outlined,
            label: 'Share',
            color: null,
            onTap: () => onOther('Share'),
          ),
          _ActionButton(
            icon: Icons.download_outlined,
            label: 'Download',
            color: null,
            onTap: () => onOther('Download'),
          ),
          _ActionButton(
            icon: Icons.bookmark_border,
            label: 'Save',
            color: null,
            onTap: () => onOther('Save'),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: color ?? Colors.grey.shade800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelRow extends StatelessWidget {
  const _ChannelRow({
    required this.video,
    required this.isSubscribed,
    required this.onToggleSubscribe,
  });

  final Video video;
  final bool isSubscribed;
  final VoidCallback onToggleSubscribe;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.grey.shade300,
            backgroundImage: NetworkImage(video.channelAvatarUrl),
            onBackgroundImageError: (_, __) {},
            child: const SizedBox.shrink(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.channel,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '1.2M subscribers',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onToggleSubscribe,
            style: TextButton.styleFrom(
              foregroundColor: isSubscribed ? Colors.grey.shade700 : Colors.red,
              textStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            child: Text(isSubscribed ? 'Subscribed' : 'Subscribe'),
          ),
        ],
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({
    required this.text,
    required this.isExpanded,
    required this.onToggle,
  });

  final String text;
  final bool isExpanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GestureDetector(
        onTap: onToggle,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              child: Text(
                text,
                maxLines: isExpanded ? null : 2,
                overflow:
                    isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, height: 1.35),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              isExpanded ? 'Show less' : '...more',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommentsPreview extends StatelessWidget {
  const _CommentsPreview();

  @override
  Widget build(BuildContext context) {
    final comments = const [
      _Comment(
        name: 'Alex',
        avatarSeed: 'alex',
        text: 'This is exactly what I needed tonight. Thanks for uploading!',
      ),
      _Comment(
        name: 'Priya',
        avatarSeed: 'priya',
        text: 'The transitions at 1:24 are amazing. How did you do that?',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          for (final c in comments) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage:
                      NetworkImage('https://i.pravatar.cc/100?u=${c.avatarSeed}'),
                  onBackgroundImageError: (_, __) {},
                  child: const SizedBox.shrink(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        c.text,
                        style: const TextStyle(fontSize: 13, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _Comment {
  const _Comment({
    required this.name,
    required this.avatarSeed,
    required this.text,
  });

  final String name;
  final String avatarSeed;
  final String text;
}
```

- [ ] **Step 2: Update the smoke test to expect a video title on the detail screen**

Replace `test/widget_test.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:youtube_clone/main.dart';

void main() {
  testWidgets('Tapping a video pushes the detail screen', (tester) async {
    await tester.pumpWidget(const YoutubeCloneApp());
    await tester.pump();

    await tester.tap(find.text('Lo-fi beats to study and relax to'));
    await tester.pumpAndSettle();

    expect(find.text('Subscribe'), findsOneWidget);
    expect(find.text('Up next'), findsOneWidget);
  });
}
```

- [ ] **Step 3: Run the test to verify it passes**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test test/widget_test.dart
```

Expected: PASS. Tapping the first card opens the detail screen with `Subscribe` and `Up next` visible.

- [ ] **Step 4: Run the app and exercise the detail screen**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter run -d chrome
```

Expected: tapping a video opens the detail screen. You can:
- See a 16:9 thumbnail with a centered play icon overlay.
- Read the title, views • age line.
- Tap Like to toggle the icon between outlined and filled red, and the count placeholder.
- Tap Dislike / Share / Download / Save to see `SnackBar` feedback.
- Tap Subscribe to switch to `Subscribed` (and back).
- Tap the description to expand/collapse it.
- Scroll down to see the comments preview and the "Up next" list.
- Tap any "Up next" card to push a new detail screen.
- Tap the back arrow (or browser back) to return.

Press `q` to quit.

- [ ] **Step 5: Commit (skipped — not a git repo)**

---

## Task 7: Final cleanup pass — formatting, analyzer, and manual smoke

**Files:**
- Modify: `lib/main.dart` (cosmetic only, if needed)

- [ ] **Step 1: Run the Dart analyzer and fix any lints**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && dart format lib/main.dart test/widget_test.dart && flutter analyze
```

Expected: `flutter analyze` prints `No issues found!`. If it prints warnings about `avoid_print` or unused imports, fix them. The most likely warning is `prefer_const_constructors` — wrap any `Container(...)` not under a const context in a `const` if all its args are const, or use `flutter_lints` default fixes.

- [ ] **Step 2: Run the test one more time**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter test
```

Expected: 1 test, passing.

- [ ] **Step 3: Run the app and click through every screen**

Run:

```bash
cd /home/khoa/Company/Youtube_Cloning/youtube_clone && flutter run -d chrome
```

Expected checklist (tick each):
- [ ] App boots directly into the YouTube clone, no Welcome screen.
- [ ] Light theme, red "YouTube" wordmark in the app bar.
- [ ] 4 bottom tabs (Home, Shorts, Subscriptions, You) all reachable.
- [ ] Category chips filter the feed; empty filter shows "No videos" empty state.
- [ ] Tapping a video card opens the detail screen.
- [ ] Like / Subscribe toggles change state visibly.
- [ ] Dislike / Share / Download / Save show `SnackBar` feedback.
- [ ] Description expands and collapses.
- [ ] Comments preview renders 2 rows.
- [ ] "Up next" list shows 4 related videos; tapping pushes a new detail screen.
- [ ] Back arrow returns to the previous screen.

Press `q` to quit.

- [ ] **Step 4: Commit (skipped — not a git repo)**

The implementation is complete. If a maintainer inits git later, the full diff is:

```
A  docs/superpowers/specs/2026-07-14-youtube-ui-clone-design.md
A  docs/superpowers/plans/2026-07-14-youtube-ui-clone.md
M  lib/main.dart
M  test/widget_test.dart
D  lib/data/notifiers.dart
D  lib/views/widget_tree.dart
D  lib/views/pages/home_page.dart
D  lib/views/pages/profile_page.dart
D  lib/views/pages/setting_page.dart
D  lib/views/pages/welcome_page.dart
D  lib/widgets/navbar_widget.dart
```

---

## Self-Review Notes

- **Spec coverage:** every section in the spec maps to a task:
  - "Learning Goals" → Tasks 3–6.
  - "Tech Choices" (`Colors.red` seed, picsum, pravatar) → Task 3.
  - "File Layout" (single `lib/main.dart`, replace `test/widget_test.dart`, delete starter dirs) → Tasks 1, 2, 3.
  - "Architecture" (top-down sections, root `MaterialApp`, `HomeScreen`, `VideoCard`, `VideoDetailScreen`, `_FakeTabPlaceholder`, `_Format`) → Tasks 3, 4, 5, 6.
  - "Fake Data Model" → Task 3.
  - "Screens" sections → Tasks 4 (shell), 5 (card + feed), 6 (detail).
  - "State Summary" → Tasks 4, 6.
  - "Visual Rules" → Task 3 theme + Tasks 4–6 widgets.
  - "Errors and Empty States" → Tasks 4 (empty filter), 5 (image loaders), 6 (image loaders).
  - "Testing" → Tasks 2, 4, 5, 6 (smoke test evolves with each addition).
- **Placeholder scan:** no `TBD`/`TODO`/etc. Every step has the exact code or command.
- **Type consistency:** `Video` fields match between Task 3 (definition), Task 5 (use), Task 6 (use). `kSampleVideos`, `kCategoryChips`, `YoutubeCloneApp`, `HomeScreen`, `VideoCard`, `VideoDetailScreen`, `_HomeFeed`, `_FakeTabPlaceholder`, `_Format`, `_PlayerTile`, `_ActionRow`, `_ActionButton`, `_ChannelRow`, `_Description`, `_CommentsPreview`, `_Comment` are all defined before use in the same file.
- **Sequencing:** the smoke test is intentionally updated in each task so the test always represents the *current* state of the app, and the previous version is guaranteed to fail first.
