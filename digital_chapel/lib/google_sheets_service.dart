// google_sheets_service.dart
// Service to fetch songs from Google Sheets and cache them locally

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'lyric_model.dart';

class GoogleSheetsService {
  // REPLACE THESE WITH YOUR VALUES AFTER SETUP
  static const String spreadsheetId = '15IEn-Uk5fS6_CDczxY9rPDS4xEflZx7UN45wIvbAerA';
  static const String apiKey = 'AIzaSyD0B7Sz2O8wJroDQ0eiXQGX18IGwGOlgxw';
  static const String sheetName = 'Songs';
  
  static const String _cacheKey = 'cached_songs';
  static const String _lastUpdateKey = 'last_update_time';
  static const String _cacheExpiryHours = 'cache_expiry_hours';
  
  // How often to check for updates (in hours)
  static const int cacheExpiryHours = 24;

  // Fetch songs from Google Sheets
  Future<List<Lyric>> fetchSongs({bool forceRefresh = false}) async {
    try {
      // Check if we should use cache
      if (!forceRefresh && await _shouldUseCache()) {
        final cachedSongs = await _getCachedSongs();
        if (cachedSongs != null && cachedSongs.isNotEmpty) {
          print('Using cached songs (${cachedSongs.length} songs)');
          return cachedSongs;
        }
      }

      // Fetch from Google Sheets
      print('Fetching songs from Google Sheets...');
      final songs = await _fetchFromSheet();
      
      // Cache the results
      await _cacheSongs(songs);
      
      print('Fetched ${songs.length} songs from Google Sheets');
      return songs;
    } catch (e) {
      print('Error fetching from Google Sheets: $e');
      
      // Fall back to cache if available
      final cachedSongs = await _getCachedSongs();
      if (cachedSongs != null && cachedSongs.isNotEmpty) {
        print('Using cached songs as fallback');
        return cachedSongs;
      }
      
      // Return empty list if no cache available
      return [];
    }
  }

  // Fetch data from Google Sheets API
  Future<List<Lyric>> _fetchFromSheet() async {
    final url = Uri.parse(
      'https://sheets.googleapis.com/v4/spreadsheets/$spreadsheetId/values/$sheetName?key=$apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> rows = data['values'] ?? [];

      // Skip header row (first row)
      if (rows.isEmpty || rows.length <= 1) {
        return [];
      }

      final List<Lyric> songs = [];
      
      // Parse each row (skip header at index 0)
      for (int i = 1; i < rows.length; i++) {
        try {
          final row = rows[i];
          
          // Skip empty rows
          if (row.isEmpty || row[0]?.toString().trim().isEmpty == true) {
            continue;
          }

          final lyric = _parseLyricFromRow(row);
          if (lyric != null) {
            songs.add(lyric);
          }
        } catch (e) {
          print('Error parsing row $i: $e');
          // Continue with next row
        }
      }

      return songs;
    } else {
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  // Parse a single row into a Lyric object
  Lyric? _parseLyricFromRow(List<dynamic> row) {
    try {
      // Expected columns:
      // 0: ID
      // 1: Title
      // 2: Author
      // 3: Scripture
      // 4: Category (hymns, psalms, contemporary, worship, praise, traditional)
      // 5: Featured (TRUE/FALSE)
      // 6: Content (lyrics)
      // 7: Artist Image URL (optional)

      final id = row[0]?.toString().trim() ?? '';
      final title = row.length > 1 ? row[1]?.toString().trim() ?? '' : '';
      
      if (id.isEmpty || title.isEmpty) {
        return null;
      }

      final author = row.length > 2 ? row[2]?.toString().trim() : null;
      final scripture = row.length > 3 ? row[3]?.toString().trim() : null;
      final categoryStr = row.length > 4 ? row[4]?.toString().trim().toLowerCase() : 'hymns';
      final featuredStr = row.length > 5 ? row[5]?.toString().trim().toUpperCase() : 'FALSE';
      final content = row.length > 6 ? row[6]?.toString().trim() ?? '' : '';
      final artistImageUrl = row.length > 7 ? row[7]?.toString().trim() : null;

      // Parse category
      SongCategory category = SongCategory.hymns;
      switch (categoryStr) {
        case 'psalms':
          category = SongCategory.psalms;
          break;
        case 'contemporary':
          category = SongCategory.contemporary;
          break;
        case 'worship':
          category = SongCategory.worship;
          break;
        case 'praise':
          category = SongCategory.praise;
          break;
        case 'traditional':
          category = SongCategory.traditional;
          break;
        default:
          category = SongCategory.hymns;
      }

      // Parse featured flag
      final isFeatured = featuredStr == 'TRUE' || featuredStr == 'YES' || featuredStr == '1';

      return Lyric(
        id: id,
        title: title,
        author: author?.isEmpty == true ? null : author,
        scripture: scripture?.isEmpty == true ? null : scripture,
        content: content,
        category: category,
        isFeatured: isFeatured,
        artistImageUrl: artistImageUrl?.isEmpty == true ? null : artistImageUrl,
      );
    } catch (e) {
      print('Error parsing lyric from row: $e');
      return null;
    }
  }

  // Cache songs locally
  Future<void> _cacheSongs(List<Lyric> songs) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert songs to JSON
    final jsonList = songs.map((song) => song.toJson()).toList();
    final jsonString = json.encode(jsonList);
    
    // Save to cache
    await prefs.setString(_cacheKey, jsonString);
    await prefs.setInt(_lastUpdateKey, DateTime.now().millisecondsSinceEpoch);
  }

  // Get cached songs
  Future<List<Lyric>?> _getCachedSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_cacheKey);
    
    if (jsonString == null) {
      return null;
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => Lyric.fromJson(json)).toList();
    } catch (e) {
      print('Error parsing cached songs: $e');
      return null;
    }
  }

  // Check if we should use cache or fetch fresh data
  Future<bool> _shouldUseCache() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);
    
    if (lastUpdate == null) {
      return false;
    }

    final lastUpdateTime = DateTime.fromMillisecondsSinceEpoch(lastUpdate);
    final now = DateTime.now();
    final difference = now.difference(lastUpdateTime);

    return difference.inHours < cacheExpiryHours;
  }

  // Clear cache (useful for debugging or forcing refresh)
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cacheKey);
    await prefs.remove(_lastUpdateKey);
  }

  // Check if Google Sheets is configured
  bool isConfigured() {
    return spreadsheetId != 'YOUR_SPREADSHEET_ID_HERE' && 
           apiKey != 'YOUR_API_KEY_HERE';
  }

  // Get cache info for debugging
  Future<Map<String, dynamic>> getCacheInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final lastUpdate = prefs.getInt(_lastUpdateKey);
    final cachedSongs = await _getCachedSongs();
    
    return {
      'has_cache': cachedSongs != null,
      'song_count': cachedSongs?.length ?? 0,
      'last_update': lastUpdate != null 
          ? DateTime.fromMillisecondsSinceEpoch(lastUpdate).toString()
          : 'Never',
      'cache_valid': await _shouldUseCache(),
    };
  }
}