abstract final class UserTable {
  static const name = 'users';

  static const id = 'id';
  static const firstName = 'first_name';
  static const lastName = 'last_name';
  static const mobileNumber = 'mobile_number';
  static const email = 'email';
  static const walletBalance = 'wallet_balance';
  static const isActive = 'is_active';
  static const createdAt = 'created_at';
  static const updatedAt = 'updated_at';

  static const createSql =
      '''
CREATE TABLE IF NOT EXISTS $name (
  $id INTEGER PRIMARY KEY AUTOINCREMENT,
  $firstName TEXT NOT NULL,
  $lastName TEXT,
  $mobileNumber TEXT NOT NULL UNIQUE,
  $email TEXT,
  $walletBalance REAL NOT NULL DEFAULT 50000,
  $isActive INTEGER NOT NULL DEFAULT 1,
  $createdAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  $updatedAt TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
)
''';
}
