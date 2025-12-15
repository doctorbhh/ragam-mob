import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/player_provider.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(spotifySessionProvider);

    if (!session.isAuthenticated) {
      return const Center(
        child: Text('Not authenticated', style: TextStyle(color: Colors.white)),
      );
    }

    final playlistApi = ref.watch(playlistEndpointProvider);

    return FutureBuilder<Map<String, dynamic>>(
      future: playlistApi.getPlaylist('YOUR_PLAYLIST_ID'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        final playlist = snapshot.data!;
        return Column(
          children: [
            Text(
              playlist['name'],
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
            Text(
              'Tracks: ${playlist['tracks']['totalCount']}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        );
      },
    );
  }
}
