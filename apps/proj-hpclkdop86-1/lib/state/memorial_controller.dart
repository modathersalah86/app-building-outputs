import 'package:flutter/foundation.dart';

import '../data/memorial_data.dart';
import '../models/memorial_item.dart';
import '../utils/format.dart';

class MemorialController extends ChangeNotifier {
  final Set<String> _favoriteIds = <String>{};

  List<MemorialItem> get items => kMemorialItems;

  int get favoriteCount => _favoriteIds.length;

  List<MemorialItem> get favorites => kMemorialItems
      .where((MemorialItem item) => _favoriteIds.contains(item.id))
      .toList(growable: false);

  MemorialItem get featured =>
      kMemorialItems.firstWhere((MemorialItem item) => item.isFeatured);

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
  }

  void clearFavorites() {
    if (_favoriteIds.isEmpty) {
      return;
    }
    _favoriteIds.clear();
    notifyListeners();
  }

  List<MemorialItem> filtered({MemorialKind? kind, String query = ''}) {
    final String needle = normalizeArabic(query);
    return kMemorialItems.where((MemorialItem item) {
      if (kind != null && item.kind != kind) {
        return false;
      }
      if (needle.isEmpty) {
        return true;
      }
      return normalizeArabic(item.searchableText).contains(needle);
    }).toList(growable: false);
  }
}
