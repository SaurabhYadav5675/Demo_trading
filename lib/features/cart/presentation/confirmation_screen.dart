import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/domain/entities/trade_order.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.order});

  final TradeOrder order;

  @override
  Widget build(BuildContext context) {
    final buy = order.side == OrderSide.buy;
    final wallet = context.watch<TradingCubit>().state.wallet;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(title: const Text('Order placed')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const Gap(16),
            Text(
              buy ? 'Buy order filled' : 'Sell order filled',
              textAlign: TextAlign.center,
              style: AppTextStyles.size20.copyWith(fontWeight: FontWeight.w700),
            ),
            const Gap(24),
            _Line(label: 'Stock', value: order.symbol),
            _Line(label: 'Quantity', value: '${order.quantity}'),
            _Line(label: 'LTP', value: order.ltp.inr),
            _Line(label: 'Order value', value: order.value.inr),
            _Line(label: 'Balance', value: wallet.inr),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.size14)),
          Text(
            value,
            style: AppTextStyles.size14.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
