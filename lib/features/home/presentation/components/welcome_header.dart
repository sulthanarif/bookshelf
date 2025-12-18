import 'package:flutter/material.dart';

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.searchQuery,
    required this.cartCount,
    required this.isDark,
  });

  final String searchQuery;
  final int cartCount;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          searchQuery.isEmpty ? 'Discover Books' : 'Search Results',
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.bold,
            letterSpacing: -1.2,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find your next great read',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[isDark ? 400 : 600],
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
