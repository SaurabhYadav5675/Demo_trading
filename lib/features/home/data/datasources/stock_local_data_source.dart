import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/features/home/data/models/stock_model.dart';

class StockLocalDataSource {
  const StockLocalDataSource(this._sqlite);

  final SqliteService _sqlite;

  Future<List<CatalogStock>> getActiveCatalog() async {
    final rows = await _sqlite.database.query(
      StockTable.name,
      where: '${StockTable.isActive} = ?',
      whereArgs: [1],
      orderBy: '${StockTable.id} ASC',
    );
    return [
      for (final row in rows)
        CatalogStock(
          id: row[StockTable.id] as int?,
          symbol: row[StockTable.symbol] as String? ?? '',
          name: row[StockTable.companyName] as String? ?? '',
          ltpPaise: row[StockTable.currentPricePaise] as int? ?? 0,
        ),
    ];
  }

  Future<List<StockModel>> getActive() async {
    final catalog = await getActiveCatalog();
    return [
      for (final stock in catalog)
        StockModel(
          symbol: stock.symbol,
          name: stock.name,
          ltpPaise: stock.ltpPaise,
        ),
    ];
  }
}
