import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/auth/domain/entities/app_user.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({super.key, required this.user});

  final AppUser user;

  static Future<void> show(BuildContext context, AppUser user) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: EditProfileSheet(user: user),
        );
      },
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.handle,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const Gap(16),
          Text(
            'Edit profile',
            style: AppTextStyles.size20.copyWith(fontWeight: FontWeight.w700),
          ),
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
        ],
      ),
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
