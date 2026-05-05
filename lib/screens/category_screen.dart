import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import '../models/product_model.dart';
import 'product_detail_screen.dart';
import 'home_screen.dart'; // re-use kBg, kCard, kAccent, kText

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});
  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _selected = 'Incenses';
  late List<Product> _allProducts;
  List<Product> _filtered = [];

  @override
  void initState() {
    super.initState();
    _allProducts = [
      // ── INCENSES ──────────────────────────────────────────────────────────
      Product(id:'I1', name:'Arabian Oud Bakhoor', category:'Incenses',
        description:'Rich and deep Arabian oud bakhoor with a warm, woody oriental character.',
        price:12.99, oldPrice:18.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0022.jpg', discountPercent:32),
      Product(id:'I2', name:'Rose Bakhoor', category:'Incenses',
        description:'Delicate rose bakhoor blended with precious oud oil for a romantic ambiance.',
        price:9.99, oldPrice:14.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0023.jpg', discountPercent:33),
      Product(id:'I3', name:'Musk Incense Sticks', category:'Incenses',
        description:'Premium musk incense sticks handcrafted for long-lasting fragrance during meditation.',
        price:7.99, oldPrice:12.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0024.jpg', discountPercent:38),
      Product(id:'I4', name:'Sandalwood Incense', category:'Incenses',
        description:'Pure sandalwood incense sticks, calming and spiritually grounding.',
        price:11.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0025.jpg'),
      Product(id:'I5', name:'Jasmine Bakhoor', category:'Incenses',
        description:'Floral and uplifting jasmine bakhoor for a refreshing living space.',
        price:8.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0026.jpg'),
      Product(id:'I6', name:'Amber Incense Cones', category:'Incenses',
        description:'Luxurious amber incense cones with warm resinous and sweet notes.',
        price:14.99, oldPrice:19.99,
        imageUrl:'assets/incenses/IMG-20260505-WA0027.jpg', discountPercent:25),

      // ── PERFUMES ──────────────────────────────────────────────────────────
      Product(id:'P1', name:'Royal Oud EDP', category:'Perfumes',
        description:'An exquisite Royal Oud fragrance, bold and long-lasting with woody amber notes.',
        price:89.99, oldPrice:129.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0028.jpg', discountPercent:31),
      Product(id:'P2', name:'Rose Elixir EDP', category:'Perfumes',
        description:'A romantic rose elixir with fresh green petals and a white musk drydown.',
        price:79.99, oldPrice:109.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0029.jpg', discountPercent:27),
      Product(id:'P3', name:'Musk Noir EDP', category:'Perfumes',
        description:'Dark, sensual musk noir with smoky patchouli and velvety woods.',
        price:69.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0030.jpg'),
      Product(id:'P4', name:'Amber Intense EDP', category:'Perfumes',
        description:'A powerfully intense amber fragrance with vanilla and exotic woods.',
        price:99.99, oldPrice:149.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0031.jpg', discountPercent:33),
      Product(id:'P5', name:'Jasmine Dreams EDP', category:'Perfumes',
        description:'Soft jasmine dreams with milky white flowers and warm sandalwood.',
        price:74.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0032.jpg'),
      Product(id:'P6', name:'Santal Luxe EDP', category:'Perfumes',
        description:'A luxurious sandalwood EDP, incredibly smooth and long-lasting.',
        price:119.99, oldPrice:169.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0033.jpg', discountPercent:29),
      Product(id:'P7', name:'Oriental Breeze EDP', category:'Perfumes',
        description:'A fresh oriental breeze blending citrus and spice over amber woods.',
        price:85.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0034.jpg'),
      Product(id:'P8', name:'Desert Rose EDP', category:'Perfumes',
        description:'A romantic desert rose with floral and musk at its heart.',
        price:129.99, oldPrice:189.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0035.jpg', discountPercent:31),
      Product(id:'P9', name:'Oud Bouquet EDP', category:'Perfumes',
        description:'A rich oud bouquet layered with rose, saffron and white musk.',
        price:95.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0036.jpg'),
      Product(id:'P10', name:'Velvet Musk EDP', category:'Perfumes',
        description:'Silky velvet musk with iris and cedarwood for an elegant signature.',
        price:109.99, oldPrice:154.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0037.jpg', discountPercent:29),
      Product(id:'P11', name:'Royal Amber EDP', category:'Perfumes',
        description:'A majestic royal amber composition with tobacco, honey and leather.',
        price:139.99, oldPrice:199.99,
        imageUrl:'assets/perfurmes/IMG-20260505-WA0038.jpg', discountPercent:30),
    ];
    _filter();
  }

  void _filter() => setState(() {
    _filtered = _allProducts.where((p) => p.category == _selected).toList();
  });

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final fav  = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 44),
            const Text('Collections', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: kText)),
            const SizedBox(height: 4),
            const Text('Browse by fragrance type', style: TextStyle(color: kAccent, fontSize: 14)),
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
                  child: Text('No products in this category', style: TextStyle(color: kAccent)),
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
        onTap: () { setState(() { _selected = cat; }); _filter(); },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: sel
              ? const LinearGradient(colors: [kAccent, kCard], begin: Alignment.topLeft, end: Alignment.bottomRight)
              : null,
            color: sel ? null : kCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: sel ? kAccent : kCard, width: 2),
            boxShadow: sel
              ? [BoxShadow(color: kAccent.withOpacity(0.35), blurRadius: 12, offset: const Offset(0,4))]
              : [],
          ),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 34)),
            const SizedBox(height: 8),
            Text(cat, style: TextStyle(color: kText, fontWeight: sel ? FontWeight.bold : FontWeight.normal, fontSize: 15)),
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(color: sel ? kText.withOpacity(0.75) : kAccent, fontSize: 11)),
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
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: kText),
      ),
      const SizedBox(height: 4),
      Text(
        isIncense
          ? 'Authentic bakhoor and incense sticks from the Gulf'
          : 'Premium eau de parfum for every personality',
        style: const TextStyle(color: kAccent, fontSize: 12),
      ),
      const SizedBox(height: 4),
      Text('${_filtered.length} products', style: TextStyle(color: kText.withOpacity(0.5), fontSize: 11)),
    ]);
  }

  Widget _productCard(Product p, FavoriteProvider fav, CartProvider cart) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: kCard, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(p.imageUrl, width: 75, height: 75, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(width: 75, height: 75, color: kBg,
                  child: const Icon(Icons.image, color: kAccent))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, color: kText)),
              const SizedBox(height: 2),
              Text(p.category, style: const TextStyle(color: kAccent, fontSize: 12)),
              const SizedBox(height: 4),
              Row(children: [
                Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: kText, fontSize: 14)),
                if (p.oldPrice != null) ...[
                  const SizedBox(width: 6),
                  Text('\$${p.oldPrice!.toStringAsFixed(0)}',
                    style: TextStyle(decoration: TextDecoration.lineThrough, color: kAccent.withOpacity(0.6), fontSize: 11)),
                ],
                if (p.discountPercent != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: kAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                    child: Text('-${p.discountPercent}%', style: const TextStyle(color: kAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ]),
            ])),
            Column(children: [
              IconButton(
                icon: Icon(fav.isFavorite(p) ? Icons.favorite : Icons.favorite_border,
                  color: fav.isFavorite(p) ? kAccent : kText),
                onPressed: () {
                  fav.toggleFavorite(p);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(fav.isFavorite(p) ? '❤️ Added to wishlist' : 'Removed from wishlist',style: TextStyle(color: kText,fontSize: 16),),
                    duration: const Duration(milliseconds: 700),
                    backgroundColor: kBg, behavior: SnackBarBehavior.floating));
                },
              ),
              IconButton(
                icon: const Icon(Icons.add_circle, color: kAccent, size: 28),
                onPressed: () {
                  cart.addToCart(p);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('🛍️ Added to cart',style: TextStyle(color: kText,fontSize: 16),),
                    duration: Duration(milliseconds: 700),
                    backgroundColor: kCard, behavior: SnackBarBehavior.floating));
                },
              ),
            ]),
          ],
        ),
      ),
    );
  }
}