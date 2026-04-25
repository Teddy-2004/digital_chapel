# Implementation Guide - Digital Chapel

## Quick Start Checklist

### ✅ Step 1: Project Setup
1. Create a new Flutter project:
   ```bash
   flutter create digital_chapel
   cd digital_chapel
   ```

2. Replace `pubspec.yaml` with the provided version

3. Create a `fonts/` directory in your project root

4. Download and add fonts:
   - Playfair Display: https://fonts.google.com/specimen/Playfair+Display
   - Lora: https://fonts.google.com/specimen/Lora

### ✅ Step 2: Add Source Files

Copy all provided `.dart` files to `lib/`:
- `main.dart`
- `lyric_model.dart`
- `lyric_page.dart`
- `audio_service.dart`
- `breathing_background.dart`
- `audio_player_bar.dart`

### ✅ Step 3: Install Dependencies
```bash
flutter pub get
```

### ✅ Step 4: Test Run
```bash
flutter run
```

---

## Detailed Integration Guide

### Adding Your Own Lyrics Database

#### Option 1: Hardcoded List (Simple)
In `main.dart`, modify the `_lyrics` list:

```dart
final List<Lyric> _lyrics = [
  const Lyric(
    id: '1',
    title: 'Amazing Grace',
    author: 'John Newton',
    scripture: 'Ephesians 2:8',
    content: '''Amazing grace! How sweet the sound
That saved a wretch like me!
I once was lost, but now am found;
Was blind, but now I see.''',
  ),
  // Add more lyrics...
];
```

#### Option 2: JSON File (Scalable)
1. Create `assets/lyrics.json`:
```json
[
  {
    "id": "1",
    "title": "Amazing Grace",
    "author": "John Newton",
    "scripture": "Ephesians 2:8",
    "content": "Amazing grace! How sweet the sound\nThat saved a wretch like me!..."
  }
]
```

2. Update `pubspec.yaml`:
```yaml
flutter:
  assets:
    - assets/lyrics.json
```

3. Load in `main.dart`:
```dart
import 'dart:convert';
import 'package:flutter/services.dart';

Future<List<Lyric>> loadLyrics() async {
  final String response = await rootBundle.loadString('assets/lyrics.json');
  final List<dynamic> data = json.decode(response);
  return data.map((json) => Lyric.fromJson(json)).toList();
}
```

#### Option 3: Hive Database (Advanced)
For larger collections with better performance:

1. Add to `pubspec.yaml`:
```yaml
dependencies:
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  
dev_dependencies:
  hive_generator: ^2.0.1
  build_runner: ^2.4.6
```

2. Make Lyric model Hive-compatible:
```dart
import 'package:hive/hive.dart';

part 'lyric_model.g.dart';

@HiveType(typeId: 0)
class Lyric {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  // ... rest of fields
}
```

3. Generate adapter:
```bash
flutter packages pub run build_runner build
```

---

## Audio Linking Flow

### User Journey
```
1. User opens a lyric
   ↓
2. Sees "Link Audio" button in top-right
   ↓
3. Taps button → File picker opens
   ↓
4. Selects audio file (MP3, FLAC, WAV, etc.)
   ↓
5. Path saved to SharedPreferences
   ↓
6. Audio loads → Player bar appears at bottom
   ↓
7. User can play/pause/seek
   ↓
8. App restart → Audio still linked (persists)
```

### Storage Format
SharedPreferences stores audio paths as:
```
Key: "audio_path_<lyric_id>"
Value: "/storage/emulated/0/Music/hymn.mp3"
```

Example:
```
audio_path_1: /storage/emulated/0/Music/amazing_grace.mp3
audio_path_2: /storage/emulated/0/Music/how_great_thou_art.mp3
```

---

## Customization Recipes

### 1. Change Breathing Speed
**Faster (6 seconds)**:
```dart
// In breathing_background.dart
_controller = AnimationController(
  duration: const Duration(seconds: 6),
  vsync: this,
)..repeat(reverse: true);
```

**Slower (12 seconds)**:
```dart
duration: const Duration(seconds: 12),
```

### 2. Adjust Color Palette
**Light Mode - Cream Instead of Parchment**:
```dart
// In breathing_background.dart
final lightBase = const Color(0xFFFFFDF7); // Cream
final lightAccent = const Color(0xFFFFF8E1); // Light cream
```

**Dark Mode - Pure Black**:
```dart
final darkBase = const Color(0xFF000000); // Pure black
final darkAccent = const Color(0xFF0A0A0A); // Near black
```

### 3. Change Font Sizes
**Larger Text for Accessibility**:
```dart
// In lyric_page.dart

// Title
fontSize: 42, // Instead of 36

// Lyrics
fontSize: 22, // Instead of 18
```

