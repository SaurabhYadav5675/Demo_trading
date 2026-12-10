import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class OrderHistory extends StatelessWidget {
  const OrderHistory({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Order history')),
      body: BlocBuilder<TradingCubit, TradingState>(
        builder: (context, state) {
          if (state.orders.isEmpty) {
            return Center(
              child: Text(
                'No orders yet. Your trades will show up here.',
                style: AppTextStyles.size16.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: state.orders.length,
            separatorBuilder: (context, index) => const Gap(10),
            itemBuilder: (context, index) {
              final order = state.orders[index];
              final buy = order.side == OrderSide.buy;
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: buy
                          ? AppColors.profitTint
                          : AppColors.lossTint,
                      child: Icon(
                        buy ? Icons.arrow_downward : Icons.arrow_upward,
                        color: buy ? AppColors.profit : AppColors.loss,
                        size: 18,
                      ),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.symbol,
                            style: AppTextStyles.size16.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${buy ? 'Buy' : 'Sell'}  ·  ${order.quantity} shares',
                            style: AppTextStyles.size12.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          order.value.inr,
                          style: AppTextStyles.size14.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'at ${order.ltp.inr}',
                          style: AppTextStyles.size12.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
