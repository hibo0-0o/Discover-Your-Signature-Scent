import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import '../api_service.dart';

// Shared palette constants
const Color kBg = Color(0xFF0F2854);
const Color kCard = Color(0xFF1C4D8D);
const Color kAccent = Color(0xFF4988C4);
const Color kText = Color(0xFFBDE8F5);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late List<Product> _featured;
  late List<Product> _bestSellers;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _featured = [
      Product(
          id: 'I1',
          name: 'Arabian Oud Bakhoor',
          category: 'Incenses',
          description:
              'Rich deep Arabian oud bakhoor, warm woody oriental fragrance.',
          price: 12.99,
          oldPrice: 18.99,
          imageUrl: 'assets/incenses/IMG-20260505-WA0022.jpg',
          discountPercent: 32),
      Product(
          id: 'I3',
          name: 'Musk Incense Sticks',
          category: 'Incenses',
          description:
              'Premium musk sticks, perfect for meditation and relaxation.',
          price: 7.99,
          oldPrice: 12.99,
          imageUrl: 'assets/incenses/IMG-20260505-WA0024.jpg',
          discountPercent: 38),
      Product(
          id: 'P1',
          name: 'Royal Oud Eau de Parfum',
          category: 'Perfumes',
          description: 'Bold long-lasting oud with deep woody and amber notes.',
          price: 89.99,
          oldPrice: 129.99,
          imageUrl: 'assets/perfurmes/IMG-20260505-WA0028.jpg',
          discountPercent: 31),
      Product(
          id: 'P4',
          name: 'Amber Intense EDP',
          category: 'Perfumes',
          description:
              'Powerfully intense amber with vanilla and exotic woods.',
          price: 99.99,
          oldPrice: 149.99,
          imageUrl: 'assets/perfurmes/IMG-20260505-WA0031.jpg',
          discountPercent: 33),
    ];
    _bestSellers = [
      Product(
          id: 'I2',
          name: 'Rose Bakhoor',
          category: 'Incenses',
          description: 'Delicate rose bakhoor blended with precious oud oil.',
          price: 9.99,
          oldPrice: 14.99,
          imageUrl: 'assets/incenses/IMG-20260505-WA0023.jpg',
          discountPercent: 33),
      Product(
          id: 'P6',
          name: 'Santal Luxe EDP',
          category: 'Perfumes',
          description: 'Luxurious sandalwood EDP, smooth and sophisticated.',
          price: 119.99,
          oldPrice: 169.99,
          imageUrl: 'assets/perfurmes/IMG-20260505-WA0033.jpg',
          discountPercent: 29),
      Product(
          id: 'I5',
          name: 'Jasmine Bakhoor',
          category: 'Incenses',
          description:
              'Floral uplifting jasmine bakhoor for a refreshing ambiance.',
          price: 8.99,
          imageUrl: 'assets/incenses/IMG-20260505-WA0026.jpg'),
      Product(
          id: 'P8',
          name: 'Desert Rose EDP',
          category: 'Perfumes',
          description:
              'A romantic desert rose fragrance with floral and musk heart.',
          price: 129.99,
          oldPrice: 189.99,
          imageUrl: 'assets/perfurmes/IMG-20260505-WA0035.jpg',
          discountPercent: 31),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: FutureBuilder<List<Product>>(
          future: _apiService.fetchProducts(),
          builder: (context, snapshot) {
            // 1. أثناء تحميل البيانات من الإنترنت
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: kAccent),
              );
            }

            // 2. في حال حدوث خطأ في الاتصال
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'حدث خطأ: ${snapshot.error}',
                  style: const TextStyle(color: kText),
                ),
              );
            }

            // 3. عندما تصل البيانات بنجاح
            if (snapshot.hasData) {
              final apiProducts = snapshot.data!;
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _sectionHeader(context, 'Featured',
                        'Handpicked scents for you', apiProducts),
                    const SizedBox(height: 12),
                    _productRow(apiProducts, fav, cart),
                    const SizedBox(height: 28),
                    _sectionHeader(context, 'Best Sellers',
                        "Our customers' top picks", apiProducts),
                    const SizedBox(height: 12),
                    _productRow(apiProducts, fav, cart),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            }

            return const Center(
              child: Text(
                'لا توجد بيانات حالياً',
                style: TextStyle(color: kText),
              ),
            );
          }),
    );
  }

  Widget _buildHeader() {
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
                    fontSize: 20,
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
      child: ListView.builder(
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
                    return const Center(
                      child: CircularProgressIndicator(color: kAccent),
                    );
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
              if (p.discountPercent != null)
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
                    onTap: () {
                      fav.toggleFavorite(p);
                      _favSnack(context, fav.isFavorite(p));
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
    final cart = Provider.of<CartProvider>(context, listen: false);
    final fav = Provider.of<FavoriteProvider>(context, listen: false);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kBg,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => DraggableScrollableSheet(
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
            child: Row(children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: kText)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: kCard, borderRadius: BorderRadius.circular(12)),
                child: Text('${products.length} items',
                    style: const TextStyle(color: kAccent, fontSize: 12)),
              ),
            ]),
          ),
          const Divider(color: kCard, height: 1),
          Expanded(
            child: ListView.builder(
              controller: ctrl,
              itemCount: products.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (ctx, i) {
                final p = products[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: p)));
                  },
                  child: Container(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: kCard, borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          p.imageUrl,
                          width: 64,
                          height: 64,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const SizedBox(
                              width: 64,
                              height: 64,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: kAccent,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 64,
                              height: 64,
                              color: kBg,
                              child: const Icon(Icons.broken_image,
                                  size: 24, color: kAccent),
                            );
                          },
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
                            fav.isFavorite(p)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: fav.isFavorite(p) ? kAccent : kText),
                        onPressed: () => fav.toggleFavorite(p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle, color: kAccent),
                        onPressed: () {
                          cart.addToCart(p);
                          ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                              content: Text(
                                'Added to cart',
                                style: TextStyle(color: kText, fontSize: 16),
                              ),
                              duration: Duration(milliseconds: 800),
                              backgroundColor: kCard,
                              behavior: SnackBarBehavior.floating));
                        },
                      ),
                    ]),
                  ),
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
            style: TextStyle(color: kText, fontSize: 16),
          ),
          duration: const Duration(seconds: 1),
          backgroundColor: kCard,
          behavior: SnackBarBehavior.floating));

  void _cartSnack(BuildContext ctx) =>
      ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
          content: Text(
            '🛍️ Added to cart',
            style: TextStyle(color: kText, fontSize: 16),
          ),
          duration: Duration(seconds: 1),
          backgroundColor: kCard,
          behavior: SnackBarBehavior.floating));
}
