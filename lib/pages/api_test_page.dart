import 'package:flutter/material.dart';
import '../models/book.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class ApiTestPage extends StatefulWidget {
  const ApiTestPage({super.key});

  @override
  State<ApiTestPage> createState() => _ApiTestPageState();
}

class _ApiTestPageState extends State<ApiTestPage> {
  final ApiService _apiService = ApiService();
  List<Book> _books = [];
  List<User> _users = [];
  bool _isLoading = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _message = 'Fetching data...';
    });

    try {
      final books = await _apiService.fetchBooks();
      final users = await _apiService.fetchUsers();

      setState(() {
        _books = books;
        _users = users;
        _message =
            'Success! Loaded ${books.length} books and ${users.length} users';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testCreateBook() async {
    setState(() {
      _isLoading = true;
      _message = 'Creating test book...';
    });

    final testBook = Book(
      id: '',
      title: 'Test Book ${DateTime.now().millisecondsSinceEpoch}',
      author: 'Test Author',
      imageUrl: 'https://via.placeholder.com/150',
      price: 19.99,
      category: 'Testing',
      description: 'This is a test book created from Flutter app',
    );

    try {
      final success = await _apiService.createBook(testBook);
      if (success) {
        setState(() {
          _message = 'Book created successfully!';
        });
        _fetchData(); // Refresh the list
      } else {
        setState(() {
          _message = 'Failed to create book';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Error creating book: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testCreateUser() async {
    setState(() {
      _isLoading = true;
      _message = 'Creating test user...';
    });

    final testUser = User(
      name: 'Test User ${DateTime.now().millisecondsSinceEpoch}',
      email: 'test${DateTime.now().millisecondsSinceEpoch}@example.com',
      password: 'password123',
    );

    try {
      final success = await _apiService.createUser(testUser);
      if (success) {
        setState(() {
          _message = 'User created successfully!';
        });
        _fetchData(); // Refresh the list
      } else {
        setState(() {
          _message = 'Failed to create user';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Error creating user: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Backend API Test'), elevation: 2),
      body: RefreshIndicator(
        onRefresh: _fetchData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Status Card
              Card(
                color: _message.contains('Error')
                    ? Colors.red.shade50
                    : Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        _message.contains('Error')
                            ? Icons.error_outline
                            : Icons.check_circle_outline,
                        color: _message.contains('Error')
                            ? Colors.red
                            : Colors.green,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _message,
                          style: TextStyle(
                            color: _message.contains('Error')
                                ? Colors.red.shade900
                                : Colors.green.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      if (_isLoading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Action Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _fetchData,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Data'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testCreateBook,
                    icon: const Icon(Icons.book),
                    label: const Text('Create Test Book'),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testCreateUser,
                    icon: const Icon(Icons.person_add),
                    label: const Text('Create Test User'),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Books Section
              Text(
                'Books (${_books.length})',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_books.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No books found. Add some books to the database!',
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _books.length,
                  itemBuilder: (context, index) {
                    final book = _books[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.network(
                            book.imageUrl,
                            width: 50,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 50,
                                height: 70,
                                color: Colors.grey.shade300,
                                child: const Icon(Icons.book),
                              );
                            },
                          ),
                        ),
                        title: Text(
                          book.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${book.author} • Rp ${book.price.toStringAsFixed(2)}',
                        ),
                        trailing: Chip(
                          label: Text(
                            book.category,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ),
                    );
                  },
                ),

              const SizedBox(height: 24),

              // Users Section
              Text(
                'Users (${_users.length})',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_users.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No users found. Add some users to the database!',
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text(user.name[0].toUpperCase()),
                        ),
                        title: Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(user.email),
                        trailing: Text(
                          'ID: ${user.id}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
