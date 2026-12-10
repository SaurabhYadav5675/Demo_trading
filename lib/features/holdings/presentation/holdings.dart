import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_quote_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Holdings extends StatelessWidget {
  const Holdings({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F8),
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: AnimatedBuilder(
            animation: Listenable.merge(
              DemoStocks.all
                  .map((stock) => context.read<MarketFeed>().quoteOf(stock.symbol))
                  .whereType<ValueNotifier<Quote>>()
                  .toList(),
            ),
            builder: (context, _) {
              return BlocBuilder<TradingCubit, TradingState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Gap(14),
                      Text(
                        'Portfolio',
                        style: AppTextStyles.size18.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Gap(12),
                      _PortfolioSummary(state: state),
                      const Gap(16),
                      Expanded(
                        child: state.holdings.isEmpty
                            ? _EmptyHoldings(wallet: state.wallet)
                            : ListView.builder(
                                itemCount: state.holdings.length,
                                itemBuilder: (context, index) {
                                  return _HoldingRow(
                                    holding: state.holdings[index],
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PortfolioSummary extends StatelessWidget {
  const _PortfolioSummary({required this.state});

  final TradingState state;

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketFeed>();
    var investedPaise = 0;
    var currentPaise = 0;
    for (final holding in state.holdings) {
      investedPaise += holding.quantity * holding.avgPaise;
      final live = feed.quoteOf(holding.symbol)?.value.ltp.paise;
      currentPaise +=
          holding.quantity * (live ?? holding.avgPaise);
    }
    final invested = Money(investedPaise);
    final current = Money(currentPaise);
    final pnl = current - invested;
    final pnlColor = pnl.paise > 0
        ? const Color(0xFF14804A)
        : pnl.paise < 0
        ? const Color(0xFFC62828)
        : Colors.black.withValues(alpha: 0.7);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'Available cash', value: state.wallet.inr),
          const Gap(10),
          _SummaryRow(label: 'Invested', value: invested.inr),
          const Gap(10),
          _SummaryRow(label: 'Current value', value: current.inr),
          const Divider(height: 24),
          _SummaryRow(
            label: 'Total P&L',
            value: '${pnl.signed}  (${pnl.percentOf(invested)})',
            valueColor: pnlColor,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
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
            fontWeight: FontWeight.w700,
            color: valueColor,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _EmptyHoldings extends StatelessWidget {
  const _EmptyHoldings({required this.wallet});

  final Money wallet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pie_chart_outline, size: 56, color: scheme.primary),
            const Gap(16),
            Text(
              'No holdings yet',
              style: AppTextStyles.size18.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(8),
            Text(
              'You have ${wallet.inr} ready to invest. Buy a stock from Home or Watchlist and it will show up here.',
              textAlign: TextAlign.center,
              style: AppTextStyles.size14.copyWith(
                height: 1.4,
                color: Colors.black.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final stock =
        DemoStocks.find(holding.symbol) ??
        DemoStock(
          symbol: holding.symbol,
          name: holding.symbol,
          ltpPaise: holding.avgPaise,
        );
    final live = context.read<MarketFeed>().quoteOf(holding.symbol);
    final ltpPaise = live?.value.ltp.paise ?? stock.ltpPaise;
    final value = Money(holding.quantity * ltpPaise);
    final invested = Money(holding.quantity * holding.avgPaise);
    final pnl = value - invested;
    return WatchlistQuoteCard(
      stock: DemoStock(
        symbol: stock.symbol,
        name: stock.name,
        ltpPaise: ltpPaise,
      ),
      footer:
          'Qty ${holding.quantity}  ·  Avg ${Money(holding.avgPaise).inr}  ·  P&L ${pnl.signed}',
      onTap: () => BuySellTicketSheet.show(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
    );
  }
}
