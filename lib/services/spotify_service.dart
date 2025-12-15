import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class SpotifyService {
  static const String _baseUrl = "https://api.spotify.com/v1";

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('spotify_token');
  }

  Future<dynamic> _get(String endpoint) async {
    final token = await _getToken();
    if (token == null) throw Exception("Not authenticated");

    final response = await http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 401) {
      // Handle token expiration (logout or refresh)
      throw Exception("Token Expired");
    }

    return jsonDecode(response.body);
  }

  Future<List<dynamic>> getUserPlaylists() async {
    final data = await _get('/me/playlists?limit=20');
    return data['items'] ?? [];
  }

  Future<List<dynamic>> getFeaturedPlaylists() async {
    // Fallback or "Browse" equivalent
    final data = await _get('/browse/featured-playlists?limit=10');
    return data['playlists']['items'] ?? [];
  }

  Future<List<dynamic>> getPlaylistTracks(String playlistId) async {
    final data = await _get('/playlists/$playlistId/tracks?limit=50');
    return data['items'].map((item) => item['track']).toList();
  }

  Future<List<dynamic>> search(String query) async {
    final q = Uri.encodeComponent(query);
    final data = await _get('/search?q=$q&type=track,album,artist&limit=10');
    return data['tracks']['items'] ?? [];
  }
}
