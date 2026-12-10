import 'package:demo_trading/core/market/market_feed.dart';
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
        ? const Color(0xFF14804A)
        : pnl.paise < 0
        ? const Color(0xFFC62828)
        : Colors.black;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.black.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Current value',
            style: AppTextStyles.size16.copyWith(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const Gap(2),
          Text(
            current.inr,
            style: AppTextStyles.size24.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Gap(4),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Today return',
                  style: AppTextStyles.size14.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const Gap(8),
              Text(
                '${pnl.signed} (${pnl.percentOf(invested)})',
                style: AppTextStyles.size14.copyWith(
                  color: pnlColor,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const Gap(10),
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
          style: AppTextStyles.size14.copyWith(
            color: Colors.black.withValues(alpha: 0.7),
          ),
        ),
        const Gap(2),
        Text(
          value,
          style: AppTextStyles.size14.copyWith(
            color: Colors.black,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
