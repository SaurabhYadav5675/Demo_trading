import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/core/widgets/quote_stock_card.dart';
import 'package:demo_trading/features/cart/presentation/widgets/buy_sell_ticket_sheet.dart';
import 'package:demo_trading/features/trading/domain/entities/holding.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AnimatedBuilder(
            animation: Listenable.merge(
              context
                  .read<StockCatalog>()
                  .all
                  .map(
                    (stock) => context.read<MarketFeed>().quoteOf(stock.symbol),
                  )
                  .whereType<ValueNotifier<Quote>>()
                  .toList(),
            ),
            builder: (context, _) {
              return BlocBuilder<TradingCubit, TradingState>(
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Gap(16),
                      Text(
                        'Portfolio',
                        style: AppTextStyles.size18.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(12),
                      _PortfolioSummary(state: state),
                      const Gap(18),
                      Text(
                        'Holdings',
                        style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Gap(10),
                      Expanded(
                        child: state.holdings.isEmpty
                            ? _EmptyHoldings(wallet: state.wallet)
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 16),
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
      investedPaise += holding.totalInvestmentPaise;
      final live = feed.quoteOf(holding.symbol)?.value.ltp.paise;
      currentPaise += holding.quantity * (live ?? holding.avgPaise);
    }
    final invested = Money(investedPaise);
    final current = Money(currentPaise);
    final pnl = current - invested;
    final pnlColor = pnl.paise > 0
        ? const Color(0xFF7DFFCE)
        : pnl.paise < 0
        ? const Color(0xFFFFB4B4)
        : Colors.white;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            const Color(0xFF0A7A73),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current value',
            style: AppTextStyles.size12.copyWith(
              color: Colors.white.withValues(alpha: 0.75),
            ),
          ),
          const Gap(4),
          Text(
            current.inr,
            style: AppTextStyles.size24.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Gap(4),
          Text(
            '${pnl.signed}  (${pnl.percentOf(invested)})',
            style: AppTextStyles.size14.copyWith(
              color: pnlColor,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: _Stat(
                  label: 'Cash',
                  value: state.wallet.inr,
                ),
              ),
              Expanded(
                child: _Stat(label: 'Invested', value: invested.inr),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.size12.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const Gap(2),
        Text(
          value,
          style: AppTextStyles.size14.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.pie_chart_outline,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const Gap(12),
          Text(
            'No holdings yet',
            style: AppTextStyles.size16.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(6),
          Text(
            'You have ${wallet.inr} ready to invest. Buy from Markets and it will show up here.',
            textAlign: TextAlign.center,
            style: AppTextStyles.size14.copyWith(
              height: 1.4,
              color: Colors.black.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({required this.holding});

  final Holding holding;

  @override
  Widget build(BuildContext context) {
    final live = context.read<MarketFeed>().quoteOf(holding.symbol);
    final ltpPaise =
        live?.value.ltp.paise ??
        context.read<StockCatalog>().find(holding.symbol)?.ltpPaise ??
        holding.avgPaise;
    final value = Money(holding.quantity * ltpPaise);
    final invested = Money(holding.totalInvestmentPaise);
    final pnl = value - invested;
    final pnlColor = pnl.paise > 0
        ? const Color(0xFF14804A)
        : pnl.paise < 0
        ? const Color(0xFFC62828)
        : Colors.black;

    return QuoteStockCard(
      symbol: holding.symbol,
      onTap: () => BuySellTicketSheet.show(
        context,
        symbol: holding.symbol,
        side: OrderSide.sell,
      ),
      metrics: [
        QuoteMetric(label: 'Qty', value: '${holding.quantity}'),
        QuoteMetric(label: 'Avg', value: Money(holding.avgPaise).inr),
        QuoteMetric(label: 'P&L', value: pnl.signed, color: pnlColor),
      ],
    );
  }
}
