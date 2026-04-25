// singers_screen.dart
// Singers/Artists screen showing unique artists

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lyric_model.dart';
import 'lyric_page.dart';
import 'localization_service.dart';
import 'recent_songs_service.dart';

class SingersScreen extends StatelessWidget {
  final List<Lyric> allLyrics;
  final bool isDarkMode;

  const SingersScreen({
    Key? key,
    required this.allLyrics,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localization = context.watch<LocalizationService>();

    // Get unique artists
    final artistMap = <String, List<Lyric>>{};
    for (final lyric in allLyrics) {
      if (lyric.author != null) {
        artistMap.putIfAbsent(lyric.author!, () => []).add(lyric);
      }
    }

    final artists = artistMap.keys.toList()..sort();

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    localization.get('nav_singers'),
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                  ),
                ],
              ),
            ),

            // Artists list
            Expanded(
              child: artists.isEmpty
                  ? Center(
                      child: Text(
                        'No artists found',
                        style: TextStyle(
                          fontFamily: 'Lora',
                          fontSize: 16,
                          color: isDarkMode
                              ? const Color(0xFF9A8B7A)
                              : const Color(0xFF6B5D4F),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: artists.length,
                      itemBuilder: (context, index) {
                        final artist = artists[index];
                        final songs = artistMap[artist]!;

                        return _buildArtistCard(
                          artist,
                          songs,
                          context,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtistCard(
    String artist,
    List<Lyric> songs,
    BuildContext context,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ArtistSongsScreen(
              artist: artist,
              songs: songs,
              isDarkMode: isDarkMode,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode
              ? const Color(0xFF1A1F2E).withOpacity(0.5)
              : const Color(0xFFFFFFFF).withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDarkMode
                ? const Color(0xFF9A8B7A).withOpacity(0.2)
                : const Color(0xFF8B7355).withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            // Artist avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? const Color(0xFFB8956A).withOpacity(0.2)
                    : const Color(0xFF8B7355).withOpacity(0.2),
              ),
              child: Center(
                child: Text(
                  artist[0].toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'Playfair Display',
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode
                        ? const Color(0xFFB8956A)
                        : const Color(0xFF8B7355),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Artist info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    artist,
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${songs.length} ${songs.length == 1 ? "song" : "songs"}',
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 13,
                      color: isDarkMode
                          ? const Color(0xFF9A8B7A)
                          : const Color(0xFF6B5D4F),
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.chevron_right,
              color: isDarkMode
                  ? const Color(0xFF9A8B7A)
                  : const Color(0xFF6B5D4F),
            ),
          ],
        ),
      ),
    );
  }
}

// Artist songs detail screen
class ArtistSongsScreen extends StatelessWidget {
  final String artist;
  final List<Lyric> songs;
  final bool isDarkMode;

  const ArtistSongsScreen({
    Key? key,
    required this.artist,
    required this.songs,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            // Header with back button
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      size: 20,
                      color: isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      artist,
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Songs list
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: songs.length,
                itemBuilder: (context, index) {
                  final song = songs[index];
                  return GestureDetector(
                    onTap: () {
                      context.read<RecentSongsService>().addRecent(song.id);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => LyricPage(
                            lyric: song,
                            isDarkMode: isDarkMode,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? const Color(0xFF1A1F2E).withOpacity(0.5)
                            : const Color(0xFFFFFFFF).withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDarkMode
                              ? const Color(0xFF9A8B7A).withOpacity(0.2)
                              : const Color(0xFF8B7355).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              song.title,
                              style: TextStyle(
                                fontFamily: 'Playfair Display',
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: isDarkMode
                                    ? const Color(0xFFE8E6E3)
                                    : const Color(0xFF2C2C2C),
                              ),
                            ),
                          ),
                          Icon(
                            Icons.music_note,
                            size: 20,
                            color: isDarkMode
                                ? const Color(0xFFB8956A)
                                : const Color(0xFF8B7355),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}