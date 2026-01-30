import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'; // For Icons
import 'package:provider/provider.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';
import 'archived_notes_screen.dart';
import 'trash_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkMode;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('settings'.tr(context)),
        previousPageTitle: 'title'.tr(context),
      ),
      backgroundColor: isDark ? CupertinoColors.black : AppTheme.background,
      child: SafeArea(
        child: ListView(
          children: [
            // Appearance Section
            _buildSectionHeader(context, 'theme'.tr(context)),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? CupertinoColors.systemGrey6.darkColor : CupertinoColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                   _buildSwitchTile(
                    context,
                    title: 'darkMode'.tr(context),
                    icon: CupertinoIcons.moon_fill,
                    iconColor: CupertinoColors.systemIndigo,
                    value: isDark,
                    onChanged: (value) => settings.toggleTheme(value),
                  ),
                  _buildDivider(isDark),
                   Padding(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text('Text Size', style: TextStyle(fontSize: 17, color: isDark ? CupertinoColors.white : CupertinoColors.black)),
                             Text('A', style: TextStyle(fontSize: 12 * settings.textScale, color: CupertinoColors.systemGrey)),
                           ],
                         ),
                         SizedBox(
                           width: double.infinity,
                           child: CupertinoSlider(
                             value: settings.textScale,
                             min: 0.8,
                             max: 1.4,
                             divisions: 3, // 0.8, 1.0, 1.2, 1.4
                             activeColor: AppTheme.notesYellow,
                             onChanged: (val) => settings.setTextScale(val),
                           ),
                         ),
                       ],
                     ),
                   ),
                  _buildDivider(isDark),
                  _buildListTile(
                    context,
                    title: 'archivedNotes'.tr(context),
                    icon: CupertinoIcons.archivebox_fill,
                    iconColor: CupertinoColors.systemPurple,
                    onTap: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (context) => const ArchivedNotesScreen(),
                        ),
                      );
                    },
                    trailing: const Icon(CupertinoIcons.chevron_forward, color: CupertinoColors.systemGrey2, size: 20),
                  ),
                  _buildDivider(isDark),
                  _buildListTile(
                    context,
                    title: 'trash'.tr(context), // "Recently Deleted"
                    icon: CupertinoIcons.trash_fill,
                    iconColor: CupertinoColors.systemRed,
                    onTap: () {
                      Navigator.of(context).push(
                        CupertinoPageRoute(
                          builder: (context) => const TrashScreen(),
                        ),
                      );
                    },
                    isLast: true,
                    trailing: const Icon(CupertinoIcons.chevron_forward, color: CupertinoColors.systemGrey2, size: 20),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Language Section
            _buildSectionHeader(context, 'language'.tr(context)),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? CupertinoColors.systemGrey6.darkColor : CupertinoColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                   _buildListTile(
                    context,
                    title: 'Қазақша',
                    icon: Icons.language, // Material icon for generic language or flag if available
                    iconColor: CupertinoColors.systemBlue,
                    trailing: settings.locale.languageCode == 'kk' 
                      ? const Icon(CupertinoIcons.checkmark_alt, color: CupertinoColors.systemBlue) 
                      : null,
                    onTap: () => settings.setLocale(const Locale('kk')),
                  ),
                  _buildDivider(isDark),
                   _buildListTile(
                    context,
                    title: 'Русский',
                    icon: Icons.language,
                    iconColor: CupertinoColors.systemRed,
                    trailing: settings.locale.languageCode == 'ru' 
                      ? const Icon(CupertinoIcons.checkmark_alt, color: CupertinoColors.systemBlue) 
                      : null,
                    onTap: () => settings.setLocale(const Locale('ru')),
                  ),
                  _buildDivider(isDark),
                   _buildListTile(
                    context,
                    title: 'English',
                    icon: Icons.language,
                    iconColor: CupertinoColors.systemGreen,
                    trailing: settings.locale.languageCode == 'en' 
                      ? const Icon(CupertinoIcons.checkmark_alt, color: CupertinoColors.systemBlue) 
                      : null,
                    onTap: () => settings.setLocale(const Locale('en')),
                    isLast: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 13,
          color: CupertinoColors.systemGrey,
        ),
      ),
    );
  }

  Widget _buildListTile(BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    Widget? trailing,
    VoidCallback? onTap,
    bool isLast = false,
  }) {
    final isDark = context.read<SettingsProvider>().isDarkMode;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent, // Hit test
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, size: 18, color: CupertinoColors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  color: isDark ? CupertinoColors.white : CupertinoColors.black,
                ),
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      margin: const EdgeInsets.only(left: 50),
      height: 1,
      color: isDark ? CupertinoColors.systemGrey.withOpacity(0.5) : CupertinoColors.systemGrey6,
    );
  }

  Widget _buildSwitchTile(BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final isDark = context.read<SettingsProvider>().isDarkMode;
    return Container(
      color: Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 18, color: CupertinoColors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                color: isDark ? CupertinoColors.white : CupertinoColors.black,
              ),
            ),
          ),
          CupertinoSwitch(
            value: value,
            onChanged: onChanged,
            activeColor: AppTheme.notesYellow,
          ),
        ],
      ),
    );
  }
}
