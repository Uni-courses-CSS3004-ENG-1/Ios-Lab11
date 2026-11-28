import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_state.dart';
import 'pages/account_page.dart';
import 'pages/cart_page.dart';
import 'pages/explore_page.dart';
import 'pages/home_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cartCount = AppScope.of(context).cartCount;

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          const HomePage(),
          const ExplorePage(),
          CartPage(onShop: () => setState(() => _tab = 0)),
          const AccountPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.search),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              backgroundColor: AppColors.orange,
              textColor: Colors.black,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            key: Key('accountTab'),
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
