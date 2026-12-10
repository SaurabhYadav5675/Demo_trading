import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/anims/rotating_widget.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:demo_trading/features/auth/presentation/cubit/auth_state.dart';
import 'package:demo_trading/features/auth/presentation/widgets/otp_input.dart';
import 'package:demo_trading/features/auth/presentation/widgets/phone_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late final TextEditingController _number;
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
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocBuilder<AuthCubit, AuthFlowState>(
      builder: (context, state) {
        final showOtp = state.step == AuthStep.loginOtp;
        final loading = state.step == AuthStep.loading;
        final canGetOtp = state.canGetOtp && !loading;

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
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.black.withValues(alpha: 0.6),
                          width: 1.2,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Login',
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
                                color: Colors.black,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(10),
                  SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Gap(14),
                          if (showOtp) ...[
                            Text(
                              'Verify your number',
                              style: AppTextStyles.size24.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Gap(8),
                            Text(
                              "We've sent a 4-digit code to your mobile number. Enter it below to continue.",
                              style: AppTextStyles.size16.copyWith(
                                height: 1.3,
                                color: Colors.black.withValues(alpha: 0.6),
                              ),
                            ),
                            const Gap(24),
                          ] else ...[
                            Text(
                              'Enter your mobile number to continue.',
                              style: AppTextStyles.size16.copyWith(
                                color: Colors.black.withValues(alpha: 0.6),
                              ),
                            ),
                            const Gap(10),
                          ],
                          PhoneInput(
                            controller: _number,
                            readOnly: showOtp,
                            onChanged: (value) {
                              context.read<AuthCubit>().updateMobile(value);
                              if (_otp.text.isNotEmpty) {
                                _otp.clear();
                              }
                            },
                            onEdit: showOtp
                                ? () {
                                    _otp.clear();
                                    context.read<AuthCubit>().editNumber();
                                  }
                                : null,
                          ),
                          if (state.error != null) ...[
                            const Gap(8),
                            Text(
                              state.error!,
                              style: AppTextStyles.size12.copyWith(
                                color: const Color(0xFFC62828),
                              ),
                            ),
                          ],
                          if (loading) ...[
                            const Gap(24),
                            const Center(child: CircularProgressIndicator()),
                          ],
                          if (!showOtp && !loading) ...[
                            const Gap(20),
                            Opacity(
                              opacity: canGetOtp ? 1 : 0.6,
                              child: FilledButton(
                                onPressed: canGetOtp
                                    ? () {
                                        FocusScope.of(context).unfocus();
                                        context
                                            .read<AuthCubit>()
                                            .submitNumber();
                                      }
                                    : null,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(50),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Validate',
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
                            ),
                          ],
                          if (showOtp) ...[
                            const Gap(24),
                            OtpInput(controller: _otp),
                            const Gap(20),
                            FilledButton(
                              onPressed: () {
                                context.read<AuthCubit>().verifyLoginOtp(
                                  _otp.text.trim(),
                                );
                              },
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Verify OTP',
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
                          ],
                          const Gap(30),
                        ],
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
