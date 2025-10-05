# 📚 BookShelf - Flutter Mobile App

Aplikasi mobile book store lengkap yang dibangun dengan Flutter, mengimplementasikan **Riverpod state management**, **REST API integration**, **SQLite**, dan **SharedPreferences**.

## ✨ Features

### 🎨 UI/UX
- ✅ Glassmorphism design dengan blur effect
- ✅ Gradient background (Navy Blue theme)
- ✅ Dark/Light theme toggle dengan persistence
- ✅ Responsive layout
- ✅ Loading & error states
- ✅ Smooth animations

### 📖 Book Management
- ✅ Browse books dari Google Books API
- ✅ Search books by title/author
- ✅ Filter by category (Fiction, Science, History, Kids)
- ✅ View detailed book information
- ✅ Add to favorites (persisted dengan SQLite)
- ✅ Shopping cart (persisted dengan SQLite)

### 🔧 Settings
- ✅ Dark mode toggle
- ✅ Notifications preferences
- ✅ Auto download settings
- ✅ Language selection
- ✅ Font size adjustment
- ✅ Semua settings persisted dengan SharedPreferences

### 🧭 Navigation
- ✅ Named routes
- ✅ Route arguments (passing data antar halaman)
- ✅ Book detail page dengan SliverAppBar
- ✅ Multiple dialogs (search, cart, favorites, settings)

## 🚀 Quick Start

```bash
# Install dependencies
flutter pub get

# Run app
flutter run
```

## ✅ Assignment Status

### Tugas 4: Flutter Fundamentals - **COMPLETE** ✅
- [x] Cross-platform concept & Flutter setup
- [x] Dart fundamentals (variables, functions, OOP, null safety)
- [x] Widgets (Stateless/Stateful, UI components)
- [x] Layout (ListView, GridView, Stack, Padding, etc)
- [x] State management dengan Riverpod
- [x] Navigation (push/pop, named routes, passing data)
- [x] **HTTP requests (GET/POST)**
- [x] **JSON parsing**
- [x] **REST API integration** (Google Books API)

### Tugas 5: Advanced Features - **COMPLETE** ✅
- [x] **Riverpod accessible dari multiple files**
- [x] **Riverpod debugging flow** (ref.watch, ref.read)
- [x] **SQLite** untuk persistent storage (favorites, cart, history)
- [x] **SharedPreferences** untuk settings persistence

## 📁 Project Structure

```
lib/
├── main.dart                    # Entry point & routes
├── models/book.dart            # Data model + JSON serialization
├── pages/book_detail_page.dart # Detail page
├── services/
│   ├── api_service.dart        # HTTP requests
│   ├── database_service.dart   # SQLite operations
│   └── storage_service.dart    # SharedPreferences
├── src/providers.dart          # Riverpod providers (12+)
└── widgets/dialogs.dart        # Reusable components
```

## 📦 Dependencies

```yaml
flutter_riverpod: ^2.5.1      # State management
http: ^1.1.0                   # HTTP client
sqflite: ^2.3.0               # SQLite database
path_provider: ^2.1.1         # File paths
shared_preferences: ^2.2.2     # Key-value storage
```

## 📚 Key Implementations

### Riverpod State Management
```dart
// Multiple providers accessible dari semua files
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(...);
final apiBooksProvider = FutureProvider<List<Book>>(...);

// Usage
final cart = ref.watch(cartProvider);
ref.read(cartProvider.notifier).addToCart(book);
```

### REST API Integration
```dart
// GET request dengan JSON parsing
final response = await http.get(Uri.parse('$baseUrl/volumes?q=flutter'));
final data = json.decode(response.body);
final books = items.map((item) => Book.fromJson(item)).toList();
```

### SQLite Persistence
```dart
// CRUD operations
await db.insert('favorites', book.toMap());
await db.query('favorites');
await db.update('cart', {'quantity': qty}, where: 'id = ?');
await db.delete('favorites', where: 'id = ?');
```

### SharedPreferences
```dart
// Settings persistence
await prefs.setBool('darkMode', true);
await prefs.setString('language', 'English');
final darkMode = prefs.getBool('darkMode') ?? false;
```

### Navigation with Data
```dart
// Named route dengan arguments
Navigator.pushNamed(context, '/book-detail', arguments: book);
```

## 📸 Screenshots

<img width="300" alt="BookShelf App Screenshot" src="https://github.com/user-attachments/assets/44226005-2b73-43fe-baf0-58da491756d3" />
