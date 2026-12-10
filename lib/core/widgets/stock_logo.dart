import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Company logo from `assets/companies/<SYMBOL>.svg`. The symbol must match
/// the file name exactly (case-sensitive); otherwise shows the initials avatar.
class StockLogo extends StatelessWidget {
  const StockLogo({super.key, required this.symbol, this.size = 40});

  final String symbol;
  final double size;

  static const _folder = 'assets/companies/';
  static Set<String>? _assets;
  static Future<Set<String>>? _loading;

  /// Reads the asset manifest once. Call at startup so the first frame
  /// already knows which logos exist; [StockLogo] also loads it lazily.
  static Future<Set<String>> preload() {
    return _loading ??= AssetManifest.loadFromAssetBundle(rootBundle).then((
      manifest,
    ) {
      return _assets = {
        for (final key in manifest.listAssets())
          if (key.startsWith(_folder)) key,
      };
    });
  }

  static String _pathOf(String symbol) => '$_folder$symbol.svg';

  @override
  Widget build(BuildContext context) {
    final assets = _assets;
    if (assets != null) {
      return _build(context, assets);
    }
    return FutureBuilder<Set<String>>(
      future: preload(),
      builder: (context, snapshot) {
        return _build(context, snapshot.data ?? const {});
      },
    );
  }

  Widget _build(BuildContext context, Set<String> assets) {
    final path = _pathOf(symbol);
    if (!assets.contains(path)) {
      return _fallback(context);
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipOval(
        child: SvgPicture.asset(
          path,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => _fallback(context),
        ),
      ),
    );
  }

  Widget _fallback(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final initials = symbol.length >= 2 ? symbol.substring(0, 2) : symbol;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: primary.withValues(alpha: 0.1),
      child: Text(
        initials,
        style: AppTextStyles.size12.copyWith(
          fontWeight: FontWeight.w700,
          color: primary,
        ),
      ),
    );
  }
}
