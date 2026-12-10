import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/features/cart/presentation/confirmation_screen.dart';
import 'package:demo_trading/features/trading/domain/entities/cart_item.dart';
import 'package:demo_trading/features/trading/domain/entities/order_side.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';

void showToast(String message) {
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    timeInSecForIosWeb: 1,
    backgroundColor: AppColors.toastBackground,
    textColor: AppColors.onDark,
    fontSize: 14.0,
  );
}

/// Adds or updates the cart entry. Returns false (and toasts why) if invalid.
bool saveCartItem(
  BuildContext context, {
  required String symbol,
  required OrderSide side,
  required int? quantity,
}) {
  final cubit = context.read<TradingCubit>();
  final updating = cubit.state.inCart(symbol);
  final error = cubit.saveToCart(
    symbol: symbol,
    side: side,
    quantity: quantity,
  );
  if (error != null) {
    showToast(error);
    return false;
  }
  showToast(updating ? '$symbol updated in cart' : '$symbol added to cart');
  return true;
}

Future<void> placeCartItem(BuildContext context, CartItem item) async {
  final navigator = Navigator.of(context);
  final result = await context.read<TradingCubit>().placeCartItem(item);
  switch (result) {
    case PlaceOrderBlocked(:final message):
      showToast(message);
    case PlaceOrderFilled(:final order):
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ConfirmationScreen(order: order),
        ),
      );
  }
}
