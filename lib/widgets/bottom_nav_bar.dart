import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final int cartItemCount;
  final int favoriteItemCount;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.cartItemCount,
    this.favoriteItemCount = 0,
  });

  // هذه الدالة تقوم برسم الدائرة (الـ Badge) فوق الأيقونة
  Widget _buildBadgeIcon(IconData icon, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -6, // تم تعديلها قليلاً لتكون في مكانها الصحيح
            top: -6,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.redAccent, // جعلناها حمراء لتكون واضحة
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: const Color(0xFF0F2854),
      selectedItemColor: const Color(0xFFBDE8F5),
      unselectedItemColor: const Color(0xFF4988C4).withOpacity(0.6),
      items: [
        const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.category), label: 'Categories'),
        BottomNavigationBarItem(
          icon: _buildBadgeIcon(Icons.favorite, favoriteItemCount),
          label: 'Favorites',
        ),
        BottomNavigationBarItem(
          icon: _buildBadgeIcon(Icons.shopping_cart, cartItemCount),
          label: 'Cart',
        ),
        const BottomNavigationBarItem(
            icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
}
