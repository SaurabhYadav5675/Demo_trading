import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/cart_actions.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/trading/domain/entities/cart_item.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:flutter/material.dart';

class CartStockRow extends StatefulWidget {
  const CartStockRow({super.key, required this.item, required this.onRemove});

  final CartItem item;
  final VoidCallback onRemove;

  @override
  State<CartStockRow> createState() => _CartStockRowState();
}

class _CartStockRowState extends State<CartStockRow> {
  var _placing = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isBuy = item.side == OrderSide.buy;
    final sideColor = isBuy ? AppColors.profit : AppColors.loss;

    return QuoteStockCard(
      symbol: item.symbol,
      onTap: _edit,
      metrics: [
        QuoteMetric(
          label: 'Side',
          value: isBuy ? 'Buy' : 'Sell',
          color: sideColor,
        ),
        QuoteMetric(label: 'Quantity', value: '${item.quantity}'),
      ],
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Edit',
            visualDensity: VisualDensity.compact,
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined, size: 18),
          ),
          IconButton(
            tooltip: 'Remove',
            visualDensity: VisualDensity.compact,
            onPressed: widget.onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
      footer: SizedBox(
        width: double.infinity,
        child: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: sideColor),
          onPressed: _placing ? null : _place,
          child: _placing
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.onDark,
                  ),
                )
              : Text(
                  '${isBuy ? 'Buy' : 'Sell'} ${item.quantity} '
                  '${item.quantity == 1 ? 'share' : 'shares'}',
                ),
        ),
      ),
    );
  }

  void _edit() {
    BuySellTicketSheet.show(
      context,
      symbol: widget.item.symbol,
      fromCart: true,
    );
  }

  Future<void> _place() async {
    setState(() => _placing = true);
    await placeCartItem(context, widget.item);
    if (mounted) {
      setState(() => _placing = false);
    }
  }
}
