import 'package:demo_trading/core/theme/app_theme.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_state.dart';
import 'package:demo_trading/features/auth/presentation/widgets/auth_sheet.dart';
import 'package:demo_trading/features/dashboard/presentation/dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Demo Trading',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const SetupScreen(),
    );
  }
}

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  @override
  void initState() {
    super.initState();
    context.read<SessionCubit>().restoreSession();
  }

  void proceedUser() {
    AuthSheet.show(context);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return BlocListener<SessionCubit, SessionState>(
      listener: (context, state) {
        if (state is SessionAuthenticated) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const Dashboard()),
          );
        }
      },
      child: Scaffold(
        backgroundColor: scheme.primary,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
            child: Column(
              children: [
                const Spacer(),
                Icon(Icons.show_chart, size: 72, color: scheme.onPrimary),
                const Gap(20),
                Text(
                  'Demo Trading',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size28.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Gap(12),
                Text(
                  'The future of investing starts with US',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size16.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.9),
                    height: 1.4,
                  ),
                ),
                const Gap(8),
                Text(
                  'Watch live markets, build watchlists, and practice orders with a demo wallet.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.size14.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.75),
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                BlocBuilder<SessionCubit, SessionState>(
                  builder: (context, state) {
                    if (state is SessionLoading) {
                      return Column(
                        children: [
                          CircularProgressIndicator(color: scheme.onPrimary),
                          const Gap(16),
                          Text(
                            'Getting your account ready',
                            style: AppTextStyles.size14.copyWith(
                              color: scheme.onPrimary.withValues(alpha: 0.85),
                            ),
                          ),
                          const Gap(32),
                        ],
                      );
                    }
                    if (state is SessionUnauthenticated) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: scheme.onPrimary,
                              foregroundColor: scheme.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => proceedUser(),
                            child: const Text('Login'),
                          ),
                          const Gap(12),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: scheme.onPrimary,
                              side: BorderSide(color: scheme.onPrimary),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => proceedUser(),
                            child: const Text('Sign up'),
                          ),
                          const Gap(8),
                        ],
                      );
                    }
                    return const SizedBox(height: 72);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
