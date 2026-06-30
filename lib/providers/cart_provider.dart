import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  // تحويل البيانات إلى Map لرفعها إلى Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': product.id,
      'name': product.name,
      'category': product.category,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'quantity': quantity,
    };
  }

  // إنشاء الكائن عند القراءة من Firestore
  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        category: map['category'] ?? '',
        price: (map['price'] as num).toDouble(),
        imageUrl: map['imageUrl'] ?? '',
        description: '',
      ),
      quantity: map['quantity'] ?? 1,
    );
  }
}

class CartProvider extends ChangeNotifier {
  List<CartItem> _items = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // إرجاع نسخة من القائمة لحمايتها من التعديل الخارجي
  List<CartItem> get items => [..._items];

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get totalPrice {
    return _items.fold<double>(
        0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }

  // 🔄 جلب السلة سحابياً للمستخدم الحالي عند فتح التطبيق أو تسجيل الدخول
  void fetchCartFromFirebase() async {
    if (kIsWeb) return; // تخطي الويب أثناء التطوير الموضعي

    final user = _auth.currentUser;
    if (user == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .get();

      _items =
          snapshot.docs.map((doc) => CartItem.fromMap(doc.data())).toList();
      notifyListeners();
    } catch (e) {
      debugPrint("Error fetching cart: $e");
    }
  }

  // 🛒 إضافة منتج للسلة (محلياً وسحابياً)
  void addToCart(Product product) async {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();

    // المزامنة مع Firestore
    if (!kIsWeb) {
      final user = _auth.currentUser;
      if (user != null) {
        final item = _items.firstWhere((i) => i.product.id == product.id);
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('cart')
            .doc(product.id)
            .set(item.toMap());
      }
    }
  }

  // 🗑 حذف منتج نهائياً من السلة
  void removeFromCart(String productId) async {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();

    if (!kIsWeb) {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore
            .collection('users')
            .doc(user.uid)
            .collection('cart')
            .doc(productId)
            .delete();
      }
    }
  }

  // ➕ زيادة الكمية بمقدار 1
  void increaseQuantity(String productId) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();

      if (!kIsWeb) {
        final user = _auth.currentUser;
        if (user != null) {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('cart')
              .doc(productId)
              .update({'quantity': _items[index].quantity});
        }
      }
    }
  }

  // ➖ إنقاص الكمية بمقدار 1 أو الحذف تلقائياً إن وصلت للصفر
  void decreaseQuantity(String productId) async {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      final user = _auth.currentUser;

      if (_items[index].quantity > 1) {
        _items[index].quantity--;
        notifyListeners();

        if (!kIsWeb && user != null) {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('cart')
              .doc(productId)
              .update({'quantity': _items[index].quantity});
        }
      } else {
        _items.removeAt(index);
        notifyListeners();

        if (!kIsWeb && user != null) {
          await _firestore
              .collection('users')
              .doc(user.uid)
              .collection('cart')
              .doc(productId)
              .delete();
        }
      }
    }
  }

  // 🧹 تفريغ السلة بالكامل (عند إتمام الشراء بنجاح مثلاً)
  void clearCart() async {
    _items.clear();
    notifyListeners();

    if (!kIsWeb) {
      final user = _auth.currentUser;
      if (user != null) {
        final cartRef =
            _firestore.collection('users').doc(user.uid).collection('cart');
        final snapshots = await cartRef.get();
        for (var doc in snapshots.docs) {
          await doc.reference.delete();
        }
      }
    }
  }
}
