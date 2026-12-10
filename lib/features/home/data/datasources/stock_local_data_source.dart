import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/services/sqlite/sqlite_service.dart';
import 'package:demo_trading/core/services/sqlite/tables/stock_table.dart';
import 'package:demo_trading/features/home/data/models/stock_model.dart';

class StockLocalDataSource {
  const StockLocalDataSource(this._sqlite);

  final SqliteService _sqlite;

  Future<List<StockModel>> getActive() async {
    final rows = await _sqlite.database.query(
      StockTable.name,
      where: '${StockTable.isActive} = ?',
      whereArgs: [1],
      orderBy: '${StockTable.id} ASC',
    );
    return [
      for (final row in rows)
        if (StockModel.fromMap(row) case final model when model.isValid) model,
    ];
  }

  /// Used once at startup to build the `MarketFeed`.
  Future<List<CatalogStock>> getActiveCatalog() async {
    final models = await getActive();
    return [for (final model in models) model.toCatalog()];
  }
}
