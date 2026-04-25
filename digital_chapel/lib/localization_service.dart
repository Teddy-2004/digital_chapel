// localization_service.dart
// Multi-language support for Amharic, Wolayta, and English

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english('en', 'English'),
  amharic('am', 'አማርኛ'),
  wolayta('wal', 'Wolaytta');

  final String code;
  final String displayName;
  const AppLanguage(this.code, this.displayName);
}

class LocalizationService extends ChangeNotifier {
  static const String _languageKey = 'app_language';
  AppLanguage _currentLanguage = AppLanguage.english;

  AppLanguage get currentLanguage => _currentLanguage;

  // Initialize and load saved language
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_languageKey);
    
    if (savedCode != null) {
      _currentLanguage = AppLanguage.values.firstWhere(
        (lang) => lang.code == savedCode,
        orElse: () => AppLanguage.english,
      );
    }
    notifyListeners();
  }

  // Change language
  Future<void> setLanguage(AppLanguage language) async {
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language.code);
    notifyListeners();
  }

  // Get translation
  String translate(String key) {
    return _translations[_currentLanguage.code]?[key] ?? key;
  }

  String get(String key) => translate(key);
}

// Translation keys
final Map<String, Map<String, String>> _translations = {
  'en': {
    // App name
    'app_name': 'Digital Chapel',
    'app_subtitle': 'Worship in Spirit',
    
    // Navigation
    'nav_home': 'Home',
    'nav_all_songs': 'All Songs',
    'nav_singers': 'Singers',
    'nav_settings': 'Settings',
    
    // Home screen
    'search_hint': 'Search songs or artists...',
    'favorites': 'Favorites',
    'featured': 'Featured Songs',
    'recent': 'Recently Played',
    'categories': 'Categories',
    'no_favorites': 'No favorites yet',
    'no_recent': 'No recently played songs',
    
    // Categories
    'cat_hymns': 'Hymns',
    'cat_psalms': 'Psalms',
    'cat_contemporary': 'Contemporary',
    'cat_worship': 'Worship',
    'cat_praise': 'Praise',
    'cat_traditional': 'Traditional',
    
    // Actions
    'play': 'Play',
    'pause': 'Pause',
    'stop': 'Stop',
    'link_audio': 'Link Audio',
    'unlink_audio': 'Unlink Audio',
    'add_favorite': 'Add to Favorites',
    'remove_favorite': 'Remove from Favorites',
    'share': 'Share',
    
    // Settings
    'language': 'Language',
    'theme': 'Theme',
    'light_mode': 'Light Mode',
    'dark_mode': 'Dark Mode',
    'about': 'About',
    'version': 'Version',
    
    // Messages
    'audio_linked': 'Audio linked successfully',
    'audio_unlinked': 'Audio unlinked',
    'added_to_favorites': 'Added to favorites',
    'removed_from_favorites': 'Removed from favorites',
  },
  
  'am': {
    // App name
    'app_name': 'ዲጂታል ቤተክርስቲያን',
    'app_subtitle': 'በመንፈስ አምልኮ',
    
    // Navigation
    'nav_home': 'ቤት',
    'nav_all_songs': 'ሁሉም መዝሙሮች',
    'nav_singers': 'ዘማሪዎች',
    'nav_settings': 'ቅንብሮች',
    
    // Home screen
    'search_hint': 'መዝሙር ወይም አርቲስት ይፈልጉ...',
    'favorites': 'ተወዳጆች',
    'featured': 'የተመረጡ መዝሙሮች',
    'recent': 'በቅርቡ የተጫወቱ',
    'categories': 'ምድቦች',
    'no_favorites': 'ገና ምንም ተወዳጅ የለም',
    'no_recent': 'ገና በቅርቡ የተጫወተ የለም',
    
    // Categories
    'cat_hymns': 'መዝሙሮች',
    'cat_psalms': 'መዝሙረ ዳዊት',
    'cat_contemporary': 'ዘመናዊ',
    'cat_worship': 'አምልኮ',
    'cat_praise': 'ስብሃት',
    'cat_traditional': 'ባህላዊ',
    
    // Actions
    'play': 'አጫውት',
    'pause': 'ቆም',
    'stop': 'አቁም',
    'link_audio': 'ድምፅ አገናኝ',
    'unlink_audio': 'ድምፅ አላግድ',
    'add_favorite': 'ወደ ተወዳጆች ጨምር',
    'remove_favorite': 'ከተወዳጆች አስወግድ',
    'share': 'አጋራ',
    
    // Settings
    'language': 'ቋንቋ',
    'theme': 'ገጽታ',
    'light_mode': 'የብርሃን ሁነታ',
    'dark_mode': 'የጨለማ ሁነታ',
    'about': 'ስለ',
    'version': 'ስሪት',
    
    // Messages
    'audio_linked': 'ድምፅ በተሳካ ሁኔታ ተገናኝቷል',
    'audio_unlinked': 'ድምፅ ተላልጓል',
    'added_to_favorites': 'ወደ ተወዳጆች ታክሏል',
    'removed_from_favorites': 'ከተወዳጆች ተወግዷል',
  },
  
  'wal': {
    // App name
    'app_name': 'Dijitaala Woosa Keetta',
    'app_subtitle': 'Ayyaanan Goynnokkite',
    
    // Navigation
    'nav_home': 'Soo',
    'nav_all_songs': 'Ubbaa Yeeloti',
    'nav_singers': 'Yeelanchati',
    'nav_settings': 'Giigissanchchota',
    
    // Home screen
    'search_hint': 'Yeelota woykko artista koyi...',
    'favorites': 'Siqanchchota',
    'featured': 'Doorettida Yeeloti',
    'recent': 'Ha77i Hattida',
    'categories': 'Gidenchchota',
    'no_favorites': 'Haalakka siqanchcha baawa',
    'no_recent': 'Ha77i hattida baawa',
    
    // Categories
    'cat_hymns': 'Yeeloti',
    'cat_psalms': 'Mazaamiira',
    'cat_contemporary': 'Ha77i Wode',
    'cat_worship': 'Goynnuwaa',
    'cat_praise': 'Galataa',
    'cat_traditional': 'Aaduwaa',
    
    // Actions
    'play': 'Hatti',
    'pause': 'Eqqi',
    'stop': 'Xaayissi',
    'link_audio': 'Qaalaa Gedentta',
    'unlink_audio': 'Qaalaa Shaakki',
    'add_favorite': 'Siqanchchuwaa Gelttantta',
    'remove_favorite': 'Siqanchchuwappe Kessi',
    'share': 'Shaakki',
    
    // Settings
    'language': 'Qaalay',
    'theme': 'Beettaa',
    'light_mode': 'Poo7o Wode',
    'dark_mode': 'Dhumaa Wode',
    'about': 'Hageeta',
    'version': 'Verisha',
    
    // Messages
    'audio_linked': 'Qaalaa loga gedenttis',
    'audio_unlinked': 'Qaalaa shaakkis',
    'added_to_favorites': 'Siqanchchuwaa gelttis',
    'removed_from_favorites': 'Siqanchchuwappe kessis',
  },
};