import 'package:demo_trading/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

/// Watchlist title. Editing stays in this widget so typing does not rebuild the list.
class WatchlistNameEditor extends StatefulWidget {
  const WatchlistNameEditor({
    super.key,
    required this.name,
    required this.onRename,
  });

  final String name;
  final ValueChanged<String> onRename;

  @override
  State<WatchlistNameEditor> createState() => _WatchlistNameEditorState();
}

class _WatchlistNameEditorState extends State<WatchlistNameEditor> {
  late final TextEditingController _controller;
  var _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.name);
  }

  @override
  void didUpdateWidget(covariant WatchlistNameEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.name != widget.name) {
      _controller.text = widget.name;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _nameChanged => _controller.text.trim() != widget.name;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.size18.copyWith(fontWeight: FontWeight.w600);

    return Row(
      children: [
        Expanded(
          child: _editing
              ? TextField(
                  controller: _controller,
                  autofocus: true,
                  style: style,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _confirm(),
                )
              : Text(
                  widget.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
        ),
        IconButton(tooltip: _tooltip, onPressed: _onPressed, icon: Icon(_icon)),
      ],
    );
  }

  String get _tooltip {
    if (!_editing) {
      return 'Edit';
    }
    return _nameChanged ? 'Save' : 'Cancel';
  }

  IconData get _icon {
    if (!_editing) {
      return Icons.edit_outlined;
    }
    return _nameChanged ? Icons.check : Icons.close;
  }

  void _onPressed() {
    if (!_editing) {
      setState(() {
        _controller.text = widget.name;
        _editing = true;
      });
      return;
    }
    if (!_nameChanged) {
      setState(() => _editing = false);
      return;
    }
    _confirm();
  }

  void _confirm() {
    final next = _controller.text.trim();
    if (next.isEmpty || next == widget.name) {
      setState(() {
        _controller.text = widget.name;
        _editing = false;
      });
      return;
    }
    widget.onRename(next);
    setState(() => _editing = false);
  }
}
