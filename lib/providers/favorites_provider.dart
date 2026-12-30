import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider จัดการรายการโปรด และบันทึกลงเครื่องด้วย SharedPreferences
class FavoritesProvider extends ChangeNotifier {
  static const String _storageKey = 'sackwear_favorite_ids';

  final Set<String> _favoriteIds = {};
  bool _isLoaded = false;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  bool get isLoaded => _isLoaded;
  int get count => _favoriteIds.length;

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  /// โหลดรายการโปรดที่บันทึกไว้เมื่อเปิดแอป
  Future<void> loadFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_storageKey) ?? [];
      _favoriteIds
        ..clear()
        ..addAll(saved);
    } catch (_) {
      _favoriteIds.clear();
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  /// สลับสถานะรายการโปรด (เพิ่ม/ลบ)
  Future<void> toggleFavorite(String productId) async {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, _favoriteIds.toList());
  }
}
