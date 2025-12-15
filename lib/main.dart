import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/ragam_theme.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'components/mini_player.dart';

import 'services/spotify_auth_service.dart';
import './services/spotify_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Initialize background audio
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.ragam_mobile.channel.audio',
    androidNotificationChannelName: 'Ragam Playback',
    androidNotificationOngoing: true,
  );

  /// 🔥 Restore Spotify auth into memory BEFORE app runs
  final authService = SpotubeAuthService();
  await authService.restoreSession();

  runApp(const ProviderScope(child: RagamApp()));
}

class RagamApp extends StatelessWidget {
  const RagamApp({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = SpotifySession.instance.isAuthenticated;

    return MaterialApp(
      title: 'Ragam',
      debugShowCheckedModeBanner: false,
      theme: RagamTheme.darkTheme,
      home: isLoggedIn ? const MainScaffold() : const LoginScreen(),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    HomeScreen(),
    Center(
      child: Text("Search", style: TextStyle(color: Colors.white)),
    ),
    Center(
      child: Text("Library", style: TextStyle(color: Colors.white)),
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          IndexedStack(index: _selectedIndex, children: _pages),
          const Positioned(bottom: 0, left: 0, right: 0, child: MiniPlayer()),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black,
        selectedItemColor: RagamTheme.primary,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(
            icon: Icon(Icons.library_music),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}
