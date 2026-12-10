import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/services/sqlite/tables/holding_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/order_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/core/services/sqlite/tables/user_table.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';
import 'package:demo_trading/features/trading/domain/entities/trading_snapshot.dart';
import 'package:sqflite/sqflite.dart';

class TradingLocalDataSource {
  const TradingLocalDataSource(this._sqlite);

  final SqliteService _sqlite;

  Future<TradingSnapshot> load(int userId) async {
    final userRows = await _sqlite.database.query(
      UserTable.name,
      columns: [UserTable.walletBalance],
      where: '${UserTable.id} = ?',
      whereArgs: [userId],
      limit: 1,
    );
    final wallet = userRows.isEmpty
        ? 0.0
        : (userRows.first[UserTable.walletBalance] as num?)?.toDouble() ?? 0;
    return TradingSnapshot(
      walletRupees: wallet,
      holdings: await _holdings(userId),
      orders: await _orders(userId),
    );
  }

  Future<TradingSnapshot> placeFill({
    required int userId,
    required int stockId,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required int ltpPaise,
  }) async {
    final valuePaise = ltpPaise * quantity;
    final now = DateTime.now().toIso8601String();
    return _sqlite.database.transaction((txn) async {
      final userRows = await txn.query(
        UserTable.name,
        columns: [UserTable.walletBalance],
        where: '${UserTable.id} = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (userRows.isEmpty) {
        throw StateError('User not found');
      }
      final walletRupees =
          (userRows.first[UserTable.walletBalance] as num?)?.toDouble() ?? 0;
      final walletPaise = Money.fromRupees(walletRupees).paise;
      final nextWalletPaise = side == OrderSide.buy
          ? walletPaise - valuePaise
          : walletPaise + valuePaise;
      await txn.update(
        UserTable.name,
        {
          UserTable.walletBalance: Money(nextWalletPaise).rupees,
          UserTable.updatedAt: now,
        },
        where: '${UserTable.id} = ?',
        whereArgs: [userId],
      );

      await _applyHolding(
        txn,
        userId: userId,
        stockId: stockId,
        side: side,
        quantity: quantity,
        ltpPaise: ltpPaise,
        now: now,
      );

      await txn.insert(OrderTable.name, {
        OrderTable.userId: userId,
        OrderTable.stockId: stockId,
        OrderTable.orderType: side == OrderSide.buy
            ? OrderTable.typeBuy
            : OrderTable.typeSell,
        OrderTable.quantity: quantity,
        OrderTable.orderPricePaise: ltpPaise,
        OrderTable.totalAmountPaise: valuePaise,
        OrderTable.orderStatus: OrderTable.statusCompleted,
        OrderTable.createdAt: now,
        OrderTable.updatedAt: now,
      });

      return TradingSnapshot(
        walletRupees: Money(nextWalletPaise).rupees,
        holdings: await _holdings(userId, txn: txn),
        orders: await _orders(userId, txn: txn),
      );
    });
  }

