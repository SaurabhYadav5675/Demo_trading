import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/watchlist_group_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/watchlist_item_table.dart';
import 'package:demo_trading/features/watchlist/data/models/watchlist_model.dart';
import 'package:sqflite/sqflite.dart';

class WatchlistLocalDataSource {
  const WatchlistLocalDataSource(this._sqlite);

  final SqliteService _sqlite;

  Future<List<WatchlistModel>> getByUser(int userId) async {
    final groups = await _sqlite.database.query(
      WatchlistGroupTable.name,
      where: '${WatchlistGroupTable.userId} = ?',
      whereArgs: [userId],
      orderBy:
          '${WatchlistGroupTable.sortOrder} ASC, ${WatchlistGroupTable.id} ASC',
    );
    final result = <WatchlistModel>[];
    for (final group in groups) {
      final groupId = group[WatchlistGroupTable.id] as int;
      result.add(await _modelForGroup(groupId, group[WatchlistGroupTable.groupName] as String? ?? ''));
    }
    return result;
  }

  Future<WatchlistModel> addToNamedGroup({
    required int userId,
    required String name,
    required List<String> symbols,
  }) async {
    final trimmed = name.trim();
    return _sqlite.database.transaction((txn) async {
      var id = await _findGroupIdByName(txn, userId, trimmed);
      if (id == null) {
        id = await txn.insert(WatchlistGroupTable.name, {
          WatchlistGroupTable.userId: userId,
          WatchlistGroupTable.groupName: trimmed,
          WatchlistGroupTable.sortOrder: await _nextGroupOrder(txn, userId),
        });
      } else {
        await txn.update(
          WatchlistGroupTable.name,
          {WatchlistGroupTable.updatedAt: DateTime.now().toIso8601String()},
          where: '${WatchlistGroupTable.id} = ?',
          whereArgs: [id],
        );
      }
      await _appendItems(txn, groupId: id, symbols: symbols);
      return _modelForGroupTxn(txn, id, trimmed);
    });
  }

  Future<WatchlistModel> updateGroup({
    required int userId,
    required int groupId,
    required String name,
    required List<String> symbols,
  }) async {
    final trimmed = name.trim();
    return _sqlite.database.transaction((txn) async {
      final existing = await _findGroupIdByName(txn, userId, trimmed);
      var targetId = groupId;
      if (existing != null && existing != groupId) {
        await _appendItems(txn, groupId: existing, symbols: symbols);
        await txn.delete(
          WatchlistGroupTable.name,
          where: '${WatchlistGroupTable.id} = ?',
          whereArgs: [groupId],
        );
        targetId = existing;
      } else {
        await txn.update(
          WatchlistGroupTable.name,
          {
            WatchlistGroupTable.groupName: trimmed,
            WatchlistGroupTable.updatedAt: DateTime.now().toIso8601String(),
          },
          where: '${WatchlistGroupTable.id} = ?',
          whereArgs: [groupId],
        );
        await _replaceItems(txn, groupId: groupId, symbols: symbols);
      }
      return _modelForGroupTxn(txn, targetId, trimmed);
    });
  }

  Future<void> deleteGroup(int groupId) async {
    await _sqlite.database.delete(
      WatchlistGroupTable.name,
      where: '${WatchlistGroupTable.id} = ?',
      whereArgs: [groupId],
    );
  }

  Future<void> removeSymbol({
    required int groupId,
    required String symbol,
  }) async {
    final stockId = await _stockIdOf(symbol);
    if (stockId == null) {
      return;
    }
    await _sqlite.database.delete(
      WatchlistItemTable.name,
      where:
          '${WatchlistItemTable.groupId} = ? AND ${WatchlistItemTable.stockId} = ?',
      whereArgs: [groupId, stockId],
    );
  }

  Future<void> reorderSymbols({
    required int groupId,
    required List<String> symbols,
  }) async {
    await _sqlite.database.transaction((txn) async {
      await _replaceItems(txn, groupId: groupId, symbols: symbols);
    });
  }

