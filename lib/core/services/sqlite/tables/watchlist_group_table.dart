abstract final class WatchlistGroupTable {
  static const name = 'watchlist_groups';

  static const id = 'id';
  static const userId = 'user_id';
  static const groupName = 'group_name';
  static const sortOrder = 'sort_order';
  static const createdAt = 'created_at';
  static const updatedAt = 'updated_at';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $userId INTEGER NOT NULL,
  $groupName TEXT NOT NULL COLLATE NOCASE,
  $sortOrder INTEGER NOT NULL DEFAULT 0,
  $createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  $updatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ($userId) REFERENCES users(id) ON DELETE CASCADE,
  UNIQUE($userId, $groupName)
)
''';
}