  Future<void> _applyHolding(
    Transaction txn, {
    required int userId,
    required int stockId,
    required OrderSide side,
    required int quantity,
    required int ltpPaise,
    required String now,
  }) async {
    final rows = await txn.query(
      HoldingTable.name,
      where: '${HoldingTable.userId} = ? AND ${HoldingTable.stockId} = ?',
      whereArgs: [userId, stockId],
      limit: 1,
    );
    if (side == OrderSide.buy) {
      if (rows.isEmpty) {
        final total = quantity * ltpPaise;
        await txn.insert(HoldingTable.name, {
          HoldingTable.userId: userId,
          HoldingTable.stockId: stockId,
          HoldingTable.quantity: quantity,
          HoldingTable.totalInvestmentPaise: total,
          HoldingTable.averageBuyPricePaise: ltpPaise,
          HoldingTable.createdAt: now,
          HoldingTable.updatedAt: now,
        });
        return;
      }
      final currentQty = rows.first[HoldingTable.quantity] as int? ?? 0;
      final currentTotal =
          rows.first[HoldingTable.totalInvestmentPaise] as int? ?? 0;
      final newQty = currentQty + quantity;
      final newTotal = currentTotal + quantity * ltpPaise;
      final avg = Money.divideHalfUp(newTotal, newQty);
      await txn.update(
        HoldingTable.name,
        {
          HoldingTable.quantity: newQty,
          HoldingTable.totalInvestmentPaise: newTotal,
          HoldingTable.averageBuyPricePaise: avg,
          HoldingTable.updatedAt: now,
        },
        where: '${HoldingTable.id} = ?',
        whereArgs: [rows.first[HoldingTable.id]],
      );
      return;
    }

    if (rows.isEmpty) {
      throw StateError('No holding to sell');
    }
    final currentQty = rows.first[HoldingTable.quantity] as int? ?? 0;
    final currentTotal =
        rows.first[HoldingTable.totalInvestmentPaise] as int? ?? 0;
    final newQty = currentQty - quantity;
    if (newQty <= 0) {
      await txn.delete(
        HoldingTable.name,
        where: '${HoldingTable.id} = ?',
        whereArgs: [rows.first[HoldingTable.id]],
      );
      return;
    }
    final newTotal = Money.divideHalfUp(currentTotal * newQty, currentQty);
    final avg = Money.divideHalfUp(newTotal, newQty);
    await txn.update(
      HoldingTable.name,
      {
        HoldingTable.quantity: newQty,
        HoldingTable.totalInvestmentPaise: newTotal,
        HoldingTable.averageBuyPricePaise: avg,
        HoldingTable.updatedAt: now,
      },
      where: '${HoldingTable.id} = ?',
      whereArgs: [rows.first[HoldingTable.id]],
    );
  }

  Future<List<Holding>> _holdings(int userId, {DatabaseExecutor? txn}) async {
    final db = txn ?? _sqlite.database;
    final rows = await db.rawQuery(
      '''
SELECT h.${HoldingTable.quantity} AS qty,
       h.${HoldingTable.totalInvestmentPaise} AS total,
       s.${StockTable.symbol} AS symbol
FROM ${HoldingTable.name} h
INNER JOIN ${StockTable.name} s ON s.${StockTable.id} = h.${HoldingTable.stockId}
WHERE h.${HoldingTable.userId} = ?
ORDER BY h.${HoldingTable.id} ASC
''',
      [userId],
    );
    return [
      for (final row in rows)
        Holding(
          symbol: row['symbol'] as String? ?? '',
          quantity: row['qty'] as int? ?? 0,
          totalInvestmentPaise: row['total'] as int? ?? 0,
        ),
    ];
  }

  Future<List<TradeOrder>> _orders(int userId, {DatabaseExecutor? txn}) async {
    final db = txn ?? _sqlite.database;
    final rows = await db.rawQuery(
      '''
SELECT o.${OrderTable.id} AS id,
       o.${OrderTable.orderType} AS type,
       o.${OrderTable.quantity} AS qty,
       o.${OrderTable.orderPricePaise} AS price,
       o.${OrderTable.totalAmountPaise} AS total,
       o.${OrderTable.createdAt} AS created_at,
       s.${StockTable.symbol} AS symbol
FROM ${OrderTable.name} o
INNER JOIN ${StockTable.name} s ON s.${StockTable.id} = o.${OrderTable.stockId}
WHERE o.${OrderTable.userId} = ?
ORDER BY o.${OrderTable.id} DESC
''',
      [userId],
    );
    return [
      for (final row in rows)
        TradeOrder(
          id: '${row['id']}',
          symbol: row['symbol'] as String? ?? '',
          side: (row['type'] as String?) == OrderTable.typeSell
              ? OrderSide.sell
              : OrderSide.buy,
          quantity: row['qty'] as int? ?? 0,
          ltpPaise: row['price'] as int? ?? 0,
          valuePaise: row['total'] as int? ?? 0,
          placedAt:
              DateTime.tryParse(row['created_at'] as String? ?? '') ??
              DateTime.now(),
        ),
    ];
  }
}
