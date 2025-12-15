import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
// IMPORTANT: Import the service file we just created
import '../services/spotify_auth_service.dart';
import '../main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Instance of our ported service
  final SpotubeAuthService _authService = SpotubeAuthService();
  final CookieManager _cookieManager = CookieManager.instance();
  bool _isLoading = false;

  // Real Login URL (Matches '.../11' in script)
  final String _loginUrl = "https://accounts.spotify.com/en/login";

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.green),
              SizedBox(height: 20),
              Text("Authenticating...", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Login to Spotify"),
        backgroundColor: Colors.black,
      ),
      body: InAppWebView(
        initialUrlRequest: URLRequest(url: WebUri(_loginUrl)),
        initialSettings: InAppWebViewSettings(
          userAgent:
              "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/123.0.0.0 Safari/537.36",
          useShouldOverrideUrlLoading: false,
          javaScriptEnabled: true,
          domStorageEnabled: true,
        ),
        onLoadStop: (controller, url) async {
          if (url != null && mounted) {
            await _checkCookies(url);
          }
        },
      ),
    );
  }

  Future<void> _checkCookies(WebUri url) async {
    final cookies = await _cookieManager.getCookies(url: url);

    String? spDc;
    for (var cookie in cookies) {
      if (cookie.name == "sp_dc") {
        spDc = cookie.value;
        break;
      }
    }

    // If we have the cookie, start the full Spotube auth flow
    if (spDc != null && !_isLoading) {
      setState(() => _isLoading = true);

      try {
        print("✅ Cookie Found! Starting Logic Port...");

        // Call the service to run Nuance -> TOTP -> Token
        await _authService.login(spDc);

        // Cleanup cookies
        await _cookieManager.deleteAllCookies();

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const MainScaffold()),
          );
        }
      } catch (e) {
        print("UI Error: $e");
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Login Failed: ${e.toString().split(':').last}"),
            ),
          );
        }
      }
    }
  }
}
