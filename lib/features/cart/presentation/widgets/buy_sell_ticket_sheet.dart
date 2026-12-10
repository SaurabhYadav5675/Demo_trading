import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/cart/presentation/cart_actions.dart';
import 'package:demo_trading/features/cart/presentation/confirmation_screen.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class BuySellTicketSheet extends StatefulWidget {
  const BuySellTicketSheet({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
  });

  final String symbol;
  final OrderSide initialSide;

  static Future<void> show(
    BuildContext context, {
    required String symbol,
    OrderSide side = OrderSide.buy,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final media = MediaQuery.of(context);
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: Scaffold(
            backgroundColor: Colors.white,
            body: BuySellTicketSheet(symbol: symbol, initialSide: side),
          ),
        );
      },
    );
  }

  @override
  State<BuySellTicketSheet> createState() => _BuySellTicketSheetState();
}

class _BuySellTicketSheetState extends State<BuySellTicketSheet> {
  late OrderSide _side;
  final _qty = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide;
    _qty.addListener(() => setState(() => _error = null));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final held = context.read<TradingCubit>().state.quantityHeld(
        widget.symbol,
      );
      if (_side == OrderSide.sell && held == 0) {
        setState(() => _side = OrderSide.buy);
        showToast(context, "Can't sell. This stock is not in your holdings.");
      }
    });
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  int? get _quantity {
    final raw = _qty.text.trim();
    if (raw.isEmpty) {
      return null;
    }
    return int.tryParse(raw);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<StockCatalog>().find(widget.symbol);
    final live = context.read<MarketFeed>().quoteOf(widget.symbol);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: BlocBuilder<TradingCubit, TradingState>(
          builder: (context, trading) {
            final quoteChild = live == null
                ? _TicketBody(
                    symbol: widget.symbol,
                    name: catalog?.name ?? widget.symbol,
                    ltp: Money(catalog?.ltpPaise ?? 0),
                    change: const Money(0),
                    previousClose: Money(catalog?.ltpPaise ?? 0),
                    wallet: trading.wallet,
                    heldQty: trading.quantityHeld(widget.symbol),
                    side: _side,
                    quantity: _quantity,
                    error: _error,
                    qtyController: _qty,
                    inCart: trading.inCart(widget.symbol),
                    onSide: (side) => _setSide(
                      context,
                      side,
                      trading.quantityHeld(widget.symbol),
                    ),
                    onSubmit: () => _submit(context),
                    onAddToCart: () => addSymbolToCart(context, widget.symbol),
                  )
                : ValueListenableBuilder<Quote>(
                    valueListenable: live,
                    builder: (context, quote, _) {
                      return _TicketBody(
                        symbol: quote.symbol,
                        name: quote.name,
                        ltp: quote.ltp,
                        change: quote.change,
                        previousClose: quote.previousClose,
                        wallet: trading.wallet,
                        heldQty: trading.quantityHeld(widget.symbol),
                        side: _side,
                        quantity: _quantity,
                        error: _error,
                        qtyController: _qty,
                        inCart: trading.inCart(widget.symbol),
                        onSide: (side) => _setSide(
                          context,
                          side,
                          trading.quantityHeld(widget.symbol),
                        ),
                        onSubmit: () => _submit(context),
                        onAddToCart: () =>
                            addSymbolToCart(context, widget.symbol),
                      );
                    },
                  );
            return quoteChild;
          },
        ),
      ),
    );
  }

  void _setSide(BuildContext context, OrderSide side, int heldQty) {
    if (side == OrderSide.sell && heldQty == 0) {
      showToast(context, "Can't sell. This stock is not in your holdings.");
      return;
    }
    setState(() {
      _side = side;
      _error = null;
    });
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<TradingCubit>();
    final heldQty = cubit.state.quantityHeld(widget.symbol);
    if (_side == OrderSide.sell && heldQty == 0) {
      showToast(context, "Can't sell. This stock is not in your holdings.");
      return;
    }
    if (_side == OrderSide.sell && _quantity != null && _quantity! > heldQty) {
      final message = 'You hold only $heldQty shares';
      setState(() => _error = message);
      showToast(context, message);
      return;
    }
    final navigator = Navigator.of(context);
    final result = await cubit.placeOrder(
      symbol: widget.symbol,
      side: _side,
      quantity: _quantity,
    );
    if (!context.mounted) {
      return;
    }
    switch (result) {
      case PlaceOrderBlocked(:final message):
        setState(() => _error = message);
        showToast(context, message);
      case PlaceOrderFilled(:final order):
        navigator.pop();
        navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => ConfirmationScreen(order: order),
          ),
        );
    }
  }
}

