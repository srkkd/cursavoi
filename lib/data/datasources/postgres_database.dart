import 'package:flutter/foundation.dart';
import 'package:postgres/postgres.dart';
import '../../domain/entities/note.dart';

class PostgresDatabaseService {
  late Connection _connection;
  bool _isConnected = false;

  Future<void> connect() async {
    if (_isConnected) return;

    if (kIsWeb) {
      throw UnsupportedError('Direct PostgreSQL connections are not supported on Flutter Web');
    }

    // Read connection params from --dart-define or use defaults
    final host = const String.fromEnvironment('DB_HOST', defaultValue: 'localhost');
    final portStr = const String.fromEnvironment('DB_PORT', defaultValue: '5432');
    final database = const String.fromEnvironment('DB_NAME', defaultValue: 'notes_app');
    final username = const String.fromEnvironment('DB_USER', defaultValue: 'postgres');
    final passwordEnv = const String.fromEnvironment('DB_PASSWORD', defaultValue: '');
    final port = int.tryParse(portStr) ?? 5432;

    // Prefer provided password; fallback to existing candidates
    final passwords = passwordEnv.isNotEmpty ? [passwordEnv] : ['sisembaev7', 'Sisembaev7'];

    for (final password in passwords) {
      try {
        print('🔌 Attempting to connect to PostgreSQL with password: $password ...');
        _connection = await Connection.open(
          Endpoint(
            host: host,
            port: port,
            database: database,
            username: username,
            password: password,
          ),
          settings: ConnectionSettings(sslMode: SslMode.disable),
        );
        _isConnected = true;
        print('✅ Connected to PostgreSQL successfully!');
        await _initSchema();
        return; // Success, exit
      } catch (e) {
        print('⚠️ Failed with password $password: $e');
        if (password == passwords.last) {
           print('❌ All password attempts failed.');
           // Use rethrow to bubble up error to Provider
           throw Exception('Could not connect to Database. Check pgAdmin is running and password is correct.');
        }
      }
    }
  }

  Future<void> _initSchema() async {
    // Idempotent schema initialization
    await _connection.execute(
      r'''CREATE TABLE IF NOT EXISTS notes (
    id UUID PRIMARY KEY,
    title TEXT,
    content TEXT,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_archived BOOLEAN DEFAULT FALSE,
    is_favorite BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    modified_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);''');

    await _connection.execute(
      r'''CREATE TABLE IF NOT EXISTS tags (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);''');

    await _connection.execute(
      r'''CREATE TABLE IF NOT EXISTS note_tags (
    note_id UUID REFERENCES notes(id) ON DELETE CASCADE,
    tag_id INT REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (note_id, tag_id)
);''');

    await _connection.execute(
      r'''CREATE INDEX IF NOT EXISTS idx_notes_created_at ON notes(created_at);''');

    // Extend schema for per-note lock
    await _connection.execute(
      r"""ALTER TABLE notes ADD COLUMN IF NOT EXISTS is_locked BOOLEAN DEFAULT FALSE;"""
    );
    await _connection.execute(
      r"""ALTER TABLE notes ADD COLUMN IF NOT EXISTS password_hash TEXT;"""
    );
    await _connection.execute(
      r"""ALTER TABLE notes ADD COLUMN IF NOT EXISTS password_hint TEXT;"""
    );
  }

