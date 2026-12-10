import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class EmptyHoldings extends StatelessWidget {
  const EmptyHoldings({super.key, required this.wallet});

  final Money wallet;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.pie_chart_outline,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const Gap(12),
          Text(
            'No holdings yet',
            style: AppTextStyles.size16.copyWith(fontWeight: FontWeight.w700),
          ),
          const Gap(6),
          Text(
            'You have ${wallet.inr} ready to invest. Buy from Markets and it will show up here.',
            textAlign: TextAlign.center,
            style: AppTextStyles.size14.copyWith(
              height: 1.4,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
