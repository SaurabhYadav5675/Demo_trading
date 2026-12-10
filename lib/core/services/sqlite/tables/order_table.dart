abstract final class OrderTable {
  static const name = 'orders';

  static const id = 'id';
  static const userId = 'user_id';
  static const stockId = 'stock_id';
  static const orderType = 'order_type';
  static const quantity = 'quantity';
  static const orderPricePaise = 'order_price_paise';
  static const totalAmountPaise = 'total_amount_paise';
  static const orderStatus = 'order_status';
  static const createdAt = 'created_at';
  static const updatedAt = 'updated_at';

  static const typeBuy = 'BUY';
  static const typeSell = 'SELL';
  static const statusPending = 'PENDING';
  static const statusCompleted = 'COMPLETED';
  static const statusCancelled = 'CANCELLED';
  static const statusRejected = 'REJECTED';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $userId INTEGER NOT NULL,
  $stockId INTEGER NOT NULL,
  $orderType TEXT NOT NULL,
  $quantity INTEGER NOT NULL,
  $orderPricePaise INTEGER NOT NULL,
  $totalAmountPaise INTEGER NOT NULL,
  $orderStatus TEXT NOT NULL DEFAULT '$statusCompleted',
  $createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  $updatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY ($userId) REFERENCES users(id),
  FOREIGN KEY ($stockId) REFERENCES stocks(id),
  CHECK($orderType IN ('$typeBuy', '$typeSell')),
  CHECK($orderStatus IN (
    '$statusPending',
    '$statusCompleted',
    '$statusCancelled',
    '$statusRejected'
  )),
  CHECK($quantity > 0),
  CHECK($orderPricePaise >= 0),
  CHECK($totalAmountPaise >= 0)
)
''';
}
