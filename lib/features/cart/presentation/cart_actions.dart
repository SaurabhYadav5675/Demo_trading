import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

void addSymbolToCart(BuildContext context, String symbol) {
  final cubit = context.read<TradingCubit>();
  final alreadyInCart = cubit.state.inCart(symbol);
  cubit.addToCart(symbol);
  showToast(
    context,
    alreadyInCart ? '$symbol is already in the cart' : '$symbol added to cart',
  );
}
