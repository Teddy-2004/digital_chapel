// lyric_page.dart
// The main Lyric View screen with Digital Chapel aesthetic

import 'package:flutter/material.dart';
import 'dart:io';
import 'lyric_model.dart';
import 'audio_service.dart';
import 'breathing_background.dart';
import 'audio_player_bar.dart';

class LyricPage extends StatefulWidget {
  final Lyric lyric;
  final bool isDarkMode;

  const LyricPage({
    Key? key,
    required this.lyric,
    this.isDarkMode = false,
  }) : super(key: key);

  @override
  State<LyricPage> createState() => _LyricPageState();
}

class _LyricPageState extends State<LyricPage> {
  final AudioService _audioService = AudioService();
  final ScrollController _scrollController = ScrollController();
  String? _linkedAudioPath;
  bool _isLoading = true;
  bool _isLinking = false;

  @override
  void initState() {
    super.initState();
    _loadLinkedAudio();
  }

  Future<void> _loadLinkedAudio() async {
    final path = await _audioService.getLinkedAudioPath(widget.lyric.id);
    setState(() {
      _linkedAudioPath = path;
      _isLoading = false;
    });

    // If audio is linked, load it
    if (path != null) {
      try {
        await _audioService.loadAudio(path);
      } catch (e) {
        print('Error loading audio: $e');
        // Audio file might be missing, clear the link
        await _audioService.unlinkAudio(widget.lyric.id);
        setState(() {
          _linkedAudioPath = null;
        });
      }
    }
  }

  Future<void> _linkAudio() async {
    setState(() {
      _isLinking = true;
    });

    final path = await _audioService.linkAudioFile(widget.lyric.id);
    
    if (path != null) {
      await _audioService.loadAudio(path);
      setState(() {
        _linkedAudioPath = path;
      });
    }

    setState(() {
      _isLinking = false;
    });
  }

  Future<void> _unlinkAudio() async {
    await _audioService.unlinkAudio(widget.lyric.id);
    await _audioService.stop();
    setState(() {
      _linkedAudioPath = null;
    });
  }

  @override
  void dispose() {
    _audioService.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Golden ratio for spacing (1.618)
    const double goldenRatio = 1.618;
    final screenWidth = MediaQuery.of(context).size.width;
    final contentPadding = screenWidth / (goldenRatio * goldenRatio * goldenRatio);

    return Scaffold(
      body: BreathingBackground(
        isDarkMode: widget.isDarkMode,
        child: SafeArea(
          child: Stack(
            children: [
              // Main content with meditative scroll
              CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  // App Bar
                  SliverAppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    leading: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        size: 20,
                        color: widget.isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    actions: [
                      // Link/Unlink audio button
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        )
                      else if (_linkedAudioPath != null)
                        IconButton(
                          icon: Icon(
                            Icons.link_off,
                            size: 20,
                            color: widget.isDarkMode
                                ? const Color(0xFFB8956A)
                                : const Color(0xFF8B7355),
                          ),
                          onPressed: _unlinkAudio,
                          tooltip: 'Unlink Audio',
                        )
                      else
                        IconButton(
                          icon: _isLinking
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  Icons.link,
                                  size: 20,
                                  color: widget.isDarkMode
                                      ? const Color(0xFFB8956A)
                                      : const Color(0xFF8B7355),
                                ),
                          onPressed: _isLinking ? null : _linkAudio,
                          tooltip: 'Link Audio',
                        ),
                      SizedBox(width: contentPadding / 2),
                    ],
                  ),

                  // Content
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: contentPadding,
                      vertical: contentPadding / goldenRatio,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Title with Playfair Display
                        Text(
                          widget.lyric.title,
                          style: TextStyle(
                            fontFamily: 'Playfair Display',
                            fontSize: 36,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            letterSpacing: 0.5,
                            color: widget.isDarkMode
                                ? const Color(0xFFE8E6E3)
                                : const Color(0xFF2C2C2C),
                          ),
                        ),

                        if (widget.lyric.author != null) ...[
                          SizedBox(height: contentPadding / goldenRatio),
                          Text(
                            widget.lyric.author!,
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              letterSpacing: 0.8,
                              color: widget.isDarkMode
                                  ? const Color(0xFFB8956A)
                                  : const Color(0xFF8B7355),
                            ),
                          ),
                        ],

                        if (widget.lyric.scripture != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            widget.lyric.scripture!,
                            style: TextStyle(
                              fontFamily: 'Lora',
                              fontSize: 13,
                              letterSpacing: 0.5,
                              color: widget.isDarkMode
                                  ? const Color(0xFF9A8B7A)
                                  : const Color(0xFF6B5D4F),
                            ),
                          ),
                        ],

                        SizedBox(height: contentPadding * 1.5),

                        // Divider with golden ratio spacing
                        Container(
                          height: 1,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                (widget.isDarkMode
                                        ? const Color(0xFF9A8B7A)
                                        : const Color(0xFF8B7355))
                                    .withOpacity(0.3),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: contentPadding * 1.5),

                        // Lyrics with Lora font
                        Text(
                          widget.lyric.content,
                          style: TextStyle(
                            fontFamily: 'Lora',
                            fontSize: 18,
                            height: 2.0, // Generous line height for readability
                            letterSpacing: 0.3,
                            color: widget.isDarkMode
                                ? const Color(0xFFE8E6E3)
                                : const Color(0xFF2C2C2C),
                          ),
                        ),

                        // Bottom padding to account for player bar
                        SizedBox(height: _linkedAudioPath != null ? 120 : 40),
                      ]),
                    ),
                  ),
                ],
              ),

              // Audio player bar at the bottom
              if (_linkedAudioPath != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: AudioPlayerBar(
                    audioService: _audioService,
                    isDarkMode: widget.isDarkMode,
                    lyricTitle: widget.lyric.title,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
