import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import '../services/youtube_service.dart';

// RENAMED CLASS to avoid conflict with just_audio's PlayerState
class AppPlayerState {
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration duration;
  final dynamic currentTrack;

  AppPlayerState({
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.currentTrack,
  });

  AppPlayerState copyWith({
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    dynamic currentTrack,
  }) {
    return AppPlayerState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentTrack: currentTrack ?? this.currentTrack,
    );
  }
}

// Update the Notifier to use AppPlayerState
class PlayerNotifier extends StateNotifier<AppPlayerState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final YouTubeService _ytService = YouTubeService();

  PlayerNotifier() : super(AppPlayerState()) {
    // Listen to stream updates
    _audioPlayer.playerStateStream.listen((playerState) {
      // Use just_audio's playerState to update our local AppPlayerState
      state = state.copyWith(isPlaying: playerState.playing);
    });
    _audioPlayer.positionStream.listen((pos) {
      state = state.copyWith(position: pos);
    });
    _audioPlayer.durationStream.listen((dur) {
      state = state.copyWith(duration: dur ?? Duration.zero);
    });
  }

  Future<void> playTrack(dynamic spotifyTrack) async {
    state = state.copyWith(isLoading: true, currentTrack: spotifyTrack);

    try {
      final video = await _ytService.searchBestMatch(
        spotifyTrack.name,
        spotifyTrack.artists[0].name,
      );

      if (video == null) throw Exception("No video found");

      final url = await _ytService.getStreamUrl(video.id.value);

      if (url == null) throw Exception("No stream found");

      final source = AudioSource.uri(
        Uri.parse(url),
        tag: MediaItem(
          id: spotifyTrack.id,
          title: spotifyTrack.name,
          artist: spotifyTrack.artists[0].name,
          artUri: Uri.parse(spotifyTrack.album.images[0].url),
        ),
      );

      await _audioPlayer.setAudioSource(source);
      _audioPlayer.play();
      state = state.copyWith(isLoading: false, isPlaying: true);
    } catch (e) {
      print("Playback error: $e");
      state = state.copyWith(isLoading: false);
    }
  }

  void togglePlayPause() {
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void seek(Duration pos) => _audioPlayer.seek(pos);
}

// Update Provider definition
final playerProvider = StateNotifierProvider<PlayerNotifier, AppPlayerState>(
  (ref) => PlayerNotifier(),
);
