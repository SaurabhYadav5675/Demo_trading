import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/anims/bottom_sheet_anim.dart';
import 'package:demo_trading/core/widgets/stock_logo.dart';
import 'package:demo_trading/core/widgets/anims/rotating_widget.dart';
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
    this.initialQuantity,
    this.fromCart = false,
  });

  final String symbol;
  final OrderSide initialSide;
  final int? initialQuantity;

  /// Opened from a cart row: closes after "Update cart", and a filled order
  /// removes the cart entry.
  final bool fromCart;

  /// Side and quantity default to the staged cart entry for [symbol], if any.
  static Future<void> show(
    BuildContext context, {
    required String symbol,
    OrderSide? side,
    bool fromCart = false,
  }) {
    final staged = context.read<TradingCubit>().state.cartItemOf(symbol);
    return showSlidingUpSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.surface,
      child: BuySellTicketSheet(
        symbol: symbol,
        initialSide: side ?? staged?.side ?? OrderSide.buy,
        initialQuantity: staged?.quantity,
        fromCart: fromCart,
      ),
    );
  }

  @override
  State<BuySellTicketSheet> createState() => _BuySellTicketSheetState();
}

class _BuySellTicketSheetState extends State<BuySellTicketSheet> {
  late OrderSide _side;
  late final TextEditingController _qty;
  String? _error;

  @override
  void initState() {
    super.initState();
    _side = widget.initialSide;
    _qty = TextEditingController(text: widget.initialQuantity?.toString());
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
        showToast("Can't sell. This stock is not in your holdings.");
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.border)),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          padding: EdgeInsetsGeometry.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Buy / Sell',
                  style: AppTextStyles.size18.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Gap(6),
              RotatingWidget(
                rotations: 1,
                rotationDuration: const Duration(milliseconds: 300),
                exitDuration: const Duration(milliseconds: 300),
                onSuccess: () {
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: const SizedBox(
                  height: 22,
                  width: 22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.textPrimary,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Gap(10),
        SingleChildScrollView(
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
                      onSide: (side) =>
                          _setSide(side, trading.quantityHeld(widget.symbol)),
                      onSubmit: () => _submit(context),
                      onAddToCart: () => _saveToCart(context),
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
                            side,
                            trading.quantityHeld(widget.symbol),
                          ),
                          onSubmit: () => _submit(context),
                          onAddToCart: () => _saveToCart(context),
                        );
                      },
                    );
              return quoteChild;
            },
          ),
        ),
      ],
    );
  }

  void _setSide(OrderSide side, int heldQty) {
    if (side == OrderSide.sell && heldQty == 0) {
      showToast("Can't sell. This stock is not in your holdings.");
      return;
    }
    setState(() {
      _side = side;
      _error = null;
    });
  }

  void _saveToCart(BuildContext context) {
    final saved = saveCartItem(
      context,
      symbol: widget.symbol,
      side: _side,
      quantity: _quantity,
    );
    if (saved && widget.fromCart) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<TradingCubit>();
    final heldQty = cubit.state.quantityHeld(widget.symbol);
    if (_side == OrderSide.sell && heldQty == 0) {
      showToast("Can't sell. This stock is not in your holdings.");
      return;
    }
    if (_side == OrderSide.sell && _quantity != null && _quantity! > heldQty) {
      final message = 'You hold only $heldQty shares';
      setState(() => _error = message);
      showToast(message);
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
        showToast(message);
      case PlaceOrderFilled(:final order):
        if (widget.fromCart) {
          cubit.removeFromCart(widget.symbol);
        }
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
    final changeColor = AppColors.forChange(
      change.paise,
      flat: AppColors.textSecondary,
    );
    final orderValue = quantity != null && quantity! > 0
        ? ltp.timesQty(quantity!)
        : const Money(0);
    final canTrade = orderValue.paise > 0;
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
            StockLogo(symbol: symbol, size: 36),
            const Gap(10),
            Expanded(
              child: Text(
                symbol,
                style: AppTextStyles.size22.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Gap(6),
            Text(
              ltp.inr,
              style: AppTextStyles.size24.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: AppTextStyles.size14,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Gap(6),
            Text(
              '${change.signed} (${change.percentOf(previousClose)})',
              style: AppTextStyles.size14.copyWith(
                color: changeColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const Gap(12),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => onSide(OrderSide.buy),
                style: FilledButton.styleFrom(
                  backgroundColor: side == OrderSide.buy
                      ? AppColors.profit
                      : AppColors.chipInactive,
                  foregroundColor: side == OrderSide.buy
                      ? AppColors.onDark
                      : AppColors.textPrimary,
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
                      ? AppColors.loss
                      : heldQty == 0
                      ? AppColors.chipDisabled
                      : AppColors.chipInactive,
                  foregroundColor: side == OrderSide.sell
                      ? AppColors.onDark
                      : heldQty == 0
                      ? AppColors.textDisabled
                      : AppColors.textPrimary,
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
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          padding: EdgeInsetsGeometry.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MetaRow(label: 'Order value', value: orderValue.inr),
              _MetaRow(label: 'Available balance', value: wallet.inr),
              _MetaRow(label: 'Quantity held', value: '$heldQty'),
            ],
          ),
        ),
        const Gap(16),
        OutlinedButton(
          onPressed: canTrade ? onAddToCart : null,
          child: Text(inCart ? 'Update cart' : 'Add to cart'),
        ),
        const Gap(8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: side == OrderSide.buy
                ? AppColors.profit
                : AppColors.loss,
          ),
          onPressed: canTrade ? onSubmit : null,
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
                color: AppColors.textSecondary,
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
