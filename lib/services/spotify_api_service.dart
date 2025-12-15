import 'dart:convert';
import 'package:http/http.dart' as http;
import './spotify_session.dart';

class SpotifyApiService {
  static const String _baseUrl = 'https://open.spotify.com/api';

  Map<String, String> _headers() {
    final token = SpotifySession.instance.accessToken;

    if (token == null) {
      throw Exception('Not authenticated');
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Referer': 'https://open.spotify.com/',
      'Origin': 'https://open.spotify.com',
    };
  }

  /// ===============================
  /// USER PLAYLISTS (WEB PLAYER API)
  /// ===============================
  Future<List<Map<String, dynamic>>> getPlaylists({
    int limit = 50,
    int offset = 0,
  }) async {
    final res = await http.get(
      Uri.parse('$_baseUrl/me/playlists?limit=$limit&offset=$offset'),
      headers: _headers(),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load playlists (${res.statusCode})');
    }

    final body = jsonDecode(res.body);
    final List items = body['items'] ?? [];

    return items.cast<Map<String, dynamic>>();
  }

  /// ===============================
  /// PLAYLIST TRACKS
  /// ===============================
  Future<List<Map<String, dynamic>>> getPlaylistTracks(
    String playlistId, {
    int limit = 100,
    int offset = 0,
  }) async {
    final res = await http.get(
      Uri.parse(
        '$_baseUrl/playlists/$playlistId/tracks'
        '?limit=$limit&offset=$offset',
      ),
      headers: _headers(),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to load playlist tracks (${res.statusCode})');
    }

    final body = jsonDecode(res.body);
    final List items = body['items'] ?? [];

    return items.cast<Map<String, dynamic>>();
  }

  /// ===============================
  /// USER PROFILE
  /// ===============================
  Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(Uri.parse('$_baseUrl/me'), headers: _headers());

    if (res.statusCode != 200) {
      throw Exception('Failed to load profile (${res.statusCode})');
    }

    return jsonDecode(res.body);
  }
}
