import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:testapp/features/home/application/home_actions.dart';
import 'package:testapp/features/home/presentation/components/category_selector.dart';
import 'package:testapp/features/home/presentation/components/guest_banner.dart';
import 'package:testapp/features/home/presentation/components/section_header.dart';
import 'package:testapp/features/home/presentation/components/welcome_header.dart';
import 'package:testapp/features/home/presentation/widgets/book_grid.dart';
import 'package:testapp/features/home/presentation/widgets/cart_sheet.dart';
import 'package:testapp/features/home/presentation/widgets/home_app_bar.dart';
import 'package:testapp/features/home/presentation/widgets/search_sheet.dart';
import 'package:testapp/features/home/presentation/widgets/user_menu_sheet.dart';
import 'package:testapp/services/auth_service.dart';
import 'package:testapp/services/storage_service.dart';
import 'package:testapp/src/providers.dart';

class ModernHomePage extends ConsumerWidget {
  const ModernHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(categoryProvider);
    final cart = ref.watch(cartProvider);
    final cartCount = cart.length;
    final isDark = ref.watch(themeProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          HomeAppBar(
            isDark: isDark,
            cartCount: cartCount,
            authState: authState,
            onSearch: () => SearchSheet.show(context, ref),
            onCart: () => CartSheet.show(context, ref),
            onToggleTheme: () => HomeActions.toggleTheme(context, ref),
            onHistory: () => Navigator.pushNamed(context, '/history'),
            onAddresses: () => Navigator.pushNamed(context, '/addresses'),
            onLogout: () {
              ref.read(authProvider.notifier).logout();
              ref.read(cartProvider.notifier).clearCart();
              Navigator.pushReplacementNamed(context, '/login');
            },
            onLogin: () => Navigator.pushNamed(context, '/login'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WelcomeHeader(
                    searchQuery: searchQuery,
                    cartCount: cartCount,
                    isDark: isDark,
                  ),
                  if (!authState.isAuthenticated) const GuestBanner(),
                  const SizedBox(height: 8),
                  CategorySelector(
                    selectedCategory: selectedCategory,
                    onSelect: (value) {
                      ref.read(categoryProvider.notifier).state = value;
                      StorageService.instance.setSelectedCategory(value);
                    },
                  ),
                  const SizedBox(height: 16),
                  SectionHeader(
                    title: searchQuery.isEmpty
                        ? 'Featured Books'
                        : 'Results',
                    onAction: () => UserMenuSheet.show(
                      context,
                      ref,
                      authState,
                    ),
                  ),
                ],
              ),
            ),
          ),
          BookGrid(isDark: isDark),
        ],
      ),
    );
  }

  // Backwards-compatible helper for hot-reload lookups that expect the old
  // `_modernCategoryChip` symbol.
  // ignore: unused_element
  Widget _modernCategoryChip(
    String label,
    IconData icon,
    WidgetRef ref,
  ) {
    final selected = ref.watch(categoryProvider);
    final isSelected = selected == label;
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => ref.read(categoryProvider.notifier).state = label,
      selectedColor: const Color(0xFF6366F1).withOpacity(0.15),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF6366F1) : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
      ),
      backgroundColor: Colors.grey.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? const Color(0xFF6366F1)
              : Colors.grey.withOpacity(0.2),
        ),
      ),
    );
  }
}
