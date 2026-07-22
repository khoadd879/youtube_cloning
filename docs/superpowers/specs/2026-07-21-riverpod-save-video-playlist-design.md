# Riverpod Save Video to Playlist Design

**Date:** 2026-07-21

## Goal

Add a UI-only, YouTube-like flow for saving a video to one or more user-created playlists. The state is managed with the project's existing Riverpod setup and persisted locally with `SharedPreferences`; no backend is required.

## Scope

Users can open the save flow from:

- a Short,
- the video detail screen,
- the overflow menu on a video card.

The save bottom sheet supports selecting multiple playlists and creating a playlist. Watch Later, account synchronization, real privacy controls, sharing, and backend integration are outside this version.

## Architecture

Extend the existing playlist model and `playlistProvider` rather than adding another provider, repository, service, or dependency.

Each playlist stores a list of video IDs. `PlaylistNotifier` remains the single source of truth and exposes one toggle operation for adding or removing a video from a playlist. All three entry points open the same reusable bottom-sheet widget and call that notifier operation.

## Data Model

Add `List<String> videoIds` to `Playlist`, defaulting to an empty immutable list. JSON deserialization treats a missing `videoIds` field as an empty list so existing local playlist data remains readable.

`videoCount` remains available for the current mock data. Whenever the user changes playlist membership, the notifier derives the updated count from `videoIds.length`, avoiding duplicate membership and count drift for locally edited playlists.

## State Operations

`PlaylistNotifier` adds these minimal operations:

- `toggleVideo(playlistId, videoId)`: adds the ID when absent and removes it when present, then persists the state.
- Playlist creation accepts the current video ID for the save flow, so a newly created playlist immediately contains that video.

A video ID can appear at most once in one playlist. Playlist names are trimmed, and an empty name is rejected at the UI trust boundary.

## User Interface

A reusable modal bottom sheet titled **“Lưu video vào…”** watches `playlistProvider`.

Each playlist row shows:

- a checked or unchecked checkbox based on whether `videoIds` contains the current video ID,
- the playlist name,
- its video count.

Tapping a row or its checkbox toggles membership immediately. No separate Done button is required. The sheet can close through the close icon, tapping outside, or swiping down.

A **“Danh sách phát mới”** action opens the existing-style playlist-name dialog. After successful creation, the playlist contains the current video and the save sheet reflects the new Riverpod state.

The same sheet is connected to:

- a Save action in the Shorts action column,
- the existing Save action on the video detail screen,
- a “Lưu vào danh sách phát” item in the existing video-card overflow menu.

## Data Flow

1. The user invokes Save from any supported video surface.
2. The shared bottom sheet receives the current `Video` and watches `playlistProvider`.
3. The user selects or deselects a playlist.
4. The sheet calls `toggleVideo` with the playlist and video IDs.
5. `PlaylistNotifier` emits a new immutable state and persists it through the existing `SharedPreferences` mechanism.
6. Riverpod rebuilds the affected rows so their checkbox and count remain synchronized.

## Error Handling

- Missing legacy `videoIds` data falls back to an empty list.
- Duplicate video IDs are prevented by membership checks.
- Empty playlist names are not submitted.
- Persistence continues to use the project's existing behavior; no remote or retry UI is necessary for this UI-only learning scope.

## Verification

Add focused tests for:

- decoding playlist JSON without `videoIds`,
- adding a video,
- not duplicating a video,
- removing a video,
- keeping `videoCount` aligned with local membership.

Run `flutter analyze` and `flutter test`. A widget test should keep the app wrapped in `ProviderScope` when exercising Riverpod-backed UI.

## Deliberate Simplifications

- No Watch Later playlist.
- No backend or user-account synchronization.
- No repository/service abstraction.
- No new package.
- No playlist privacy editing or collaboration.
- Playlist details do not need a full video-list browsing experience for this feature; add that only when the user requests playlist playback or management.
