abstract final class StockTable {
  static const name = 'stocks';

  static const id = 'id';
  static const symbol = 'symbol';
  static const companyName = 'company_name';
  static const currentPricePaise = 'current_price_paise';
  static const isActive = 'is_active';
  static const createdAt = 'created_at';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $symbol TEXT NOT NULL UNIQUE,
  $companyName TEXT NOT NULL,
  $currentPricePaise INTEGER NOT NULL DEFAULT 0,
  $isActive INTEGER NOT NULL DEFAULT 1,
  $createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
)
''';

  static const seedSql =
      '''
INSERT OR IGNORE INTO $name ($symbol, $companyName, $currentPricePaise, $isActive)
VALUES
  ('RELIANCE', 'Reliance Industries Ltd', 128550, 1),
  ('TCS', 'Tata Consultancy Services Ltd', 412000, 1),
  ('INFY', 'Infosys Ltd', 185625, 1),
  ('HDFCBANK', 'HDFC Bank Ltd', 174280, 1),
  ('ICICIBANK', 'ICICI Bank Ltd', 128840, 1),
  ('SBIN', 'State Bank of India', 82560, 1),
  ('ITC', 'ITC Ltd', 46815, 1),
  ('LT', 'Larsen and Toubro Ltd', 362500, 1),
  ('BHARTIARTL', 'Bharti Airtel Ltd', 164890, 1),
  ('AXISBANK', 'Axis Bank Ltd', 112435, 1)
''';
}
