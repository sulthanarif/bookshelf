import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class ApiService {
  // Using a public books API for demonstration
  static const String baseUrl = 'https://www.googleapis.com/books/v1';
  
  // GET request - Fetch books from API
  Future<List<Book>> fetchBooks({String query = 'flutter'}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/volumes?q=$query&maxResults=10'),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['items'] ?? [];
        
        return items.map((item) {
          final volumeInfo = item['volumeInfo'];
          final saleInfo = item['saleInfo'];
          
          return Book(
            id: item['id'] ?? '',
            title: volumeInfo['title'] ?? 'Unknown Title',
            author: (volumeInfo['authors'] as List?)?.join(', ') ?? 'Unknown Author',
            imageUrl: volumeInfo['imageLinks']?['thumbnail'] ?? 
                      'https://via.placeholder.com/150',
            price: (saleInfo['listPrice']?['amount'] as num?)?.toDouble() ?? 9.99,
            category: (volumeInfo['categories'] as List?)?.first ?? 'General',
            description: volumeInfo['description'] ?? 'No description available.',
          );
        }).toList();
      } else {
        throw Exception('Failed to load books: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching books: $e');
      throw Exception('Failed to fetch books: $e');
    }
  }
  
  // POST request - Example of posting a review
  Future<bool> postBookReview({
    required String bookId,
    required String review,
    required double rating,
  }) async {
    try {
      // This is a mock POST request (Google Books API doesn't accept posts)
      // In a real app, you would have your own backend
      final response = await http.post(
        Uri.parse('https://jsonplaceholder.typicode.com/posts'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'bookId': bookId,
          'review': review,
          'rating': rating,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
      
      return response.statusCode == 201;
    } catch (e) {
      print('Error posting review: $e');
      return false;
    }
  }
  
  // GET request with parameters
  Future<List<Book>> searchBooks(String query, {String? category}) async {
    try {
      String searchQuery = query;
      if (category != null && category != 'All') {
        searchQuery = '$query+subject:$category';
      }
      
      final response = await http.get(
        Uri.parse('$baseUrl/volumes?q=$searchQuery&maxResults=20'),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List items = data['items'] ?? [];
        
        return items.map((item) {
          final volumeInfo = item['volumeInfo'];
          final saleInfo = item['saleInfo'];
          
          return Book(
            id: item['id'] ?? '',
            title: volumeInfo['title'] ?? 'Unknown Title',
            author: (volumeInfo['authors'] as List?)?.join(', ') ?? 'Unknown Author',
            imageUrl: volumeInfo['imageLinks']?['thumbnail']?.replaceAll('http:', 'https:') ?? 
                      'https://via.placeholder.com/150',
            price: (saleInfo['listPrice']?['amount'] as num?)?.toDouble() ?? 9.99,
            category: (volumeInfo['categories'] as List?)?.first ?? category ?? 'General',
            description: volumeInfo['description'] ?? 'No description available.',
          );
        }).toList();
      } else {
        throw Exception('Failed to search books');
      }
    } catch (e) {
      print('Error searching books: $e');
      throw Exception('Failed to search books: $e');
    }
  }
}
