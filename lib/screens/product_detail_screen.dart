import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import 'home_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav = Provider.of<FavoriteProvider>(context);
    final isFav = fav.isFavorite(product);

    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Image ──────────────────────────────────────────────────
            Stack(
              children: [
                Image.network(
                  product.imageUrl,
                  height: 360,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Center(
                      child: SizedBox(
                        height: 360,
                        child: Center(
                          child: CircularProgressIndicator(color: kAccent),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 360,
                    width: double.infinity,
                    color: kCard,
                    child: const Icon(Icons.broken_image,
                        size: 80, color: kAccent),
                  ),
                ),
                // Gradient overlay
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [kBg, kBg.withOpacity(0)],
                      ),
                    ),
                  ),
                ),
                // Back button
                Positioned(
                  top: 44,
                  left: 12,
                  child: Container(
                    decoration: BoxDecoration(
                        color: kBg.withOpacity(0.7), shape: BoxShape.circle),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: kText),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                // Favourite button
                Positioned(
                  top: 44,
                  right: 12,
                  child: Container(
                    decoration: BoxDecoration(
                        color: kBg.withOpacity(0.7), shape: BoxShape.circle),
                    child: IconButton(
                      icon: Icon(
                        isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? kAccent : kText,
                        size: 26,
                      ),
                      onPressed: () {
                        fav.toggleFavorite(product);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                            fav.isFavorite(product)
                                ? '❤️ Added to wishlist'
                                : 'Removed from wishlist',
                            style: TextStyle(color: kText, fontSize: 16),
                          ),
                          backgroundColor: kCard,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ));
                      },
                    ),
                  ),
                ),
                // Category badge
                Positioned(
                  bottom: 16,
                  left: 16,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: kAccent.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category == 'Incenses'
                          ? '🪔  ${product.category}'
                          : '🌸  ${product.category}',
                      style: const TextStyle(
                          color: kText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),

            // ── Details ─────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: kText,
                          height: 1.2)),
                  const SizedBox(height: 12),

                  // Price row
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: kText)),
                    if (product.oldPrice != null) ...[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('\$${product.oldPrice!.toStringAsFixed(2)}',
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: kAccent.withOpacity(0.65),
                              fontSize: 16,
                            )),
                      ),
                    ],
                    if (product.discountPercent != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: kAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kAccent.withOpacity(0.4)),
                        ),
                        child: Text('-${product.discountPercent}% OFF',
                            style: const TextStyle(
                                color: kAccent,
                                fontSize: 13,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ]),

                  const SizedBox(height: 22),
                  const Divider(color: kCard, height: 1),
                  const SizedBox(height: 18),

                  // Description
                  const Text('Description',
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: kText)),
                  const SizedBox(height: 8),
                  Text(product.description,
                      style: TextStyle(
                          fontSize: 14,
                          color: kText.withOpacity(0.75),
                          height: 1.6)),

                  const SizedBox(height: 22),

                  // Info chips
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _chip(Icons.local_shipping_outlined, 'Free Delivery'),
                    _chip(Icons.verified_outlined, 'Authentic'),
                    _chip(Icons.refresh, '14-Day Returns'),
                  ]),

                  const SizedBox(height: 32),

                  // Add to Cart button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        cart.addToCart(product);
                        ScaffoldMessenger.of(context)
                            .showSnackBar(const SnackBar(
                          content: Text(
                            '🛍️ Added to cart',
                            style: TextStyle(color: kText, fontSize: 16),
                          ),
                          duration: Duration(seconds: 1),
                          backgroundColor: kCard,
                          behavior: SnackBarBehavior.floating,
                        ));
                      },
                      icon: const Icon(Icons.add_shopping_cart, color: kBg),
                      label: const Text('ADD TO CART',
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: kBg)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kText,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kAccent.withOpacity(0.3)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: kAccent, size: 14),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: kText, fontSize: 12)),
      ]),
    );
  }
}
