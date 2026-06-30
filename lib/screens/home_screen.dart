import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // لقراءة kIsWeb
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart'; // ضروري لعملية تسجيل الخروج على الموبايل
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import 'cart_screen.dart';
import 'category_screen.dart';
import 'favorite_screen.dart';
import 'product_detail_screen.dart';
import '../api_service.dart';
import '../widgets/bottom_nav_bar.dart';

// Shared palette constants
const Color kBg = Color(0xFF0F2854);
const Color kCard = Color(0xFF1C4D8D);
const Color kAccent = Color(0xFF4988C4);
const Color kText = Color(0xFFBDE8F5);

// 🌐 القيمة الابتدائية الافتراضية يجب أن تكون false حتى يقوم ملف الـ Login بتغييرها بعد النجاح
final ValueNotifier<bool> webLoggedInNotifier = ValueNotifier<bool>(false);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  // 🌐 قائمة منتجات احتياطية مخصصة للويب لمنع الانهيار والمحافظة على جمال الواجهة أثناء العرض
  final List<Product> _webMockProducts = [
    Product(
      id: 'web_incense_1',
      name: 'Bakhoor Al-Sultan',
      category: 'Premium Incenses',
      description:
          'Luxury royal oriental agarwood incense for special occasions.',
      price: 45.00,
      oldPrice: 60.00,
      imageUrl:
          'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?q=80&w=300&auto=format&fit=crop',
      discountPercent: 25,
    ),
    Product(
      id: 'web_perfume_1',
      name: 'Oud Oud Signature',
      category: 'Luxury Perfumes',
      description:
          'Intense and long-lasting premium fragrance with rich oud notes.',
      price: 89.99,
      imageUrl:
          'https://images.unsplash.com/photo-1541643600914-78b084683601?q=80&w=300&auto=format&fit=crop',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav = Provider.of<FavoriteProvider>(context);

    // 🌐 إذا كنا على بيئة الويب، نعرض المنتجات المحلية فوراً ونتخطى الـ StreamBuilder لتفادي المشاكل
    if (kIsWeb) {
      return Scaffold(
        backgroundColor: kBg,
        bottomNavigationBar: BottomNavBar(
          currentIndex: 0, // هذا هو رقم صفحة الـ Home
          cartItemCount: Provider.of<CartProvider>(context).totalItems,
          onTap: (index) {
            if (index == 1)
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const CategoryScreen()));
            if (index == 2)
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const FavoriteScreen()));
            if (index == 3)
              Navigator.pushReplacement(context,
                  MaterialPageRoute(builder: (_) => const CartScreen()));
          },
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _sectionHeader(context, '🪔 Premium Incenses',
                  'Authentic oriental bakhoor', _webMockProducts),
              const SizedBox(height: 12),
              _productRow(
                  _webMockProducts
                      .where((p) => p.category.contains('Incenses'))
                      .toList(),
                  fav,
                  cart),
              const SizedBox(height: 28),
              _sectionHeader(context, '🌸 Luxury Perfumes',
                  "Our top signature fragrances", _webMockProducts),
              const SizedBox(height: 12),
              _productRow(
                  _webMockProducts
                      .where((p) => p.category.contains('Perfumes'))
                      .toList(),
                  fav,
                  cart),
              const SizedBox(height: 32),
            ],
          ),
        ),
      );
    }

    // 📱 كود الموبايل والمحاكي: يعمل على جلب البيانات الحية من الفايربيس بنسبة 100%
    return Scaffold(
      backgroundColor: kBg,
      body: StreamBuilder<List<Product>>(
        stream: _apiService.getProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: kAccent));
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'حدث خطأ في قاعدة البيانات: ${snapshot.error}',
                style: const TextStyle(color: kText),
              ),
            );
          }

          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final firebaseProducts = snapshot.data!;

            final incensesProducts = firebaseProducts
                .where((p) =>
                    p.category.toLowerCase().contains('incense') ||
                    p.category.contains('بخور'))
                .toList();

            final perfumesProducts = firebaseProducts
                .where((p) =>
                    p.category.toLowerCase().contains('perfume') ||
                    p.category.contains('عطور'))
                .toList();

            final featuredList = incensesProducts.isNotEmpty
                ? incensesProducts
                : firebaseProducts;
            final bestSellersList = perfumesProducts.isNotEmpty
                ? perfumesProducts
                : firebaseProducts.reversed.toList();

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 24),
                  _sectionHeader(context, '🪔 Premium Incenses',
                      'Authentic oriental bakhoor', featuredList),
                  const SizedBox(height: 12),
                  _productRow(featuredList, fav, cart),
                  const SizedBox(height: 28),
                  _sectionHeader(context, '🌸 Luxury Perfumes',
                      "Our top signature fragrances", bestSellersList),
                  const SizedBox(height: 12),
                  _productRow(bestSellersList, fav, cart),
                  const SizedBox(height: 32),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 100),
                const Center(
                  child: Text(
                    'لا توجد منتجات في الفايربيز حالياً.\nقم بإضافة منتجات داخل كولكشن "products"',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: kText, fontSize: 14, height: 1.5),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // 🚪 الهيدر مع زر تسجيل الخروج
  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kBg, kCard],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kAccent.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.auto_awesome, color: kText, size: 22),
                ),
                const SizedBox(width: 10),
                const Text('Scentique',
                    style: TextStyle(
                        color: kText,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2)),
              ]),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: kAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kAccent, width: 1),
                    ),
                    child: const Text('Free Shipping',
                        style: TextStyle(color: kText, fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded,
                        color: Colors.redAccent, size: 22),
                    tooltip: 'تسجيل الخروج',
                    onPressed: () async {
                      if (kIsWeb) {
                        webLoggedInNotifier.value = false;
                      } else {
                        await FirebaseAuth.instance.signOut();
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('تم تسجيل الخروج بنجاح'),
                              backgroundColor: kCard),
                        );
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Discover Your\nSignature Scent',
              style: TextStyle(
                  color: kText,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  height: 1.3)),
          const SizedBox(height: 6),
          Text('Premium perfumes & authentic bakhoor',
              style: TextStyle(color: kText.withOpacity(0.65), fontSize: 13)),
          const SizedBox(height: 18),
          Row(children: [
            _pill('🪔 Incenses'),
            const SizedBox(width: 10),
            _pill('🌸 Perfumes'),
            const SizedBox(width: 10),
            _pill('🎁 Gift Sets'),
          ]),
        ],
      ),
    );
  }

  Widget _pill(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: kAccent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kAccent.withOpacity(0.5)),
        ),
        child: Text(label, style: const TextStyle(color: kText, fontSize: 11)),
      );

  Widget _sectionHeader(
      BuildContext context, String title, String sub, List<Product> products) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kText,
                    letterSpacing: 0.4)),
            const SizedBox(height: 2),
            Text(sub, style: const TextStyle(color: kAccent, fontSize: 12)),
          ]),
          TextButton(
            onPressed: () => _showSheet(context, title, products),
            child: const Text('See all →',
                style: TextStyle(
                    color: kAccent, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _productRow(
      List<Product> products, FavoriteProvider fav, CartProvider cart) {
    return SizedBox(
      height: 310,
      child: products.isEmpty
          ? const Center(
              child: Text('No items available',
                  style: TextStyle(color: kAccent, fontSize: 12)))
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 16),
              itemCount: products.length,
              itemBuilder: (_, i) => _card(products[i], fav, cart),
            ),
    );
  }

  Widget _card(Product p, FavoriteProvider fav, CartProvider cart) {
    final isFav = fav.isFavorite(p);
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        width: 190,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 10,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(18)),
                child: Image.network(
                  p.imageUrl,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const SizedBox(
                        height: 150,
                        child: Center(
                            child: CircularProgressIndicator(color: kAccent)));
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 150,
                      color: kBg,
                      child: const Icon(Icons.broken_image,
                          size: 50, color: kAccent),
                    );
                  },
                ),
              ),
              if (p.discountPercent != null && p.discountPercent! > 0)
                Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                          color: kAccent,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('-${p.discountPercent}%',
                          style: const TextStyle(
                              color: kText,
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    )),
              Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () async {
                      await fav.toggleFavorite(p);
                      if (context.mounted) {
                        _favSnack(context, fav.isFavorite(p));
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                          color: kBg.withOpacity(0.75), shape: BoxShape.circle),
                      child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? kAccent : kText,
                          size: 18),
                    ),
                  )),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: kText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text(p.category,
                        style: const TextStyle(color: kAccent, fontSize: 11)),
                    const SizedBox(height: 6),
                    Row(children: [
                      Text('\$${p.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: kText)),
                      if (p.oldPrice != null) ...[
                        const SizedBox(width: 6),
                        Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                            style: TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: kAccent.withOpacity(0.7),
                                fontSize: 11)),
                      ],
                    ]),
                  ]),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    cart.addToCart(p);
                    _cartSnack(context);
                  },
                  icon:
                      const Icon(Icons.add_shopping_cart, size: 13, color: kBg),
                  label: const Text('Add to Cart',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: kBg)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kText,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSheet(BuildContext context, String title, List<Product> products) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        expand: false,
        builder: (_, ctrl) => Column(children: [
          Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: kAccent, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: kText)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: kCard, borderRadius: BorderRadius.circular(12)),
                  child: Text('${products.length} items',
                      style: const TextStyle(color: kAccent, fontSize: 12)),
                ),
              ],
            ),
          ),
          const Divider(color: kCard, height: 1),
          Expanded(
            child: Consumer<FavoriteProvider>(
              builder: (ctx, favProvider, child) {
                return ListView.builder(
                  controller: ctrl,
                  itemCount: products.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemBuilder: (ctx, i) {
                    final p = products[i];
                    final isItemFav = favProvider.isFavorite(p);
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(sheetContext);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(product: p)));
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: kCard,
                            borderRadius: BorderRadius.circular(14)),
                        child: Row(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(p.imageUrl,
                                width: 64, height: 64, fit: BoxFit.cover),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                Text(p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kText)),
                                Text(p.category,
                                    style: const TextStyle(
                                        color: kAccent, fontSize: 12)),
                                Text('\$${p.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kText,
                                        fontSize: 13)),
                              ])),
                          IconButton(
                            icon: Icon(
                                isItemFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: isItemFav ? kAccent : kText),
                            onPressed: () async {
                              await favProvider.toggleFavorite(p);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle, color: kAccent),
                            onPressed: () {
                              Provider.of<CartProvider>(context, listen: false)
                                  .addToCart(p);
                              ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                                  content: const Text('Added to cart',
                                      style: TextStyle(
                                          color: kText, fontSize: 16)),
                                  duration: const Duration(milliseconds: 800),
                                  backgroundColor: kCard,
                                  behavior: SnackBarBehavior.floating));
                            },
                          ),
                        ]),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ]),
      ),
    );
  }

  void _favSnack(BuildContext ctx, bool added) =>
      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text(
              added ? '❤️ Added to wishlist' : 'Removed from wishlist',
              style: const TextStyle(color: kText, fontSize: 16)),
          duration: const Duration(seconds: 1),
          backgroundColor: kCard,
          behavior: SnackBarBehavior.floating));

  void _cartSnack(BuildContext ctx) =>
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
          content: Text('🛍 Added to cart',
              style: TextStyle(color: kText, fontSize: 16)),
          duration: const Duration(seconds: 1),
          backgroundColor: kCard,
          behavior: SnackBarBehavior.floating));
}
