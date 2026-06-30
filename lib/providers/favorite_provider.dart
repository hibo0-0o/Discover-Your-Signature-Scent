import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'dart:async'; // تم استيراده لإدارة اشتراكات الـ Streams بأمان
import '../models/product_model.dart';

class FavoriteProvider extends ChangeNotifier {
  // 🟢 تعديل الـ Getters لترجع نال (null) فوراً على الويب لمنع المتصفح من لمس الـ instance
  FirebaseFirestore? get _firestore =>
      kIsWeb ? null : FirebaseFirestore.instance;
  FirebaseAuth? get _auth => kIsWeb ? null : FirebaseAuth.instance;

  List<Product> _favorites = [];

  // تحسين: إرجاع نسخة لحماية القائمة من التعديل الخارجي بدون الـ Provider
  List<Product> get favorites => [..._favorites];

  // لتخزين اشتراك الفايربيس وإلغائه عند تغيير المستخدم لتفادي تسريب البيانات أو الأخطاء
  StreamSubscription<QuerySnapshot>? _favoritesSubscription;

  FavoriteProvider() {
    // 🌐 إذا كنا على الويب، لا نشغل مستمع الفايربيس لتفادي الشاشة الحمراء
    if (!kIsWeb) {
      _initFavoriteListener();
    }
  }

  get items => null;

  get totalItems => null;

  // الاستماع للتغيرات في قاعدة البيانات بشكل حي (Real-time) للأجهزة المحمولة
  void _initFavoriteListener() {
    // 🟢 التعديل: إضافة علامات || الصحيحة لضمان عمل الـ Listener
    if (kIsWeb || _auth == null || _firestore == null) return;

    try {
      _auth!.authStateChanges().listen((User? user) {
        // إلغاء الاشتراك القديم فوراً عند خروج المستخدم أو تبديل الحساب
        _favoritesSubscription?.cancel();

        if (user != null) {
          _favoritesSubscription = _firestore!
              .collection('users')
              .doc(user.uid)
              .collection('favorites')
              .snapshots()
              .listen((snapshot) {
            _favorites = snapshot.docs.map((doc) {
              // استخدام الدالة المحدثة التي تستقبل البيانات مع الـ Document ID بأمان
              return Product.fromFirestore(
                  doc.data() as Map<String, dynamic>, doc.id);
            }).toList();
            notifyListeners();
          }, onError: (error) {
            if (kDebugMode) print("⚠️ الـ Stream واجه خطأ: $error");
          });
        } else {
          _favorites = [];
          notifyListeners();
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print("⚠️ Live listener error: $e");
      }
    }
  }

  bool isFavorite(Product product) {
    return _favorites.any((item) => item.id == product.id);
  }

  // إضافة أو إزالة المنتج من المفضلة (يدعم الويب محلياً، ويدعم المحمول سحابياً)
  Future<void> toggleFavorite(Product product) async {
    // 🌐 إذا كنا على الويب، نقوم بإدارتها محلياً في الذاكرة فوراً لتشتغل الواجهة تماماً
    if (kIsWeb) {
      if (isFavorite(product)) {
        _favorites.removeWhere((item) => item.id == product.id);
      } else {
        _favorites.add(product);
      }
      notifyListeners();
      return; // إنهاء الدالة هنا للويب وعدم النزول لأكواد الفايربيس بالأسفل
    }

    // 📱 كود الموبايل والمحاكي السحابي الحقيقي
    if (_auth == null || _firestore == null) return;

    User? user = _auth!.currentUser;
    if (user == null) {
      if (kDebugMode) {
        print("يجب تسجيل الدخول أولاً");
      }
      return;
    }

    final docRef = _firestore!
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(product.id);

    try {
      if (isFavorite(product)) {
        // إزالة من المفضلة سحابياً
        await docRef.delete();
      } else {
        // 🟢 رفع البيانات السحابية بالكامل باستخدام الدالة الموحدة المجهزة في الـ Model
        await docRef.set(product.toFirestore());
      }
    } catch (e) {
      if (kDebugMode) {
        print("❌ خطأ أثناء تحديث المفضلة سحابياً: $e");
      }
    }
  }

  @override
  void dispose() {
    // تنظيف وإغلاق السناب شوت عند تدمير الـ Provider لمنع الـ Memory Leak
    _favoritesSubscription?.cancel();
    super.dispose();
  }
}
