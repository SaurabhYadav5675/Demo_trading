import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_state.dart';
import 'package:demo_trading/features/profile/presentation/order_history.dart';
import 'package:demo_trading/features/profile/presentation/widgets/edit_profile_sheet.dart';
import 'package:demo_trading/features/trading/presentation/cubit/trading_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:demo_trading/startup/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Profile extends StatelessWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF6F7F8),
        appBar: const AppBarMaster(),
        body: BlocBuilder<SessionCubit, SessionState>(
          builder: (context, session) {
            if (session is! SessionAuthenticated) {
              return const Center(child: Text('Not signed in'));
            }
            final user = session.user;
            final wallet = context.watch<TradingCubit>().state.wallet;

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                _ProfileCard(user: user),
                const Gap(16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const Gap(12),
                      Expanded(
                        child: Text(
                          'Wallet balance',
                          style: AppTextStyles.size14.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        wallet.inr,
                        style: AppTextStyles.size16.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(20),
                Text(
                  'ACCOUNT SETTINGS',
                  style: AppTextStyles.size12.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.6,
                    color: Colors.black.withValues(alpha: 0.45),
                  ),
                ),
                const Gap(8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      _SettingTile(
                        icon: Icons.receipt_long_outlined,
                        label: 'Order history',
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const OrderHistory(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 52),
                      _SettingTile(
                        icon: Icons.logout,
                        label: 'Logout',
                        onTap: () => _logout(context),
                      ),
                    ],
                  ),
                ),
                const Gap(24),
                Text(
                  'Version 1.0.0',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size12.copyWith(
                    color: Colors.black.withValues(alpha: 0.4),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Sign out of this demo account?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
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
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: scheme.primary.withValues(alpha: 0.12),
            child: Text(
              user.initials,
              style: AppTextStyles.size16.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ),
          const Gap(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: AppTextStyles.size16.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(2),
                Text(
                  '+91 ${user.mobileNumber}',
                  style: AppTextStyles.size12.copyWith(
                    color: Colors.black.withValues(alpha: 0.55),
                  ),
                ),
                if (user.email != null && user.email!.isNotEmpty)
                  Text(
                    user.email!,
                    style: AppTextStyles.size12.copyWith(
                      color: Colors.black.withValues(alpha: 0.55),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => EditProfileSheet.show(context, user),
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),
        ],
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, size: 22),
      title: Text(
        label,
        style: AppTextStyles.size15.copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right, size: 20),
    );
  }
}
