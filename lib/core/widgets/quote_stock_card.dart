import 'package:demo_trading/core/catalog/stock_catalog.dart';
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
  });

  final String symbol;
  final String? name;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final List<QuoteMetric> metrics;
  final String? badge;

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
    final down = change.paise < 0;
    final tone = up
        ? const Color(0xFF14804A)
        : down
        ? const Color(0xFFC62828)
        : const Color(0xFF5C6570);
    final scheme = Theme.of(context).colorScheme;
    final initials = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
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
                            Text(
                              symbol,
                              style: AppTextStyles.size15.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Gap(2),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.size12.copyWith(
                                color: Colors.black.withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap(8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            ltp.inr,
                            style: AppTextStyles.size15.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const Gap(4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${change.signed}  ${change.percentOf(previousClose)}',
                              style: AppTextStyles.size11.copyWith(
                                color: tone,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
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
                          color: Colors.black.withValues(alpha: 0.5),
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
                        color: const Color(0xFFF6F7F8),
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
                                color: Colors.black.withValues(alpha: 0.08),
                              ),
                            Expanded(child: _metric(metrics[i])),
                          ],
                        ],
                      ),
                    ),
                  ],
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
          style: AppTextStyles.size11.copyWith(
            color: Colors.black.withValues(alpha: 0.5),
          ),
        ),
        const Gap(2),
        Text(
          metric.value,
          style: AppTextStyles.size12.copyWith(
            fontWeight: FontWeight.w700,
            color: metric.color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
