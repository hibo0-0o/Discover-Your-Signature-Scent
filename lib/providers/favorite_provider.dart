import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class FavoriteProvider extends ChangeNotifier {
  List<Product> _favorites = [];

  List<Product> get favorites => _favorites;

  int get favoriteCount => _favorites.length;

  FavoriteProvider() {
    _loadFavorites();
  }

  bool isFavorite(Product product) {
    return _favorites.any((item) => item.id == product.id);
  }

  void toggleFavorite(Product product) {
    if (isFavorite(product)) {
      _favorites.removeWhere((item) => item.id == product.id);
    } else {
      _favorites.add(product);
    }
    _saveFavorites();
    notifyListeners();
  }

  // الدالة تستقبل الـ id كـ int وتطابق الكود الأصلي لصفحتكِ تماماً
  // الدالة الآن تقبل نوع dynamic لتقضي على أي تعارض في الأنواع فوراً
  void removeFromFavorites(dynamic productId) {
    _favorites
        .removeWhere((item) => item.id.toString() == productId.toString());
    _saveFavorites();
    notifyListeners();
  }

  // دالة الحفظ الدائم متوافقة مع مسميات موديل العطور الخاص بكِ
  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> encodeData = _favorites.map((item) {
      return json.encode({
        'id': item.id,
        'name': item.name, // تعديل لـ name ليتطابق مع صفحتكِ
        'category': item.category, // إضافة القسم
        'price': item.price,
        'imageUrl': item.imageUrl, // تعديل لـ imageUrl ليتطابق مع صفحتكِ
      });
    }).toList();
    await prefs.setStringList('user_favorites', encodeData);
  }

  // دالة استرجاع المفضلة عند فتح التطبيق
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? cachedFavorites = prefs.getStringList('user_favorites');

    if (cachedFavorites != null) {
      _favorites = cachedFavorites.map((item) {
        final Map<String, dynamic> decoded = json.decode(item);
        return Product.fromJson(decoded);
      }).toList();
      notifyListeners();
    }
  }
}
