import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class PortfolioSummary extends StatelessWidget {
  const PortfolioSummary({super.key, required this.state});

  final TradingState state;

  @override
  Widget build(BuildContext context) {
    final feed = context.read<MarketFeed>();
    final quotes = [
      for (final holding in state.holdings) ?feed.quoteOf(holding.symbol),
    ];
    if (quotes.isEmpty || !TickerMode.valuesOf(context).enabled) {
      return _content(feed);
    }
    // Listens only to held symbols; the rest of the page does not rebuild.
    return ListenableBuilder(
      listenable: Listenable.merge(quotes),
      builder: (context, _) => _content(feed),
    );
  }

  Widget _content(MarketFeed feed) {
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
    final pnlColor = AppColors.forChange(
      pnl.paise,
      flat: AppColors.textPrimary,
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current value',
            style: AppTextStyles.size16.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const Gap(2),
          Row(
            children: [
              Expanded(
                child: Text(
                  current.inr,
                  style: AppTextStyles.size24.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const Gap(6),
              Row(
                children: [
                  if (pnl.paise != 0) ...[
                    Icon(
                      pnl.paise > 0 ? Icons.trending_up : Icons.trending_down,
                      color: pnlColor,
                      size: 16,
                    ),
                    const Gap(2),
                  ],
                  Text(
                    '${pnl.signed} (${pnl.percentOf(invested)})',
                    style: AppTextStyles.size16.copyWith(
                      color: pnlColor,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Gap(8),
          Row(
            children: [
              Expanded(
                child: _Stat(label: 'Cash', value: state.wallet.inr),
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
          style: AppTextStyles.size16.copyWith(color: AppColors.textSecondary),
        ),
        const Gap(2),
        Text(
          value,
          style: AppTextStyles.size16.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
