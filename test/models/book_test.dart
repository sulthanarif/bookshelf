import 'package:flutter_test/flutter_test.dart';
import 'package:testapp/models/book.dart';

void main() {
  group('Book Model Tests', () {
    test('Book should be created with all properties', () {
      final book = Book(
        id: '1',
        title: 'Test Book',
        author: 'Test Author',
        description: 'Test Description',
        imageUrl: 'https://example.com/image.jpg',
        price: 29.99,
        category: 'Fiction',
      );

      expect(book.id, '1');
      expect(book.title, 'Test Book');
      expect(book.author, 'Test Author');
      expect(book.description, 'Test Description');
      expect(book.imageUrl, 'https://example.com/image.jpg');
      expect(book.price, 29.99);
      expect(book.category, 'Fiction');
    });

    test('Book fromJson should parse JSON correctly', () {
      final json = {
        'id': '1',
        'title': 'JSON Book',
        'author': 'JSON Author',
        'description': 'JSON Description',
        'imageUrl': 'https://example.com/json.jpg',
        'price': 19.99,
        'category': 'Technology',
      };

      final book = Book.fromJson(json);

      expect(book.id, '1');
      expect(book.title, 'JSON Book');
      expect(book.author, 'JSON Author');
      expect(book.description, 'JSON Description');
      expect(book.imageUrl, 'https://example.com/json.jpg');
      expect(book.price, 19.99);
      expect(book.category, 'Technology');
    });

    test('Book toJson should convert to JSON correctly', () {
      final book = Book(
        id: '2',
        title: 'Export Book',
        author: 'Export Author',
        description: 'Export Description',
        imageUrl: 'https://example.com/export.jpg',
        price: 39.99,
        category: 'Science',
      );

      final json = book.toJson();

      expect(json['id'], '2');
      expect(json['title'], 'Export Book');
      expect(json['author'], 'Export Author');
      expect(json['description'], 'Export Description');
      expect(json['price'], 39.99);
      expect(json['category'], 'Science');
      expect(json['imageUrl'], 'https://example.com/export.jpg');
    });

    test('Book copyWith should update only specified fields', () {
      final original = Book(
        id: '3',
        title: 'Original Title',
        author: 'Original Author',
        description: 'Original Description',
        imageUrl: 'https://example.com/original.jpg',
        price: 25.00,
        category: 'Drama',
      );

      final updated = original.copyWith(
        title: 'Updated Title',
        price: 30.00,
      );

      expect(updated.id, '3'); // Unchanged
      expect(updated.title, 'Updated Title'); // Changed
      expect(updated.author, 'Original Author'); // Unchanged
      expect(updated.price, 30.00); // Changed
      expect(updated.category, 'Drama'); // Unchanged
    });

    test('Book equality should work correctly (based on ID)', () {
      final book1 = Book(
        id: '4',
        title: 'Equal Book',
        author: 'Equal Author',
        description: 'Equal Description',
        imageUrl: 'https://example.com/equal.jpg',
        price: 20.00,
        category: 'Comedy',
      );

      final book2 = Book(
        id: '4',
        title: 'Different Title',  // Same ID, different details
        author: 'Different Author',
        description: 'Different Description',
        imageUrl: 'https://example.com/different.jpg',
        price: 25.00,
        category: 'Drama',
      );

      final book3 = Book(
        id: '5',  // Different ID
        title: 'Different Book',
        author: 'Different Author',
        description: 'Different Description',
        imageUrl: 'https://example.com/different.jpg',
        price: 15.00,
        category: 'Horror',
      );

      // Books with same ID are equal (based on Book's == operator)
      expect(book1 == book2, true);
      expect(book1 == book3, false);
      expect(book1.hashCode == book2.hashCode, true);
    });

    test('Book fromJson should handle missing fields with defaults', () {
      final json = {
        // Missing some fields - should use defaults
        'price': 10.0,
      };

      final book = Book.fromJson(json);

      expect(book.id, '');
      expect(book.title, 'Unknown');
      expect(book.author, 'Unknown');
      expect(book.imageUrl, 'https://via.placeholder.com/150');
      expect(book.price, 10.0);
      expect(book.category, 'General');
      expect(book.description, '');
    });

    test('Book with price 0 should be valid', () {
      final book = Book(
        id: '7',
        title: 'Free Book',
        author: 'Free Author',
        description: 'Free Description',
        imageUrl: 'https://example.com/free.jpg',
        price: 0.0,
        category: 'Education',
      );

      expect(book.price, 0.0);
      expect(book.id, '7');
    });

    test('Book toString should return formatted string', () {
      final book = Book(
        id: '8',
        title: 'ToString Book',
        author: 'ToString Author',
        description: 'Description',
        imageUrl: 'https://example.com/image.jpg',
        price: 12.50,
        category: 'Testing',
      );

      final result = book.toString();
      expect(result, contains('ToString Book'));
      expect(result, contains('ToString Author'));
      expect(result, contains('12.5'));
    });

    test('CartItem should be created correctly', () {
      final book = Book(
        id: '9',
        title: 'Cart Book',
        author: 'Cart Author',
        description: 'Description',
        imageUrl: 'https://example.com/cart.jpg',
        price: 15.00,
        category: 'Fiction',
      );

      final cartItem = CartItem(book: book, quantity: 3);

      expect(cartItem.book, book);
      expect(cartItem.quantity, 3);
    });

    test('CartItem copyWith should work correctly', () {
      final book = Book(
        id: '10',
        title: 'Copy Book',
        author: 'Copy Author',
        description: 'Description',
        imageUrl: 'https://example.com/copy.jpg',
        price: 20.00,
        category: 'Science',
      );

      final cartItem = CartItem(book: book, quantity: 2);
      final updated = cartItem.copyWith(quantity: 5);

      expect(updated.book, book);
      expect(updated.quantity, 5);
    });
  });
}
