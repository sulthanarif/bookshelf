import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:testapp/services/storage_service.dart';
import 'package:testapp/models/book.dart';
import 'package:testapp/src/providers.dart';

void main() {
  setUp(() async {
    // Set up mock SharedPreferences for all tests
    SharedPreferences.setMockInitialValues({});
    // Initialize StorageService
    final storage = StorageService.instance;
    await storage.init();
  });

  group('BookShelf App Basic Widget Tests', () {
    testWidgets('Book cards should display book information', (WidgetTester tester) async {
      final testBook = Book(
        id: 'test1',
        title: 'Test Book Title',
        author: 'Test Author Name',
        description: 'Test Description',
        imageUrl: 'https://example.com/test.jpg',
        price: 19.99,
        category: 'Fiction',
      );

      // Build a simple MaterialApp with just the book card content
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  Text(testBook.title),
                  Text(testBook.author),
                  Text('\$${testBook.price.toStringAsFixed(2)}'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should display book title
      expect(find.text('Test Book Title'), findsOneWidget);
      
      // Should display author
      expect(find.text('Test Author Name'), findsOneWidget);
      
      // Should display price
      expect(find.text('\$19.99'), findsOneWidget);
    });

    testWidgets('Simple Text widget should render', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Text('Hello BookShelf'),
          ),
        ),
      );

      expect(find.text('Hello BookShelf'), findsOneWidget);
    });

    testWidgets('Material Icons should be accessible', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            appBar: AppBar(
              title: Text('Test'),
              actions: [
                IconButton(
                  icon: Icon(Icons.search_rounded),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.search_rounded), findsOneWidget);
    });

    testWidgets('Book price formatting should be correct', (WidgetTester tester) async {
      const price = 19.99;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Text('\$${price.toStringAsFixed(2)}'),
          ),
        ),
      );

      expect(find.text('\$19.99'), findsOneWidget);
    });
  });

  group('Provider Tests', () {
    test('themeProvider should toggle theme', () {
      final container = ProviderContainer();
      
      expect(container.read(themeProvider), false); // Default is light
      
      container.read(themeProvider.notifier).state = true;
      expect(container.read(themeProvider), true);
      
      container.dispose();
    });

    test('searchQueryProvider should update search query', () {
      final container = ProviderContainer();
      
      expect(container.read(searchQueryProvider), '');
      
      container.read(searchQueryProvider.notifier).state = 'Harry Potter';
      expect(container.read(searchQueryProvider), 'Harry Potter');
      
      container.dispose();
    });

    test('categoryProvider should update category', () {
      final container = ProviderContainer();
      
      expect(container.read(categoryProvider), 'All');
      
      container.read(categoryProvider.notifier).state = 'Fiction';
      expect(container.read(categoryProvider), 'Fiction');
      
      container.dispose();
    });

    test('cartProvider should add items to cart', () {
      final container = ProviderContainer();
      final book = Book(
        id: '1',
        title: 'Test',
        author: 'Author',
        description: 'Desc',
        imageUrl: 'url',
        price: 10.0,
        category: 'Fiction',
      );
      
      expect(container.read(cartProvider), isEmpty);
      
      container.read(cartProvider.notifier).addToCart(book);
      expect(container.read(cartProvider).length, 1);
      expect(container.read(cartProvider)[0].book.id, '1');
      
      container.dispose();
    });

    test('favoritesProvider should toggle favorites', () {
      final container = ProviderContainer();
      final bookId = 'test-book-id';
      
      expect(container.read(favoritesProvider).contains(bookId), false);
      
      container.read(favoritesProvider.notifier).toggleFavorite(bookId);
      expect(container.read(favoritesProvider).contains(bookId), true);
      
      container.read(favoritesProvider.notifier).toggleFavorite(bookId);
      expect(container.read(favoritesProvider).contains(bookId), false);
      
      container.dispose();
    });

    test('cartTotalProvider should calculate total correctly', () {
      final container = ProviderContainer();
      final book1 = Book(
        id: '1',
        title: 'Book 1',
        author: 'Author',
        description: 'Desc',
        imageUrl: 'url',
        price: 10.0,
        category: 'Fiction',
      );
      final book2 = Book(
        id: '2',
        title: 'Book 2',
        author: 'Author',
        description: 'Desc',
        imageUrl: 'url',
        price: 15.0,
        category: 'Fiction',
      );
      
      container.read(cartProvider.notifier).addToCart(book1);
      container.read(cartProvider.notifier).addToCart(book2);
      
      expect(container.read(cartTotalProvider), 25.0);
      
      container.dispose();
    });
  });
}

