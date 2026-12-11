import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:demo_trading/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class LogoutConfirmationDialog extends StatefulWidget {
  const LogoutConfirmationDialog({super.key});

  @override
  State<LogoutConfirmationDialog> createState() =>
      _LogoutConfirmationDialogState();
}

class _LogoutConfirmationDialogState extends State<LogoutConfirmationDialog> {
  bool _loggingOut = false;

  Future<void> _confirmLogout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);

    context.read<WatchlistCubit>().clearSession();
    context.read<TradingCubit>().clearSession();
    await context.read<SessionCubit>().logout();
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const SetupScreen()),
      (route) => false,
    );
    try {} catch (_) {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_loggingOut,
      child: Dialog(
        elevation: 20,
        shadowColor: AppColors.borderStrong,
        insetPadding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: AppColors.border, width: 1.3),
        ),
        clipBehavior: Clip.antiAlias,
        backgroundColor: AppColors.background,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(20),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Log out of Demo Trading?',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.size16.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.3,
                        // color: magnifiTheme.neutral.v900,
                      ),
                    ),
                    const Gap(12),
                    Text(
                      'You will need to sign in again to view your portfolio and use Demo Trading on this device.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.size14.copyWith(
                        height: 1.5,
                        color: AppColors.neutral,
                      ),
                    ),
                    const Gap(22),
                    _LogoutDialogAction(
                      label: 'Cancel',
                      onTap: _loggingOut
                          ? null
                          : () => Navigator.pop(context, false),
                      backgroundColor: Colors.white,
                      borderColor: AppColors.border,
                      labelColor: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                    const Gap(8),
                    _LogoutDialogAction(
                      label: 'Log out',
                      loading: _loggingOut,
                      onTap: _loggingOut ? null : _confirmLogout,
                      backgroundColor: AppColors.loss,
                      borderColor: AppColors.lossTint,
                      labelColor: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoutDialogAction extends StatelessWidget {
  const _LogoutDialogAction({
    required this.label,
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.labelColor,
    required this.fontWeight,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final Color borderColor;
  final Color labelColor;
  final FontWeight fontWeight;
  final bool loading;

  static const double _height = 38;
  static const double _radius = 8;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                onTap!();
              },
        borderRadius: BorderRadius.circular(_radius),
        child: Ink(
          height: _height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(_radius),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Center(
            child: loading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(color: AppColors.neutral),
                  )
                : Text(
                    label,
                    style: AppTextStyles.size14.copyWith(
                      fontWeight: fontWeight,
                      letterSpacing: -0.2,
                      color: labelColor,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
