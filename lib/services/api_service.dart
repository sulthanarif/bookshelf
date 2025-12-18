import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../models/user.dart';
import 'api_config.dart';

class ApiService {
  // ====================
  // BOOK ENDPOINTS
  // ====================

  // GET request - Fetch all books from backend
  Future<List<Book>> fetchBooks() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.booksEndpoint}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data
            .map(
              (item) => Book.fromJson({
                'id': item['id']?.toString() ?? '',
                'title': item['title'] ?? 'Unknown Title',
                'author': item['author'] ?? 'Unknown Author',
                'imageUrl':
                    item['imageUrl'] ?? 'https://via.placeholder.com/150',
                'price': (item['price'] is String)
                    ? double.tryParse(item['price']) ?? 0.0
                    : (item['price'] as num?)?.toDouble() ?? 0.0,
                'category': item['category'] ?? 'General',
                'description':
                    item['description'] ?? 'No description available.',
              }),
            )
            .toList();
      } else {
        throw Exception('Failed to load books: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching books: $e');
      throw Exception('Failed to fetch books: $e');
    }
  }

  // GET request - Fetch book by ID
  Future<Book> fetchBookById(String id) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.booksEndpoint}/$id'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 200) {
        final item = json.decode(response.body);
        return Book.fromJson({
          'id': item['id']?.toString() ?? '',
          'title': item['title'] ?? 'Unknown Title',
          'author': item['author'] ?? 'Unknown Author',
          'imageUrl': item['imageUrl'] ?? 'https://via.placeholder.com/150',
          'price': (item['price'] is String)
              ? double.tryParse(item['price']) ?? 0.0
              : (item['price'] as num?)?.toDouble() ?? 0.0,
          'category': item['category'] ?? 'General',
          'description': item['description'] ?? 'No description available.',
        });
      } else {
        throw Exception('Book not found');
      }
    } catch (e) {
      print('Error fetching book: $e');
      throw Exception('Failed to fetch book: $e');
    }
  }

  // Order endpoints
  Future<Map<String, dynamic>> createOrder(
      int userId, int bookId, int quantity) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/orders'),
        headers: ApiConfig.headers,
        body: json.encode({
          'userId': userId,
          'bookId': bookId,
          'quantity': quantity,
        }),
      );

      return json.decode(response.body);
    } catch (e) {
      print('Error creating order: $e');
      return {'success': false, 'message': 'Connection error: $e'};
    }
  }

  Future<List<dynamic>> getUserOrders(int userId) async {
    try {
      final response =
          await http.get(Uri.parse('${ApiConfig.baseUrl}/orders/user/$userId'));

      final body = json.decode(response.body);
      if (body is Map<String, dynamic> && body['success'] == true) {
        final orders = body['orders'];
        if (orders is List) return orders;
        return [];
      }
      if (body is List) return body;
      return [];
    } catch (e) {
      print('Error fetching user orders: $e');
      return [];
    }
  }

  // Address endpoints
  Future<List<dynamic>> fetchAddresses(int userId) async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addressesEndpoint}/user/$userId'),
      headers: ApiConfig.headers,
    );
    final body = json.decode(response.body);
    if (body['success'] == true) {
      return body['addresses'] as List<dynamic>;
    }
    return [];
  }

  Future<Map<String, dynamic>> createAddress(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addressesEndpoint}'),
      headers: ApiConfig.headers,
      body: json.encode(payload),
    );
    return json.decode(response.body);
  }

  Future<Map<String, dynamic>> updateAddress(
    int addressId,
    Map<String, dynamic> payload,
  ) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addressesEndpoint}/$addressId'),
      headers: ApiConfig.headers,
      body: json.encode(payload),
    );
    return json.decode(response.body);
  }

  // Checkout with multiple items
  Future<Map<String, dynamic>> checkout(Map<String, dynamic> payload) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.ordersEndpoint}/checkout'),
      headers: ApiConfig.headers,
      body: json.encode(payload),
    );
    return json.decode(response.body);
  }

  Future<Map<String, dynamic>> payOrder(int orderId) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.ordersEndpoint}/$orderId/pay'),
      headers: ApiConfig.headers,
    );
    return json.decode(response.body);
  }

  Future<bool> deleteAddress(int addressId) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiConfig.addressesEndpoint}/$addressId'),
      headers: ApiConfig.headers,
    );
    return response.statusCode == 200;
  }

  // POST request - Create new book
  Future<bool> createBook(Book book) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.booksEndpoint}'),
            headers: ApiConfig.headers,
            body: json.encode(book.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      return response.statusCode == 201;
    } catch (e) {
      print('Error creating book: $e');
      return false;
    }
  }

  // PUT request - Update book
  Future<bool> updateBook(String id, Book book) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.booksEndpoint}/$id'),
            headers: ApiConfig.headers,
            body: json.encode(book.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating book: $e');
      return false;
    }
  }

  // DELETE request - Delete book
  Future<bool> deleteBook(String id) async {
    try {
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.booksEndpoint}/$id'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      return response.statusCode == 200;
    } catch (e) {
      print('Error deleting book: $e');
      return false;
    }
  }

  // GET request - Search books with query and category
  Future<List<Book>> searchBooks(String query, {String? category}) async {
    try {
      final queryParams = <String, String>{};
      if (query.isNotEmpty) queryParams['query'] = query;
      if (category != null && category != 'All')
        queryParams['category'] = category;

      final uri = Uri.parse(
        '${ApiConfig.baseUrl}${ApiConfig.booksSearchEndpoint}',
      ).replace(queryParameters: queryParams);

      final response = await http
          .get(uri, headers: ApiConfig.headers)
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data
            .map(
              (item) => Book.fromJson({
                'id': item['id']?.toString() ?? '',
                'title': item['title'] ?? 'Unknown Title',
                'author': item['author'] ?? 'Unknown Author',
                'imageUrl':
                    item['imageUrl'] ?? 'https://via.placeholder.com/150',
                'price': (item['price'] is String)
                    ? double.tryParse(item['price']) ?? 0.0
                    : (item['price'] as num?)?.toDouble() ?? 0.0,
                'category': item['category'] ?? 'General',
                'description':
                    item['description'] ?? 'No description available.',
              }),
            )
            .toList();
      } else {
        throw Exception('Failed to search books');
      }
    } catch (e) {
      print('Error searching books: $e');
      throw Exception('Failed to search books: $e');
    }
  }

  // ====================
  // USER ENDPOINTS
  // ====================

  // GET request - Fetch all users
  Future<List<User>> fetchUsers() async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.usersEndpoint}'),
            headers: ApiConfig.headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => User.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching users: $e');
      throw Exception('Failed to fetch users: $e');
    }
  }

  // POST request - Create new user (legacy)
  Future<bool> createUser(User user) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.usersEndpoint}'),
            headers: ApiConfig.headers,
            body: json.encode(user.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      return response.statusCode == 201;
    } catch (e) {
      print('Error creating user: $e');
      return false;
    }
  }

  // ====================
  // AUTH ENDPOINTS
  // ====================

  // POST request - Register new user
  Future<Map<String, dynamic>> register(User user) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authRegisterEndpoint}'),
            headers: ApiConfig.headers,
            body: json.encode(user.toJson()),
          )
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'user': User.fromJson(data['user']),
        };
      } else {
        final error = json.decode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      print('Error registering user: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // POST request - Login user
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiConfig.authLoginEndpoint}'),
            headers: ApiConfig.headers,
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(ApiConfig.connectionTimeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'success': true,
          'message': data['message'],
          'user': User.fromJson(data['user']),
        };
      } else {
        final error = json.decode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Login failed',
        };
      }
    } catch (e) {
      print('Error logging in: $e');
      return {'success': false, 'message': 'Network error: $e'};
    }
  }
}
