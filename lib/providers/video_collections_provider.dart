import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VideoIdCollectionNotifier extends StateNotifier<Set<String>> {
  VideoIdCollectionNotifier(this._storageKey) : super({}) {
    _load();
  }

  final String _storageKey;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = (prefs.getStringList(_storageKey) ?? const <String>[]).toSet();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, state.toList());
  }

  Future<void> toggle(String videoId) async {
    state = state.contains(videoId)
        ? ({...state}..remove(videoId))
        : {...state, videoId};
    await _save();
  }

  Future<void> add(String videoId) async {
    state = {...state, videoId};
    await _save();
  }

  Future<void> remove(String videoId) async {
    state = {...state}..remove(videoId);
    await _save();
  }
}

final watchLaterProvider =
    StateNotifierProvider<VideoIdCollectionNotifier, Set<String>>((ref) {
      return VideoIdCollectionNotifier('watch_later_video_ids_v1');
    });

final downloadedVideosProvider =
    StateNotifierProvider<VideoIdCollectionNotifier, Set<String>>((ref) {
      return VideoIdCollectionNotifier('downloaded_video_ids_v1');
    });
