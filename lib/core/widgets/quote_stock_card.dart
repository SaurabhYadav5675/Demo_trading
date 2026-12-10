import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/market/market_feed.dart';
import 'package:demo_trading/core/market/quote.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class QuoteMetric {
  const QuoteMetric({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;
}

class QuoteStockCard extends StatelessWidget {
  const QuoteStockCard({
    super.key,
    required this.symbol,
    this.name,
    this.onTap,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.metrics = const [],
    this.badge,
    this.footer,
  });

  final String symbol;
  final String? name;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final List<QuoteMetric> metrics;
  final String? badge;

  /// Shown under the metrics, e.g. action buttons.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final catalog = context.read<StockCatalog>().find(symbol);
    final displayName = name ?? catalog?.name ?? symbol;
    final fallback = Money(catalog?.ltpPaise ?? 0);
    final live = context.read<MarketFeed>().quoteOf(symbol);
    if (live == null) {
      return _card(
        context: context,
        name: displayName,
        ltp: fallback,
        previousClose: fallback,
      );
    }
    // Hidden IndexedStack tabs get TickerMode(enabled: false): skip the 100ms
    // subscription and paint the last quote; re-subscribes when shown again.
    if (!TickerMode.valuesOf(context).enabled) {
      final quote = live.value;
      return _card(
        context: context,
        name: quote.name.isEmpty ? displayName : quote.name,
        ltp: quote.ltp,
        previousClose: quote.previousClose,
      );
    }
    return ValueListenableBuilder<Quote>(
      valueListenable: live,
      builder: (context, quote, _) {
        return _card(
          context: context,
          name: quote.name.isEmpty ? displayName : quote.name,
          ltp: quote.ltp,
          previousClose: quote.previousClose,
        );
      },
    );
  }

  Widget _card({
    required BuildContext context,
    required String name,
    required Money ltp,
    required Money previousClose,
  }) {
    final change = ltp - previousClose;
    final up = change.paise > 0;
    final tone = AppColors.forChange(change.paise);
    final scheme = Theme.of(context).colorScheme;
    final initials = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      ?leading,
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: scheme.primary.withValues(alpha: 0.1),
                        child: Text(
                          initials,
                          style: AppTextStyles.size12.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      const Gap(10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    symbol,
                                    style: AppTextStyles.size15.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const Gap(10),
                                Text(
                                  ltp.inr,
                                  style: AppTextStyles.size15.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Gap(2),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.size12.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                const Gap(10),
                                Row(
                                  children: [
                                    if (change.paise != 0) ...[
                                      Icon(
                                        up
                                            ? Icons.trending_up
                                            : Icons.trending_down,
                                        color: tone,
                                        size: 16,
                                      ),
                                      const Gap(2),
                                    ],
                                    Text(
                                      '${change.signed} (${change.percentOf(previousClose)})',
                                      style: AppTextStyles.size12.copyWith(
                                        fontSize: 13,
                                        color: tone,
                                        fontWeight: FontWeight.w500,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  if (badge != null) ...[
                    const Gap(8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        badge!,
                        style: AppTextStyles.size12.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                  if (metrics.isNotEmpty) ...[
                    const Gap(12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          for (var i = 0; i < metrics.length; i++) ...[
                            if (i > 0)
                              Container(
                                width: 1,
                                height: 28,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                color: AppColors.divider,
                              ),
                            Expanded(child: _metric(metrics[i])),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (footer != null) ...[const Gap(10), footer!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _metric(QuoteMetric metric) {
    return Column(
      children: [
        Text(
          metric.label,
          style: AppTextStyles.size12.copyWith(color: AppColors.textMuted),
        ),
        const Gap(2),
        Text(
          metric.value,
          style: AppTextStyles.size14.copyWith(
            fontWeight: FontWeight.w500,
            color: metric.color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
