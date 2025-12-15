import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import '../theme/ragam_theme.dart';
import '../screens/player_screen.dart'; // Ensure this file exists

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the Player State from Riverpod
    final playerState = ref.watch(playerProvider);
    final track = playerState.currentTrack;

    // 2. Hide Player if no track is loaded
    if (track == null) return const SizedBox.shrink();

    // 3. Extract Track Metadata safely
    final String trackName = track['name'] ?? 'Unknown';
    final String artistName =
        (track['artists'] != null && track['artists'].isNotEmpty)
        ? track['artists'][0]['name']
        : 'Unknown Artist';
    final String? albumArt =
        (track['album']['images'] != null &&
            track['album']['images'].isNotEmpty)
        ? track['album']['images'][0]['url']
        : null;

    return GestureDetector(
      onTap: () {
        // 4. Open Full Player Screen on Tap (Slide Up Transition)
        Navigator.of(context).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const PlayerScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  const begin = Offset(0.0, 1.0);
                  const end = Offset.zero;
                  const curve = Curves.easeOutCubic;
                  var tween = Tween(
                    begin: begin,
                    end: end,
                  ).chain(CurveTween(curve: curve));
                  return SlideTransition(
                    position: animation.drive(tween),
                    child: child,
                  );
                },
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.all(12),
        height: 64,
        decoration: BoxDecoration(
          color: RagamTheme.playerBackground.withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // --- Progress Bar (Bottom) ---
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(
                  value: playerState.duration.inSeconds > 0
                      ? playerState.position.inSeconds /
                            playerState.duration.inSeconds
                      : 0,
                  color: RagamTheme.primary,
                  backgroundColor: Colors.transparent,
                  minHeight: 2,
                ),
              ),

              // --- Main Content Row ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    // Album Art
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: albumArt != null
                          ? Image.network(
                              albumArt,
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    width: 42,
                                    height: 42,
                                    color: Colors.grey[850],
                                  ),
                            )
                          : Container(
                              width: 42,
                              height: 42,
                              color: Colors.grey[850],
                            ),
                    ),
                    const SizedBox(width: 12),

                    // Track Info
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trackName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            artistName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: RagamTheme.mutedForeground,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Controls (Using Standard Material Icons)
                    IconButton(
                      icon: Icon(
                        playerState.isLoading
                            ? Icons.hourglass_empty_rounded
                            : (playerState.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded),
                        color: Colors.white,
                        size: 32,
                      ),
                      onPressed: () {
                        ref.read(playerProvider.notifier).togglePlayPause();
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
