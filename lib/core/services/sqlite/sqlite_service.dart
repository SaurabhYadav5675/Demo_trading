import 'package:demo_trading/core/services/sqlite/tables/user_table.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqliteService {
  SqliteService._(this._database);

  static const _dbName = 'demo_trading.db';
  static const _dbVersion = 1;

  final Database _database;

  Database get database => _database;

  static Future<SqliteService> open() async {
    final dbPath = await getDatabasesPath();
    final database = await openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onDowngrade: onDatabaseDowngradeDelete,
      onCreate: (db, version) async {
        await db.execute(UserTable.createSql);
      },
      onUpgrade: (db, oldVersion, newVersion) {

      },
      onOpen: (db) async {
        await db.execute(UserTable.createSql);
      },
    );
    return SqliteService._(database);
  }

  Future<void> close() => _database.close();
}
