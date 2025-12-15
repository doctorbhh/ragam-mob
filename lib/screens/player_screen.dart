import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import '../providers/player_provider.dart';
import '../theme/ragam_theme.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _lyrics = [];
  bool _isLoadingLyrics = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 0: Art, 1: Lyrics
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fetch lyrics when opening player
    final track = ref.read(playerProvider).currentTrack;
    if (track != null) _fetchLyrics(track);
  }

  Future<void> _fetchLyrics(dynamic track) async {
    setState(() => _isLoadingLyrics = true);
    try {
      final artist = track['artists'][0]['name'];
      final title = track['name'];
      final url = Uri.parse(
        "https://lrclib.net/api/get?artist_name=$artist&track_name=$title",
      );

      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['syncedLyrics'] != null) {
          _parseLyrics(data['syncedLyrics']);
        }
      }
    } catch (e) {
      print("Lyrics Error: $e");
    } finally {
      setState(() => _isLoadingLyrics = false);
    }
  }

  void _parseLyrics(String lrc) {
    // Simple LRC parser
    final lines = lrc.split('\n');
    final List<Map<String, dynamic>> parsed = [];
    final regex = RegExp(r'\[(\d+):(\d+\.\d+)\](.*)');

    for (var line in lines) {
      final match = regex.firstMatch(line);
      if (match != null) {
        final min = int.parse(match.group(1)!);
        final sec = double.parse(match.group(2)!);
        final text = match.group(3)!.trim();
        parsed.add({
          'time': Duration(milliseconds: ((min * 60 + sec) * 1000).toInt()),
          'text': text,
        });
      }
    }
    setState(() => _lyrics = parsed);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(playerProvider);
    final track = state.currentTrack;

    if (track == null) return const Scaffold();

    return Scaffold(
      backgroundColor: RagamTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Now Playing", style: TextStyle(fontSize: 14)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // TABS: ARTWORK vs LYRICS
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Artwork View
                Center(
                  child: Container(
                    margin: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: RagamTheme.primary.withOpacity(0.3),
                          blurRadius: 40,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        track['album']['images'][0]['url'],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),

                // 2. Lyrics View
                _isLoadingLyrics
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: _lyrics.length,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 40,
                        ),
                        itemBuilder: (context, index) {
                          final line = _lyrics[index];
                          final isActive =
                              state.position >= line['time'] &&
                              (index == _lyrics.length - 1 ||
                                  state.position < _lyrics[index + 1]['time']);

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(
                              line['text'],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isActive ? 24 : 18,
                                fontWeight: isActive
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isActive ? Colors.white : Colors.white54,
                              ),
                            ),
                          );
                        },
                      ),
              ],
            ),
          ),

          // INFO & CONTROLS
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track['name'],
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  track['artists'][0]['name'],
                  style: TextStyle(
                    fontSize: 16,
                    color: RagamTheme.mutedForeground,
                  ),
                ),

                const SizedBox(height: 20),

                // Progress Bar
                Slider(
                  value: state.position.inSeconds.toDouble(),
                  max: state.duration.inSeconds.toDouble(),
                  onChanged: (val) {
                    ref
                        .read(playerProvider.notifier)
                        .seek(Duration(seconds: val.toInt()));
                  },
                ),

                // Time Labels
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_formatDuration(state.position)),
                    Text(_formatDuration(state.duration)),
                  ],
                ),

                const SizedBox(height: 20),

                // Main Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.shuffle, size: 28),
                      onPressed: () {}, // Shuffle Logic
                      color: Colors.white54,
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_previous_rounded, size: 48),
                      onPressed: () {},
                    ),
                    Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                      child: IconButton(
                        icon: Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: Colors.black,
                          size: 42,
                        ),
                        onPressed: () {
                          ref.read(playerProvider.notifier).togglePlayPause();
                        },
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.skip_next_rounded, size: 48),
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.lyrics_rounded, size: 28),
                      onPressed: () {
                        // Switch to Lyrics Tab
                        _tabController.animateTo(1);
                      },
                      color: _tabController.index == 1
                          ? RagamTheme.primary
                          : Colors.white54,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
