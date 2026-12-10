import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PhoneInput extends StatelessWidget {
  const PhoneInput({
    super.key,
    required this.controller,
    required this.readOnly,
    required this.onChanged,
    this.onEdit,
  });

  final TextEditingController controller;
  final bool readOnly;
  final ValueChanged<String> onChanged;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Phone Number'.toUpperCase(),
          style: AppTextStyles.size14.copyWith(
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          maxLength: 10,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: onChanged,
          style: AppTextStyles.size18.copyWith(fontWeight: FontWeight.w600),
          decoration: InputDecoration(
            counterText: '',
            hintText: 'Enter contact number',
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 12, right: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '+91',
                    style: AppTextStyles.size18.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 28,
                    child: VerticalDivider(
                      color: AppColors.textHint,
                      width: 1,
                      thickness: 1,
                    ),
                  ),
                ],
              ),
            ),
            suffixIcon: readOnly && onEdit != null
                ? IconButton(
                    onPressed: onEdit,
                    icon: Icon(Icons.mode_edit_outlined, color: scheme.primary),
                  )
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 18,
            ),
          ),
        ),
      ],
    );
  }
}
