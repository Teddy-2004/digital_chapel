// all_songs_screen.dart
// All songs screen with category filtering

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lyric_model.dart';
import 'lyric_page.dart';
import 'localization_service.dart';
import 'favorites_service.dart';
import 'recent_songs_service.dart';

class AllSongsScreen extends StatefulWidget {
  final List<Lyric> allLyrics;
  final bool isDarkMode;

  const AllSongsScreen({
    Key? key,
    required this.allLyrics,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  State<AllSongsScreen> createState() => _AllSongsScreenState();
}

class _AllSongsScreenState extends State<AllSongsScreen> {
  SongCategory? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final localization = context.watch<LocalizationService>();
    final favorites = context.watch<FavoritesService>();

    final filteredLyrics = _selectedCategory == null
        ? widget.allLyrics
        : widget.allLyrics
            .where((lyric) => lyric.category == _selectedCategory)
            .toList();

    return Scaffold(
      backgroundColor:
          widget.isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    localization.get('nav_all_songs'),
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: widget.isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                  ),
                ],
              ),
            ),

            // Category filter chips
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildCategoryChip('All', null, localization),
                  ...SongCategory.values.map((category) {
                    return _buildCategoryChip(
                      _getCategoryName(category, localization),
                      category,
                      localization,
                    );
                  }).toList(),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Songs list
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: filteredLyrics.length,
                itemBuilder: (context, index) {
                  final lyric = filteredLyrics[index];
                  return _buildSongCard(lyric, context, favorites);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    String label,
    SongCategory? category,
    LocalizationService localization,
  ) {
    final isSelected = _selectedCategory == category;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            fontFamily: 'Lora',
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected
                ? (widget.isDarkMode
                    ? const Color(0xFF2C2C2C)
                    : const Color(0xFFFAF7F2))
                : (widget.isDarkMode
                    ? const Color(0xFFE8E6E3)
                    : const Color(0xFF2C2C2C)),
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = selected ? category : null;
          });
        },
        backgroundColor: widget.isDarkMode
            ? const Color(0xFF1A1F2E).withOpacity(0.5)
            : const Color(0xFFFFFFFF).withOpacity(0.7),
        selectedColor: widget.isDarkMode
            ? const Color(0xFFB8956A)
            : const Color(0xFF8B7355),
        side: BorderSide(
          color: widget.isDarkMode
              ? const Color(0xFF9A8B7A).withOpacity(0.2)
              : const Color(0xFF8B7355).withOpacity(0.2),
        ),
        showCheckmark: false,
      ),
    );
  }

  String _getCategoryName(SongCategory category, LocalizationService loc) {
    switch (category) {
      case SongCategory.hymns:
        return loc.get('cat_hymns');
      case SongCategory.psalms:
        return loc.get('cat_psalms');
      case SongCategory.contemporary:
        return loc.get('cat_contemporary');
      case SongCategory.worship:
        return loc.get('cat_worship');
      case SongCategory.praise:
        return loc.get('cat_praise');
      case SongCategory.traditional:
        return loc.get('cat_traditional');
    }
  }

  Widget _buildSongCard(
    Lyric lyric,
    BuildContext context,
    FavoritesService favorites,
  ) {
    return GestureDetector(
      onTap: () {
        context.read<RecentSongsService>().addRecent(lyric.id);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LyricPage(
              lyric: lyric,
              isDarkMode: widget.isDarkMode,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDarkMode
              ? const Color(0xFF1A1F2E).withOpacity(0.5)
              : const Color(0xFFFFFFFF).withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDarkMode
                ? const Color(0xFF9A8B7A).withOpacity(0.2)
                : const Color(0xFF8B7355).withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            // Category indicator
            Container(
              width: 4,
              height: 40,
              decoration: BoxDecoration(
                color: widget.isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 16),

            // Song info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lyric.title,
                    style: TextStyle(
                      fontFamily: 'Playfair Display',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: widget.isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                  ),
                  if (lyric.author != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      lyric.author!,
                      style: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 13,
                        color: widget.isDarkMode
                            ? const Color(0xFF9A8B7A)
                            : const Color(0xFF6B5D4F),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Favorite button
            IconButton(
              icon: Icon(
                favorites.isFavorite(lyric.id)
                    ? Icons.favorite
                    : Icons.favorite_border,
                size: 20,
                color: widget.isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
              ),
              onPressed: () {
                favorites.toggleFavorite(lyric.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}