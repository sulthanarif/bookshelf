class Book {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final double price;
  final String category;
  final String description;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    required this.price,
    required this.category,
    required this.description,
  });

  // JSON serialization - for parsing API responses
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? 'Unknown',
      author: json['author'] ?? 'Unknown',
      imageUrl: json['imageUrl'] ?? 'https://via.placeholder.com/150',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      category: json['category'] ?? 'General',
      description: json['description'] ?? '',
    );
  }

  // JSON deserialization - for sending to API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'imageUrl': imageUrl,
      'price': price,
      'category': category,
      'description': description,
    };
  }

  // Copy with method for immutability
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? imageUrl,
    double? price,
    String? category,
    String? description,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      category: category ?? this.category,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
  
  @override
  String toString() {
    return 'Book{id: $id, title: $title, author: $author, price: $price}';
  }
}

class CartItem {
  final Book book;
  final int quantity;

  CartItem({
    required this.book,
    required this.quantity,
  });

  CartItem copyWith({
    Book? book,
    int? quantity,
  }) {
    return CartItem(
      book: book ?? this.book,
      quantity: quantity ?? this.quantity,
    );
  }
}