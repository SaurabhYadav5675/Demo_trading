import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_quote_card.dart';
import 'package:flutter/material.dart';

class WatchlistStockRow extends StatelessWidget {
  const WatchlistStockRow({
    super.key,
    required this.index,
    required this.symbol,
    required this.onRemove,
  });

  final int index;
  final String symbol;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final stock =
        DemoStocks.find(symbol) ??
        DemoStock(symbol: symbol, name: symbol, ltpPaise: 0);

    return WatchlistQuoteCard(
      stock: stock,
      onTap: () => BuySellTicketSheet.show(context, symbol: symbol),
      leading: ReorderableDragStartListener(
        index: index,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Icon(Icons.drag_handle),
        ),
      ),
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.close, size: 18),
      ),
    );
  }
}
