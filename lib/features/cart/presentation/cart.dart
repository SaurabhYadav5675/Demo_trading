import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/cart/presentation/widgets/cart_stock_row.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Cart extends StatelessWidget {
  const Cart({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F8),
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BlocBuilder<TradingCubit, TradingState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Gap(14),
                  Text(
                    'Cart',
                    style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Gap(4),
                  Text(
                    'Balance ${state.wallet.inr}',
                    style: AppTextStyles.size14.copyWith(
                      color: Colors.black.withValues(alpha: 0.6),
                    ),
                  ),
                  const Gap(12),
                  Expanded(
                    child: state.cartSymbols.isEmpty
                        ? Center(
                            child: Text(
                              'Your cart is empty.',
                              style: AppTextStyles.size16.copyWith(
                                color: Colors.black.withValues(alpha: 0.6),
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: state.cartSymbols.length,
                            itemBuilder: (context, index) {
                              final symbol = state.cartSymbols[index];
                              return CartStockRow(
                                key: ValueKey(symbol),
                                symbol: symbol,
                                onRemove: () {
                                  context.read<TradingCubit>().removeFromCart(
                                    symbol,
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
