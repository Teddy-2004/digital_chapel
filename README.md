# Digital Chapel - Christian Lyrics App

A liturgical, meditative Flutter app for Christian lyrics with a "Digital Chapel" aesthetic. Features minimalist design, breathing backgrounds, and local audio linking.

## 🎨 Design Philosophy

### Visual Aesthetic
- **Light Mode**: Warm parchment theme (`#FAF7F2`) reminiscent of aged prayer books
- **Dark Mode**: Midnight/Obsidian theme (`#0D1117`) for evening meditation
- **Typography**: 
  - Playfair Display for titles (elegant, liturgical)
  - Lora for body text (readable, classical)
- **Golden Ratio Spacing**: All spacing follows φ (1.618) for harmonious proportions
- **Thin-line Icons**: Minimalist icons that feel liturgical rather than utilitarian

### Meditative Features
- **Breathing Background**: 9-second animation cycle that subtly shifts colors, creating a calming, contemplative atmosphere
- **Smooth Scrolling**: Physics-based scrolling with easing that feels natural, not mechanical
- **Generous Line Height**: 2.0 line height for lyrics ensures comfortable reading during worship

## 🎵 Core Features

### 1. Lyric Display
- Pre-defined lyrics stored in the app (admin-managed)
- Beautiful typography with scripture references
- Meditative scroll experience
- Breathing background animation

### 2. Local Audio Linking
- **Link Audio Button**: Opens file picker to select local audio files
- **Persistent Storage**: Audio paths saved via SharedPreferences
- **Automatic Loading**: Previously linked audio loads automatically on app restart
- **File Verification**: Checks if files still exist before loading

### 3. Audio Playback
- **Minimalist Player Bar**: Appears at bottom when audio is linked
- **Controls**: Play/pause, stop, and seek functionality
- **Progress Display**: Shows current position and total duration
- **Clean UI**: Integrated seamlessly with liturgical design

## 📦 Installation

### 1. Add Dependencies

The `pubspec.yaml` includes:
```yaml
dependencies:
  just_audio: ^0.9.36          # Audio playback engine
  file_picker: ^6.1.1          # Local file selection
  shared_preferences: ^2.2.2   # Persistent storage
```

Run:
```bash
flutter pub get
```

### 2. Add Custom Fonts

Download and add these fonts to your project:

