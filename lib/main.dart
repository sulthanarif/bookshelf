
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/providers.dart';
import 'models/book.dart';
import 'widgets/dialogs.dart';
import 'pages/book_detail_page.dart';
import 'services/storage_service.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage service
  await StorageService.instance.init();
  
  // Initialize database
  await DatabaseService.instance.database;
  
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    
    // Load saved theme from storage
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final storage = StorageService.instance;
      final savedDarkMode = storage.getDarkMode();
      if (savedDarkMode != isDark) {
        ref.read(themeProvider.notifier).state = savedDarkMode;
      }
    });
    
    return MaterialApp(
      title: 'BookShelf App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFF1A237E),
          brightness: isDark ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      // Named routes
      initialRoute: '/',
      routes: {
        '/': (context) => const MyHomePage(title: 'BookShelf Home'),
      },
      onGenerateRoute: (settings) {
        // Handle routes with parameters
        if (settings.name == '/book-detail') {
          final book = settings.arguments as Book;
          return MaterialPageRoute(
            builder: (context) => BookDetailPage(book: book),
          );
        }
        return null;
      },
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
                              // Cart summary
                              Row(
                                children: [
                                  Icon(Icons.shopping_cart, color: Colors.white, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    '$cartCount items in cart',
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
    
    return GestureDetector(
      onTap: () {
        // Navigate to book detail page using named route and passing data
        Navigator.pushNamed(
          context,
          '/book-detail',
          arguments: book,
        );
      },
      child: Container(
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
      onPressed: () => _showOptionsBottomSheet(context, ref),
      backgroundColor: Color(0xFF1A237E),
      foregroundColor: Colors.white,
      icon: Icon(Icons.more_vert),
      label: Text('Options'),
    );
  }

  void _showOptionsBottomSheet(BuildContext context, WidgetRef ref) {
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
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            SizedBox(height: 20),
            _buildOptionTile(
              context,
              ref,
              icon: Icons.favorite,
              title: 'View Favorites',
              subtitle: 'See your favorite books',
              onTap: () => _showFavoritesDialog(context, ref),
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
      message: 'BookShelf v1.0\n\nA modern book store app built with Flutter and Riverpod.\n\nFeatures:\n• Browse books by category\n• Add to cart and favorites\n• Search functionality\n• Dark/Light theme\n• Beautiful glassmorphism UI',
    );
  }
}
