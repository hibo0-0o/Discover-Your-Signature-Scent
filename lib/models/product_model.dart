class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? oldPrice;
  final String imageUrl;
  final int? discountPercent;
  final String? timeLeft;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.imageUrl,
    this.discountPercent,
    this.timeLeft,
  });

  // 1️⃣ دالة لاستقبال البيانات القادمة من موقع (API) مثل السابق
  factory Product.fromJson(Map<String, dynamic> json) {
    double currentPrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    double discountPercentage =
        (json['discountPercentage'] as num?)?.toDouble() ?? 0.0;
    double calculatedOldPrice = currentPrice / (1 - (discountPercentage / 100));

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['title'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      price: currentPrice,
      oldPrice: discountPercentage > 0 ? calculatedOldPrice : null,
      imageUrl: json['thumbnail'] ?? '',
      discountPercent: discountPercentage.round(),
      timeLeft: json['timeLeft'],
    );
  }

  // 2️⃣ الدالة المطلوبة للنشاط: لاستقبال البيانات من قاعدة بيانات الفايربيز (Firestore)
  factory Product.fromFirestore(
      Map<String, dynamic> firestoreData, String documentId) {
    return Product(
      id: documentId, // يأخذ المعرّف التلقائي الخاص بالـ Document من الفايربيز
      name: firestoreData['name'] ?? '',
      category: firestoreData['category'] ?? '',
      description: firestoreData['description'] ?? '',
      price: (firestoreData['price'] as num?)?.toDouble() ?? 0.0,
      oldPrice: (firestoreData['oldPrice'] as num?)?.toDouble(),
      imageUrl: firestoreData['imageUrl'] ?? '',
      // التحسين هنا: تحويل آمن لتجنب مشكلة الـ Casting بين int و double
      discountPercent: (firestoreData['discountPercent'] as num?)?.toInt(),
      timeLeft: firestoreData['timeLeft'],
    );
  }

  // 3️⃣ الإضافة الجديدة: تحويل بيانات المنتج إلى Map لرفعها إلى الفايربيس (تخدم التمرين الثالث للمفضلة)
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'oldPrice': oldPrice,
      'imageUrl': imageUrl,
      'discountPercent': discountPercent,
      'timeLeft': timeLeft,
    };
  }

  double get discountPercentage {
    if (oldPrice != null && oldPrice! > 0) {
      return ((oldPrice! - price) / oldPrice! * 100).roundToDouble();
    }
    return discountPercent?.toDouble() ?? 0;
  }
}
