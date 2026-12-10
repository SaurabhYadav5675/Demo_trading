import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/cart/presentation/cart_actions.dart';
import 'package:demo_trading/features/watchlist/presentation/watchlist.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_name_editor.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_stock_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import 'cubit/watchlist_cubit.dart';
import 'cubit/watchlist_state.dart';
import 'package:demo_trading/features/watchlist/domain/entities/watchlist.dart'
    as domain;

class WatchlistPanel extends StatefulWidget {
  const WatchlistPanel({
    super.key,
    required this.state,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
  });

  final WatchlistReady state;
  final VoidCallback onCreate;
  final ValueChanged<domain.Watchlist> onEdit;
  final ValueChanged<domain.Watchlist> onDelete;

  @override
  State<WatchlistPanel> createState() => WatchlistPanelState();
}

class WatchlistPanelState extends State<WatchlistPanel>
    with TickerProviderStateMixin {
  TabController? _controller;
  var _syncing = false;

  @override
  void initState() {
    super.initState();
    _bindController(widget.state);
  }

  @override
  void didUpdateWidget(covariant WatchlistPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_tabsChanged(oldWidget.state, widget.state)) {
      _controller?.removeListener(_onTabChanged);
      _controller?.dispose();
      _controller = null;
      _bindController(widget.state);
      return;
    }
    _showSelectedTab();
  }

  @override
  void dispose() {
    _controller?.removeListener(_onTabChanged);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watchlists = widget.state.watchlists;
    final selected = widget.state.selected ?? watchlists.first;
    final tabs = _controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Gap(14),
        Row(
          children: [
            Expanded(
              child: WatchlistNameEditor(
                key: ValueKey(selected.id),
                name: selected.name,
                validate: (name) => context.read<WatchlistCubit>().validateName(
                  name,
                  exceptId: selected.id,
                ),
                onRename: (name) async {
                  final error = await context.read<WatchlistCubit>().rename(
                    id: selected.id,
                    name: name,
                  );
                  if (error != null) {
                    showToast(error);
                  }
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                visualDensity: VisualDensity(horizontal: -4, vertical: -4),
                padding: EdgeInsets.zero,
                tooltip: 'Delete',
                onPressed: () => widget.onDelete(selected),
                icon: const Icon(Icons.delete_outline, size: 18),
              ),
            ),
            const Gap(2),
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                visualDensity: VisualDensity(horizontal: -4, vertical: -4),
                padding: EdgeInsets.zero,
                tooltip: 'Add watchlist',
                onPressed: widget.onCreate,
                icon: const Icon(Icons.add, size: 18),
              ),
            ),
          ],
        ),
        if (tabs != null)
          TabBar(
            controller: tabs,
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: AppColors.textHint,
            dividerHeight: 1.4,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorPadding: EdgeInsetsGeometry.symmetric(
              horizontal: 4,
              vertical: 10,
            ),
            indicator: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            labelStyle: AppTextStyles.size14.copyWith(
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
            unselectedLabelStyle: AppTextStyles.size14,
            tabs: [
              for (final watchlist in watchlists) Tab(text: watchlist.name),
            ],
          ),
        const Gap(12),
        Expanded(
          child: tabs == null
              ? _SymbolList(
                  watchlist: selected,
                  onAdd: () => widget.onEdit(selected),
                )
              : TabBarView(
                  controller: tabs,
                  children: [
                    for (final watchlist in watchlists)
                      _SymbolList(
                        key: ValueKey(watchlist.id),
                        watchlist: watchlist,
                        onAdd: () => widget.onEdit(watchlist),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OutlinedButton.icon(
            onPressed: () => widget.onEdit(selected),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add stocks'),
          ),
        ),
      ],
    );
  }

  void _bindController(WatchlistReady state) {
    if (state.watchlists.length < 2) {
      return;
    }
    final index = _indexOf(state);
    _controller = TabController(
      length: state.watchlists.length,
      vsync: this,
      initialIndex: index,
    );
    _controller!.addListener(_onTabChanged);
  }

  void _onTabChanged() {
    final controller = _controller;
    if (controller == null || _syncing || controller.indexIsChanging) {
      return;
    }
    final watchlists = widget.state.watchlists;
    if (controller.index < 0 || controller.index >= watchlists.length) {
      return;
    }
    final id = watchlists[controller.index].id;
    if (id != widget.state.selectedId) {
      context.read<WatchlistCubit>().select(id);
    }
  }

  void _showSelectedTab() {
    final controller = _controller;
    if (controller == null) {
      return;
    }
    final index = _indexOf(widget.state);
    if (controller.index == index) {
      return;
    }
    _syncing = true;
    controller.index = index;
    _syncing = false;
  }

  int _indexOf(WatchlistReady state) {
    final selectedId = state.selectedId;
    final index = state.watchlists.indexWhere((item) => item.id == selectedId);
    if (index < 0) {
      return 0;
    }
    return index;
  }

  bool _tabsChanged(WatchlistReady previous, WatchlistReady next) {
    if (previous.watchlists.length != next.watchlists.length) {
      return true;
    }
    for (var i = 0; i < previous.watchlists.length; i++) {
      final before = previous.watchlists[i];
      final after = next.watchlists[i];
      if (before.id != after.id || before.name != after.name) {
        return true;
      }
    }
    return false;
  }
}

class _SymbolList extends StatelessWidget {
  const _SymbolList({super.key, required this.watchlist, required this.onAdd});

  final domain.Watchlist watchlist;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (watchlist.symbols.isEmpty) {
      return WatchlistMessageBody(
        message: 'This watchlist is empty',
        detail: 'Add stocks from the top 10.',
        action: 'Add stocks',
        onPressed: onAdd,
      );
    }

    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      itemCount: watchlist.symbols.length,
      onReorder: (oldIndex, newIndex) {
        context.read<WatchlistCubit>().reorder(
          id: watchlist.id,
          oldIndex: oldIndex,
          newIndex: newIndex,
        );
      },
      itemBuilder: (context, index) {
        final symbol = watchlist.symbols[index];
        return WatchlistStockRow(
          key: ValueKey('${watchlist.id}-$symbol'),
          index: index,
          symbol: symbol,
          onRemove: () {
            context.read<WatchlistCubit>().removeSymbol(
              id: watchlist.id,
              symbol: symbol,
            );
          },
        );
      },
    );
  }
}
