import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/spotify_session.dart';
import '../services/spotify_gql_client.dart';
import '../services/playlist_endpoint.dart';

/// Auth/session provider
final spotifySessionProvider = Provider<SpotifySession>((ref) {
  return SpotifySession.instance;
});

/// GQL client provider
final spotifyGqlClientProvider = Provider<SpotifyGqlClient>((ref) {
  return SpotifyGqlClient();
});

/// Playlist endpoint provider (Spotube-style)
final playlistEndpointProvider = Provider<PlaylistEndpoint>((ref) {
  final client = ref.watch(spotifyGqlClientProvider);
  return PlaylistEndpoint(client);
});
