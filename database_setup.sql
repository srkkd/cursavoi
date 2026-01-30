-- Database: notes_app
-- Create a database named 'notes_app' in pgAdmin first if it doesn't exist.
-- Then right click on 'notes_app' -> Query Tool -> User this script -> Run (F5).

-- 1. Table: Notes
CREATE TABLE IF NOT EXISTS notes (
    id UUID PRIMARY KEY,
    title TEXT,
    content TEXT, -- Encrypted content
    is_pinned BOOLEAN DEFAULT FALSE,
    is_archived BOOLEAN DEFAULT FALSE,
    is_favorite BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    modified_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- 2. Table: Tags
CREATE TABLE IF NOT EXISTS tags (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL
);

-- 3. Table: Note_Tags (Many-to-Many Relationship)
CREATE TABLE IF NOT EXISTS note_tags (
    note_id UUID REFERENCES notes(id) ON DELETE CASCADE,
    tag_id INT REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (note_id, tag_id)
);

-- Index for sorting performance
CREATE INDEX IF NOT EXISTS idx_notes_created_at ON notes(created_at);
