import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  final String baseUrl = "https://dummyjson.com/products/category/fragrances";

  Future<List<Product>> fetchProducts() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      // تعديل حاسم: وضعنا مهلة ثانيتين فقط للاتصال بالإنترنت لمنع تعليق الشاشة في الويب
      final response = await http.get(Uri.parse(baseUrl)).timeout(
            const Duration(seconds: 2),
          );

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        // حفظ البيانات فور نجاح الاتصال
        await prefs.setString('cached_products', response.body);

        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> jsonList = data['products'] ?? [];

        return jsonList.map((item) => Product.fromJson(item)).toList();
      } else {
        throw Exception('فشل في تحميل المنتجات');
      }
    } catch (e) {
      // وضع الـ Offline: إذا انقطع الإنترنت أو انتهت مهلت ثانيتين، نجلب الكاش فوراً
      print("تم تفعيل وضع الـ Offline وقراءة البيانات المحلية...");

      final String? cachedData = prefs.getString('cached_products');
      if (cachedData != null && cachedData.isNotEmpty) {
        final Map<String, dynamic> data = json.decode(cachedData);
        final List<dynamic> jsonList = data['products'] ?? [];
        return jsonList.map((item) => Product.fromJson(item)).toList();
      }

      // إذا لم تكن هناك بيانات مخزنة والنت مقطوع، نرجع قائمة فارغة آمنة تمنع تعليق الواجهة
      return [];
    }
  }
}
