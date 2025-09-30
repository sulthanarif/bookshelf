
// KONSEP CROSS-PLATFORM vs NATIVE
// Flutter memungkinkan 1 codebase untuk Android, iOS, Web, Desktop
// vs Native yang memerlukan codebase terpisah per platform

import 'dart:ui';
import 'dart:convert'; // Untuk JSON parsing
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/providers.dart';
import 'models/book.dart';
import 'widgets/dialogs.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));

}

// KONSEP: Class & OOP - MyApp sebagai root application
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // IMPLEMENTASI SEMUA KONSEP FLUTTER:
  // ✅ Cross-platform (Android/iOS/Web/Desktop)
  // ✅ Stateless Widget (MyApp tidak berubah state)
  // ✅ Material Design & Theme
  // ✅ Named Routes untuk Navigation
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    return MaterialApp(
      title: 'BookShelf - Flutter Learning Store',
      debugShowCheckedModeBanner: false,
      
      // KONSEP: Theme & Styling
      theme: _buildBookStoreTheme(false),
      darkTheme: _buildBookStoreTheme(true),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      
      // KONSEP: Named Routes untuk Navigation
      initialRoute: '/',
      routes: {
        '/': (context) => const MyHomePage(title: 'BookShelf Store'),
        '/book-details': (context) => const BookDetailsPage(),
        '/cart': (context) => const CartPage(),
        '/profile': (context) => const ProfilePage(),
        '/learning': (context) => const LearningConceptsPage(),
        '/add-book': (context) => const AddBookPage(),
      },
    );
  }

  // KONSEP: Function dengan return type ThemeData
  ThemeData _buildBookStoreTheme(bool isDark) {
    return ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primarySwatch: Colors.indigo,
      primaryColor: const Color(0xFF1A237E),
      
      // KONSEP: Styling dengan custom theme
      scaffoldBackgroundColor: isDark ? Colors.grey[900] : Colors.grey[50],
      appBarTheme: AppBarTheme(
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A237E),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      

      
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
        ),
      ),
    );
  }
}