### 4. Modify Line Height
**Tighter Spacing**:
```dart
height: 1.6, // Instead of 2.0
```

**More Generous Spacing**:
```dart
height: 2.4,
```

---

## Advanced Features

### Adding Search Functionality

```dart
class LyricListPage extends StatefulWidget {
  // Add search controller
  final TextEditingController _searchController = TextEditingController();
  List<Lyric> _filteredLyrics = [];
  
  void _filterLyrics(String query) {
    setState(() {
      _filteredLyrics = _lyrics.where((lyric) {
        return lyric.title.toLowerCase().contains(query.toLowerCase()) ||
               lyric.content.toLowerCase().contains(query.toLowerCase());
      }).toList();
    });
  }
}
```

### Adding Favorites

1. Create favorites service:
```dart
class FavoritesService {
  static const String _favoritesKey = 'favorite_lyrics';
  
  Future<void> toggleFavorite(String lyricId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    
    if (favorites.contains(lyricId)) {
      favorites.remove(lyricId);
    } else {
      favorites.add(lyricId);
    }
    
    await prefs.setStringList(_favoritesKey, favorites);
  }
  
  Future<bool> isFavorite(String lyricId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList(_favoritesKey) ?? [];
    return favorites.contains(lyricId);
  }
}
```

2. Add favorite button to `lyric_page.dart`:
```dart
IconButton(
  icon: Icon(
    isFavorite ? Icons.favorite : Icons.favorite_border,
    color: isDarkMode ? Color(0xFFB8956A) : Color(0xFF8B7355),
  ),
  onPressed: () => _toggleFavorite(),
)
```

### Adding Sharing

```dart
import 'package:share_plus/share_plus.dart';

void _shareLyric() {
  Share.share(
    '${widget.lyric.title}\n\n${widget.lyric.content}\n\n- ${widget.lyric.author}',
    subject: widget.lyric.title,
  );
}
```

---

## Troubleshooting

### Audio Won't Play
**Check file path validity**:
```dart
final file = File(path);
if (await file.exists()) {
  print('File exists at: $path');
} else {
  print('File not found!');
}
```

**Verify audio format**:
- Supported: MP3, AAC, FLAC, WAV, OGG
- If issues persist, try converting to MP3

### Fonts Not Loading
1. Verify font files are in `fonts/` directory
2. Check `pubspec.yaml` indentation (YAML is strict)
3. Run `flutter clean` then `flutter pub get`
4. Restart IDE

### SharedPreferences Not Persisting
**Clear and retry**:
```dart
final prefs = await SharedPreferences.getInstance();
await prefs.clear(); // Clears all preferences
```

### Breathing Background Too Subtle
**Increase color contrast**:
```dart
// In breathing_background.dart
final lightAccent = const Color(0xFFEBDBC8); // More contrast
```

---

## Performance Optimization

### Large Lyric Collections (100+ songs)

1. **Use ListView.builder** (already implemented)
2. **Add pagination**:
```dart
final int _itemsPerPage = 20;
int _currentPage = 0;

List<Lyric> get _displayedLyrics {
  final start = _currentPage * _itemsPerPage;
  final end = start + _itemsPerPage;
  return _lyrics.sublist(start, min(end, _lyrics.length));
}
```

3. **Implement search index** with package like `searchable_listview`

### Memory Management

Dispose audio player properly:
```dart
@override
void dispose() {
  _audioService.dispose();
  _scrollController.dispose();
  super.dispose();
}
```

---

## Building for Production

### iOS
```bash
flutter build ios --release
```

Add permissions to `Info.plist`:
```xml
<key>NSAppleMusicUsageDescription</key>
<string>Access music files to link with lyrics</string>
```

### Android
```bash
flutter build apk --release
```

Or for app bundle:
```bash
flutter build appbundle --release
```

---

## Testing Checklist

- [ ] Light mode displays correctly
- [ ] Dark mode displays correctly
- [ ] Breathing background animates smoothly
- [ ] Lyrics scroll smoothly
- [ ] Link audio button opens file picker
- [ ] Audio loads and plays
- [ ] Player bar shows correct time/duration
- [ ] Play/pause works
- [ ] Seek works
- [ ] Stop button works
- [ ] Audio link persists after app restart
- [ ] Unlink audio removes player bar
- [ ] Back button works from lyric page
- [ ] Fonts render correctly
- [ ] Icons display properly
- [ ] No lag or jank during scrolling

---

## Next Steps

1. **Add more lyrics** to your collection
2. **Test on real devices** (iOS and Android)
3. **Gather feedback** from users
4. **Iterate on design** based on feedback
5. **Consider adding**:
   - Playlist creation
   - Export/import lyric collections
   - Cloud sync (optional)
   - Lyrics search
   - Song categories/tags

---

**May this app serve as a digital sanctuary for worship and meditation.**
