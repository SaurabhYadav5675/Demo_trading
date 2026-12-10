import 'package:flutter/material.dart';

/// Single source for every color in the app. Alpha variants are baked in so
/// they stay `const`.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF065C57);

  // Surfaces
  static const background = Color(0xFFF6F7F8);
  static const surface = Colors.white;
  static const surfaceTranslucent = Color(0xCCFFFFFF);
  static const transparent = Colors.transparent;

  // Text and icons
  static const textPrimary = Colors.black;
  static const textSecondary = Color(0x99000000); // 60%
  static const textMuted = Color(0x8C000000); // 55%
  static const textHint = Color(0x66000000); // 40%
  static const textDisabled = Color(0x59000000); // 35%
  static const onDark = Colors.white;
  static const iconMuted = Color(0xFF9AA3AB);

  // Borders and dividers
  static const border = Color(0x1A000000); // 10%
  static const borderStrong = Color(0x4D000000); // 30%
  static const divider = Color(0x14000000); // 8%
  static const handle = Color(0x26000000); // 15%

  // Market / status
  static const profit = Color(0xFF14804A);
  static const loss = Color(0xFFC62828);
  static const neutral = Color(0xFF5C6570);
  static const profitTint = Color(0x1F14804A); // 12%
  static const lossTint = Color(0x1FC62828); // 12%

  // Buttons and chips
  static const chipInactive = Color(0x14000000); // 8%
  static const chipDisabled = Color(0x0A000000); // 4%

  // Overlays
  static const shadow = Colors.black26;
  static const toastBackground = Colors.black;

  /// Green for gains, red for losses, [flat] when zero.
  static Color forChange(num value, {Color flat = neutral}) {
    if (value > 0) {
      return profit;
    }
    if (value < 0) {
      return loss;
    }
    return flat;
  }
}
