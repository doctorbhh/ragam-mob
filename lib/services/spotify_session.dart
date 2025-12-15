class SpotifySession {
  static final SpotifySession instance = SpotifySession._();

  SpotifySession._();

  String? accessToken;
  int? expiration;

  bool get isAuthenticated {
    if (accessToken == null || expiration == null) return false;
    return DateTime.now().millisecondsSinceEpoch < expiration!;
  }

  void clear() {
    accessToken = null;
    expiration = null;
  }
}
