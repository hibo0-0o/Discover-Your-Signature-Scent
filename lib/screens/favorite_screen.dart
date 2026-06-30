import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'category_screen.dart';
import 'cart_screen.dart';

const Color kBg = Color(0xFF0F2854);
const Color kAccent = Color(0xFFBDE8F5);
const Color kText = Colors.white;
const Color kCard = Color(0xFF1C4D8D);

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // التعديل: جلب بيانات المفضلة للوصول للعدد
    final favProvider = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,

      // التعديل: تمرير favoriteItemCount إلى البار
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        cartItemCount: Provider.of<CartProvider>(context).totalItems,
        favoriteItemCount:
            favProvider.favorites.length, // هذا السطر سيظهر العدد فوق القلب
        onTap: (index) {
          if (index == 0)
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const HomeScreen()));
          if (index == 1)
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const CategoryScreen()));
          // index 2 نحن هنا بالفعل
          if (index == 3)
            Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const CartScreen()));
        },
      ),

      body: Consumer<FavoriteProvider>(
        builder: (context, fav, child) {
          final cart = Provider.of<CartProvider>(context, listen: false);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 44),
                Row(children: [
                  const Icon(Icons.favorite, color: kAccent, size: 26),
                  const SizedBox(width: 10),
                  const Text('Wishlist',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: kText)),
                ]),
                const SizedBox(height: 4),
                Text(
                  fav.favorites.isEmpty
                      ? 'Start saving your favourite scents'
                      : '${fav.favorites.length} saved scent${fav.favorites.length == 1 ? '' : 's'}',
                  style: const TextStyle(color: kAccent, fontSize: 13),
                ),
                const SizedBox(height: 20),
                if (fav.favorites.isEmpty)
                  _emptyState()
                else
                  ...fav.favorites.map((p) => _favCard(p, fav, cart, context)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: kCard, shape: BoxShape.circle),
            child: const Icon(Icons.favorite_border, size: 56, color: kAccent),
          ),
          const SizedBox(height: 20),
          const Text('No favourites yet',
              style: TextStyle(
                  color: kText, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
              'Browse our collection and save your\nfavourite scents here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kAccent, fontSize: 13)),
        ]),
      ),
    );
  }

  Widget _favCard(Product p, FavoriteProvider fav, CartProvider cart,
      BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 3))
          ],
        ),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              p.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                  width: 80,
                  height: 80,
                  color: kBg,
                  child: const Icon(Icons.broken_image)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(p.name,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: kText)),
                const SizedBox(height: 3),
                Text(p.category,
                    style: const TextStyle(color: kAccent, fontSize: 12)),
                const SizedBox(height: 5),
                Text('\$${p.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: kText)),
              ])),
          Column(children: [
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Color.fromARGB(255, 82, 110, 171)),
              onPressed: () {
                fav.toggleFavorite(p);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Removed from wishlist'),
                    duration: Duration(milliseconds: 700)));
              },
            ),
            IconButton(
              icon: const Icon(Icons.add_shopping_cart, color: kAccent),
              onPressed: () {
                cart.addToCart(p);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('🛍 Added to cart'),
                    duration: Duration(milliseconds: 700)));
              },
            ),
          ]),
        ]),
      ),
    );
  }
}
