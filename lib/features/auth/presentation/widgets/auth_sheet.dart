import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/features/auth/domain/repositories/user_repository.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_state.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/auth/presentation/login.dart';
import 'package:demo_trading/features/auth/presentation/sign_up.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthSheet extends StatelessWidget {
  const AuthSheet({super.key});

  static Future<void> show(BuildContext context) {
    final users = context.read<UserRepository>();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: true,
      backgroundColor: AppColors.surface,
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        final viewInsets = MediaQuery.viewInsetsOf(sheetContext).bottom;
        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets),
          child: BlocProvider(
            create: (_) => AuthCubit(users),
            child: Material(
              color: AppColors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: const AuthSheet(),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthFlowState>(
      listenWhen: (previous, current) =>
          previous.authenticatedUser != current.authenticatedUser,
      listener: (context, state) async {
        final user = state.authenticatedUser;
        if (user == null) {
          return;
        }
        await context.read<SessionCubit>().setLoggedIn(user);
        if (context.mounted) {
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        if (state.step == AuthStep.signUp) {
          return const SignUp();
        }
        return const Login();
      },
    );
  }
}
