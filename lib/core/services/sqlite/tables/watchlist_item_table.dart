abstract final class WatchlistItemTable {
  static const name = 'watchlist_items';

  static const id = 'id';
  static const groupId = 'group_id';
  static const stockId = 'stock_id';
  static const sortOrder = 'sort_order';
  static const addedAt = 'added_at';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $groupId INTEGER NOT NULL,
  $stockId INTEGER NOT NULL,
  $sortOrder INTEGER NOT NULL DEFAULT 0,
  $addedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ($groupId) REFERENCES watchlist_groups(id) ON DELETE CASCADE,
  FOREIGN KEY ($stockId) REFERENCES stocks(id) ON DELETE CASCADE,
  UNIQUE($groupId, $stockId)
)
''';
}
