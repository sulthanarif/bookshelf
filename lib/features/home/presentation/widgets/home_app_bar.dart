import 'package:flutter/material.dart';

import 'package:testapp/services/auth_service.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
    required this.isDark,
    required this.cartCount,
    required this.authState,
    required this.onSearch,
    required this.onCart,
    required this.onToggleTheme,
    this.onHistory,
    this.onAddresses,
    this.onLogout,
    this.onLogin,
  });

  final bool isDark;
  final int cartCount;
  final AuthState authState;
  final VoidCallback onSearch;
  final VoidCallback onCart;
  final VoidCallback onToggleTheme;
  final VoidCallback? onHistory;
  final VoidCallback? onAddresses;
  final VoidCallback? onLogout;
  final VoidCallback? onLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverAppBar(
      floating: true,
      snap: true,
      elevation: 0,
      backgroundColor: theme.scaffoldBackgroundColor,
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'BookShelf',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 20,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: IconButton(
            icon: const Icon(Icons.search_rounded, size: 22),
            onPressed: onSearch,
            tooltip: 'Search',
          ),
        ),
        Container(
          margin: const EdgeInsets.only(right: 4),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: IconButton(
                  icon: const Icon(Icons.shopping_bag_outlined, size: 22),
                  onPressed: onCart,
                  tooltip: 'Cart',
                ),
              ),
              if (cartCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEC4899), Color(0xFFF43F5E)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Center(
                      child: Text(
                        '$cartCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        PopupMenuButton<String>(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              authState.isAuthenticated
                  ? Icons.account_circle
                  : Icons.menu_rounded,
              size: 22,
            ),
          ),
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          itemBuilder: (context) => [
            if (authState.isAuthenticated) ...[
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      authState.user?.name ?? 'User',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      authState.user?.email ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              const PopupMenuItem(
                child: Divider(),
                enabled: false,
              ),
            ],
            PopupMenuItem<String>(
              value: 'theme',
              child: Row(
                children: [
                  Icon(isDark ? Icons.light_mode : Icons.dark_mode, size: 20),
                  const SizedBox(width: 12),
                  Text(isDark ? 'Light Mode' : 'Dark Mode'),
                ],
              ),
            ),
            if (authState.isAuthenticated)
              const PopupMenuItem<String>(
                value: 'history',
                child: Row(
                  children: [
                    Icon(Icons.receipt_long_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('Order History'),
                  ],
                ),
              ),
            if (authState.isAuthenticated)
              const PopupMenuItem<String>(
                value: 'addresses',
                child: Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 20),
                    SizedBox(width: 12),
                    Text('My Addresses'),
                  ],
                ),
              ),
            if (authState.isAuthenticated)
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20, color: Colors.red),
                    SizedBox(width: 12),
                    Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              )
            else
              const PopupMenuItem<String>(
                value: 'login',
                child: Row(
                  children: [
                    Icon(Icons.login, size: 20),
                    SizedBox(width: 12),
                    Text('Login'),
                  ],
                ),
              ),
          ],
          onSelected: (value) {
            switch (value) {
              case 'theme':
                onToggleTheme();
                break;
              case 'history':
                onHistory?.call();
                break;
              case 'addresses':
                onAddresses?.call();
                break;
              case 'logout':
                onLogout?.call();
                break;
              case 'login':
                onLogin?.call();
                break;
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}
