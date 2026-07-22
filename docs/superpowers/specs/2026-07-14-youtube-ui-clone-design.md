# YouTube Mobile UI Clone — Design Spec

**Date:** 2026-07-14
**Status:** Approved (pending user review)
**Project:** youtube_clone (Flutter)

## Purpose

Help the user (a learner) clone the YouTube mobile app UI as a frontend-only Flutter project. The clone is intentionally a static, fake-data prototype whose goal is teaching value, not a real product.

## Learning Goals

By building this, the user practices:

- Composing Flutter widgets (`Scaffold`, `AppBar`, `SafeArea`, `Column`, `Row`, `Stack`, `ListView`, `Container`).
- Laying out responsive cards with `AspectRatio`, `ClipRRect`, `CircleAvatar`.
- Using Material 3 with a seeded `ColorScheme` (YouTube-like red accent).
- Loading remote images safely with `Image.network`, `loadingBuilder`, and `errorBuilder`.
- Local state with `setState` and `ValueNotifier`.
- Multi-screen navigation with `Navigator.push` and `MaterialPageRoute`.
- Polish: spacing, typography, badges, dividers, `SnackBar`, empty states.

## Non-Goals (Skipped on Purpose)

- Backend, real YouTube API, auth, accounts.
- Real video playback.
- Dark mode, theme toggle, system-following.
- Search that actually filters, watch history, subscriptions, notifications.
- Persistence (no `shared_preferences` / `hive` / `sqflite`).
- New packages — no `cached_network_image`, `go_router`, `riverpod`, `bloc`, `dio`, etc.
- File split until `lib/main.dart` becomes genuinely hard to edit.
- Pixel-perfect YouTube rebuild; aim for recognizable layout and learning value.

## Tech Choices

- Flutter 3 (Dart `^3.12.2` per existing `pubspec.yaml`).
- Material 3, `ColorScheme.fromSeed(seedColor: Colors.red)` to get a YouTube-like red accent on a light background.
- All `pubspec.yaml` assets stay; no new assets are required.
- Network thumbnails: `https://picsum.photos/seed/<id>/640/360` (deterministic per seed, free, no key).
- Network avatars: `https://i.pravatar.cc/100?u=<id>` (deterministic per id, free, no key).

## File Layout

```
lib/main.dart          # All UI + fake data (intentional for v1)
assets/images/         # Untouched; not used by the clone
test/widget_test.dart  # Replaced with a smoke test for the new shell
```

The project is a non-git directory. No `git commit` step is taken for the spec file (see "Versioning" below).

## Architecture

Single-file `lib/main.dart`, organized as top-down sections:

1. Imports
2. Fake data models
3. Sample video list
4. `YoutubeCloneApp` (`StatelessWidget` — root `MaterialApp`)
5. `HomeScreen` (`StatefulWidget` — app shell + Home tab)
6. `VideoCard` (`StatelessWidget` — feed cell)
7. `VideoDetailScreen` (`StatefulWidget` — video detail)
8. `_FakeTabPlaceholder` (`StatelessWidget` — Shorts / Subscriptions / You)
9. Small private helpers (e.g. `_Format.compactNumber`)

## Fake Data Model

```dart
class Video {
  final String id;
  final String title;
  final String channel;
  final String channelAvatarUrl;
  final String thumbnailUrl;
  final String duration;        // "12:34"
  final int views;              // 12345
  final String age;             // "3 days ago"
  final int likes;
  final String description;
  final List<String> relatedIds;
}
```

- 8–12 sample videos with stable ids (`v1`..`v12`).
- `relatedIds` is a small list of other ids, used to render the "Up next" list on the detail screen.
- All data lives in a top-level `const` list — no providers, no JSON, no files.

## Screens

### Home (the only fully implemented tab)

- `Scaffold` with:
  - `AppBar` (height ~56, elevation 0, scrolledUnderElevation 0):
    - Leading: YouTube logo (text `YouTube` in red, plain `Text` is fine; no custom font needed).
    - Actions: `cast`, `notifications`, `search`, `avatar` (all `IconButton`s; tapping shows a `SnackBar` like `"Cast — not implemented"`).
  - Body (`SafeArea` + `Column`):
    - Horizontal `ListView` of `ChoiceChip`s with categories: `All`, `Music`, `Gaming`, `News`, `Mixes`, `Live`, `Cooking`, `Recently uploaded`.
      - Selecting a chip updates `selectedChip` and filters the feed (case-insensitive substring match in title; `All` shows everything).
    - Vertical `ListView.builder` of `VideoCard`s.
  - `bottomNavigationBar: NavigationBar` with 4 destinations:
    - `Home` (filled icon), `Shorts`, `Subscriptions`, `You`.
    - Tapping a tab updates `selectedTab`; only `Home` and the per-tap push to detail are wired.

### VideoCard