class _TicketBody extends StatelessWidget {
  const _TicketBody({
    required this.symbol,
    required this.name,
    required this.ltp,
    required this.change,
    required this.previousClose,
    required this.wallet,
    required this.heldQty,
    required this.side,
    required this.quantity,
    required this.error,
    required this.qtyController,
    required this.inCart,
    required this.onSide,
    required this.onSubmit,
    required this.onAddToCart,
  });

  final String symbol;
  final String name;
  final Money ltp;
  final Money change;
  final Money previousClose;
  final Money wallet;
  final int heldQty;
  final OrderSide side;
  final int? quantity;
  final String? error;
  final TextEditingController qtyController;
  final bool inCart;
  final ValueChanged<OrderSide> onSide;
  final VoidCallback onSubmit;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final changeColor = change.paise > 0
        ? const Color(0xFF14804A)
        : change.paise < 0
        ? const Color(0xFFC62828)
        : Colors.black.withValues(alpha: 0.6);
    final orderValue = quantity != null && quantity! > 0
        ? ltp.timesQty(quantity!)
        : const Money(0);
    final liveError = context.read<TradingCubit>().validate(
      symbol: symbol,
      side: side,
      quantity: quantity,
    );
    final shownError = error ?? (qtyController.text.isEmpty ? null : liveError);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Buy / Sell',
                style: AppTextStyles.size18.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text(
          symbol,
          style: AppTextStyles.size22.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(name, style: AppTextStyles.size14),
        const Gap(12),
        Text(
          ltp.inr,
          style: AppTextStyles.size24.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          '${change.signed}  ${change.percentOf(previousClose)}',
          style: AppTextStyles.size14.copyWith(
            color: changeColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const Gap(16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => onSide(OrderSide.buy),
                style: FilledButton.styleFrom(
                  backgroundColor: side == OrderSide.buy
                      ? null
                      : Colors.black.withValues(alpha: 0.08),
                  foregroundColor: side == OrderSide.buy ? null : Colors.black,
                ),
                child: const Text('Buy'),
              ),
            ),
            const Gap(8),
            Expanded(
              child: FilledButton(
                onPressed: () => onSide(OrderSide.sell),
                style: FilledButton.styleFrom(
                  backgroundColor: side == OrderSide.sell
                      ? const Color(0xFFC62828)
                      : Colors.black.withValues(
                          alpha: heldQty == 0 ? 0.04 : 0.08,
                        ),
                  foregroundColor: side == OrderSide.sell
                      ? Colors.white
                      : Colors.black.withValues(alpha: heldQty == 0 ? 0.35 : 1),
                ),
                child: const Text('Sell'),
              ),
            ),
          ],
        ),
        const Gap(12),
        TextField(
          controller: qtyController,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(
            labelText: 'Quantity',
            border: const OutlineInputBorder(),
            errorText: shownError,
          ),
        ),
        const Gap(12),
        _MetaRow(label: 'Order value', value: orderValue.inr),
        _MetaRow(label: 'Available balance', value: wallet.inr),
        _MetaRow(label: 'Quantity held', value: '$heldQty'),
        const Gap(16),
        OutlinedButton(
          onPressed: inCart ? null : onAddToCart,
          child: Text(inCart ? 'Added to cart' : 'Add to cart'),
        ),
        const Gap(8),
        FilledButton(
          onPressed: onSubmit,
          child: Text(side == OrderSide.buy ? 'Buy' : 'Sell'),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.size14.copyWith(
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ),
          Text(
            value,
            style: AppTextStyles.size14.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
