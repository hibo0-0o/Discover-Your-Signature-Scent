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

  factory Product.fromJson(Map<String, dynamic> json) {
    // حساب السعر القديم بناءً على نسبة الخصم القادمة من الموقع
    double currentPrice = (json['price'] as num?)?.toDouble() ?? 0.0;
    double discountPercentage =
        (json['discountPercentage'] as num?)?.toDouble() ?? 0.0;
    double calculatedOldPrice = currentPrice / (1 - (discountPercentage / 100));

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['title'] ?? '', // الموقع يرسل الاسم بـ 'title' وليس 'name'
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      price: currentPrice,
      oldPrice: discountPercentage > 0 ? calculatedOldPrice : null,
      imageUrl: json['thumbnail'] ??
          '', // الموقع يرسل الرابط بـ 'thumbnail' وليس 'imageUrl'
      discountPercent: discountPercentage.round(),
      timeLeft: json['timeLeft'],
    );
  }

  double get discountPercentage {
    if (oldPrice != null && oldPrice! > 0) {
      return ((oldPrice! - price) / oldPrice! * 100).roundToDouble();
    }
    return discountPercent?.toDouble() ?? 0;
  }
}
