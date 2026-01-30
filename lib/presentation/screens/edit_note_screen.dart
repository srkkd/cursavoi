import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:crypto/crypto.dart' as crypto;
import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/entities/note.dart';
import '../providers/notes_provider.dart';
import '../../core/localization/app_localizations.dart';

class EditNoteScreen extends StatefulWidget {
  final Note note;

  const EditNoteScreen({super.key, required this.note});

  @override
  State<EditNoteScreen> createState() => _EditNoteScreenState();
}

class _EditNoteScreenState extends State<EditNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late String _currentId;
  late DateTime _createdAt;
  bool _isNew = true;
  Timer? _debounce;

  List<String> _tags = [];
  String _tagInput = '';
  late TextEditingController _tagController;
  bool _isLocked = false;
  String _passwordHash = '';
  String _passwordHint = '';
  bool _unlockedForSession = false;

  @override
  void initState() {
    super.initState();
    _currentId = widget.note.id.isEmpty ? const Uuid().v4() : widget.note.id;
    _createdAt = widget.note.id.isEmpty ? DateTime.now() : widget.note.createdAt;
    _isNew = widget.note.id.isEmpty;
    _tags = List.from(widget.note.tags);
    _isLocked = widget.note.isLocked;
    _passwordHash = widget.note.passwordHash;
    _passwordHint = widget.note.passwordHint;

    _titleController = TextEditingController(text: widget.note.title);
    _contentController = TextEditingController(text: _isLocked ? '' : widget.note.content);
    _tagController = TextEditingController();
    
    // Autosave & Stats listener
    _contentController.addListener(_onTextChanged);
    _titleController.addListener(_onTextChanged);

    if (_isLocked) {
      Future.microtask(() => _promptUnlockIfNeeded());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _contentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    // Update stats UI
    setState(() {});
    
    // Debounce save
    if (_isLocked && !_unlockedForSession) return; // do not autosave while locked
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 1000), () {
      _saveNote();
    });
  }
  
  void _addTag() {
    final tag = _tagController.text.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
      HapticFeedback.lightImpact();
      _saveNote();
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
    HapticFeedback.selectionClick();
    _saveNote();
  }

  Future<void> _saveNote() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty && !_isNew) {
       // logic handled in exit usually, but if user deletes everything and autosave runs, 
       // maybe we shouldn't delete immediately? Let's keep it until explicit delete or exit.
       return;
    }
    
    // Don't save empty new notes automatically
    if (title.isEmpty && content.isEmpty && _isNew) return;

    final updatedNote = Note(
      id: _currentId,
      title: title,
      content: content,
      createdAt: _isNew ? DateTime.now() : _createdAt,
      isPinned: widget.note.isPinned, 
      isArchived: widget.note.isArchived,
      tags: _tags,
      isLocked: _isLocked,
      passwordHash: _passwordHash,
      passwordHint: _passwordHint,
    );

    await context.read<NotesProvider>().addOrUpdateNote(updatedNote);
    if (_isNew) {
      _isNew = false; // Once saved, it's no longer 'new' in session
    }
  }

  void _handleDone() {
    HapticFeedback.mediumImpact();
    // Immediate save check
    _debounce?.cancel();
    if (_isLocked && !_unlockedForSession) {
      _promptUnlockIfNeeded();
      return;
    }
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty && _isNew) {
       Navigator.pop(context);
       return;
    }

    if (title.isEmpty && content.isEmpty && !_isNew) {
        HapticFeedback.heavyImpact();
        showCupertinoDialog(
         context: context, 
         builder: (ctx) => CupertinoAlertDialog(
           title: Text('deleteNote'.tr(context)),
           content: Text('confirmDelete'.tr(context)),
           actions: [
             CupertinoDialogAction(
               isDestructiveAction: true,
               onPressed: () {
                 context.read<NotesProvider>().removeNote(_currentId);
                 Navigator.pop(ctx); 
                 Navigator.pop(context); 
               },
               child: Text('delete'.tr(context)),
             ),
             CupertinoDialogAction(
               isDefaultAction: true,
               onPressed: () => Navigator.pop(ctx),
               child: Text('cancel'.tr(context)),
             ),
           ],
         )
       );
       return;
    }

    _saveNote();
    Navigator.pop(context);
  }

  Future<void> _promptUnlockIfNeeded() async {
    if (!_isLocked || _unlockedForSession) return;
    String input = '';
    await showCupertinoDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text('enterPassword'.tr(context)),
        content: Column(
          children: [
            if (_passwordHint.isNotEmpty) Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('${'passwordHint'.tr(context)}: $_passwordHint'),
            ),
            const SizedBox(height: 8),
            CupertinoTextField(
              placeholder: 'password'.tr(context),
              obscureText: true,
              onChanged: (v) => input = v,
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(ctx);
            },
            child: Text('cancel'.tr(context)),
          ),
          CupertinoDialogAction(
            onPressed: () {
              Navigator.pop(ctx, true);
            },
            child: Text('unlock'.tr(context)),
          ),
        ],
      ),
    ).then((proceed) {
      if (proceed == true) {
        final hash = crypto.sha256.convert(utf8.encode(input)).toString();
        if (_passwordHash.isEmpty || _passwordHash == hash) {
          _unlockedForSession = true;
          if (_contentController.text.isEmpty) {
            _contentController.text = widget.note.content;
          }
          setState(() {});
        } else {
          showCupertinoDialog(
            context: context,
            builder: (ctx) => CupertinoAlertDialog(
              title: Text('incorrectPassword'.tr(context)),
              actions: [
                CupertinoDialogAction(
                  isDefaultAction: true,
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } else {
        Navigator.pop(context);
      }
    });
  }

  Future<void> _toggleLock() async {
    if (_isLocked) {
      // Require password to unlock
      await _promptUnlockIfNeeded();
      if (!_unlockedForSession) return;
      setState(() {
        _isLocked = false;
        _passwordHash = '';
        _passwordHint = '';
      });
      await _saveNote();
    } else {
      String pwd = '';
      String hint = '';
      await showCupertinoDialog(
        context: context,
        builder: (ctx) => CupertinoAlertDialog(
          title: Text('setPassword'.tr(context)),
          content: Column(
            children: [
              CupertinoTextField(
                placeholder: 'password'.tr(context),
                obscureText: true,
                onChanged: (v) => pwd = v,
              ),
              const SizedBox(height: 8),
              CupertinoTextField(
                placeholder: 'passwordHint'.tr(context),
                onChanged: (v) => hint = v,
              ),
            ],
          ),
          actions: [
            CupertinoDialogAction(
              child: Text('cancel'.tr(context)),
              onPressed: () => Navigator.pop(ctx),
            ),
            CupertinoDialogAction(
              isDefaultAction: true,
              child: Text('save'.tr(context)),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ).then((ok) async {
        if (ok == true && pwd.isNotEmpty) {
          setState(() {
            _isLocked = true;
            _passwordHash = crypto.sha256.convert(utf8.encode(pwd)).toString();
            _passwordHint = hint;
          });
          await _saveNote();
        }
      });
    }
  }

  void _shareNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    if (_isLocked && !_unlockedForSession) {
      _promptUnlockIfNeeded();
      return;
    }
    if (title.isEmpty && content.isEmpty) return;
    
    final textToShare = "$title\n\n$content".trim();
    Share.share(textToShare);
  }

  @override
  Widget build(BuildContext context) {
    final wordCount = _contentController.text.trim().isEmpty ? 0 : _contentController.text.trim().split(RegExp(r'\s+')).length;
    final charCount = _contentController.text.length;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: Text(_isNew ? 'newNote'.tr(context) : 'editNote'.tr(context)),
        previousPageTitle: 'title'.tr(context),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _toggleLock,
              child: Icon(
                _isLocked ? CupertinoIcons.lock_fill : CupertinoIcons.lock_open,
                size: 22,
                color: AppTheme.notesYellow,
              ),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _shareNote,
              child: const Icon(CupertinoIcons.share, size: 24, color: AppTheme.notesYellow),
            ),
            const SizedBox(width: 8),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _handleDone,
              child: Text('done'.tr(context), style: const TextStyle(color: AppTheme.notesYellow, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: CupertinoTextField(
                controller: _titleController,
                placeholder: 'noteTitle'.tr(context),
                placeholderStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: CupertinoColors.systemGrey3,
                ),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: AppTheme.textPrimary,
                ),
                decoration: null,
                maxLength: 50,
              ),
            ),
            // Tags Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  const Icon(CupertinoIcons.tag, size: 20, color: CupertinoColors.systemGrey),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Expanded(
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: _tags.map((tag) => Padding(
                                padding: const EdgeInsets.only(right: 8.0, top: 4, bottom: 4),
                                child: GestureDetector(
                                  onTap: () => _removeTag(tag),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppTheme.notesYellow.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(tag, style: const TextStyle(color: AppTheme.notesYellow, fontSize: 13)),
                                        const SizedBox(width: 4),
                                        const Icon(CupertinoIcons.clear_thick, size: 10, color: AppTheme.notesYellow),
                                      ],
                                    ),
                                  ),
                                ),
                              )).toList(),
                            ),
                          ),
                          Container(
                            width: 120, // Explicit width
                            padding: const EdgeInsets.only(left: 8),
                            child: CupertinoTextField(
                                controller: _tagController,
                                placeholder: 'addTag'.tr(context),
                                decoration: null,
                                style: const TextStyle(fontSize: 14),
                                onSubmitted: (_) => _addTag(),
                                suffix: CupertinoButton(
                                  padding: EdgeInsets.zero,
                                  minSize: 0,
                                  onPressed: _addTag,
                                  child: const Icon(CupertinoIcons.add_circled, size: 20, color: AppTheme.notesYellow),
                                ),
                              ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
             Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              color: CupertinoColors.systemGrey5,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: CupertinoTextField(
                  controller: _contentController,
                  placeholder: 'typeSomething'.tr(context),
                  placeholderStyle: const TextStyle(fontSize: 17, color: CupertinoColors.systemGrey3),
                  style: const TextStyle(fontSize: 17, color: AppTheme.textPrimary, height: 1.5),
                  decoration: null,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),
            ),
            // Stats Bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: CupertinoColors.systemGrey6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$wordCount ${'words'.tr(context)}  |  $charCount ${'chars'.tr(context)}',
                    style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
