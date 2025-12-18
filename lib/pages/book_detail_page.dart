import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/book.dart';
import '../widgets/dialogs.dart';
import '../src/providers.dart';
import '../services/database_service.dart';

class BookDetailPage extends ConsumerWidget {
  final Book book;

  const BookDetailPage({Key? key, required this.book}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(book.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  book.title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  BookImage(
                    imageUrl: book.imageUrl,
                    width: double.infinity,
                    height: double.infinity,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : Colors.white,
                ),
                onPressed: () async {
                  if (isFavorite) {
                    ref
                        .read(favoritesProvider.notifier)
                        .toggleFavorite(book.id);
                    await DatabaseService.instance.removeFavorite(book.id);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Removed from favorites'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } else {
                    ref
                        .read(favoritesProvider.notifier)
                        .toggleFavorite(book.id);
                    await DatabaseService.instance.addFavorite(book);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added to favorites'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
              ),
              IconButton(
                icon: Icon(Icons.share),
                onPressed: () {
                  AlertDialogs.showInfoDialog(
                    context,
                    title: 'Share Book',
                    message: 'Share "${book.title}" with your friends!',
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Book info card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      book.title,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'by ${book.author}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Color(
                                    0xFF1A237E,
                                  ).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                'Rp ${book.price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A237E),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Chip(
                            label: Text(book.category),
                            backgroundColor: Color(
                              0xFF1A237E,
                            ).withValues(alpha: 0.1),
                            avatar: Icon(Icons.category, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Description section
                  Text(
                    'Description',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        book.description,
                        style: TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            final confirmed =
                                await AlertDialogs.showConfirmationDialog(
                                  context,
                                  title: 'Add to Cart',
                                  content: 'Add "${book.title}" to your cart?',
                                  confirmText: 'Add',
                                  cancelText: 'Cancel',
                                );

                            if (confirmed == true) {
                              ref.read(cartProvider.notifier).addToCart(book);
                              await DatabaseService.instance.addToCart(book, 1);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Added to cart'),
                                  backgroundColor: Colors.green,
                                  action: SnackBarAction(
                                    label: 'VIEW CART',
                                    textColor: Colors.white,
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          icon: Icon(Icons.shopping_cart),
                          label: Text('Add to Cart'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1A237E),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          AlertDialogs.showSuccessDialog(
                            context,
                            title: 'Coming Soon',
                            message: 'Buy Now feature will be available soon!',
                          );
                        },
                        icon: Icon(Icons.payment),
                        label: Text('Buy Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 20,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24),

                  // Related info
                  Text(
                    'Book Information',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  Card(
                    elevation: 2,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.person, color: Color(0xFF1A237E)),
                          title: Text('Author'),
                          subtitle: Text(book.author),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.category,
                            color: Color(0xFF1A237E),
                          ),
                          title: Text('Category'),
                          subtitle: Text(book.category),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.attach_money,
                            color: Color(0xFF1A237E),
                          ),
                          title: Text('Price'),
                          subtitle: Text('Rp ${book.price.toStringAsFixed(2)}'),
                        ),
                        Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.fingerprint,
                            color: Color(0xFF1A237E),
                          ),
                          title: Text('Book ID'),
                          subtitle: Text(book.id),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
