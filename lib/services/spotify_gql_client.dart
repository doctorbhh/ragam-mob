import 'dart:convert';
import 'package:http/http.dart' as http;
import './spotify_session.dart';

class SpotifyGqlClient {
  static const String _endpoint =
      'https://api-partner.spotify.com/pathfinder/v1/query';

  Future<Map<String, dynamic>> query(
    String query, {
    Map<String, dynamic>? variables,
  }) async {
    final token = SpotifySession.instance.accessToken;

    if (token == null) {
      throw Exception('Not authenticated');
    }

    final res = await http.post(
      Uri.parse(_endpoint),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Origin': 'https://open.spotify.com',
        'Referer': 'https://open.spotify.com/',
      },
      body: jsonEncode({'query': query, 'variables': variables ?? {}}),
    );

    if (res.statusCode != 200) {
      throw Exception('Spotify GQL error ${res.statusCode}: ${res.body}');
    }

    return jsonDecode(res.body);
  }
}
