# BookShelf App - Flutter Implementation

## Ringkasan Implementasi

Aplikasi **BookShelf** adalah aplikasi mobile yang dibangun dengan Flutter untuk mengelola koleksi buku. Aplikasi ini telah mengimplementasikan semua requirement dari **Tugas 4** dan **Tugas 5**.

---

## ✅ TUGAS 4 - Implementasi Lengkap

### 1. Konsep Cross-Platform vs Native
- ✅ **Flutter** adalah framework cross-platform yang memungkinkan development untuk Android, iOS, Web, dan Desktop dari satu codebase
- ✅ Menggunakan Dart sebagai bahasa pemrograman

### 2. Instalasi & Setup
- ✅ Flutter SDK terinstall
- ✅ Project structure Flutter standar
- ✅ Dependencies management via `pubspec.yaml`

### 3. Struktur Project Flutter
```
lib/
├── main.dart                 # Entry point aplikasi
├── models/
│   └── book.dart            # Data model dengan JSON serialization
├── pages/
│   └── book_detail_page.dart # Halaman detail buku
├── services/
│   ├── api_service.dart     # HTTP service untuk REST API
│   ├── database_service.dart # SQLite service
│   └── storage_service.dart  # SharedPreferences service
├── src/
│   └── providers.dart       # Riverpod state management
└── widgets/
    └── dialogs.dart         # Reusable dialog components
```

### 4. Dart Fundamentals

#### Variabel & Tipe Data
```dart
// Explicit types
String title = 'Book Title';
double price = 15.99;
int quantity = 1;
bool isFavorite = false;
List<Book> books = [];
Map<String, dynamic> settings = {};
```

#### Control Flow
```dart
// If-else
if (isFavorite) {
  removeFavorite();
} else {
  addFavorite();
}

// For loop
for (var book in books) {
  print(book.title);
}

// Ternary operator
final icon = isFavorite ? Icons.favorite : Icons.favorite_border;
```

#### Functions
```dart
// Named parameters
Future<bool> postBookReview({
  required String bookId,
  required String review,
  required double rating,
}) async {
  // Implementation
}

// Arrow functions
double getTotal() => cartItems.fold(0.0, (sum, item) => sum + item.price);
```

#### Class & OOP
```dart
class Book {
  final String id;
  final String title;
  
  Book({required this.id, required this.title});
  
  // Factory constructor
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(id: json['id'], title: json['title']);
  }
  
  // Method
  Map<String, dynamic> toJson() {
    return {'id': id, 'title': title};
  }
}

// Inheritance
class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);
  
  void addToCart(Book book) {
    state = [...state, CartItem(book: book, quantity: 1)];
  }
}
```

### 5. Null Safety
```dart
// Nullable types
String? userName;  // Dapat bernilai null
Book? selectedBook;

// Null-aware operators
final name = userName ?? 'Guest';  // Default value
final length = title?.length;       // Safe navigation
final data = response!.data;        // Null assertion (hati-hati!)

// Null checking
if (userName != null) {
  print(userName.toUpperCase());
}
```

### 6. Stateless vs Stateful Widget

#### Stateless Widget (dengan Riverpod)
```dart
class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider);
    return MaterialApp(...);
  }
}
```

#### Stateful Widget
```dart
class _BookImageState extends State<BookImage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(...);
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return FadeTransition(...);
  }
}
```

### 7. Basic Widgets

#### Text, Container, Row, Column
```dart
Container(
  padding: EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.blue,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Title', style: TextStyle(fontSize: 24)),
      SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Author'),
          Text('\$15.99'),
        ],
      ),
    ],
  ),
)
```

#### Image
```dart
// Network image with loading & error states
Image.network(
  book.imageUrl,
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) return child;
    return CircularProgressIndicator();
  },
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.broken_image);
  },
)
```

### 8. Layout Widgets

#### Padding, Margin, Alignment
```dart
Container(
  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  padding: EdgeInsets.all(12),
  alignment: Alignment.center,
  child: Text('Centered Text'),
)
```

#### ListView
```dart
ListView.builder(
  itemCount: books.length,
  itemBuilder: (context, index) {
    return ListTile(
      title: Text(books[index].title),
      subtitle: Text(books[index].author),
    );
  },
)
```

