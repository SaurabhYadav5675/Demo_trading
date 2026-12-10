abstract final class HoldingTable {
  static const name = 'holdings';

  static const id = 'id';
  static const userId = 'user_id';
  static const stockId = 'stock_id';
  static const quantity = 'quantity';
  static const averageBuyPricePaise = 'average_buy_price_paise';
  static const totalInvestmentPaise = 'total_investment_paise';
  static const createdAt = 'created_at';
  static const updatedAt = 'updated_at';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $userId INTEGER NOT NULL,
  $stockId INTEGER NOT NULL,
  $quantity INTEGER NOT NULL DEFAULT 0,
  $averageBuyPricePaise INTEGER NOT NULL DEFAULT 0,
  $totalInvestmentPaise INTEGER NOT NULL DEFAULT 0,
  $createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  $updatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ($userId) REFERENCES users(id),
  FOREIGN KEY ($stockId) REFERENCES stocks(id),
  UNIQUE($userId, $stockId),
  CHECK($quantity >= 0),
  CHECK($averageBuyPricePaise >= 0),
  CHECK($totalInvestmentPaise >= 0)
)
''';
}
