import '../../domain/entities/note.dart';

class NoteModel extends Note {
  NoteModel({
    required String id,
    required String title,
    required String content,
    required DateTime createdAt,
    bool isPinned = false,
    bool isArchived = false,
    bool isFavorite = false,
    bool isDeleted = false,
    List<String> tags = const [],
  }) : super(
          id: id,
          title: title,
          content: content,
          createdAt: createdAt,
          isPinned: isPinned,
          isArchived: isArchived,
          isFavorite: isFavorite,
          isDeleted: isDeleted,
          tags: tags,
        );

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      isPinned: json['isPinned'] == true,
      isArchived: json['isArchived'] == true,
      isFavorite: json['isFavorite'] == true,
      isDeleted: json['isDeleted'] == true,
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isPinned': isPinned,
      'isArchived': isArchived,
      'isFavorite': isFavorite,
      'isDeleted': isDeleted,
      'tags': tags,
    };
  }

  factory NoteModel.fromEntity(Note note) {
    return NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      isPinned: note.isPinned,
      isArchived: note.isArchived,
      isFavorite: note.isFavorite,
      isDeleted: note.isDeleted,
      tags: note.tags,
    );
  }
}
