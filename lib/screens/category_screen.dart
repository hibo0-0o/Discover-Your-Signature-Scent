import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scentique/api_service.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';

import 'cart_screen.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart'; // re-use kBg, kCard, kAccent, kText
import '../widgets/bottom_nav_bar.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _selected = 'fragrances';
  late List<Product> _allProducts;
  List<Product> _filtered = [];

  @override
  void initState() {
    super.initState();
    _loadOnlineProducts();
  }

  void _loadOnlineProducts() {
    ApiService().getProductsStream().listen((onlineProducts) {
      if (mounted) {
        setState(() {
          _filtered = onlineProducts;
        });
      }
    }, onError: (e) {
      print("خطأ في التحميل: $e");
    });
  }

  void _filter() => setState(() {
        _filtered = _allProducts.where((p) => p.category == _selected).toList();
      });

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,

      // إضافة الشريط مع currentIndex: 1
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        cartItemCount: Provider.of<CartProvider>(context).totalItems,
        onTap: (index) {
          if (index == 0)
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          // index 1 نحن هنا بالفعل

          if (index == 3)
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const CartScreen()));
        },
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 44),
            const Text('Collections',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: kText)),
            const SizedBox(height: 4),
            const Text('Browse by fragrance type',
                style: TextStyle(color: kAccent, fontSize: 14)),
            const SizedBox(height: 24),
            Row(children: [
              _catCard('Incenses', '🪔', 'Bakhoor & Sticks'),
              const SizedBox(width: 12),
              _catCard('Perfumes', '🌸', 'Eau de Parfum'),
            ]),
            const SizedBox(height: 28),
            _categoryTitle(),
            const SizedBox(height: 14),
            ..._filtered.map((p) => _productCard(p, fav, cart)),
            if (_filtered.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('No products in this category',
                      style: TextStyle(color: kAccent)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _catCard(String cat, String emoji, String subtitle) {
    final sel = _selected == cat;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selected = cat;
          });
          _filter();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: sel
                ? const LinearGradient(
                    colors: [kAccent, kCard],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight)
                : null,
            color: sel ? null : kCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? kAccent : kCard, width: 2),
            boxShadow: sel
                ? [
                    BoxShadow(
                        color: kAccent.withOpacity(0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ]
                : [],
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 8),
            Text(cat,
                style: TextStyle(
                    color: kText,
                    fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15)),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(
                    color: sel ? kText.withOpacity(0.75) : kAccent,
                    fontSize: 11)),
          ]),
        ),
      ),
    );
  }

  Widget _categoryTitle() {
    final isIncense = _selected == 'Incenses';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        isIncense ? '🪔 Incenses & Bakhoor' : '🌸 Perfumes & EDP',
        style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold, color: kText),
      ),
      const SizedBox(height: 4),
      Text(
        isIncense
            ? 'Authentic bakhoor and incense sticks from the Gulf'
            : 'Premium eau de parfum for every personality',
        style: const TextStyle(color: kAccent, fontSize: 12),
      ),
      const SizedBox(height: 4),
      Text('${_filtered.length} products',
          style: TextStyle(color: kText.withOpacity(0.5), fontSize: 11)),
    ]);
  }

  Widget _productCard(Product p, FavoriteProvider fav, CartProvider cart) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: kCard, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p.imageUrl,
                width: 75,
                height: 75,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 75,
                  height: 75,
                  color: kBg,
                  child: const Icon(Icons.broken_image, color: kAccent),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(p.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, color: kText)),
                  const SizedBox(height: 2),
                  Text(p.category,
                      style: const TextStyle(color: kAccent, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(children: [
                    Text('\$${p.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: kText,
                            fontSize: 14)),
                    if (p.oldPrice != null) ...[
                      const SizedBox(width: 6),
                      Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                          style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: kAccent.withOpacity(0.6),
                              fontSize: 11)),
                    ],
                    if (p.discountPercent != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: kAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6)),
                        child: Text('-${p.discountPercent}%',
                            style: const TextStyle(
                                color: kAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ]),
                ])),
            Column(children: [
              IconButton(
                icon: Icon(
                    fav.isFavorite(p) ? Icons.favorite : Icons.favorite_border,
                    color: fav.isFavorite(p) ? kAccent : kText),
                onPressed: () {
                  fav.toggleFavorite(p);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(
                        fav.isFavorite(p)
                            ? '❤️ Added to wishlist'
                            : 'Removed from wishlist',
                        style: TextStyle(color: kText, fontSize: 16),
                      ),
                      duration: const Duration(milliseconds: 700),
                      backgroundColor: kBg,
                      behavior: SnackBarBehavior.floating));
                },
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: kAccent, size: 28),
                onPressed: () {
                  cart.addToCart(p);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                        '🛍️ Added to cart',
                        style: TextStyle(color: kText, fontSize: 16),
                      ),
                      duration: Duration(milliseconds: 700),
                      backgroundColor: kCard,
                      behavior: SnackBarBehavior.floating));
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
