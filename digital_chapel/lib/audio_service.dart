// audio_service.dart
// Service for managing local audio file linking and persistence

import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:just_audio/just_audio.dart';
import '../../lyric_model.dart';

class AudioService {
  static const String _audioPathPrefix = 'audio_path_';
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  AudioPlayer get player => _audioPlayer;

  // Link a local audio file to a specific lyric
  Future<String?> linkAudioFile(String lyricId) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        
        // Verify the file exists
        if (await File(filePath).exists()) {
          // Save the path to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('$_audioPathPrefix$lyricId', filePath);
          return filePath;
        }
      }
      return null;
    } catch (e) {
      print('Error picking audio file: $e');
      return null;
    }
  }

  // Retrieve the linked audio path for a lyric
  Future<String?> getLinkedAudioPath(String lyricId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final path = prefs.getString('$_audioPathPrefix$lyricId');
      
      // Verify the file still exists
      if (path != null && await File(path).exists()) {
        return path;
      } else if (path != null) {
        // Clean up broken reference
        await unlinkAudio(lyricId);
      }
      return null;
    } catch (e) {
      print('Error retrieving audio path: $e');
      return null;
    }
  }

  // Unlink audio from a lyric
  Future<void> unlinkAudio(String lyricId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_audioPathPrefix$lyricId');
  }

  // Load and play audio
  Future<void> loadAudio(String filePath) async {
    try {
      await _audioPlayer.setFilePath(filePath);
    } catch (e) {
      print('Error loading audio: $e');
      rethrow;
    }
  }

  // Play/Pause toggle
  Future<void> togglePlayPause() async {
    if (_audioPlayer.playing) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.play();
    }
  }

  // Stop and reset
  Future<void> stop() async {
    await _audioPlayer.stop();
    await _audioPlayer.seek(Duration.zero);
  }

  // Dispose
  void dispose() {
    _audioPlayer.dispose();
  }

  // Get current position stream
  Stream<Duration> get positionStream => _audioPlayer.positionStream;
  
  // Get duration stream
  Stream<Duration?> get durationStream => _audioPlayer.durationStream;
  
  // Get playing state stream
  Stream<bool> get playingStream => _audioPlayer.playingStream;
}
