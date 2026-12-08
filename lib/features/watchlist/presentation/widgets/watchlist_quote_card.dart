import 'package:demo_trading/core/catalog/demo_stocks.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/utils/money.dart';
import 'package:flutter/material.dart';

class WatchlistQuoteCard extends StatelessWidget {
  const WatchlistQuoteCard({
    super.key,
    required this.stock,
    this.onTap,
    this.leading,
    this.trailing,
    this.enabled = true,
    this.footer,
  });

  final DemoStock stock;
  final VoidCallback? onTap;
  final Widget? leading;
  final Widget? trailing;
  final bool enabled;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final price = Money(stock.ltpPaise);
    final change = const Money(0);
    final changeColor = Colors.black.withValues(alpha: 0.6);

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black.withValues(alpha: 0.2)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 8, 10),
          child: Row(
            children: [
              ?leading,
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: enabled ? onTap : null,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stock.symbol,
                              style: AppTextStyles.size14.copyWith(
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          Text(
                            price.inr,
                            style: AppTextStyles.size14.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stock.name,
                              style: AppTextStyles.size12.copyWith(
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          Text(
                            '${change.signed}  ${change.percentOf(price)}',
                            style: AppTextStyles.size12.copyWith(
                              color: changeColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (footer case final note?)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            note,
                            style: AppTextStyles.size12.copyWith(
                              color: Colors.black.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