- Container with `padding: 8` (no Material ink on the whole card; use `InkWell` around the thumbnail area only).
- `AspectRatio(16/9)` → `ClipRRect(8)` → `Image.network(thumbnailUrl, fit: BoxFit.cover, loadingBuilder: spinner, errorBuilder: gray box)`.
- Duration badge: `Positioned` bottom-right inside the thumbnail stack, `Container` with `Colors.black87`, `padding: 2 4`, white `Text`, `borderRadius: 2`.
- Below thumbnail: `Row` of `CircleAvatar(channelAvatarUrl, radius: 18)` + `Expanded(Column(title: w500 14sp 2lines, metadata: 12sp grey))` + `IconButton(more_vert)` (overflow shows a `BottomSheet` with `ListTile`s: `Not interested`, `Add to queue`, `Save to playlist` — none wired, all just close the sheet).
- `InkWell` on the thumbnail + title region calls `Navigator.push(MaterialPageRoute(builder: (_) => VideoDetailScreen(video: video)))`.

### VideoDetailScreen

- `StatefulWidget` with state:
  - `bool isLiked`
  - `bool isSubscribed`
  - `bool isExpandedDescription`
- `Scaffold` with `CustomScrollView`:
  - `SliverAppBar(pinned: false, expandedHeight: 0)` — invisible app bar, just back gesture.
  - "Player" tile: `AspectRatio(16/9)` + `Image.network` thumbnail + centered `Icon(play_circle_filled, size: 64, color: white70)` overlay.
  - Padding 12: `Text(title, style: 18sp w500)`.
  - `Text('$viewsCompact views • $age')` (12sp grey).
  - Action row (`Row(mainAxisAlignment: spaceBetween)`): `Like`, `Dislike`, `Share`, `Download`, `Save`. Tapping toggles `isLiked` (changes icon between thumb_up / thumb_up filled red) and shows `SnackBar` for the others.
  - Channel row: `CircleAvatar` + `Column(channel, subscribers)` + `TextButton('Subscribe' / 'Subscribed')` that toggles `isSubscribed` and changes color (red ↔ grey).
  - Description: `Text` with `maxLines: isExpandedDescription ? null : 2`, tappable "…more" / "less" text in the same `TextSpan` via `Text.rich` + `TextSpan(recognizer: ...)`.
  - Comments preview: 2 hard-coded comment rows (avatar + name + text).
  - `Divider()`.
  - "Up next" header.
  - Vertical `ListView.builder` of 4–5 `VideoCard`s for related videos (shrinkWrap, `NeverScrollableScrollPhysics`). Tapping pushes a new `VideoDetailScreen` (so back works as expected).

### Fake Tabs (Shorts / Subscriptions / You)

- One shared `_FakeTabPlaceholder(String title, IconData icon, String message)` widget.
- Center column: large icon, title, and short message: `"Coming soon"`.
- No state, no logic, no nav.

## State Summary

- `HomeScreen` owns:
  - `int selectedTab` (0..3) — controlled by `NavigationBar`.
  - `String selectedChip` — controlled by `ChoiceChip` row.
- `VideoDetailScreen` owns its own `isLiked`, `isSubscribed`, `isExpandedDescription`.
- The existing `selectedPageNotify` and `isDarkModeNotifier` are removed from `data/notifiers.dart` because `main.dart` no longer imports them.
- No global state. No `InheritedWidget`. No `Provider`.

## Visual Rules

- Seed color: `Colors.red` → red 600/700 accent; primary surfaces white.
- Spacing scale: 4 / 8 / 12 / 16. Avoid magic numbers.
- Typography: titles 14–16 sp w500, metadata 12 sp grey.shade700, description 14 sp.
- Use `ColorScheme` and `Theme.of(context).textTheme`; never hardcode `Colors.black` for text.
- Every interactive control must visibly react (tint change, `SnackBar`, or `setState`).
- Tap targets ≥ 44 dp on all `IconButton`s.

## Errors and Empty States

- `Image.network` always passes both `loadingBuilder` (spinner + grey background) and `errorBuilder` (grey box with `Icons.broken_image`).
- Filter chip that matches nothing shows a centered `Text("No videos")` + `Icon`.
- `SnackBar` is used for every non-implemented action to keep the app feeling responsive.

## Testing

`test/widget_test.dart` is replaced with a smoke test that:
- Pumps `YoutubeCloneApp`.
- Expects to find a `NavigationBar` and the `Text("Home")` (or the first video title) in the tree.

No unit tests for the fake data — it's a const list and not worth a test.

## Versioning

- The project root is not a git repository (`git status` returns "not a git repository").
- The spec is written to `docs/superpowers/specs/2026-07-14-youtube-ui-clone-design.md` but is not committed.
- The implementation plan (next step) is also written to `docs/superpowers/` and not committed.
- If the user later inits git, both files can be committed in one step.

## Upgrade Path (Deliberately Not Done Now)

- Split `lib/main.dart` into `lib/data/`, `lib/screens/`, `lib/widgets/` once it crosses ~400 lines or feels noisy.
- Add `cached_network_image` if thumbnails flicker on scroll.
- Add `go_router` only when there are more than 2 push-able screens and the back stack gets complex.
- Add a real `ChipFilter` search with debounce.
- Add dark mode by switching `Brightness` and re-tuning the seeded `ColorScheme`.
- Replace fake data with `http` / `dio` + a small repository when ready to learn networking.
