import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book.dart';
import '../models/address.dart';
import '../services/api_service.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

// Service providers
final apiServiceProvider = Provider<ApiService>((ref) => ApiService());
final databaseServiceProvider = Provider<DatabaseService>(
  (ref) => DatabaseService.instance,
);
final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService.instance,
);

// Theme provider - navy blue theme
final themeProvider = StateProvider<bool>((ref) => false);

// Selected category provider
final categoryProvider = StateProvider<String>((ref) => 'All');

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Books data provider - using local data as fallback
final localBooksProvider = Provider<List<Book>>((ref) {
  return [
    Book(
      id: '1',
      title: 'The Great Gatsby',
      author: 'F. Scott Fitzgerald',
      imageUrl: 'https://images.unsplash.com/photo-1512820790803-83ca734da794',
      price: 15.99,
      category: 'Fiction',
      description: 'A classic American novel about the Jazz Age.',
    ),
    Book(
      id: '2',
      title: '1984',
      author: 'George Orwell',
      imageUrl: 'https://images.unsplash.com/photo-1524985069026-dd778a71c7b4',
      price: 12.99,
      category: 'Fiction',
      description: 'A dystopian social science fiction novel.',
    ),
    Book(
      id: '3',
      title: 'To Kill a Mockingbird',
      author: 'Harper Lee',
      imageUrl: 'https://images.unsplash.com/photo-1465101046530-73398c7f28ca',
      price: 14.99,
      category: 'Fiction',
      description: 'A novel about racial injustice and childhood.',
    ),
    Book(
      id: '4',
      title: 'Sapiens',
      author: 'Yuval Noah Harari',
      imageUrl: 'https://images.unsplash.com/photo-1516979187457-637abb4f9353',
      price: 18.99,
      category: 'Science',
      description: 'A brief history of humankind.',
    ),
    Book(
      id: '5',
      title: 'The Art of War',
      author: 'Sun Tzu',
      imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c',
      price: 9.99,
      category: 'History',
      description: 'Ancient Chinese military treatise.',
    ),
    Book(
      id: '6',
      title: 'Harry Potter',
      author: 'J.K. Rowling',
      imageUrl: 'https://images.unsplash.com/photo-1481627834876-b7833e8f5570',
      price: 16.99,
      category: 'Kids',
      description: 'Magical adventures of a young wizard.',
    ),
  ];
});

// API Books provider - fetches from REST API (backend database)
final apiBooksProvider = FutureProvider<List<Book>>((ref) async {
  final apiService = ref.read(apiServiceProvider);
  try {
    // Always fetch from backend API (connected to MySQL database)
    final books = await apiService.fetchBooks();
    return books;
  } catch (e) {
    print('Error fetching books from API: $e');
    // Return empty list on error, forcing user to check connection
    return [];
  }
});

// Combined books provider - uses API data (from database)
final booksProvider = Provider<List<Book>>((ref) {
  final apiBooks = ref.watch(apiBooksProvider);

  return apiBooks.when(
    data: (books) => books,
    loading: () => [], // Show loading state
    error: (_, __) => [], // Show error state
  );
});

// Filtered books provider
final filteredBooksProvider = Provider<List<Book>>((ref) {
  final books = ref.watch(booksProvider);
  final category = ref.watch(categoryProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();

  var filteredBooks = books;

  // Filter by category
  if (category != 'All') {
    filteredBooks = filteredBooks
        .where((book) => book.category == category)
        .toList();
  }

  // Filter by search query
  if (searchQuery.isNotEmpty) {
    filteredBooks = filteredBooks
        .where(
          (book) =>
              book.title.toLowerCase().contains(searchQuery) ||
              book.author.toLowerCase().contains(searchQuery),
        )
        .toList();
  }

  return filteredBooks;
});

// Cart items provider
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

// Favorites provider
final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>(
  (ref) {
    return FavoritesNotifier();
  },
);

// Cart total provider
final cartTotalProvider = Provider<double>((ref) {
  final cartItems = ref.watch(cartProvider);
  return cartItems.fold(
    0.0,
    (total, item) => total + (item.book.price * item.quantity),
  );
});

// Loading states provider
final isLoadingProvider = StateProvider<bool>((ref) => false);
final searchLoadingProvider = StateProvider<bool>((ref) => false);
final cartLoadingProvider = StateProvider<bool>((ref) => false);

// Settings/Options provider
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((
  ref,
) {
  return SettingsNotifier();
});

// Alert/Dialog state provider
final showDialogProvider = StateProvider<DialogType?>((ref) => null);

enum DialogType { confirmation, info, error, success, loading, options }

class AppSettings {
  final bool notifications;
  final bool autoDownload;
  final String language;
  final double fontSize;
  final bool darkMode;

  AppSettings({
    this.notifications = true,
    this.autoDownload = false,
    this.language = 'English',
    this.fontSize = 14.0,
    this.darkMode = false,
  });

  AppSettings copyWith({
    bool? notifications,
    bool? autoDownload,
    String? language,
    double? fontSize,
    bool? darkMode,
  }) {
    return AppSettings(
      notifications: notifications ?? this.notifications,
      autoDownload: autoDownload ?? this.autoDownload,
      language: language ?? this.language,
      fontSize: fontSize ?? this.fontSize,
      darkMode: darkMode ?? this.darkMode,
    );
  }
}

// Addresses (backend stored)
final addressesProvider =
    FutureProvider.family<List<AddressModel>, int>((ref, userId) async {
  final api = ref.read(apiServiceProvider);
  final data = await api.fetchAddresses(userId);
  return data.map((json) => AddressModel.fromJson(json)).toList();
});

// Orders history
final ordersProvider =
    FutureProvider.family<List<dynamic>, int>((ref, userId) async {
  final api = ref.read(apiServiceProvider);
  return api.getUserOrders(userId);
});

// Cart notifier
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addToCart(Book book) {
    final existingIndex = state.indexWhere((item) => item.book.id == book.id);

    if (existingIndex >= 0) {
      // Increase quantity
      final updatedItems = [...state];
      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: updatedItems[existingIndex].quantity + 1,
      );
      state = updatedItems;
    } else {
      // Add new item
      state = [...state, CartItem(book: book, quantity: 1)];
    }
  }

  void removeFromCart(String bookId) {
    state = state.where((item) => item.book.id != bookId).toList();
  }

  void updateQuantity(String bookId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(bookId);
      return;
    }

    final updatedItems = state.map((item) {
      if (item.book.id == bookId) {
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    state = updatedItems;
  }

  void clearCart() {
    state = [];
  }
}

// Favorites notifier
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super({});

  void toggleFavorite(String bookId) {
    if (state.contains(bookId)) {
      state = {...state}..remove(bookId);
    } else {
      state = {...state, bookId};
    }
  }

  bool isFavorite(String bookId) {
    return state.contains(bookId);
  }
}

// Settings notifier
class SettingsNotifier extends StateNotifier<AppSettings> {
  SettingsNotifier() : super(AppSettings());

  void updateNotifications(bool enabled) {
    state = state.copyWith(notifications: enabled);
  }

  void updateAutoDownload(bool enabled) {
    state = state.copyWith(autoDownload: enabled);
  }

  void updateLanguage(String language) {
    state = state.copyWith(language: language);
  }

  void updateFontSize(double size) {
    state = state.copyWith(fontSize: size);
  }

  void updateDarkMode(bool enabled) {
    state = state.copyWith(darkMode: enabled);
  }

  void resetSettings() {
    state = AppSettings();
  }
}
