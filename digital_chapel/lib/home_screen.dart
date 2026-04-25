// home_screen.dart
// Home screen with search, favorites, featured, and recent songs

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lyric_model.dart';
import 'lyric_page.dart';
import 'localization_service.dart';
import 'favorites_service.dart';
import 'recent_songs_service.dart';

class HomeScreen extends StatefulWidget {
  final List<Lyric> allLyrics;
  final bool isDarkMode;
  final VoidCallback? onRefresh;
  final String? errorMessage;

  const HomeScreen({
    Key? key,
    required this.allLyrics,
    required this.isDarkMode,
    this.onRefresh,
    this.errorMessage,
  }) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Lyric> _filteredLyrics = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      setState(() {
        _isSearching = false;
        _filteredLyrics = [];
      });
    } else {
      setState(() {
        _isSearching = true;
        _filteredLyrics = widget.allLyrics.where((lyric) {
          return lyric.title.toLowerCase().contains(query) ||
              (lyric.author?.toLowerCase().contains(query) ?? false);
        }).toList();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.watch<LocalizationService>();
    final favorites = context.watch<FavoritesService>();
    final recent = context.watch<RecentSongsService>();

    final featuredLyrics = widget.allLyrics.where((l) => l.isFeatured).toList();
    final favoriteLyrics = widget.allLyrics
        .where((l) => favorites.isFavorite(l.id))
        .toList();
    final recentLyrics = recent.recentIds
        .map((id) => widget.allLyrics.firstWhere(
              (l) => l.id == id,
              orElse: () => widget.allLyrics.first,
            ))
        .toList();

    return Scaffold(
      backgroundColor:
          widget.isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App bar with name
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    Text(
                      localization.get('app_name'),
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: widget.isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                    ),
                    const Spacer(),
                    if (widget.onRefresh != null)
                      IconButton(
                        icon: Icon(
                          Icons.refresh,
                          size: 24,
                          color: widget.isDarkMode
                              ? const Color(0xFFB8956A)
                              : const Color(0xFF8B7355),
                        ),
                        onPressed: widget.onRefresh,
                        tooltip: 'Refresh songs',
                      ),
                  ],
                ),
              ),
            ),

            // Error message banner (if any)
            if (widget.errorMessage != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: widget.isDarkMode
                          ? const Color(0xFFB8956A).withOpacity(0.1)
                          : const Color(0xFF8B7355).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: widget.isDarkMode
                            ? const Color(0xFFB8956A).withOpacity(0.3)
                            : const Color(0xFF8B7355).withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 20,
                          color: widget.isDarkMode
                              ? const Color(0xFFB8956A)
                              : const Color(0xFF8B7355),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.errorMessage!,
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 13,
                              color: widget.isDarkMode
                                  ? const Color(0xFFE8E6E3)
                                  : const Color(0xFF2C2C2C),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.isDarkMode
                        ? const Color(0xFF1A1F2E).withOpacity(0.5)
                        : const Color(0xFFFFFFFF).withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: widget.isDarkMode
                          ? const Color(0xFF9A8B7A).withOpacity(0.2)
                          : const Color(0xFF8B7355).withOpacity(0.2),
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    style: TextStyle(
                      fontFamily: 'Lora',
                      fontSize: 16,
                      color: widget.isDarkMode
                          ? const Color(0xFFE8E6E3)
                          : const Color(0xFF2C2C2C),
                    ),
                    decoration: InputDecoration(
                      hintText: localization.get('search_hint'),
                      hintStyle: TextStyle(
                        fontFamily: 'Lora',
                        fontSize: 15,
                        color: widget.isDarkMode
                            ? const Color(0xFF9A8B7A)
                            : const Color(0xFF6B5D4F),
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: widget.isDarkMode
                            ? const Color(0xFFB8956A)
                            : const Color(0xFF8B7355),
                        size: 20,
                      ),
                      suffixIcon: _isSearching
                          ? IconButton(
                              icon: Icon(
                                Icons.close,
                                size: 20,
                                color: widget.isDarkMode
                                    ? const Color(0xFF9A8B7A)
                                    : const Color(0xFF6B5D4F),
                              ),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Search results
            if (_isSearching)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final lyric = _filteredLyrics[index];
                      return _buildSongCard(lyric, context, favorites);
                    },
                    childCount: _filteredLyrics.length,
                  ),
                ),
              )
            else ...[
              // Favorites section
              if (favoriteLyrics.isNotEmpty) ...[
                _buildSectionHeader(
                  localization.get('favorites'),
                  context,
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: favoriteLyrics.length,
                      itemBuilder: (context, index) {
                        return _buildHorizontalCard(
                          favoriteLyrics[index],
                          context,
                          favorites,
                        );
                      },
                    ),
                  ),
                ),
              ],

              // Featured section
              if (featuredLyrics.isNotEmpty) ...[
                _buildSectionHeader(
                  localization.get('featured'),
                  context,
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: featuredLyrics.length,
                      itemBuilder: (context, index) {
                        return _buildHorizontalCard(
                          featuredLyrics[index],
                          context,
                          favorites,
                        );
                      },
                    ),
                  ),
                ),
              ],

              // Recent section
              if (recentLyrics.isNotEmpty) ...[
                _buildSectionHeader(
                  localization.get('recent'),
                  context,
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final lyric = recentLyrics[index];
                        return _buildSongCard(lyric, context, favorites);
                      },
                      childCount: recentLyrics.length > 5
                          ? 5
                          : recentLyrics.length,
                    ),
                  ),
                ),
              ],

              // Bottom spacing
              const SliverToBoxAdapter(
                child: SizedBox(height: 100),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Text(
          title,
          style: TextStyle(
            fontFamily: 'Playfair Display',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: widget.isDarkMode
                ? const Color(0xFFE8E6E3)
                : const Color(0xFF2C2C2C),
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalCard(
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
        width: 160,
        margin: const EdgeInsets.only(right: 16, bottom: 8),
        decoration: BoxDecoration(
          color: widget.isDarkMode
              ? const Color(0xFF1A1F2E).withOpacity(0.5)
              : const Color(0xFFFFFFFF).withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isDarkMode
                ? const Color(0xFF9A8B7A).withOpacity(0.2)
                : const Color(0xFF8B7355).withOpacity(0.2),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lyric.title,
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (lyric.author != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        lyric.author!,
                        style: TextStyle(
                          fontFamily: 'Lora',
                          fontSize: 12,
                          color: widget.isDarkMode
                              ? const Color(0xFF9A8B7A)
                              : const Color(0xFF6B5D4F),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.music_note,
                    size: 16,
                    color: widget.isDarkMode
                        ? const Color(0xFFB8956A)
                        : const Color(0xFF8B7355),
                  ),
                  Icon(
                    favorites.isFavorite(lyric.id)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    size: 16,
                    color: widget.isDarkMode
                        ? const Color(0xFFB8956A)
                        : const Color(0xFF8B7355),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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