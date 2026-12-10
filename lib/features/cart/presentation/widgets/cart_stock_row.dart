import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:flutter/material.dart';

class CartStockRow extends StatelessWidget {
  const CartStockRow({super.key, required this.symbol, required this.onRemove});

  final String symbol;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return QuoteStockCard(
      symbol: symbol,
      onTap: () => BuySellTicketSheet.show(context, symbol: symbol),
      trailing: IconButton(
        onPressed: onRemove,
        icon: const Icon(Icons.close, size: 18),
      ),
    );
  }
}
