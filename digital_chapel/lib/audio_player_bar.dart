// audio_player_bar.dart
// Minimalist audio player bar for the bottom of the screen

import 'package:flutter/material.dart';
import '../../audio_service.dart';

class AudioPlayerBar extends StatelessWidget {
  final AudioService audioService;
  final bool isDarkMode;
  final String lyricTitle;

  const AudioPlayerBar({
    Key? key,
    required this.audioService,
    required this.isDarkMode,
    required this.lyricTitle,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? const Color(0xFF1A1F2E).withOpacity(0.95)
            : const Color(0xFFFAF7F2).withOpacity(0.95),
        border: Border(
          top: BorderSide(
            color: isDarkMode
                ? const Color(0xFF9A8B7A).withOpacity(0.2)
                : const Color(0xFF8B7355).withOpacity(0.2),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDarkMode ? 0.3 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Progress bar
          StreamBuilder<Duration>(
            stream: audioService.positionStream,
            builder: (context, positionSnapshot) {
              return StreamBuilder<Duration?>(
                stream: audioService.durationStream,
                builder: (context, durationSnapshot) {
                  final position = positionSnapshot.data ?? Duration.zero;
                  final duration = durationSnapshot.data ?? Duration.zero;
                  final progress = duration.inMilliseconds > 0
                      ? position.inMilliseconds / duration.inMilliseconds
                      : 0.0;

                  return SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 2,
                      thumbShape: const RoundSliderThumbShape(
                        enabledThumbRadius: 6,
                      ),
                      overlayShape: const RoundSliderOverlayShape(
                        overlayRadius: 14,
                      ),
                      activeTrackColor: isDarkMode
                          ? const Color(0xFFB8956A)
                          : const Color(0xFF8B7355),
                      inactiveTrackColor: isDarkMode
                          ? const Color(0xFF9A8B7A).withOpacity(0.2)
                          : const Color(0xFF8B7355).withOpacity(0.2),
                      thumbColor: isDarkMode
                          ? const Color(0xFFB8956A)
                          : const Color(0xFF8B7355),
                    ),
                    child: Slider(
                      value: progress.clamp(0.0, 1.0),
                      onChanged: (value) {
                        audioService.player.seek(
                          Duration(
                            milliseconds:
                                (value * duration.inMilliseconds).round(),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),

          // Controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                // Song title
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        lyricTitle,
                        style: TextStyle(
                          fontFamily: 'Playfair Display',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDarkMode
                              ? const Color(0xFFE8E6E3)
                              : const Color(0xFF2C2C2C),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      StreamBuilder<Duration>(
                        stream: audioService.positionStream,
                        builder: (context, positionSnapshot) {
                          return StreamBuilder<Duration?>(
                            stream: audioService.durationStream,
                            builder: (context, durationSnapshot) {
                              final position =
                                  positionSnapshot.data ?? Duration.zero;
                              final duration =
                                  durationSnapshot.data ?? Duration.zero;

                              return Text(
                                '${_formatDuration(position)} / ${_formatDuration(duration)}',
                                style: TextStyle(
                                  fontFamily: 'Lora',
                                  fontSize: 12,
                                  color: isDarkMode
                                      ? const Color(0xFF9A8B7A)
                                      : const Color(0xFF6B5D4F),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Play/Pause button
                StreamBuilder<bool>(
                  stream: audioService.playingStream,
                  builder: (context, snapshot) {
                    final isPlaying = snapshot.data ?? false;

                    return IconButton(
                      onPressed: audioService.togglePlayPause,
                      icon: Icon(
                        isPlaying ? Icons.pause_circle : Icons.play_circle,
                        size: 48,
                        color: isDarkMode
                            ? const Color(0xFFB8956A)
                            : const Color(0xFF8B7355),
                      ),
                    );
                  },
                ),

                const SizedBox(width: 8),

                // Stop button
                IconButton(
                  onPressed: audioService.stop,
                  icon: Icon(
                    Icons.stop_circle_outlined,
                    size: 32,
                    color: isDarkMode
                        ? const Color(0xFF9A8B7A)
                        : const Color(0xFF6B5D4F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
