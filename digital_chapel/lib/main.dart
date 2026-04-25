// main.dart
// Digital Chapel - With Google Sheets integration

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lyric_model.dart';
import 'localization_service.dart';
import 'favorites_service.dart';
import 'recent_songs_service.dart';
import 'google_sheets_service.dart';
import 'intro_screen.dart';
import 'home_screen.dart';
import 'all_songs_screen.dart';
import 'singers_screen.dart';
import 'settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  final localization = LocalizationService();
  final favorites = FavoritesService();
  final recent = RecentSongsService();

  await Future.wait([
    localization.initialize(),
    favorites.initialize(),
    recent.initialize(),
  ]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: localization),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: recent),
      ],
      child: const DigitalChapelApp(),
    ),
  );
}

class DigitalChapelApp extends StatefulWidget {
  const DigitalChapelApp({Key? key}) : super(key: key);

  @override
  State<DigitalChapelApp> createState() => _DigitalChapelAppState();
}

class _DigitalChapelAppState extends State<DigitalChapelApp> {
  bool _isDarkMode = false;
  bool _showIntro = true;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
    });
  }

  Future<void> _saveThemePreference(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', isDark);
    setState(() {
      _isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Digital Chapel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.brown,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFFAF7F2),
        fontFamily: 'Lora',
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.brown,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D1117),
        fontFamily: 'Lora',
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: _showIntro
          ? IntroScreen(
              onComplete: () {
                setState(() {
                  _showIntro = false;
                });
              },
              isDarkMode: _isDarkMode,
            )
          : MainNavigationScreen(
              isDarkMode: _isDarkMode,
              onThemeChanged: _saveThemePreference,
            ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;

  const MainNavigationScreen({
    Key? key,
    required this.isDarkMode,
    required this.onThemeChanged,
  }) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  List<Lyric> _allLyrics = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSongs();
  }

  Future<void> _loadSongs({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Check if Google Sheets is configured
      if (!_sheetsService.isConfigured()) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Google Sheets not configured yet.\nPlease follow the setup guide.';
          _allLyrics = _getSampleSongs(); // Use sample songs
        });
        return;
      }

      // Fetch songs from Google Sheets
      final songs = await _sheetsService.fetchSongs(forceRefresh: forceRefresh);
      
      setState(() {
        _allLyrics = songs;
        _isLoading = false;
        
        // If no songs, show helpful message
        if (songs.isEmpty) {
          _errorMessage = 'No songs found.\nAdd songs to your Google Sheet.';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Error loading songs: $e';
        // Use sample songs as fallback
        _allLyrics = _getSampleSongs();
      });
    }
  }

  // Sample songs for testing (will be replaced by Google Sheets data)
  List<Lyric> _getSampleSongs() {
    return [
      const Lyric(
        id: 'sample1',
        title: 'Sample Song - Replace with Google Sheets',
        author: 'Digital Chapel',
        scripture: 'Setup Guide',
        category: SongCategory.hymns,
        isFeatured: true,
        content: '''This is a sample song.

Please follow the setup guide to connect your Google Sheet.

Once configured, your songs will appear here automatically.

You can edit them anytime in Google Sheets!''',
      ),
      const Lyric(
        id: 'sample2',
        title: 'እንኳን ደህና መጣችሁ',
        author: 'ናሙና',
        scripture: 'መዝሙር 100',
        category: SongCategory.praise,
        isFeatured: true,
        content: '''ይህ የናሙና ዘፈን ነው።

የ Google Sheets ማዋቀሪያ መመሪያውን ይከተሉ።

ከተዋቀረ በኋላ፣ ዘፈኖችዎ እዚህ ይታያሉ።''',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.watch<LocalizationService>();

    // Show loading screen
    if (_isLoading) {
      return Scaffold(
        backgroundColor: widget.isDarkMode 
            ? const Color(0xFF0D1117) 
            : const Color(0xFFFAF7F2),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: widget.isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
              ),
              const SizedBox(height: 20),
              Text(
                'Loading songs...',
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 16,
                  color: widget.isDarkMode
                      ? const Color(0xFF9A8B7A)
                      : const Color(0xFF6B5D4F),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final screens = [
      HomeScreen(
        allLyrics: _allLyrics,
        isDarkMode: widget.isDarkMode,
        onRefresh: () => _loadSongs(forceRefresh: true),
        errorMessage: _errorMessage,
      ),
      AllSongsScreen(
        allLyrics: _allLyrics,
        isDarkMode: widget.isDarkMode,
      ),
      SingersScreen(
        allLyrics: _allLyrics,
        isDarkMode: widget.isDarkMode,
      ),
      SettingsScreen(
        isDarkMode: widget.isDarkMode,
        onThemeChanged: widget.onThemeChanged,
        onRefreshSongs: () => _loadSongs(forceRefresh: true),
        sheetsService: _sheetsService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: widget.isDarkMode
                  ? const Color(0xFF9A8B7A).withOpacity(0.2)
                  : const Color(0xFF8B7355).withOpacity(0.2),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(widget.isDarkMode ? 0.3 : 0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: widget.isDarkMode
              ? const Color(0xFF0D1117)
              : const Color(0xFFFAF7F2),
          selectedItemColor: widget.isDarkMode
              ? const Color(0xFFB8956A)
              : const Color(0xFF8B7355),
          unselectedItemColor: widget.isDarkMode
              ? const Color(0xFF9A8B7A)
              : const Color(0xFF6B5D4F),
          selectedLabelStyle: const TextStyle(
            fontFamily: 'Lora',
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'Lora',
            fontSize: 11,
          ),
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined, size: 24),
              activeIcon: const Icon(Icons.home, size: 24),
              label: localization.get('nav_home'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.library_music_outlined, size: 24),
              activeIcon: const Icon(Icons.library_music, size: 24),
              label: localization.get('nav_all_songs'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_outline, size: 24),
              activeIcon: const Icon(Icons.people, size: 24),
              label: localization.get('nav_singers'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined, size: 24),
              activeIcon: const Icon(Icons.settings, size: 24),
              label: localization.get('nav_settings'),
            ),
          ],
        ),
      ),
    );
  }
}