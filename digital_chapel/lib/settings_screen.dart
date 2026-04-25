// settings_screen.dart
// Settings screen with language, theme, and app info

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'localization_service.dart';
import 'favorites_service.dart';
import 'recent_songs_service.dart';
import 'google_sheets_service.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Function(bool) onThemeChanged;
  final VoidCallback? onRefreshSongs;
  final GoogleSheetsService? sheetsService;

  const SettingsScreen({
    Key? key,
    required this.isDarkMode,
    required this.onThemeChanged,
    this.onRefreshSongs,
    this.sheetsService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localization = context.watch<LocalizationService>();

    return Scaffold(
      backgroundColor:
          isDarkMode ? const Color(0xFF0D1117) : const Color(0xFFFAF7F2),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            Text(
              localization.get('nav_settings'),
              style: TextStyle(
                fontFamily: 'Playfair Display',
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: isDarkMode
                    ? const Color(0xFFE8E6E3)
                    : const Color(0xFF2C2C2C),
              ),
            ),

            const SizedBox(height: 32),

            // Language section
            _buildSectionTitle(localization.get('language'), context),
            const SizedBox(height: 12),
            _buildLanguageSelector(localization, context),

            const SizedBox(height: 32),

            // Theme section
            _buildSectionTitle(localization.get('theme'), context),
            const SizedBox(height: 12),
            _buildThemeSelector(localization, context),

            const SizedBox(height: 32),

            // Google Sheets section
            if (sheetsService != null) ...[
              _buildSectionTitle('Google Sheets', context),
              const SizedBox(height: 12),
              _buildGoogleSheetsOptions(context),
              
              const SizedBox(height: 32),
            ],

            // Data management
            _buildSectionTitle('Data', context),
            const SizedBox(height: 12),
            _buildDataOptions(context),

            const SizedBox(height: 32),

            // About section
            _buildSectionTitle(localization.get('about'), context),
            const SizedBox(height: 12),
            _buildAboutCard(localization, context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Playfair Display',
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: isDarkMode
            ? const Color(0xFFE8E6E3)
            : const Color(0xFF2C2C2C),
      ),
    );
  }

  Widget _buildLanguageSelector(
    LocalizationService localization,
    BuildContext context,
  ) {
    return Container(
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
      child: Column(
        children: AppLanguage.values.map((language) {
          final isSelected = localization.currentLanguage == language;
          return _buildLanguageOption(
            language.displayName,
            isSelected,
            () {
              localization.setLanguage(language);
            },
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLanguageOption(
    String name,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isDarkMode
                      ? const Color(0xFFE8E6E3)
                      : const Color(0xFF2C2C2C),
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                size: 20,
                color: isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeSelector(
    LocalizationService localization,
    BuildContext context,
  ) {
    return Container(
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
      child: Column(
        children: [
          _buildThemeOption(
            localization.get('light_mode'),
            Icons.light_mode_outlined,
            !isDarkMode,
            () => onThemeChanged(false),
          ),
          _buildThemeOption(
            localization.get('dark_mode'),
            Icons.dark_mode_outlined,
            isDarkMode,
            () => onThemeChanged(true),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption(
    String name,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDarkMode
                  ? const Color(0xFFB8956A)
                  : const Color(0xFF8B7355),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isDarkMode
                      ? const Color(0xFFE8E6E3)
                      : const Color(0xFF2C2C2C),
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                size: 20,
                color: isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataOptions(BuildContext context) {
    return Container(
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
      child: Column(
        children: [
          _buildDataOption(
            'Clear Favorites',
            Icons.favorite_border,
            () async {
              final confirmed = await _showConfirmDialog(
                context,
                'Clear all favorites?',
                'This action cannot be undone.',
              );
              if (confirmed) {
                context.read<FavoritesService>().clearAll();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Favorites cleared')),
                );
              }
            },
          ),
          _buildDataOption(
            'Clear Recent',
            Icons.history,
            () async {
              final confirmed = await _showConfirmDialog(
                context,
                'Clear recent history?',
                'This action cannot be undone.',
              );
              if (confirmed) {
                context.read<RecentSongsService>().clearAll();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Recent history cleared')),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDataOption(
    String name,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isDarkMode
                  ? const Color(0xFF9A8B7A)
                  : const Color(0xFF6B5D4F),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  fontFamily: 'Lora',
                  fontSize: 16,
                  color: isDarkMode
                      ? const Color(0xFFE8E6E3)
                      : const Color(0xFF2C2C2C),
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: isDarkMode
                  ? const Color(0xFF9A8B7A)
                  : const Color(0xFF6B5D4F),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleSheetsOptions(BuildContext context) {
    return Container(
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
      child: Column(
        children: [
          if (onRefreshSongs != null)
            _buildDataOption(
              'Refresh Songs',
              Icons.refresh,
              () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Refreshing songs...')),
                );
                onRefreshSongs!();
              },
            ),
          if (sheetsService != null)
            _buildDataOption(
              'Clear Cache',
              Icons.delete_outline,
              () async {
                final confirmed = await _showConfirmDialog(
                  context,
                  'Clear song cache?',
                  'Songs will be downloaded again next time.',
                );
                if (confirmed) {
                  await sheetsService!.clearCache();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cache cleared')),
                  );
                }
              },
            ),
          if (sheetsService != null)
            _buildDataOption(
              'Cache Info',
              Icons.info_outline,
              () async {
                final info = await sheetsService!.getCacheInfo();
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    backgroundColor: isDarkMode
                        ? const Color(0xFF1A1F2E)
                        : const Color(0xFFFAF7F2),
                    title: Text(
                      'Cache Information',
                      style: TextStyle(
                        fontFamily: 'Playfair Display',
                        color: isDarkMode
                            ? const Color(0xFFE8E6E3)
                            : const Color(0xFF2C2C2C),
                      ),
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('Cached Songs', '${info['song_count']}'),
                        _buildInfoRow('Last Update', info['last_update']),
                        _buildInfoRow('Cache Valid', info['cache_valid'] ? 'Yes' : 'No'),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Close',
                          style: TextStyle(
                            color: isDarkMode
                                ? const Color(0xFFB8956A)
                                : const Color(0xFF8B7355),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 14,
              color: isDarkMode
                  ? const Color(0xFF9A8B7A)
                  : const Color(0xFF6B5D4F),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDarkMode
                  ? const Color(0xFFE8E6E3)
                  : const Color(0xFF2C2C2C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(
    LocalizationService localization,
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        children: [
          Icon(
            Icons.add,
            size: 48,
            color: isDarkMode
                ? const Color(0xFFB8956A)
                : const Color(0xFF8B7355),
          ),
          const SizedBox(height: 12),
          Text(
            localization.get('app_name'),
            style: TextStyle(
              fontFamily: 'Playfair Display',
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: isDarkMode
                  ? const Color(0xFFE8E6E3)
                  : const Color(0xFF2C2C2C),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            localization.get('app_subtitle'),
            style: TextStyle(
              fontFamily: 'Lora',
              fontSize: 14,
              fontStyle: FontStyle.italic,
              color: isDarkMode
                  ? const Color(0xFF9A8B7A)
                  : const Color(0xFF6B5D4F),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Version 1.0.0',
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
    );
  }

  Future<bool> _showConfirmDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode
            ? const Color(0xFF1A1F2E)
            : const Color(0xFFFAF7F2),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Playfair Display',
            color: isDarkMode
                ? const Color(0xFFE8E6E3)
                : const Color(0xFF2C2C2C),
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            fontFamily: 'Lora',
            color: isDarkMode
                ? const Color(0xFF9A8B7A)
                : const Color(0xFF6B5D4F),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFF9A8B7A)
                    : const Color(0xFF6B5D4F),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Confirm',
              style: TextStyle(
                color: isDarkMode
                    ? const Color(0xFFB8956A)
                    : const Color(0xFF8B7355),
              ),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}