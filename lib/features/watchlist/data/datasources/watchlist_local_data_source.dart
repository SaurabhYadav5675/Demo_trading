import 'dart:convert';

import 'package:demo_trading/features/watchlist/data/models/watchlist_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WatchlistLocalDataSource {
  static const _key = 'watchlists';

  Future<List<WatchlistModel>> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) {
        return const [];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      final lists = <WatchlistModel>[];
      for (final item in decoded) {
        if (item is! Map) {
          continue;
        }
        final model = WatchlistModel.fromJson(Map<String, dynamic>.from(item));
        if (model.id.isEmpty || model.name.isEmpty) {
          continue;
        }
        lists.add(model);
      }
      return lists;
    } catch (_) {
      return const [];
    }
  }

  Future<void> write(List<WatchlistModel> watchlists) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      watchlists.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_key, encoded);
  }
}
