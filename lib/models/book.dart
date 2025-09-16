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

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Book && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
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