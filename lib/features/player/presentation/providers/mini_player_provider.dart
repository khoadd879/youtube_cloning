import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Trạng thái mini-player: đang phát hay đang dừng.
/// UI (mini-player, list video, full screen) có thể watch provider này
/// để hiển thị icon play/pause đồng bộ.
class MiniPlayerState {
  final bool isPlaying;
  const MiniPlayerState({required this.isPlaying});

  MiniPlayerState copyWith({bool? isPlaying}) =>
      MiniPlayerState(isPlaying: isPlaying ?? this.isPlaying);
}

class MiniPlayerNotifier extends StateNotifier<MiniPlayerState> {
  MiniPlayerNotifier() : super(const MiniPlayerState(isPlaying: false));

  void setPlaying(bool playing) {
    state = state.copyWith(isPlaying: playing);
  }

  void toggle() {
    state = state.copyWith(isPlaying: !state.isPlaying);
  }
}

final miniPlayerProvider =
    StateNotifierProvider<MiniPlayerNotifier, MiniPlayerState>((ref) {
      return MiniPlayerNotifier();
    });