  Future<WatchlistModel> _modelForGroup(int groupId, String name) async {
    final items = await _sqlite.database.rawQuery(
      '''
SELECT s.${StockTable.symbol} AS symbol
FROM ${WatchlistItemTable.name} i
INNER JOIN ${StockTable.name} s ON s.${StockTable.id} = i.${WatchlistItemTable.stockId}
WHERE i.${WatchlistItemTable.groupId} = ?
ORDER BY i.${WatchlistItemTable.sortOrder} ASC, i.${WatchlistItemTable.id} ASC
''',
      [groupId],
    );
    return WatchlistModel(
      id: '$groupId',
      name: name,
      symbols: [
        for (final item in items)
          if ((item['symbol'] as String?)?.isNotEmpty == true)
            item['symbol'] as String,
      ],
    );
  }

  Future<WatchlistModel> _modelForGroupTxn(
    Transaction txn,
    int groupId,
    String name,
  ) async {
    final items = await txn.rawQuery(
      '''
SELECT s.${StockTable.symbol} AS symbol
FROM ${WatchlistItemTable.name} i
INNER JOIN ${StockTable.name} s ON s.${StockTable.id} = i.${WatchlistItemTable.stockId}
WHERE i.${WatchlistItemTable.groupId} = ?
ORDER BY i.${WatchlistItemTable.sortOrder} ASC, i.${WatchlistItemTable.id} ASC
''',
      [groupId],
    );
    return WatchlistModel(
      id: '$groupId',
      name: name,
      symbols: [
        for (final item in items)
          if ((item['symbol'] as String?)?.isNotEmpty == true)
            item['symbol'] as String,
      ],
    );
  }

  Future<int?> _findGroupIdByName(
    DatabaseExecutor txn,
    int userId,
    String name,
  ) async {
    final rows = await txn.query(
      WatchlistGroupTable.name,
      columns: [WatchlistGroupTable.id],
      where:
          '${WatchlistGroupTable.userId} = ? AND ${WatchlistGroupTable.groupName} = ? COLLATE NOCASE',
      whereArgs: [userId, name],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first[WatchlistGroupTable.id] as int?;
  }

  Future<int> _nextGroupOrder(DatabaseExecutor txn, int userId) async {
    return Sqflite.firstIntValue(
          await txn.rawQuery(
            '''
SELECT COALESCE(MAX(${WatchlistGroupTable.sortOrder}), 0) + 1
FROM ${WatchlistGroupTable.name}
WHERE ${WatchlistGroupTable.userId} = ?
''',
            [userId],
          ),
        ) ??
        1;
  }

  Future<void> _appendItems(
    Transaction txn, {
    required int groupId,
    required List<String> symbols,
  }) async {
    final nextOrder =
        Sqflite.firstIntValue(
          await txn.rawQuery(
            '''
SELECT COALESCE(MAX(${WatchlistItemTable.sortOrder}), 0)
FROM ${WatchlistItemTable.name}
WHERE ${WatchlistItemTable.groupId} = ?
''',
            [groupId],
          ),
        ) ??
        0;
    var order = nextOrder;
    for (final symbol in symbols) {
      final stockId = await _stockIdOf(symbol, txn: txn);
      if (stockId == null) {
        continue;
      }
      order += 1;
      await txn.insert(WatchlistItemTable.name, {
        WatchlistItemTable.groupId: groupId,
        WatchlistItemTable.stockId: stockId,
        WatchlistItemTable.sortOrder: order,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  Future<void> _replaceItems(
    Transaction txn, {
    required int groupId,
    required List<String> symbols,
  }) async {
    await txn.delete(
      WatchlistItemTable.name,
      where: '${WatchlistItemTable.groupId} = ?',
      whereArgs: [groupId],
    );
    var order = 1;
    for (final symbol in symbols) {
      final stockId = await _stockIdOf(symbol, txn: txn);
      if (stockId == null) {
        continue;
      }
      await txn.insert(WatchlistItemTable.name, {
        WatchlistItemTable.groupId: groupId,
        WatchlistItemTable.stockId: stockId,
        WatchlistItemTable.sortOrder: order,
      });
      order += 1;
    }
  }

  Future<int?> _stockIdOf(String symbol, {DatabaseExecutor? txn}) async {
    final db = txn ?? _sqlite.database;
    final rows = await db.query(
      StockTable.name,
      columns: [StockTable.id],
      where: '${StockTable.symbol} = ?',
      whereArgs: [symbol],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return rows.first[StockTable.id] as int?;
  }
}
