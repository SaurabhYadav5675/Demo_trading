import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/core/widgets/app_bar.dart';
import 'package:demo_trading/features/auth/presentation/cubit/session_cubit.dart';
import 'package:demo_trading/features/cart/presentation/cart_actions.dart';
import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart'
    as domain;
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_state.dart';
import 'package:demo_trading/features/watchlist/presentation/watchlist_panel.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_editor_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class Watchlist extends StatelessWidget {
  const Watchlist({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppBarMaster(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: BlocBuilder<WatchlistCubit, WatchlistState>(
            builder: (context, state) {
              return switch (state) {
                WatchlistLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                WatchlistFailure(:final message) => WatchlistMessageBody(
                  message: message,
                  action: 'Retry',
                  onPressed: () {
                    final user = context.read<SessionCubit>().currentUser;
                    if (user != null) {
                      context.read<WatchlistCubit>().load(user.id);
                    }
                  },
                ),
                WatchlistReady(:final watchlists) when watchlists.isEmpty =>
                  WatchlistMessageBody(
                    message: 'No watchlists yet',
                    detail: 'Create a watchlist and add stocks',
                    action: 'Add watchlist',
                    onPressed: () => _create(context),
                  ),
                WatchlistReady() => WatchlistPanel(
                  state: state,
                  onCreate: () => _create(context),
                  onEdit: (watchlist) => _edit(context, watchlist),
                  onDelete: (watchlist) => _delete(context, watchlist),
                ),
              };
            },
          ),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
    final current = context.read<WatchlistCubit>().state;
    final existing = current is WatchlistReady
        ? current.watchlists
        : const <domain.Watchlist>[];
    final draft = await WatchlistEditorSheet.show(
      context,
      title: 'New watchlist',
      actionLabel: 'Create',
      initialName: _nextName(existing),
      requireSymbols: true,
      takenNames: context.read<WatchlistCubit>().namesTaken(),
    );
    if (draft == null || !context.mounted) {
      return;
    }
    final error = await context.read<WatchlistCubit>().create(
      name: draft.name,
      symbols: draft.symbols,
    );
    if (error != null) {
      showToast(error);
    }
  }

  Future<void> _edit(BuildContext context, domain.Watchlist watchlist) async {
    final draft = await WatchlistEditorSheet.show(
      context,
      title: 'Edit watchlist',
      actionLabel: 'Save',
      initialName: watchlist.name,
      lockedSymbols: watchlist.symbols,
      takenNames: context.read<WatchlistCubit>().namesTaken(
        exceptId: watchlist.id,
      ),
    );
    if (draft == null || !context.mounted) {
      return;
    }
    final error = await context.read<WatchlistCubit>().update(
      id: watchlist.id,
      name: draft.name,
      symbols: draft.symbols,
    );
    if (error != null) {
      showToast(error);
    }
  }

  Future<void> _delete(BuildContext context, domain.Watchlist watchlist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete watchlist'),
          content: Text('Delete "${watchlist.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    await context.read<WatchlistCubit>().delete(watchlist.id);
  }

  String _nextName(List<domain.Watchlist> watchlists) {
    const base = 'Watchlist';
    final names = watchlists.map((item) => item.name.toLowerCase()).toSet();
    if (!names.contains(base.toLowerCase())) {
      return base;
    }
    var index = 2;
    while (names.contains('$base $index'.toLowerCase())) {
      index++;
    }
    return '$base $index';
  }
}

class WatchlistMessageBody extends StatelessWidget {
  const WatchlistMessageBody({
    super.key,
    required this.message,
    required this.action,
    required this.onPressed,
    this.detail,
  });

  final String message;
  final String? detail;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const Gap(12),
            Text(
              message,
              style: AppTextStyles.size16.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            if (detail != null) ...[
              const Gap(6),
              Text(
                detail!,
                style: AppTextStyles.size14.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            const Gap(16),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