#### GridView
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    crossAxisSpacing: 8,
    mainAxisSpacing: 8,
  ),
  itemCount: books.length,
  itemBuilder: (context, index) {
    return BookCard(book: books[index]);
  },
)
```

#### Stack
```dart
Stack(
  children: [
    Image.network(book.imageUrl),
    Positioned(
      top: 8,
      right: 8,
      child: FavoriteButton(),
    ),
  ],
)
```

### 9. Styling dengan Theme
```dart
MaterialApp(
  theme: ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: Color(0xFF1A237E),
      brightness: isDark ? Brightness.dark : Brightness.light,
    ),
    useMaterial3: true,
  ),
)
```

### 10. Input Widgets

#### TextField
```dart
TextField(
  decoration: InputDecoration(
    hintText: 'Search books...',
    prefixIcon: Icon(Icons.search),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  onChanged: (value) {
    ref.read(searchQueryProvider.notifier).state = value;
  },
)
```

#### Button
```dart
ElevatedButton.icon(
  onPressed: () => addToCart(book),
  icon: Icon(Icons.shopping_cart),
  label: Text('Add to Cart'),
  style: ElevatedButton.styleFrom(
    backgroundColor: Color(0xFF1A237E),
    foregroundColor: Colors.white,
  ),
)
```

#### GestureDetector
```dart
GestureDetector(
  onTap: () {
    Navigator.pushNamed(context, '/book-detail', arguments: book);
  },
  child: BookCard(book: book),
)
```

### 11. Form & Validation
```dart
// Input with validation
TextField(
  autofocus: true,
  decoration: InputDecoration(
    hintText: 'Enter book title...',
    errorText: title.isEmpty ? 'Title required' : null,
  ),
  onChanged: (value) {
    setState(() => title = value);
  },
)
```

### 12. setState (di Stateful Widget)
```dart
setState(() {
  _animationController.forward();
});
```

### 13. Lifting State Up dengan Riverpod
```dart
// Provider definition
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

// Reading state
final cart = ref.watch(cartProvider);

// Modifying state
ref.read(cartProvider.notifier).addToCart(book);
```

### 14. Navigation

#### Navigator.push
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => BookDetailPage(book: book),
  ),
);
```

#### Navigator.pop
```dart
Navigator.pop(context);
```

#### Named Routes
```dart
// Definisi routes
MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => MyHomePage(),
  },
  onGenerateRoute: (settings) {
    if (settings.name == '/book-detail') {
      final book = settings.arguments as Book;
      return MaterialPageRoute(
        builder: (context) => BookDetailPage(book: book),
      );
    }
  },
)

// Navigasi dengan named route
Navigator.pushNamed(
  context,
  '/book-detail',
  arguments: book,
);
```

### 15. HTTP Request & REST API

#### GET Request
```dart
Future<List<Book>> fetchBooks() async {
  final response = await http.get(
    Uri.parse('$baseUrl/volumes?q=flutter&maxResults=10'),
  );
  
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    return parseBooks(data);
  } else {
    throw Exception('Failed to load books');
  }
}
```

#### POST Request
```dart
Future<bool> postBookReview({
  required String bookId,
  required String review,
  required double rating,
}) async {
  final response = await http.post(
    Uri.parse('$baseUrl/reviews'),
    headers: {'Content-Type': 'application/json'},
    body: json.encode({
      'bookId': bookId,
      'review': review,
      'rating': rating,
    }),
  );
  
  return response.statusCode == 201;
}
```

#### JSON Parsing
```dart
// From JSON
factory Book.fromJson(Map<String, dynamic> json) {
  return Book(
    id: json['id'] ?? '',
    title: json['title'] ?? 'Unknown',
    price: (json['price'] as num?)?.toDouble() ?? 0.0,
  );
}

// To JSON
Map<String, dynamic> toJson() {
  return {
    'id': id,
    'title': title,
    'price': price,
  };
}

// Parsing list
final List items = data['items'];
final books = items.map((item) => Book.fromJson(item)).toList();
```

---

## ✅ TUGAS 5 - Implementasi Lengkap

### 1. Riverpod State Management

#### Provider accessible dari multiple files
```dart
// providers.dart
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(...);
final themeProvider = StateProvider<bool>(...);
final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>(...);

// main.dart
import 'src/providers.dart';
final cart = ref.watch(cartProvider);

// dialogs.dart
import '../src/providers.dart';
ref.read(settingsProvider.notifier).updateTheme();
```

#### Debugging Flow Riverpod
1. **Read State**: `ref.watch(provider)` - Rebuilds widget saat state berubah
2. **Modify State**: `ref.read(provider.notifier).method()` - Mengubah state
3. **Provider Hierarchy**: Semua providers terbungkus dalam `ProviderScope`

### 2. SQLite - Persistent Database

#### Database Setup
```dart
class DatabaseService {
  static Database? _database;
  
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
}
```

#### Create Tables
```dart
Future<void> _createDatabase(Database db, int version) async {
  await db.execute('''
    CREATE TABLE favorites (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      author TEXT NOT NULL,
      price REAL NOT NULL
    )
  ''');
  
  await db.execute('''
    CREATE TABLE cart (
      id TEXT PRIMARY KEY,
      quantity INTEGER NOT NULL
    )
  ''');
}
```

#### CRUD Operations
```dart
// CREATE
await db.insert('favorites', book.toMap());

// READ
final List<Map<String, dynamic>> maps = await db.query('favorites');

// UPDATE
await db.update(
  'cart',
  {'quantity': newQuantity},
  where: 'id = ?',
  whereArgs: [bookId],
);

// DELETE
await db.delete('favorites', where: 'id = ?', whereArgs: [bookId]);
```

### 3. SharedPreferences - Persistent Settings

#### Initialize
```dart
class StorageService {
  SharedPreferences? _prefs;
  
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
}
```

#### Save Data
```dart
// Boolean
await prefs.setBool('darkMode', true);

// String
await prefs.setString('language', 'English');

// Double
await prefs.setDouble('fontSize', 14.0);

// Int
await prefs.setInt('cartCount', 5);
```

#### Read Data
```dart
final darkMode = prefs.getBool('darkMode') ?? false;
final language = prefs.getString('language') ?? 'English';
final fontSize = prefs.getDouble('fontSize') ?? 14.0;
```

#### Delete Data
```dart
await prefs.remove('darkMode');
await prefs.clear(); // Clear all
```

---

## 🎯 Fitur Aplikasi

### Fitur Utama
1. **Book Catalog** - Menampilkan daftar buku dari API
2. **Search** - Mencari buku berdasarkan judul/author
3. **Categories** - Filter buku berdasarkan kategori
4. **Favorites** - Simpan buku favorit ke SQLite
5. **Shopping Cart** - Keranjang belanja dengan SQLite
6. **Book Details** - Halaman detail dengan navigation
7. **Settings** - Pengaturan tersimpan di SharedPreferences
8. **Theme Toggle** - Dark/Light mode dengan persistence
9. **Glassmorphism UI** - Modern UI dengan efek blur

### State Management Flow
```
User Action → Riverpod Provider → UI Update
                    ↓
              Database/Storage
                (Persistence)
```

### Data Flow
```
API (Google Books) → Provider → UI
      ↓
Local Fallback Data
      ↓
SQLite (Favorites/Cart)
SharedPreferences (Settings)
```

---

## 🚀 Cara Menjalankan

### Prerequisites
- Flutter SDK installed
- Android Studio / VS Code
- Android Emulator / Physical Device

### Install Dependencies
```bash
cd d:\kuliah\mobile\testapp
flutter pub get
```

### Run App
```bash
# Debug mode
flutter run

# Release mode
flutter run --release

# Specific device
flutter run -d chrome
flutter run -d android
```

### Testing
```bash
# Run tests
flutter test

# Check for issues
flutter analyze
```

---

## 📝 Dependencies Used

```yaml
dependencies:
  flutter_riverpod: ^2.5.1    # State management
  http: ^1.1.0                 # HTTP requests
  sqflite: ^2.3.0             # SQLite database
  path_provider: ^2.1.1       # File paths
  shared_preferences: ^2.2.2   # Persistent storage
```

---

## 🏗️ Architecture

### Clean Architecture Layers
```
Presentation Layer (UI)
    ↓
Business Logic Layer (Providers/Notifiers)
    ↓
Data Layer (Services)
    ↓
Data Sources (API, Database, Storage)
```

### Separation of Concerns
- **models/** - Data structures
- **pages/** - UI screens
- **widgets/** - Reusable components
- **services/** - Business logic
- **src/providers.dart** - State management

---

## 🎓 Learning Outcomes

### Tugas 4
✅ Memahami konsep cross-platform development
✅ Menguasai Dart fundamentals (variables, functions, OOP)
✅ Mengimplementasi UI dengan berbagai widget
✅ Mengelola state dengan Riverpod
✅ Mengimplementasi navigation
✅ Mengintegrasikan REST API
✅ Parsing JSON data

### Tugas 5
✅ Mengimplementasi SQLite untuk data persistence
✅ Menggunakan SharedPreferences untuk settings
✅ Memahami Riverpod provider flow
✅ Debugging state management
✅ Data synchronization (API ↔ Database)

---

## 📚 Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Riverpod Documentation](https://riverpod.dev/)
- [Google Books API](https://developers.google.com/books)
- [SQLite Flutter Plugin](https://pub.dev/packages/sqflite)
- [SharedPreferences](https://pub.dev/packages/shared_preferences)

---

## 👨‍💻 Developer Notes

### Best Practices Implemented
1. **Null Safety** - All code follows sound null safety
2. **Immutability** - Using `final` and `const` where possible
3. **Separation of Concerns** - Clear file structure
4. **Error Handling** - Try-catch blocks for API calls
5. **Loading States** - User feedback during async operations
6. **Responsive UI** - Adapts to different screen sizes

### Future Improvements
- [ ] Add unit tests and widget tests
- [ ] Implement authentication
- [ ] Add pagination for book list
- [ ] Offline mode with caching
- [ ] Push notifications
- [ ] Book reviews and ratings

---

**Status**: ✅ Semua requirement Tugas 4 dan Tugas 5 sudah diimplementasikan dengan lengkap!
