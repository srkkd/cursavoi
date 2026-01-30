import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/localization/app_localizations.dart';
import '../providers/notes_provider.dart';
import '../widgets/note_list_item.dart';

class ArchivedNotesScreen extends StatelessWidget {
  const ArchivedNotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text('archivedNotes'.tr(context)),
        previousPageTitle: 'settings'.tr(context),
      ),
      backgroundColor: AppTheme.background,
      child: SafeArea(
        child: Consumer<NotesProvider>(
          builder: (context, provider, child) {
            final archived = provider.archivedNotes;
            
            if (archived.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(CupertinoIcons.archivebox, size: 64, color: CupertinoColors.systemGrey3),
                    const SizedBox(height: 16),
                    Text(
                      'noArchivedNotes'.tr(context),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: archived.length,
              itemBuilder: (context, index) {
                final note = archived[index];
                return NoteListItem(note: note);
              },
            );
          },
        ),
      ),
    );
  }
}
