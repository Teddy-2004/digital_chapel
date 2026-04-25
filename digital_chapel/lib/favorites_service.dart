// favorites_service.dart
// Service for managing favorite songs

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService extends ChangeNotifier {
  static const String _favoritesKey = 'favorite_lyrics';
  Set<String> _favoriteIds = {};

  Set<String> get favoriteIds => _favoriteIds;

  // Initialize and load favorites
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    _favoriteIds = favorites.toSet();
    notifyListeners();
  }

  // Check if a song is favorite
  bool isFavorite(String lyricId) {
    return _favoriteIds.contains(lyricId);
  }

  // Toggle favorite status
  Future<void> toggleFavorite(String lyricId) async {
    if (_favoriteIds.contains(lyricId)) {
      _favoriteIds.remove(lyricId);
    } else {
      _favoriteIds.add(lyricId);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    notifyListeners();
  }

  // Add to favorites
  Future<void> addFavorite(String lyricId) async {
    if (!_favoriteIds.contains(lyricId)) {
      _favoriteIds.add(lyricId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
      notifyListeners();
    }
  }

  // Remove from favorites
  Future<void> removeFavorite(String lyricId) async {
    if (_favoriteIds.contains(lyricId)) {
      _favoriteIds.remove(lyricId);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
      notifyListeners();
    }
  }

  // Clear all favorites
  Future<void> clearAll() async {
    _favoriteIds.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_favoritesKey);
    notifyListeners();
  }
}