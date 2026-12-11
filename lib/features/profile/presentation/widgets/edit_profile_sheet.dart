import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/anims/bottom_sheet_anim.dart';
import 'package:demo_trading/core/widgets/anims/rotating_widget.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key, required this.user});

  final AppUser user;

  static Future<void> show(BuildContext context, AppUser user) {
    return showSlidingUpSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.surface,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: EditProfileSheet(user: user),
      ),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _email;
  String? _error;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController(text: widget.user.firstName);
    _last = TextEditingController(text: widget.user.lastName ?? '');
    _email = TextEditingController(text: widget.user.email ?? '');
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 1.4),
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(10),
              topRight: Radius.circular(10),
            ),
          ),
          padding: EdgeInsetsGeometry.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Edit profile',
                  style: AppTextStyles.size18.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Gap(6),
              RotatingWidget(
                rotations: 1,
                rotationDuration: const Duration(milliseconds: 300),
                exitDuration: const Duration(milliseconds: 300),
                onSuccess: () {
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: const SizedBox(
                  height: 22,
                  width: 22,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.textPrimary,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.onDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Gap(16),
              TextField(
                controller: _first,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'First name',
                  border: OutlineInputBorder(),
                ),
              ),
              const Gap(12),
              TextField(
                controller: _last,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Last name',
                  border: OutlineInputBorder(),
                ),
              ),
              const Gap(12),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const Gap(8),
                Text(
                  _error!,
                  style: AppTextStyles.size12.copyWith(color: AppColors.loss),
                ),
              ],
              const Gap(20),
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Save'),
              ),
              const Gap(20),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final first = _first.text.trim();
    if (first.isEmpty) {
      setState(() => _error = 'First name is required');
      return;
    }
    final last = _last.text.trim();
    final email = _email.text.trim();
    await context.read<SessionCubit>().updateProfile(
      firstName: first,
      lastName: last.isEmpty ? null : last,
      email: email.isEmpty ? null : email,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}
