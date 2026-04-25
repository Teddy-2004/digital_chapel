// lyric_model.dart
// Data Model for a Lyric Entry in the Digital Chapel App

enum SongCategory {
  hymns,
  psalms,
  contemporary,
  worship,
  praise,
  traditional,
}

class Lyric {
  final String id;
  final String title;
  final String content; // The full lyric text
  final String? author;
  final String? scripture; // Optional scripture reference
  final String? localAudioPath; // Path to locally linked audio file
  final SongCategory category;
  final bool isFeatured;
  final String? artistImageUrl; // Optional artist image

  const Lyric({
    required this.id,
    required this.title,
    required this.content,
    this.author,
    this.scripture,
    this.localAudioPath,
    this.category = SongCategory.hymns,
    this.isFeatured = false,
    this.artistImageUrl,
  });

  // CopyWith method for immutable updates (especially for linking audio)
  Lyric copyWith({
    String? id,
    String? title,
    String? content,
    String? author,
    String? scripture,
    String? localAudioPath,
    SongCategory? category,
    bool? isFeatured,
    String? artistImageUrl,
  }) {
    return Lyric(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      author: author ?? this.author,
      scripture: scripture ?? this.scripture,
      localAudioPath: localAudioPath ?? this.localAudioPath,
      category: category ?? this.category,
      isFeatured: isFeatured ?? this.isFeatured,
      artistImageUrl: artistImageUrl ?? this.artistImageUrl,
    );
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'author': author,
      'scripture': scripture,
      'localAudioPath': localAudioPath,
      'category': category.name,
      'isFeatured': isFeatured,
      'artistImageUrl': artistImageUrl,
    };
  }

  // Create from JSON
  factory Lyric.fromJson(Map<String, dynamic> json) {
    return Lyric(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      author: json['author'] as String?,
      scripture: json['scripture'] as String?,
      localAudioPath: json['localAudioPath'] as String?,
      category: SongCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => SongCategory.hymns,
      ),
      isFeatured: json['isFeatured'] as bool? ?? false,
      artistImageUrl: json['artistImageUrl'] as String?,
    );
  }

  // Check if audio is linked
  bool get hasAudio => localAudioPath != null && localAudioPath!.isNotEmpty;
}