  Future<List<Note>> getAllNotes(String Function(String) decryptor) async {
    await connect();
    // Fetch notes (explicit columns to ensure positions)
    final result = await _connection.execute(
      'SELECT id, title, content, is_pinned, is_archived, is_favorite, is_deleted, created_at, modified_at, is_locked, password_hash, password_hint FROM notes ORDER BY modified_at DESC'
    );
    print('📥 Loaded notes count: ${result.length}');
    
    // Fetch tags for all notes (simple approach: fetch all tags and map, or fetch per note)
    // Better: Fetch tags with join or separate query. 
    // Let's do separate query for simplicity in mapping.
    
    // Efficient: Fetch all note_tags + tags
    // SELECT nt.note_id, t.name FROM note_tags nt JOIN tags t ON nt.tag_id = t.id
    
    final tagResult = await _connection.execute(
      'SELECT nt.note_id, t.name FROM note_tags nt JOIN tags t ON nt.tag_id = t.id'
    );
    
    Map<String, List<String>> noteTagsMap = {};
    for (final row in tagResult) {
      final noteId = row[0] as String; // UUID returns as string usually in Dart postgres driver? Or separate type?
      // Check type: row[0] might be just String or UuidValue depending on driver version. 
      // V3 returns generic types.
      final tagName = row[1] as String;
      
      noteTagsMap.putIfAbsent(noteId.toString(), () => []).add(tagName);
    }

    return result.map((row) {
      final id = row[0].toString();
      final title = (row[1] ?? '') as String;
      final encryptedContent = (row[2] ?? '') as String;
      final isPinned = (row[3] ?? false) as bool;
      final isArchived = (row[4] ?? false) as bool;
      final isFavorite = (row[5] ?? false) as bool;
      final isDeleted = (row[6] ?? false) as bool;
      final createdAt = row[7] as DateTime;
      final isLocked = (row[9] ?? false) as bool;
      final passwordHash = (row[10] ?? '') as String;
      final passwordHint = (row[11] ?? '') as String;

      return Note(
        id: id,
        title: title,
        content: decryptor(encryptedContent),
        createdAt: createdAt,
        isPinned: isPinned,
        isArchived: isArchived,
        isFavorite: isFavorite,
        isDeleted: isDeleted,
        tags: noteTagsMap[id] ?? [],
        isLocked: isLocked,
        passwordHash: passwordHash,
        passwordHint: passwordHint,
      );
    }).toList();
  }

  Future<void> saveNote(Note note, String Function(String) encryptor) async {
    await connect();
    
    // Upsert Note
    print('💾 Saving note ${note.id} title="${note.title}" tags=${note.tags}');
    await _connection.execute(
      r'INSERT INTO notes (id, title, content, is_pinned, is_archived, is_favorite, is_deleted, created_at, modified_at, is_locked, password_hash, password_hint) '
      r'VALUES ($1, $2, $3, $4, $5, $6, $7, $8, NOW(), $9, $10, $11) '
      r'ON CONFLICT (id) DO UPDATE SET '
      r'title = EXCLUDED.title, content = EXCLUDED.content, is_pinned = EXCLUDED.is_pinned, '
      r'is_archived = EXCLUDED.is_archived, is_favorite = EXCLUDED.is_favorite, '
      r'is_deleted = EXCLUDED.is_deleted, is_locked = EXCLUDED.is_locked, password_hash = EXCLUDED.password_hash, password_hint = EXCLUDED.password_hint, '
      r'modified_at = NOW()',
      parameters: [
        note.id,
        note.title,
        encryptor(note.content), // Encrypt
        note.isPinned,
        note.isArchived,
        note.isFavorite,
        note.isDeleted,
        note.createdAt,
        note.isLocked,
        note.passwordHash,
        note.passwordHint,
      ]
    );

    // Handle Tags
    // 1. Clear existing tags for this note
    await _connection.execute(
      r'DELETE FROM note_tags WHERE note_id = $1',
      parameters: [note.id]
    );

    // 2. Insert tags
    if (note.tags.isNotEmpty) {
      for (final tag in note.tags) {
        // Ensure tag exists
        // INSERT ON CONFLICT DO NOTHING returns nothing, need separate select or RETURNING?
        // Simple: Try Insert, ignore conflict, then Select ID.
        // Or:
        // WITH t AS (INSERT INTO tags (name) VALUES ($1) ON CONFLICT (name) DO UPDATE SET name=EXCLUDED.name RETURNING id)
        // SELECT id FROM t UNION SELECT id FROM tags WHERE name=$1
        
        final result = await _connection.execute(
           r'WITH ins AS (INSERT INTO tags (name) VALUES ($1) ON CONFLICT (name) DO NOTHING RETURNING id) '
           r'SELECT id FROM ins UNION ALL SELECT id FROM tags WHERE name = $1 LIMIT 1',
           parameters: [tag]
        );
        
        final tagId = result.first[0];
        
        await _connection.execute(
          r'INSERT INTO note_tags (note_id, tag_id) VALUES ($1, $2)',
          parameters: [note.id, tagId]
        );
      }
    }
    print('✅ Saved note ${note.id}');
  }

  Future<void> deleteNote(String id) async {
    await connect();
    await _connection.execute(r'DELETE FROM notes WHERE id = $1', parameters: [id]);
  }
}
