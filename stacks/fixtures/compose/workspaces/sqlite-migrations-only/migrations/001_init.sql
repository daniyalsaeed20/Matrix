-- Fixture migration for PKG-SQL migrations detect (Compose only).
CREATE TABLE IF NOT EXISTS m4trix_fixture (
  id INTEGER PRIMARY KEY NOT NULL,
  note TEXT NOT NULL
);
