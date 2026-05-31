import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/cart_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = Provider.of<FavoriteProvider>(context);
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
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
                      fontSize: 26, fontWeight: FontWeight.bold, color: kText)),
            ]),
            const SizedBox(height: 4),
            Text(
              fav.favorites.isEmpty
                  ? 'Start saving your favourite scents'
                  : '${fav.favoriteCount} saved scent${fav.favoriteCount == 1 ? '' : 's'}',
              style: const TextStyle(color: kAccent, fontSize: 13),
            ),
            const SizedBox(height: 20),
            if (fav.favorites.isEmpty)
              _emptyState()
            else
              ...fav.favorites.map((p) => _favCard(p, fav, cart, context)),
          ],
        ),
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
            decoration: BoxDecoration(
              color: kCard,
              shape: BoxShape.circle,
            ),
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
                child: const Icon(Icons.broken_image, size: 40, color: kAccent),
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
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () {
                fav.removeFromFavorites(p.id.toString());
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Removed from wishlist'),
                    backgroundColor: kCard,
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(milliseconds: 700)));
              },
            ),
            IconButton(
              icon: const Icon(Icons.add_shopping_cart, color: kAccent),
              onPressed: () {
                cart.addToCart(p);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('🛍️ Added to cart'),
                    backgroundColor: kCard,
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(milliseconds: 700)));
              },
            ),
          ]),
        ]),
      ),
    );
  }
}
