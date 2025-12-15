import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:otp/otp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'spotify_session.dart';

class SpotubeAuthService {
  static const String _nuanceUrl =
      'https://codeberg.org/sonic-liberation/blubber-junkyard-elitism/raw/branch/main/nuances.json';

  static const String _serverTimeUrl =
      'https://open.spotify.com/api/server-time';

  static const String _tokenEndpoint = 'https://open.spotify.com/api/token';

  /// ================== RESTORE SESSION ==================
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final expiry = prefs.getInt('token_expiry');

    if (token == null || expiry == null) return;

    SpotifySession.instance.accessToken = token;
    SpotifySession.instance.expiration = expiry;
  }

  /// ================== NUANCE ==================
  Future<Map<String, dynamic>> _getLatestNuance() async {
    final res = await http.get(Uri.parse(_nuanceUrl));
    final List data = jsonDecode(res.body);
    data.sort((a, b) => b['v'].compareTo(a['v']));
    return data.first;
  }

  /// ================== SERVER TIME ==================
  Future<int> _getSpotifyServerTime() async {
    final res = await http.get(Uri.parse(_serverTimeUrl));
    return jsonDecode(res.body)['serverTime'];
  }

  /// ================== TOTP ==================
  Future<String> _generateTOTP(String secret) async {
    final serverTime = await _getSpotifyServerTime();

    return OTP.generateTOTPCodeString(
      secret,
      serverTime * 1000,
      length: 6,
      interval: 30,
      algorithm: Algorithm.SHA1,
      isGoogle: true,
    );
  }

  /// ================== RANDOM BYTES ==================
  String _randomBytesFromMath(int length) {
    final r = Random();
    return List.generate(length, (_) => r.nextInt(256).toString()).join();
  }

  /// ================== TOKEN ==================
  Future<Map<String, dynamic>> _getToken({
    required String spDc,
    required String totp,
    required int totpVer,
  }) async {
    final uri = Uri.parse(_tokenEndpoint).replace(
      queryParameters: {
        'reason': 'transport',
        'productType': 'web-player',
        'totp': totp,
        'totpServer': totp,
        'totpVer': totpVer.toString(),
      },
    );

    final ua =
        '${DateTime.now().millisecondsSinceEpoch}'
        '${Random().nextInt(100) * 1000}'
        '${_randomBytesFromMath(16)}';

    final res = await http.get(
      uri,
      headers: {
        'Cookie': 'sp_dc=$spDc;',
        'User-Agent': ua,
        'Referer': 'https://open.spotify.com/',
        'Origin': 'https://open.spotify.com',
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Token error ${res.statusCode}');
    }

    return jsonDecode(res.body);
  }

  /// ================== LOGIN ==================
  Future<void> login(String spDc) async {
    final nuance = await _getLatestNuance();
    final totp = await _generateTOTP(nuance['s']);

    final token = await _getToken(spDc: spDc, totp: totp, totpVer: nuance['v']);

    if (token['accessToken'] == null) {
      throw Exception('Authentication failed');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('access_token', token['accessToken']);
    await prefs.setInt(
      'token_expiry',
      token['accessTokenExpirationTimestampMs'],
    );

    await prefs.setString(
      'credentials',
      jsonEncode({
        'cookies': [
          {'name': 'sp_dc', 'value': spDc},
        ],
        'accessToken': token['accessToken'],
        'expiration': token['accessTokenExpirationTimestampMs'],
      }),
    );

    /// 🔥 UPDATE IN-MEMORY SESSION
    SpotifySession.instance.accessToken = token['accessToken'];
    SpotifySession.instance.expiration =
        token['accessTokenExpirationTimestampMs'];

    print('✅ Spotify Login Successful');
  }

  /// ================== LOGOUT ==================
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    SpotifySession.instance.clear();
  }
}
