import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../models/product.dart';
import '../widgets/common.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, this.showBackButton = false, this.onShop});

  final bool showBackButton;
  final VoidCallback? onShop;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final items = app.cart.entries.toList();

    return Scaffold(
      appBar: storeAppBar(
        context,
        showBack: showBackButton,
        title: const Text('Cart'),
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Find something you love and add it here.',
              buttonText: 'Continue shopping',
              onPressed: showBackButton
                  ? () => Navigator.popUntil(context, (r) => r.isFirst)
                  : onShop,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Subtotal ', style: TextStyle(fontSize: 20)),
                    PriceTag(app.cartTotal, size: 26),
                  ],
                ),
                const SizedBox(height: 6),
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF16A34A)),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text('Your order qualifies for FREE delivery.'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CheckoutPage()),
                  ),
                  child: Text('Proceed to checkout (${app.cartCount} items)'),
                ),
                const SizedBox(height: 16),
                for (final item in items)
                  _CartItem(
                    product: productById(item.key),
                    quantity: item.value,
                  ),
              ],
            ),
    );
  }
}

class _CartItem extends StatelessWidget {
  const _CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: 96,
                    child: ProductImage(product.images.first, padding: 8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      PriceTag(product.price, size: 20),
                      const SizedBox(height: 4),
                      const Text(
                        'In Stock',
                        style: TextStyle(color: Color(0xFF16A34A)),
                      ),
                      Text(
                        'FREE delivery ${deliveryDate(2)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                QuantityStepper(
                  quantity: quantity,
                  onChanged: (q) => app.setQuantity(product, q),
                ),
                const Spacer(),
                OutlinedButton(
                  onPressed: () => app.setQuantity(product, 0),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
