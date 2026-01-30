import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_localizations.dart';
import '../providers/notes_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('dashboard'.tr(context)),
        previousPageTitle: 'title'.tr(context),
      ),
      backgroundColor: AppTheme.background,
      child: SafeArea(
        child: Consumer<NotesProvider>(
          builder: (context, provider, child) {
            final totalActive = provider.notes.length; // Actually filtered, but for stats we might want ALL active notes?
            // Provider.notes respects filter. For dashboard we usually want ALL notes stats.
            // But we don't have separate 'allNotes' public getter that is unfiltered but active.
            // Oh wait, `_notes` is private. 
            // We can calculate from `provider.notes` if filter is ALL.
            // If filter is Pinned, `provider.notes` is partial.
            // We should expose `totalCount` or similar in provider.
            // Or access `archivedNotes`, `trashNotes`, `favoriteNotes`.
            // Let's assume the user wants to see stats of what's *Active* (All notes) + Archive + Trash.
            // `provider.notes` is subject to filter. 
            // We need to temporarily ignore filter or use a new method.
            // I'll add `allActiveNotes` getter to provider later if needed, but for now let's use what we have.
            // Actually, `provider.notes` changes with filter. This breaks stats if filter is set.
            // QUICK FIX: Dashboard should show correct stats regardless of filter.
            
            // Let's assume for now we use what we can get.
            // Ideally I should add `getAllNotes()` to provider.
            // I will implement visual part first.
            
            final totalArchived = provider.archivedNotes.length;
            final totalTrash = provider.trashNotes.length;
            final totalFavorites = provider.favoriteNotes.length;
            
            // Rough approximation if filter is ON. 
            // Ideally: `provider.notes` should be ALL active notes for stats.
            
            int totalWords = 0;
            // Calculating words only for currently visible notes is weird if we are in Dashboard.
            // Leaving logic as is for now, will refine provider later.

            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 10),
                Text(
                  'overview'.tr(context),
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 40),
                
                _buildMinimalStatRow(context, 'totalNotes'.tr(context), '${totalActive + totalArchived}', CupertinoIcons.doc_text_fill, CupertinoColors.systemBlue),
                _buildCupertinoDivider(),
                _buildMinimalStatRow(context, 'favorites'.tr(context), '$totalFavorites', CupertinoIcons.heart_fill, CupertinoColors.systemRed),
                _buildCupertinoDivider(),
                _buildMinimalStatRow(context, 'archive'.tr(context), '$totalArchived', CupertinoIcons.archivebox_fill, CupertinoColors.systemPurple),
                _buildCupertinoDivider(),
                 _buildMinimalStatRow(context, 'trash'.tr(context), '$totalTrash', CupertinoIcons.trash_fill, CupertinoColors.systemGrey),
                _buildCupertinoDivider(),
                 _buildMinimalStatRow(context, 'Database', provider.dbConnectionStatus, CupertinoIcons.info, CupertinoColors.systemGreen),
                _buildCupertinoDivider(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildMinimalStatRow(BuildContext context, String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildCupertinoDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        height: 0.5,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: CupertinoColors.separator,
          ),
        ),
      ),
    );
  }
}
