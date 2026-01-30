import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/note.dart';
import '../providers/notes_provider.dart';
import '../screens/edit_note_screen.dart';
import '../../core/localization/app_localizations.dart';

class NoteGridItem extends StatelessWidget {
  final Note note;

  const NoteGridItem({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (_) => EditNoteScreen(note: note),
          ),
        );
      },
      onLongPress: () {
        HapticFeedback.mediumImpact();
        showCupertinoModalPopup(
          context: context,
          builder: (BuildContext context) => CupertinoActionSheet(
            title: Text(note.title.isNotEmpty ? note.title : 'noTitle'.tr(context)),
            actions: <CupertinoActionSheetAction>[
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  context.read<NotesProvider>().toggleFavorite(note.id);
                },
                child: Text(note.isFavorite ? 'unlike'.tr(context) : 'like'.tr(context)),
              ),
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  context.read<NotesProvider>().togglePin(note.id);
                },
                child: Text(note.isPinned ? 'unpin'.tr(context) : 'pin'.tr(context)),
              ),
              CupertinoActionSheetAction(
                onPressed: () {
                  Navigator.pop(context);
                  context.read<NotesProvider>().toggleArchive(note.id);
                },
                child: Text('archive'.tr(context)),
              ),
            ],
            cancelButton: CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.pop(context);
                context.read<NotesProvider>().removeNote(note.id);
              },
              child: Text('delete'.tr(context)),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: note.isPinned ? CupertinoColors.systemYellow.withOpacity(0.1) : AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CupertinoColors.systemGrey6),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    note.title.isNotEmpty ? note.title : 'noTitle'.tr(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                if (note.isFavorite)
                  const Icon(CupertinoIcons.heart_fill, size: 14, color: CupertinoColors.systemRed)
                else if (note.isPinned)
                  const Icon(CupertinoIcons.pin_fill, size: 14, color: CupertinoColors.systemOrange),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                note.isLocked ? '••••••••' : note.content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormatter.format(context, note.createdAt),
              style: const TextStyle(
                fontSize: 11,
                color: CupertinoColors.systemGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
