import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/anims/rotating_widget.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_state.dart';
import 'package:demo_trading/features/auth/presentation/widgets/otp_input.dart';
import 'package:demo_trading/features/auth/presentation/widgets/phone_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  late final TextEditingController _number;
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _otp = TextEditingController();

  @override
  void initState() {
    super.initState();
    _number = TextEditingController(
      text: context.read<AuthCubit>().state.mobile,
    );
  }

  @override
  void dispose() {
    _number.dispose();
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<AuthCubit, AuthFlowState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, con) {
            final viewInsets = MediaQuery.of(context).viewInsets.bottom;
            final screenHeight = MediaQuery.of(context).size.height;
            final safeHeight = screenHeight * 0.8;

            final maxAllowedHeight = safeHeight;
            return AnimatedContainer(
              constraints: BoxConstraints(maxHeight: maxAllowedHeight),
              padding: EdgeInsets.only(bottom: viewInsets),
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.textSecondary,
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Create account',
                            style: AppTextStyles.size24.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Gap(12),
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
                            height: 28,
                            width: 28,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.textPrimary,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.onDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Gap(14),
                            Text(
                              'This number is new. Add your details and verify OTP to sign up.',
                              style: AppTextStyles.size16.copyWith(
                                height: 1.3,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Gap(16),
                            PhoneInput(
                              controller: _number,
                              readOnly: true,
                              onChanged: (_) {},
                              onEdit: () {
                                _otp.clear();
                                context.read<AuthCubit>().editNumber();
                              },
                            ),
                            const Gap(16),
                            TextField(
                              controller: _firstName,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'First name',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const Gap(12),
                            TextField(
                              controller: _lastName,
                              textCapitalization: TextCapitalization.words,
                              decoration: InputDecoration(
                                labelText: 'Last name (optional)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const Gap(12),
                            TextField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: 'Email (optional)',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const Gap(20),
                            OtpInput(controller: _otp),
                            if (state.error != null) ...[
                              const Gap(8),
                              Text(
                                state.error!,
                                style: AppTextStyles.size12.copyWith(
                                  color: AppColors.loss,
                                ),
                              ),
                            ],
                            const Gap(20),
                            FilledButton(
                              onPressed: () {
                                context.read<AuthCubit>().signUp(
                                  firstName: _firstName.text,
                                  lastName: _lastName.text,
                                  email: _email.text,
                                  otp: _otp.text.trim(),
                                );
                              },
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Sign up',
                                    style: AppTextStyles.size18.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: scheme.onPrimary,
                                    ),
                                  ),
                                  const Gap(6),
                                  Icon(
                                    Icons.arrow_forward_outlined,
                                    color: scheme.onPrimary,
                                  ),
                                ],
                              ),
                            ),
                            const Gap(30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
