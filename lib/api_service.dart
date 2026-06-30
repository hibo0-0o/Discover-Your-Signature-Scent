import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart'; // ضروري لمعرفة بيئة التشغيل (Web أو Mobile)
import '../models/product_model.dart'; // تأكدي من صحة مسار المودل لديكِ

class ApiService {
  // تحسين: منع الوصول تماماً لـ FirebaseFirestore على الويب لتفادي كراش الإقلاع
  FirebaseFirestore? get _firestore =>
      kIsWeb ? null : FirebaseFirestore.instance;

  Stream<List<Product>> getProductsStream() {
    // 🌐 إذا كنا على المتصفح (Web)، نعيد بيانات تجريبية فوراً لتشغيل الواجهات بسلاسة
    if (kIsWeb) {
      return Stream.value([
        Product(
          id: 'perfume_01',
          name: 'عطر سكِنتيك الملكي',
          category: 'perfumes',
          description: 'نفحات فرنسية ساحرة تدوم طويلاً مع لمسة من الفخامة.',
          price: 45.0,
          imageUrl:
              'https://images.unsplash.com/photo-1541643600914-78b084683601?w=500',
          oldPrice: 55.0,
          discountPercent: 18,
          timeLeft: '02:30:00',
        ),
        Product(
          id: 'incense_02',
          name: 'بخور عود فاخر',
          category: 'incenses',
          description: 'بخور عود ملكي أصيل للمناسبات والمجالس الفخمة.',
          price: 60.0,
          imageUrl:
              'https://images.unsplash.com/photo-1608571423902-eed4a5ad8108?w=500',
          oldPrice: 80.0,
          discountPercent: 25,
        ),
        Product(
          id: 'perfume_03',
          name: 'مسك الختام شير',
          category: 'perfumes',
          description: 'رائحة النظافة والانتعاش اليومي بلمسات المسك الأبيض.',
          price: 30.0,
          imageUrl:
              'https://images.unsplash.com/photo-1523293182086-7651a899d37f?w=500',
        ),
      ]);
    }

    // 📱 إذا كان على الجوال أو المحاكي، يسحب من الفايربيس بشكل حي وديناميكي
    if (_firestore == null) {
      return Stream.value([]); // حماية إضافية في حال حدوث خلل ما
    }

    return _firestore!.collection('products').snapshots().map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return [
          Product(
            id: 'demo_01',
            name: 'عطر تجريبي (قاعدة البيانات فارغة)',
            category: 'perfumes',
            description:
                'هذا المنتج تجريبي، يرجى إضافة منتجاتكِ في الـ Firestore لمشاهدتها هنا!',
            price: 0.0,
            imageUrl: 'https://via.placeholder.com/150',
          )
        ];
      }

      return snapshot.docs.map((doc) {
        // تم تمرير doc.data() و doc.id بشكل متوافق تماماً مع دالة fromFirestore في المودل
        return Product.fromFirestore(
            doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }
}
