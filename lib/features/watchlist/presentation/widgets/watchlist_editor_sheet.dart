import 'package:demo_trading/core/catalog/stock_catalog.dart';
import 'package:demo_trading/core/theme/app_colors.dart';
import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:demo_trading/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:demo_trading/features/watchlist/presentation/widgets/watchlist_quote_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class WatchlistDraft {
  const WatchlistDraft({required this.name, required this.symbols});

  final String name;
  final List<String> symbols;
}

class WatchlistEditorSheet extends StatefulWidget {
  const WatchlistEditorSheet({
    super.key,
    required this.title,
    required this.actionLabel,
    this.initialName = 'Watchlist',
    this.lockedSymbols = const [],
    this.requireSymbols = false,
    this.takenNames = const [],
  });

  final String title;
  final String actionLabel;
  final String initialName;

  /// The user's other watchlist names; the entered name must not match any.
  final List<String> takenNames;

  /// Symbols already saved in this watchlist. They stay selected and disabled.
  final List<String> lockedSymbols;
  final bool requireSymbols;

  static Future<WatchlistDraft?> show(
    BuildContext context, {
    required String title,
    required String actionLabel,
    String initialName = 'Watchlist',
    List<String> lockedSymbols = const [],
    bool requireSymbols = false,
    List<String> takenNames = const [],
  }) {
    return showModalBottomSheet<WatchlistDraft>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final media = MediaQuery.of(context);
        final height = (media.size.height * 0.88 - media.viewInsets.bottom)
            .clamp(320.0, media.size.height * 0.88);
        return Padding(
          padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
          child: SizedBox(
            height: height,
            child: WatchlistEditorSheet(
              title: title,
              actionLabel: actionLabel,
              initialName: initialName,
              lockedSymbols: lockedSymbols,
              requireSymbols: requireSymbols,
              takenNames: takenNames,
            ),
          ),
        );
      },
    );
  }

  @override
  State<WatchlistEditorSheet> createState() => _WatchlistEditorSheetState();
}

class _WatchlistEditorSheetState extends State<WatchlistEditorSheet> {
  late final TextEditingController _name;
  late final TextEditingController _search;
  late final Set<String> _locked;
  final List<String> _added = [];
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName);
    _search = TextEditingController();
    _locked = widget.lockedSymbols.toSet();
  }

  @override
  void dispose() {
    _name.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final stocks = [
      for (final stock in context.read<StockCatalog>().all)
        if (query.isEmpty ||
            stock.symbol.toLowerCase().contains(query) ||
            stock.name.toLowerCase().contains(query))
          stock,
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: AppTextStyles.size18.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const Gap(8),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Watchlist name',
              errorText: _nameError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) {
              if (_nameError != null) {
                setState(() => _nameError = null);
              }
            },
          ),
          const Gap(12),
          TextField(
            controller: _search,
            decoration: const InputDecoration(
              hintText: 'Search stocks',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const Gap(12),
          Expanded(
            child: stocks.isEmpty
                ? Center(
                    child: Text(
                      'No stocks match your search',
                      style: AppTextStyles.size14.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: stocks.length,
                    itemBuilder: (context, index) {
                      final stock = stocks[index];
                      final locked = _locked.contains(stock.symbol);
                      final checked = locked || _added.contains(stock.symbol);
                      return WatchlistQuoteCard(
                        stock: stock,
                        enabled: !locked,
                        footer: locked ? 'Already added' : null,
                        onTap: locked ? null : () => _toggle(stock.symbol),
                        leading: Checkbox(
                          visualDensity: VisualDensity(
                            horizontal: -4,
                            vertical: -4,
                          ),
                          value: checked,
                          onChanged: locked
                              ? null
                              : (_) => _toggle(stock.symbol),
                        ),
                      );
                    },
                  ),
          ),
          const Gap(12),
          FilledButton(onPressed: _save, child: Text(widget.actionLabel)),
        ],
      ),
    );
  }

  void _toggle(String symbol) {
    if (_locked.contains(symbol)) {
      return;
    }
    setState(() {
      if (_added.contains(symbol)) {
        _added.remove(symbol);
      } else {
        _added.add(symbol);
      }
    });
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Enter a watchlist name');
      return;
    }
    final duplicate = duplicateNameError(name, widget.takenNames);
    if (duplicate != null) {
      setState(() => _nameError = duplicate);
      return;
    }
    final symbols = <String>[
      for (final symbol in widget.lockedSymbols) symbol,
      for (final symbol in _added)
        if (!_locked.contains(symbol)) symbol,
    ];
    if (widget.requireSymbols && symbols.isEmpty) {
      setState(() => _nameError = 'Add at least one stock');
      return;
    }
    Navigator.of(context).pop(WatchlistDraft(name: name, symbols: symbols));
  }
}
