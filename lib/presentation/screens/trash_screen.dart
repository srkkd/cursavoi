import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_localizations.dart';
import '../providers/notes_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_list_item.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('recentlyDeleted'.tr(context)),
        previousPageTitle: 'settings'.tr(context),
      ),
      backgroundColor: AppTheme.background,
      child: SafeArea(
        child: Consumer<NotesProvider>(
          builder: (context, provider, child) {
            final trash = provider.trashNotes;
            
            if (trash.isEmpty) {
              return EmptyState(
                title: 'emptyTrash'.tr(context),
                icon: CupertinoIcons.trash,
              );
            }

            return ListView.builder(
              itemCount: trash.length,
              itemBuilder: (context, index) {
                final note = trash[index];
                // Custom item for trash with restore option? 
                // Using standard item but maybe tapping explicitly asks logic?
                // Or better: Use slide actions for Restore / Delete Permanently
                return Dismissible(
                  key: Key(note.id),
                  direction: DismissDirection.horizontal,
                  onDismissed: (direction) {
                    if (direction == DismissDirection.endToStart) {
                      // Delete completely
                      provider.deletePermanently(note.id);
                    } else {
                      // Restore
                      provider.restoreFromTrash(note.id);
                    }
                  },
                  confirmDismiss: (direction) async {
                     if (direction == DismissDirection.endToStart) {
                       // Delete completely
                       return await showCupertinoDialog(
                         context: context, 
                         builder: (ctx) => CupertinoAlertDialog(
                           title: Text('deletePermanently'.tr(context)),
                           actions: [
                             CupertinoDialogAction(isDestructiveAction: true, child: Text('delete'.tr(context)), onPressed: () => Navigator.pop(ctx, true)),
                             CupertinoDialogAction(isDefaultAction: true, child: Text('cancel'.tr(context)), onPressed: () => Navigator.pop(ctx, false)),
                           ]
                         )
                       );
                     } else {
                       // Restore
                       // We return true so it dismisses from UI, then onDismissed updates data
                       return true; 
                     }
                  },
                  background: Container(
                    color: CupertinoColors.systemGreen,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(CupertinoIcons.arrow_counterclockwise, color: CupertinoColors.white),
                  ),
                  secondaryBackground: Container(
                    color: CupertinoColors.systemRed,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(CupertinoIcons.delete, color: CupertinoColors.white),
                  ),
                  child: NoteListItem(note: note, isReadOnly: true), // We need isReadOnly or just handle tap
                );
              },
            );
          },
        ),
      ),
    );
  }
}
