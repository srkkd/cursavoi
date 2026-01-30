import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/note.dart';
import '../providers/notes_provider.dart';
import '../screens/edit_note_screen.dart';
import '../../core/localization/app_localizations.dart';

class NoteListItem extends StatelessWidget {
  final Note note;
  final bool isReadOnly;

  const NoteListItem({
    super.key,
    required this.note,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    // If read-only (e.g., Trash), do not wrap with Dismissible here to avoid nested Dismissible
    if (isReadOnly) {
      return GestureDetector(
        onTap: null,
        child: Container(
          color: note.isPinned ? CupertinoColors.systemYellow.withOpacity(0.1) : AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: _highlightSearch(
                        context,
                        note.title.isNotEmpty ? note.title : 'noTitle'.tr(context),
                        TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.textPrimary,
                          fontFamily: 'System',
                        ),
                      ),
                    ),
                  ),
                  if (note.isFavorite)
                    const Padding(
                      padding: EdgeInsets.only(left: 6.0),
                      child: Icon(CupertinoIcons.heart_fill, size: 14, color: CupertinoColors.systemRed),
                    ),
                  if (note.isPinned)
                    const Padding(
                      padding: EdgeInsets.only(left: 6.0),
                      child: Icon(CupertinoIcons.pin_fill, size: 14, color: CupertinoColors.systemOrange),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormatter.format(context, note.createdAt),
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                       maxLines: 2,
                       overflow: TextOverflow.ellipsis,
                       text: _highlightSearch(
                         context,
                         note.isLocked ? '••••••••' : note.content.replaceAll('\n', ' ').trim(),
                         const TextStyle(
                          fontSize: 14,
                          color: CupertinoColors.systemGrey2,
                          height: 1.2,
                          fontFamily: 'System',
                        ),
                       ),
                    ),
                  ),
                ],
              ),
              if (note.tags.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: note.tags.map((tag) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemGrey6,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#$tag',
                          style: const TextStyle(fontSize: 11, color: CupertinoColors.systemBlue, fontWeight: FontWeight.w500),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                height: 0.5,
                margin: const EdgeInsets.only(left: 0),
                color: CupertinoColors.separator,
              ),
            ],
          ),
        ),
      );
    }

    // Determine haptic feedback based upon direction
    return Dismissible(
      key: Key(note.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          HapticFeedback.mediumImpact();
          context.read<NotesProvider>().togglePin(note.id);
          return false; // Don't dismiss, just toggle pin
        } else {
           HapticFeedback.heavyImpact();
           return true;
        }
      },
      onDismissed: (direction) {
        if (direction == DismissDirection.endToStart) {
          context.read<NotesProvider>().removeNote(note.id);
        }
      },
      background: Container(
        color: CupertinoColors.systemOrange,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20.0),
        child: Icon(
          note.isPinned ? CupertinoIcons.pin_slash_fill : CupertinoIcons.pin_fill,
          color: CupertinoColors.white,
        ),
      ),
      secondaryBackground: Container(
        color: AppTheme.destructive,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        child: const Icon(
          CupertinoIcons.delete,
          color: CupertinoColors.white,
        ),
      ),
      child: GestureDetector(
        onTap: isReadOnly
            ? null
            : () {
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => EditNoteScreen(note: note),
                  ),
                );
              },
        onLongPress: isReadOnly
            ? null
            : () {
          HapticFeedback.mediumImpact();
          showCupertinoModalPopup(
            context: context,
            builder: (BuildContext context) => CupertinoActionSheet(
              title: Text(note.title.isNotEmpty ? note.title : 'noTitle'.tr(context)),
              actions: <CupertinoActionSheetAction>[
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
                    context.read<NotesProvider>().toggleFavorite(note.id);
                  },
                  child: Text(note.isFavorite ? 'unlike'.tr(context) : 'like'.tr(context)),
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
                  Navigator.pop(context); // Close sheet
                  // Show delete confirmation or just delete? ActionSheet delete is usually explicit. 
                  // Let's show confirmation dialog to be safe or just delete if that's "Elite" speed.
                  // iOS Notes deletes immediately from list swipe, but unsure about menu.
                  // Let's delete and rely on potential "Undo" or just safety.
                  // Replicating swipe delete logic:
                  context.read<NotesProvider>().removeNote(note.id);
                },
                child: Text('delete'.tr(context)),
              ),
            ),
          );
        },
        child: Container(
          color: note.isPinned ? CupertinoColors.systemYellow.withOpacity(0.1) : AppTheme.surface,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: _highlightSearch(
                        context,
                        note.title.isNotEmpty ? note.title : 'noTitle'.tr(context),
                        TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16, 
                          color: AppTheme.textPrimary,
                          fontFamily: 'System', // Ensure default font family
                        ),
                      ),
                    ),
                  ),
                  if (note.isFavorite)
                    const Padding(
                      padding: EdgeInsets.only(left: 6.0),
                      child: Icon(CupertinoIcons.heart_fill, size: 14, color: CupertinoColors.systemRed),
                    ),
                  if (note.isPinned)
                    const Padding(
                      padding: EdgeInsets.only(left: 6.0),
                      child: Icon(CupertinoIcons.pin_fill, size: 14, color: CupertinoColors.systemOrange),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormatter.format(context, note.createdAt),
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey, 
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: RichText(
                       maxLines: 2,
                       overflow: TextOverflow.ellipsis,
                       text: _highlightSearch(
                         context,
                         note.isLocked ? '••••••••' : note.content.replaceAll('\n', ' ').trim(),
                         const TextStyle(
                          fontSize: 14,
                          color: CupertinoColors.systemGrey2,
                          height: 1.2,
                          fontFamily: 'System', 
                        ),
                       ),
                    ),
                  ),
                ],
              ),
              if (note.tags.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: note.tags.map((tag) => Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemGrey6,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '#$tag',
                          style: const TextStyle(fontSize: 11, color: CupertinoColors.systemBlue, fontWeight: FontWeight.w500),
                        ),
                      )).toList(),
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Container(
                height: 0.5, 
                margin: const EdgeInsets.only(left: 0), 
                color: CupertinoColors.separator, 
              ),
            ],
          ),
        ),
      ),
    );
  }
  TextSpan _highlightSearch(BuildContext context, String source, TextStyle baseStyle) {
    if (source.isEmpty) return TextSpan(text: '', style: baseStyle);
    final query = context.select<NotesProvider, String>((p) => p.searchQuery);
    if (query.isEmpty || !source.toLowerCase().contains(query.toLowerCase())) {
      return TextSpan(text: source, style: baseStyle);
    }
    
    final matches = RegExp(RegExp.escape(query), caseSensitive: false).allMatches(source);
    int lastMatchEnd = 0;
    final List<TextSpan> children = [];
    
    for (final match in matches) {
      if (match.start > lastMatchEnd) {
        children.add(TextSpan(
          text: source.substring(lastMatchEnd, match.start),
          style: baseStyle,
        ));
      }
      children.add(TextSpan(
        text: source.substring(match.start, match.end),
        style: baseStyle.copyWith(
          backgroundColor: CupertinoColors.systemYellow.withOpacity(0.4),
          color: CupertinoColors.black, // Ensure contrast
        ),
      ));
      lastMatchEnd = match.end;
    }
    
    if (lastMatchEnd < source.length) {
      children.add(TextSpan(
        text: source.substring(lastMatchEnd),
        style: baseStyle,
      ));
    }
    
    return TextSpan(children: children);
  }
}