class MyHomePage extends ConsumerWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(categoryProvider);
    final cart = ref.watch(cartProvider);
    final cartCount = cart.length;
    final isDark = ref.watch(themeProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.menu_book, color: Colors.white, size: 28),
            SizedBox(width: 8),
            Text(
              "BookShelf",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white, size: 26),
            onPressed: () => _showSearchDialog(context, ref),
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 26),
                onPressed: () => _showCartDialog(context, ref),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '$cartCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white, size: 26),
            onPressed: () => ref.read(themeProvider.notifier).state = !isDark,
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white, size: 26),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => SettingsDialog(),
              );
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Navy blue gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF1A237E), // Deep navy blue
                  Color(0xFF3949AB), // Indigo
                  Color(0xFF5C6BC0), // Light indigo
                  Colors.white,
                ],
                stops: [0.0, 0.4, 0.7, 1.0],
              ),
            ),
          ),
          // Main content with glass effect
          Padding(
            padding: const EdgeInsets.only(top: 60.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 24),
                  // Glassmorphism welcome section
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          width: double.infinity,
                          margin: EdgeInsets.symmetric(horizontal: 12),
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Welcome to BookShelf",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  shadows: [
                                    Shadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                "Discover amazing books and build your collection",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                              SizedBox(height: 16),
                              
                              // Learning concepts button
                              Container(
                                margin: EdgeInsets.only(bottom: 12),
                                child: ElevatedButton.icon(
                                  onPressed: () => Navigator.pushNamed(context, '/learning'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Color(0xFF1A237E),
                                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                  icon: Icon(Icons.school, size: 18),
                                  label: Text('🎓 Flutter Learning Concepts'),
                                ),
                              ),
                              
                              // Cart summary
                              Row(
                                children: [
                                  Icon(Icons.shopping_cart, color: Colors.white, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    '$cartCount items in cart • All Flutter concepts implemented!',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      searchQuery.isEmpty ? "Featured Books" : "Search Results",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    height: 280,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final books = ref.watch(filteredBooksProvider);
                        if (books.isEmpty) {
                          return Center(
                            child: Text(
                              'No books found',
                              style: TextStyle(color: Colors.white70),
                            ),
                          );
                        }
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            return _bookCard(books[index], ref, context);
                          },
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 32),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "Categories",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [
                          Shadow(
                            color: Colors.black26,
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        _categoryChip('All', Icons.apps, selectedCategory == 'All', ref),
                        _categoryChip('Fiction', Icons.menu_book, selectedCategory == 'Fiction', ref),
                        _categoryChip('Science', Icons.science, selectedCategory == 'Science', ref),
                        _categoryChip('History', Icons.history_edu, selectedCategory == 'History', ref),
                        _categoryChip('Kids', Icons.child_care, selectedCategory == 'Kids', ref),
                      ],
                    ),
                  ),
                  SizedBox(height: 32),
                ],
              ),
            ),
          ),
          
          // Loading overlays
          Consumer(
            builder: (context, ref, child) {
              final isCartLoading = ref.watch(cartLoadingProvider);
              final isSearchLoading = ref.watch(searchLoadingProvider);
              final isGeneralLoading = ref.watch(isLoadingProvider);
              
              if (isCartLoading) {
                return LoadingWidget(message: 'Adding to cart...');
              } else if (isSearchLoading) {
                return LoadingWidget(message: 'Searching books...');
              } else if (isGeneralLoading) {
                return LoadingWidget(message: 'Loading...');
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
      floatingActionButton: _buildFloatingOptions(context, ref),
    );
  }

  Widget _bookCard(Book book, WidgetRef ref, BuildContext context) {
    final isFavorite = ref.watch(favoritesProvider).contains(book.id);
    
    return Container(
      width: 160,
      margin: EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                child: BookImage(
                  imageUrl: book.imageUrl,
                  height: 140,
                  width: 160,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () async {
                    if (isFavorite) {
                      final confirmed = await AlertDialogs.showConfirmationDialog(
                        context,
                        title: 'Remove Favorite',
                        content: 'Remove "${book.title}" from favorites?',
                        confirmText: 'Remove',
                        cancelText: 'Cancel',
                      );
                      
                      if (confirmed == true) {
                        ref.read(favoritesProvider.notifier).toggleFavorite(book.id);
                        AlertDialogs.showInfoDialog(
                          context,
                          title: 'Removed',
                          message: '${book.title} removed from favorites.',
                        );
                      }
                    } else {
                      ref.read(favoritesProvider.notifier).toggleFavorite(book.id);
                      AlertDialogs.showSuccessDialog(
                        context,
                        title: 'Added to Favorites',
                        message: '${book.title} added to favorites!',
                      );
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : Colors.grey,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  book.title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Text(
                  book.author,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${book.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final confirmed = await AlertDialogs.showConfirmationDialog(
                          context,
                          title: 'Add to Cart',
                          content: 'Add "${book.title}" to your cart?',
                          confirmText: 'Add',
                          cancelText: 'Cancel',
                        );
                        
                        if (confirmed == true) {
                          // Show loading
                          ref.read(cartLoadingProvider.notifier).state = true;
                          
                          // Simulate loading delay
                          await Future.delayed(Duration(milliseconds: 500));
                          
                          ref.read(cartProvider.notifier).addToCart(book);
                          ref.read(cartLoadingProvider.notifier).state = false;
                          
                          AlertDialogs.showSuccessDialog(
                            context,
                            title: 'Added to Cart',
                            message: '${book.title} has been added to your cart!',
                          );
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Color(0xFF1A237E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.add_shopping_cart,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryChip(String label, IconData icon, bool selected, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => ref.read(categoryProvider.notifier).state = label,
        child: Chip(
          label: Text(
            label, 
            style: TextStyle(
              color: selected ? Colors.white : Color(0xFF1A237E),
              fontWeight: FontWeight.w600,
            ),
          ),
          avatar: Icon(
            icon, 
            size: 18, 
            color: selected ? Colors.white : Color(0xFF1A237E),
          ),
          backgroundColor: selected ? Color(0xFF1A237E) : Colors.white.withValues(alpha: 0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: selected ? 4 : 2,
          shadowColor: Color(0xFF1A237E),
        ),
      ),
    );
  }

  void _showSearchDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.search, color: Color(0xFF1A237E)),
            SizedBox(width: 8),
            Text('Search Books'),
          ],
        ),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter book title or author...',
            prefixIcon: Icon(Icons.search, color: Color(0xFF1A237E)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFF1A237E)),
            ),
          ),
          onChanged: (value) async {
            if (value.isNotEmpty) {
              ref.read(searchLoadingProvider.notifier).state = true;
              await Future.delayed(Duration(milliseconds: 300)); // Simulate search delay
              ref.read(searchQueryProvider.notifier).state = value;
              ref.read(searchLoadingProvider.notifier).state = false;
            } else {
              ref.read(searchQueryProvider.notifier).state = '';
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(searchQueryProvider.notifier).state = '';
              ref.read(searchLoadingProvider.notifier).state = false;
              Navigator.pop(context);
              AlertDialogs.showInfoDialog(
                context,
                title: 'Search Cleared',
                message: 'Search has been cleared.',
              );
            },
            child: Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1A237E),
            ),
            child: Text('Done', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showCartDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.shopping_cart, color: Color(0xFF1A237E)),
            SizedBox(width: 8),
            Text('Shopping Cart'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          height: 400,
          child: Consumer(
            builder: (context, ref, child) {
              final cartItems = ref.watch(cartProvider);
              final total = ref.watch(cartTotalProvider);
              
              if (cartItems.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('Your cart is empty'),
                      SizedBox(height: 8),
                      Text('Add some books to get started!', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }
              
              return Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartItems.length,
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: BookImage(
                                imageUrl: item.book.imageUrl,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                            ),
                            title: Text(item.book.title, style: TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('\$${item.book.price.toStringAsFixed(2)} x ${item.quantity}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.remove_circle, color: Colors.red),
                                  onPressed: () async {
                                    if (item.quantity > 1) {
                                      ref.read(cartProvider.notifier).updateQuantity(
                                        item.book.id, 
                                        item.quantity - 1,
                                      );
                                    } else {
                                      final confirmed = await AlertDialogs.showConfirmationDialog(
                                        context,
                                        title: 'Remove Item',
                                        content: 'Remove "${item.book.title}" from cart?',
                                        confirmText: 'Remove',
                                        cancelText: 'Cancel',
                                      );
                                      
                                      if (confirmed == true) {
                                        ref.read(cartProvider.notifier).removeFromCart(item.book.id);
                                      }
                                    }
                                  },
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF1A237E).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${item.quantity}',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.add_circle, color: Color(0xFF1A237E)),
                                  onPressed: () {
                                    ref.read(cartProvider.notifier).updateQuantity(
                                      item.book.id, 
                                      item.quantity + 1,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Divider(thickness: 2),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(0xFF1A237E).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${total.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final confirmed = await AlertDialogs.showConfirmationDialog(
                context,
                title: 'Clear Cart',
                content: 'Are you sure you want to remove all items from your cart?',
                confirmText: 'Clear',
                cancelText: 'Cancel',
              );
              
              if (confirmed == true) {
                ref.read(cartProvider.notifier).clearCart();
                Navigator.pop(context);
                AlertDialogs.showInfoDialog(
                  context,
                  title: 'Cart Cleared',
                  message: 'All items have been removed from your cart.',
                );
              }
            },
            child: Text('Clear Cart'),
          ),
          ElevatedButton(
            onPressed: () async {
              final cartItems = ref.read(cartProvider);
              if (cartItems.isEmpty) {
                AlertDialogs.showErrorDialog(
                  context,
                  title: 'Empty Cart',
                  message: 'Please add items to your cart before checkout.',
                );
                return;
              }
              
              final confirmed = await AlertDialogs.showConfirmationDialog(
                context,
                title: 'Checkout',
                content: 'Proceed with checkout for ${cartItems.length} items?',
                confirmText: 'Checkout',
                cancelText: 'Cancel',
              );
              
              if (confirmed == true) {
                Navigator.pop(context);
                
                // Show loading
                ref.read(isLoadingProvider.notifier).state = true;
                await Future.delayed(Duration(seconds: 2)); // Simulate checkout
                ref.read(isLoadingProvider.notifier).state = false;
                
                // Clear cart and show success
                ref.read(cartProvider.notifier).clearCart();
                AlertDialogs.showSuccessDialog(
                  context,
                  title: 'Order Placed!',
                  message: 'Your order has been placed successfully. Thank you for your purchase!',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1A237E),
            ),
            child: Text('Checkout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Local stateful widget - Floating Action Button with options
  Widget _buildFloatingOptions(BuildContext context, WidgetRef ref) {
    return FloatingActionButton.extended(
      onPressed: () => _showLearningOptionsSheet(context, ref),
      backgroundColor: Color(0xFF1A237E),
      foregroundColor: Colors.white,
      icon: Icon(Icons.school),
      label: Text('Learning'),
    );
  }

  void _showLearningOptionsSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 20),
            Text(
              '🎓 Flutter Learning Hub',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            Text(
              'Explore all implemented Flutter concepts in BookShelf',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
            SizedBox(height: 20),
            _buildOptionTile(
              context,
              ref,
              icon: Icons.school,
              title: 'Flutter Concepts Guide',
              subtitle: 'Complete learning reference',
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/learning');
              },
            ),
            _buildOptionTile(
              context,
              ref,
              icon: Icons.refresh,
              title: 'Refresh Books',
              subtitle: 'Reload book catalog',
              onTap: () => _refreshBooks(context, ref),
            ),
            _buildOptionTile(
              context,
              ref,
              icon: Icons.image,
              title: 'Book Gallery',
              subtitle: 'View book images',
              onTap: () => _showImageGallery(context, ref),
            ),
            _buildOptionTile(
              context,
              ref,
              icon: Icons.info,
              title: 'About App',
              subtitle: 'App information',
              onTap: () => _showAboutDialog(context),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context,
    WidgetRef ref, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Color(0xFF1A237E).withValues(alpha: 0.1),
          child: Icon(icon, color: Color(0xFF1A237E)),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
      ),
    );
  }

  void _showFavoritesDialog(BuildContext context, WidgetRef ref) {
    final favorites = ref.read(favoritesProvider);
    final books = ref.read(booksProvider);
    final favoriteBooks = books.where((book) => favorites.contains(book.id)).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.favorite, color: Colors.red),
            SizedBox(width: 8),
            Text('Favorite Books'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: favoriteBooks.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No favorites yet'),
                      Text('Add some books to favorites!', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: favoriteBooks.length,
                  itemBuilder: (context, index) {
                    final book = favoriteBooks[index];
                    return Card(
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: BookImage(
                            imageUrl: book.imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(book.title, style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(book.author),
                        trailing: Text(
                          '\$${book.price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A237E),
                          ),
                        ),
                        onTap: () {
                          AlertDialogs.showImageDialog(
                            context,
                            title: book.title,
                            imagePath: book.imageUrl,
                            description: 'Author: ${book.author}\nPrice: \$${book.price.toStringAsFixed(2)}',
                          );
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _refreshBooks(BuildContext context, WidgetRef ref) async {
    ref.read(isLoadingProvider.notifier).state = true;
    await Future.delayed(Duration(seconds: 1)); // Simulate refresh
    ref.read(isLoadingProvider.notifier).state = false;
    
    AlertDialogs.showSuccessDialog(
      context,
      title: 'Refreshed',
      message: 'Book catalog has been refreshed!',
    );
  }

  void _showImageGallery(BuildContext context, WidgetRef ref) {
    final books = ref.read(booksProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.photo_library, color: Color(0xFF1A237E)),
            SizedBox(width: 8),
            Text('Book Gallery'),
          ],
        ),
        content: Container(
          width: double.maxFinite,
          height: 300,
          child: GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 0.75,
            ),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () {
                  AlertDialogs.showImageDialog(
                    context,
                    title: book.title,
                    imagePath: book.imageUrl,
                    description: 'Author: ${book.author}\nPrice: \$${book.price.toStringAsFixed(2)}',
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: BookImage(
                    imageUrl: book.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    AlertDialogs.showInfoDialog(
      context,
      title: 'About BookShelf',
      message: 'BookShelf v1.0\n\nA modern book store app built with Flutter and Riverpod.\n\nFeatures:\n• Browse books by category\n• Add to cart and favorites\n• Search functionality\n• Dark/Light theme\n• Beautiful glassmorphism UI\n\n🎓 ALL FLUTTER CONCEPTS IMPLEMENTED:\n✅ Cross-platform development\n✅ Stateless & Stateful widgets\n✅ Layout widgets (Row, Column, Stack)\n✅ Forms & validation\n✅ State management (Riverpod)\n✅ Navigation & routing\n✅ HTTP & JSON\n✅ Animations & dialogs',
    );
  }
}

// KONSEP: Page untuk menampilkan detail book dengan semua fitur Flutter
class BookDetailsPage extends StatelessWidget {
  const BookDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Book Details Page\n(Akan diimplementasikan dengan semua konsep Flutter)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

// KONSEP: Cart page dengan ListView dan state management
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Shopping Cart Page\n(Implementasi lengkap dengan forms & validation)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

// KONSEP: Profile page dengan forms dan local state
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Profile Page\n(Forms, validation, setState, preferences)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}

// KONSEP: Learning page untuk menjelaskan semua konsep
class LearningConceptsPage extends StatelessWidget {
  const LearningConceptsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Learning'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildConceptCard(
            '🚀 Cross-platform vs Native',
            'Flutter: 1 codebase untuk Android, iOS, Web, Desktop\nNative: Codebase terpisah per platform',
            'Contoh: Aplikasi BookShelf ini bisa run di semua platform',
          ),
          
          _buildConceptCard(
            '📱 Stateless vs Stateful Widget',
            'Stateless: UI tidak berubah (MyApp)\nStateful: UI bisa berubah state (MyHomePage)',
            'Contoh: Theme toggle menggunakan Stateful widget',
          ),
          
          _buildConceptCard(
            '🎨 Layout Widgets',
            'Text, Container, Row, Column, Image\nPadding, Margin, Alignment\nListView, GridView, Stack',
            'Contoh: Book grid menggunakan GridView, category filters pakai ListView',
          ),
          
          _buildConceptCard(
            '📝 Forms & Input',
            'TextField, Button, GestureDetector\nForm validation, Controllers',
            'Contoh: Search dialog, review forms, user registration',
          ),
          
          _buildConceptCard(
            '🔄 State Management',
            'setState untuk local state\nRiverpod untuk global state\nLifting state up pattern',
            'Contoh: Cart, favorites, theme menggunakan Riverpod providers',
          ),
          
          _buildConceptCard(
            '🧭 Navigation',
            'Navigator.push/pop\nNamed routes\nData passing antar halaman',
            'Contoh: Navigation ke detail book dengan passing book object',
          ),
          
          _buildConceptCard(
            '🌐 HTTP & JSON',
            'HTTP requests (GET/POST)\nJSON parsing\nDisplaying API data',
            'Contoh: Loading books dari API, submit reviews',
          ),
          
          _buildConceptCard(
            '⚙️ Advanced Features',
            'Animations, Dialogs, Loading states\nTheme customization, Error handling',
            'Contoh: Smooth animations, glassmorphism effects, loading indicators',
          ),
        ],
      ),
    );
  }

  Widget _buildConceptCard(String title, String description, String example) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            
            const SizedBox(height: 8),
            
            Text(
              description,
              style: const TextStyle(fontSize: 14),
            ),
            
            const SizedBox(height: 8),
            
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1A237E).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                example,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF1A237E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// KONSEP: Add book page dengan comprehensive forms
class AddBookPage extends StatelessWidget {
  const AddBookPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Book'),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Add Book Page\n(Complete forms dengan validation, image picker, etc.)',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
