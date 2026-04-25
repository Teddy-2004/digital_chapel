// recent_songs_service.dart
// Service for tracking recently played songs

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentSongsService extends ChangeNotifier {
  static const String _recentKey = 'recent_songs';
  static const int _maxRecent = 10; // Keep last 10 played songs
  
  List<String> _recentIds = [];

  List<String> get recentIds => _recentIds;

  // Initialize and load recent songs
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _recentIds = prefs.getStringList(_recentKey) ?? [];
    notifyListeners();
  }

  // Add a song to recent (called when song is played)
  Future<void> addRecent(String lyricId) async {
    // Remove if already exists (to move to front)
    _recentIds.remove(lyricId);
    
    // Add to front
    _recentIds.insert(0, lyricId);
    
    // Keep only last N songs
    if (_recentIds.length > _maxRecent) {
      _recentIds = _recentIds.sublist(0, _maxRecent);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_recentKey, _recentIds);
    notifyListeners();
  }

  // Clear all recent songs
  Future<void> clearAll() async {
    _recentIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentKey);
    notifyListeners();
  }
}