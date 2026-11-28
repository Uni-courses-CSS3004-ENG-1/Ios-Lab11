import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final products = app.wishlist.map(productById).toList();

    return Scaffold(
      appBar: storeAppBar(context, title: const Text('Wishlist')),
      body: products.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border,
              title: 'No saved items yet',
              message: 'Tap the heart on any product to save it here.',
            )
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                ProductGrid(products: products, tag: 'wish'),
              ],
            ),
    );
  }
}