**Playfair Display**:
- Download from [Google Fonts](https://fonts.google.com/specimen/Playfair+Display)
- Add to `fonts/` directory:
  - PlayfairDisplay-Regular.ttf
  - PlayfairDisplay-Medium.ttf
  - PlayfairDisplay-SemiBold.ttf
  - PlayfairDisplay-Bold.ttf

**Lora**:
- Download from [Google Fonts](https://fonts.google.com/specimen/Lora)
- Add to `fonts/` directory:
  - Lora-Regular.ttf
  - Lora-Medium.ttf
  - Lora-SemiBold.ttf
  - Lora-Italic.ttf

### 3. Platform-Specific Setup

**iOS** (add to `ios/Runner/Info.plist`):
```xml
<key>NSAppleMusicUsageDescription</key>
<string>We need access to your music library to link audio files with lyrics</string>
```

**Android** (already included in modern Flutter):
- No additional permissions needed for scoped storage

### 4. Run the App
```bash
flutter run
```

## 🏗️ Architecture

### File Structure
```
lib/
├── main.dart                    # App entry point & lyric list
├── lyric_model.dart             # Data model for lyrics
├── lyric_page.dart              # Main lyric view screen
├── audio_service.dart           # Audio linking & playback logic
├── breathing_background.dart    # Animated background painter
└── audio_player_bar.dart        # Minimalist player UI component
```

### Data Flow

1. **Lyric Display**:
   ```
   LyricListPage → Tap → LyricPage
   ```

2. **Audio Linking**:
   ```
   Link Button → FilePicker → Save Path (SharedPreferences) → Load Audio
   ```

3. **Persistence**:
   ```
   App Start → Check SharedPreferences → Auto-load Audio → Display Player
   ```

## 🎯 Key Components

### 1. Lyric Model
```dart
class Lyric {
  final String id;
  final String title;
  final String content;
  final String? author;
  final String? scripture;
  final String? localAudioPath;
}
```

### 2. Audio Service
Manages:
- File picking and path storage
- Audio loading and playback
- Persistence via SharedPreferences
- File existence verification

### 3. Breathing Background
- 9-second animation cycle
- Smooth easeInOutSine curve
- Color interpolation between base and accent
- Radial gradient overlay for depth

### 4. Meditative Scroll
- BouncingScrollPhysics for natural feel
- Golden ratio spacing throughout
- No jarring animations or transitions

## 🎨 Color Palette

### Light Mode (Parchment)
- **Base**: `#FAF7F2` - Warm parchment
- **Accent**: `#F5EBE0` - Darker parchment
- **Text**: `#2C2C2C` - Soft black
- **Accent Text**: `#8B7355` - Warm brown
- **Secondary**: `#6B5D4F` - Muted brown

### Dark Mode (Midnight/Obsidian)
- **Base**: `#0D1117` - Deep midnight
- **Accent**: `#1A1F2E` - Obsidian
- **Text**: `#E8E6E3` - Soft white
- **Accent Text**: `#B8956A` - Warm gold
- **Secondary**: `#9A8B7A` - Muted gold

## 📱 Usage Example

### Adding Your Lyrics

In `main.dart`, replace the sample lyrics with your own:

```dart
final List<Lyric> _lyrics = [
  const Lyric(
    id: '1',
    title: 'Your Hymn Title',
    author: 'Hymn Author',
    scripture: 'Psalm 23:1',
    content: '''First verse here
Second line here

Chorus or refrain
Multiple lines...''',
  ),
  // Add more lyrics...
];
```

### Linking Audio

1. Open a lyric
2. Tap the link icon in the top-right
3. Select an audio file from your device
4. Audio automatically loads and player bar appears
5. Play/pause/seek as desired
6. Link persists across app restarts

### Unlinking Audio

Tap the unlink icon (chain with slash) to remove the audio association.

## 🛠️ Customization

### Adjusting Breathing Speed
In `breathing_background.dart`:
```dart
_controller = AnimationController(
  duration: const Duration(seconds: 9), // Change this value
  vsync: this,
)..repeat(reverse: true);
```

### Changing Colors
Update color constants in:
- `breathing_background.dart` - Background colors
- `lyric_page.dart` - Text and UI colors
- `audio_player_bar.dart` - Player colors

### Font Sizes
All font sizes use golden ratio proportions. Adjust base sizes in `lyric_page.dart`:
```dart
fontSize: 36, // Title (Playfair Display)
fontSize: 18, // Body (Lora)
```

## 🔐 Privacy & Storage

- **No Network Access**: All audio files are local
- **User Privacy**: Files never leave the device
- **SharedPreferences**: Only stores file paths, not audio data
- **File Verification**: Checks file existence before loading

## 🌟 Best Practices

1. **Use High-Quality Audio**: Lossless formats (FLAC, WAV) for best experience
2. **Keep Files Local**: Store audio in device's music library for persistence
3. **Regular Backups**: Audio links are stored locally; backup lyrics list
4. **Test Dark Mode**: Ensure lyrics are readable in both themes

## 📖 Liturgical Design Tips

- **Silence is Golden**: Don't overcrowd the UI
- **Respect White Space**: Golden ratio spacing creates breathing room
- **Quality Over Quantity**: Fewer, better-designed elements
- **Consistency**: Use the same accent colors throughout
- **Reverence**: Design should invite meditation, not distraction

## 🙏 Credits

**Design Philosophy**: Digital Chapel aesthetic - where technology serves worship
**Typography**: Playfair Display & Lora (Google Fonts)
**Audio Engine**: just_audio package
**File Handling**: file_picker package

---

**Built for meditation, designed for worship.**
