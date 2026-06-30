import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'home_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 44),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: kText, size: 28),
                  onPressed: () {
                    // التحقق من وجود شاشة سابقة قبل الرجوع
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    } else {
                      // إذا لم توجد شاشة، انتقل للهوم مباشرة
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const HomeScreen()));
                    }
                  },
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.shopping_bag_outlined,
                  color: kAccent,
                  size: 26,
                ),
                const SizedBox(width: 10),
                const Text(
                  'My Cart',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: kText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              cart.items.isEmpty
                  ? 'Your cart is empty'
                  : '${cart.totalItems} item${cart.totalItems == 1 ? '' : 's'} in your cart',
              style: const TextStyle(color: kAccent, fontSize: 13),
            ),
            const SizedBox(height: 20),
            if (cart.items.isEmpty)
              _emptyState()
            else
              Column(
                children: [
                  ...cart.items.map((item) => _cartItem(item, cart)),
                  const SizedBox(height: 20),
                  _orderSummary(cart),
                  const SizedBox(height: 16),
                  _checkoutBtn(context, cart),
                  const SizedBox(height: 32),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: kCard,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 56,
                color: kAccent,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your cart is empty',
              style: TextStyle(
                color: kText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add some fragrances and bakhoor\nto get started.',
              textAlign: TextAlign.center,
              style: TextStyle(color: kAccent, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartItem(CartItem item, CartProvider cart) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.product.imageUrl,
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
                Text(
                  item.product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.product.category,
                  style: const TextStyle(color: kAccent, fontSize: 12),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _qtyBtn(
                      Icons.remove_circle_outline,
                      () => cart.decreaseQuantity(item.product.id),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        item.quantity.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: kText,
                        ),
                      ),
                    ),
                    _qtyBtn(
                      Icons.add_circle_outline,
                      () => cart.increaseQuantity(item.product.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${(item.product.price * item.quantity).toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: kText,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => cart.removeFromCart(item.product.id),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: kAccent.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kAccent.withOpacity(0.4)),
        ),
        child: Icon(icon, color: kAccent, size: 18),
      ),
    );
  }

  Widget _orderSummary(CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kAccent.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: kAccent, size: 18),
              SizedBox(width: 8),
              Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _summaryRow('Total Items', '${cart.totalItems}'),
          const SizedBox(height: 8),
          _summaryRow('Subtotal', '\$${cart.totalPrice.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _summaryRow('Shipping', 'Free 🎁'),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: kAccent, height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: kText,
                ),
              ),
              Text(
                '\$${cart.totalPrice.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: kAccent, fontSize: 13)),
        Text(
          value,
          style: const TextStyle(
            color: kText,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _checkoutBtn(BuildContext context, CartProvider cart) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          cart.clearCart();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                '✅ Order placed successfully! Thank you for shopping with Scentique.',
                style: TextStyle(color: kText, fontSize: 16),
              ),
              backgroundColor: kCard,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 3),
            ),
          );
        },
        icon: const Icon(Icons.check_circle_outline, color: kBg),
        label: const Text(
          'PLACE ORDER',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: kBg,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: kText,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
