import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/book.dart';

class DatabaseService {
  static Database? _database;
  
  // Singleton pattern
  static final DatabaseService instance = DatabaseService._init();
  DatabaseService._init();
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'bookshelf.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }
  
  Future<void> _createDatabase(Database db, int version) async {
    // Create favorites table
    await db.execute('''
      CREATE TABLE favorites (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    
    // Create cart table
    await db.execute('''
      CREATE TABLE cart (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        imageUrl TEXT NOT NULL,
        price REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        quantity INTEGER NOT NULL
      )
    ''');
    
    // Create reading history table
    await db.execute('''
      CREATE TABLE reading_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        bookId TEXT NOT NULL,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        accessedAt TEXT NOT NULL
      )
    ''');
  }
  
  // Favorites operations
  Future<void> addFavorite(Book book) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'id': book.id,
        'title': book.title,
        'author': book.author,
        'imageUrl': book.imageUrl,
        'price': book.price,
        'category': book.category,
        'description': book.description,
        'createdAt': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<void> removeFavorite(String bookId) async {
    final db = await database;
    await db.delete(
      'favorites',
      where: 'id = ?',
      whereArgs: [bookId],
    );
  }
  
  Future<List<Book>> getFavorites() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('favorites');
    
    return List.generate(maps.length, (i) {
      return Book(
        id: maps[i]['id'],
        title: maps[i]['title'],
        author: maps[i]['author'],
        imageUrl: maps[i]['imageUrl'],
        price: maps[i]['price'],
        category: maps[i]['category'],
        description: maps[i]['description'],
      );
    });
  }
  
  Future<bool> isFavorite(String bookId) async {
    final db = await database;
    final result = await db.query(
      'favorites',
      where: 'id = ?',
      whereArgs: [bookId],
    );
    return result.isNotEmpty;
  }
  
  // Cart operations
  Future<void> addToCart(Book book, int quantity) async {
    final db = await database;
    await db.insert(
      'cart',
      {
        'id': book.id,
        'title': book.title,
        'author': book.author,
        'imageUrl': book.imageUrl,
        'price': book.price,
        'category': book.category,
        'description': book.description,
        'quantity': quantity,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  
  Future<void> updateCartQuantity(String bookId, int quantity) async {
    final db = await database;
    if (quantity <= 0) {
      await removeFromCart(bookId);
    } else {
      await db.update(
        'cart',
        {'quantity': quantity},
        where: 'id = ?',
        whereArgs: [bookId],
      );
    }
  }
  
  Future<void> removeFromCart(String bookId) async {
    final db = await database;
    await db.delete(
      'cart',
      where: 'id = ?',
      whereArgs: [bookId],
    );
  }
  
  Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;
    return await db.query('cart');
  }
  
  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }
  
  // Reading history operations
  Future<void> addToHistory(Book book) async {
    final db = await database;
    await db.insert(
      'reading_history',
      {
        'bookId': book.id,
        'title': book.title,
        'author': book.author,
        'accessedAt': DateTime.now().toIso8601String(),
      },
    );
  }
  
  Future<List<Map<String, dynamic>>> getHistory() async {
    final db = await database;
    return await db.query(
      'reading_history',
      orderBy: 'accessedAt DESC',
      limit: 50,
    );
  }
  
  Future<void> clearHistory() async {
    final db = await database;
    await db.delete('reading_history');
  }
  
  // Close database
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
