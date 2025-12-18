import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:testapp/models/book.dart';
import 'package:testapp/services/database_service.dart';
import 'package:testapp/services/storage_service.dart';
import 'package:testapp/services/auth_service.dart';
import 'package:testapp/src/providers.dart';

class HomeActions {
  static bool requireAuth(BuildContext context, WidgetRef ref) {
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) return true;

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: const [
            Icon(Icons.lock_outline, color: Color(0xFF6366F1)),
            SizedBox(width: 12),
            Text('Login Required'),
          ],
        ),
        content: const Text('Please login to use this feature.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Login'),
          ),
        ],
      ),
    );
    return false;
  }

  static Future<void> addToCart(
    BuildContext context,
    WidgetRef ref,
    Book book,
  ) async {
    if (!requireAuth(context, ref)) return;
    ref.read(cartProvider.notifier).addToCart(book);
    await DatabaseService.instance.addToCart(book, 1);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${book.title} added to cart'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static Future<void> toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    Book book,
  ) async {
    if (!requireAuth(context, ref)) return;
    ref.read(favoritesProvider.notifier).toggleFavorite(book.id);
    final isFavorite =
        ref.read(favoritesProvider.notifier).isFavorite(book.id);

    if (isFavorite) {
      await DatabaseService.instance.addFavorite(book);
    } else {
      await DatabaseService.instance.removeFavorite(book.id);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFavorite
              ? '${book.title} added to favorites'
              : '${book.title} removed from favorites',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void toggleTheme(BuildContext context, WidgetRef ref) {
    final isDark = ref.read(themeProvider);
    final next = !isDark;
    ref.read(themeProvider.notifier).state = next;
    StorageService.instance.setDarkMode(next);
  }
}
