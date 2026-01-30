class Note {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final bool isPinned;
  final bool isArchived;
  final bool isFavorite;
  final bool isDeleted;
  final List<String> tags;
  final bool isLocked;
  final String passwordHint;
  final String passwordHash;

  Note({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.isPinned = false,
    this.isArchived = false,
    this.isFavorite = false,
    this.isDeleted = false,
    this.tags = const [],
    this.isLocked = false,
    this.passwordHint = '',
    this.passwordHash = '',
  });

  // Empty note factory for convenience
  factory Note.empty() {
    return Note(
      id: '',
      title: '',
      content: '',
      createdAt: DateTime.now(),
      isPinned: false,
      isArchived: false,
      tags: [],
      isLocked: false,
      passwordHint: '',
      passwordHash: '',
    );
  }

  Note copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    bool? isPinned,
    bool? isArchived,
    bool? isFavorite,
    bool? isDeleted,
    List<String>? tags,
    bool? isLocked,
    String? passwordHint,
    String? passwordHash,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      isFavorite: isFavorite ?? this.isFavorite,
      isDeleted: isDeleted ?? this.isDeleted,
      tags: tags ?? this.tags,
      isLocked: isLocked ?? this.isLocked,
      passwordHint: passwordHint ?? this.passwordHint,
      passwordHash: passwordHash ?? this.passwordHash,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'isPinned': isPinned ? 1 : 0,
      'isArchived': isArchived ? 1 : 0,
      'tags': tags, // Will be serialized by JSON usually as list
      'isLocked': isLocked ? 1 : 0,
      'passwordHint': passwordHint,
      'passwordHash': passwordHash,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
      isPinned: (map['isPinned'] as int? ?? 0) == 1,
      isArchived: (map['isArchived'] as int? ?? 0) == 1,
      tags: List<String>.from(map['tags'] ?? []),
      isLocked: (map['isLocked'] as int? ?? 0) == 1,
      passwordHint: map['passwordHint'] ?? '',
      passwordHash: map['passwordHash'] ?? '',
    );
  }
}
