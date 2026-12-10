import 'package:demo_trading/core/services/sqlite/tables/holding_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/order_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/user_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/watchlist_group_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/watchlist_item_table.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqliteService {
  SqliteService._(this._database);

  static const _dbName = 'demo_trading.db';
  static const _dbVersion = 2;

  final Database _database;

  Database get database => _database;

  static Future<SqliteService> open() async {
    final dbPath = await getDatabasesPath();
    final database = await openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onDowngrade: onDatabaseDowngradeDelete,
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedStocksIfEmpty(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createSchema(db);
        await _seedStocksIfEmpty(db);
      },
      onOpen: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await _createSchema(db);
        await _seedStocksIfEmpty(db);
      },
    );
    return SqliteService._(database);
  }

  static Future<void> _createSchema(Database db) async {
    await db.execute(UserTable.createSql);
    await db.execute(StockTable.createSql);
    await db.execute(WatchlistGroupTable.createSql);
    await db.execute(WatchlistItemTable.createSql);
    await db.execute(HoldingTable.createSql);
    await db.execute(OrderTable.createSql);
  }

  static Future<void> _seedStocksIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM ${StockTable.name}'),
    );
    if (count != null && count > 0) {
      return;
    }
    await db.execute(StockTable.seedSql);
  }

  Future<void> close() => _database.close();
}
