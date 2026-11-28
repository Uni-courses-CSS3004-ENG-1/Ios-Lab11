import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../data/catalog.dart';
import '../models/product.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.product, required this.heroTag});

  final Product product;
  final String heroTag;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _quantity = 1;
  int _imageIndex = 0;

  Product get product => widget.product;

  void _addToCart() {
    AppScope.of(context).addToCart(product, _quantity);
    showAddedToCart(context, product);
  }

  void _buyNow() {
    AppScope.of(context).addToCart(product, _quantity);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage(showBackButton: true)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final wished = app.isWished(product);
    final similar = catalog
        .where((p) => p.category == product.category && p.id != product.id)
        .toList();

    return Scaffold(
      appBar: storeAppBar(
        context,
        title: Text(product.brand),
        actions: const [CartButton()],
      ),
      body: ListView(
        children: [
          Stack(
            children: [
              SizedBox(
                height: 340,
                child: PageView.builder(
                  itemCount: product.images.length,
                  onPageChanged: (i) => setState(() => _imageIndex = i),
                  itemBuilder: (context, i) {
                    final image = ProductImage(product.images[i], padding: 28);
                    return i == 0
                        ? Hero(tag: widget.heroTag, child: image)
                        : image;
                  },
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () => app.toggleWish(product),
                    icon: Icon(
                      wished ? Icons.favorite : Icons.favorite_border,
                      color: wished ? AppColors.red : Colors.black54,
                    ),
                  ),
                ),
              ),
              if (product.discount > 0)
                Positioned(
                  left: 12,
                  top: 12,
                  child: DiscountBadge(product.discount),
                ),
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: _Dots(count: product.images.length, index: _imageIndex),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Visit the ${product.brand} Store',
                  style: TextStyle(color: colors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  product.title,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    RatingStars(rating: product.rating, size: 18),
                    const SizedBox(width: 6),
                    Text(
                      '${product.reviews} ratings',
                      style: TextStyle(color: colors.primary),
                    ),
                  ],
                ),
                const Divider(height: 32),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.discount > 0) ...[
                      Text(
                        '-${product.discount}%',
                        style: const TextStyle(
                          fontSize: 26,
                          color: AppColors.red,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    PriceTag(product.price, size: 32),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'List Price: ${money(product.listPrice)}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                const SizedBox(height: 12),
                const PlusBadge(),
                const SizedBox(height: 4),
                _InfoRow(
                  icon: Icons.local_shipping_outlined,
                  text: 'FREE delivery ${deliveryDate(2)}',
                ),
                _InfoRow(
                  icon: Icons.location_on_outlined,
                  text: 'Deliver to ${app.userName}',
                ),
                const SizedBox(height: 8),
                Text(
                  product.stock < 10
                      ? 'Only ${product.stock} left in stock - order soon.'
                      : 'In Stock',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: product.stock < 10
                        ? AppColors.red
                        : const Color(0xFF16A34A),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Quantity',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    QuantityStepper(
                      quantity: _quantity,
                      onChanged: (q) =>
                          setState(() => _quantity = q.clamp(1, 99)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _addToCart,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Add to Cart'),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _buyNow,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: AppColors.orange,
                  ),
                  child: const Text('Buy Now'),
                ),
                const SizedBox(height: 12),
                _InfoRow(icon: Icons.lock_outline, text: 'Secure transaction'),
                const SizedBox(height: 8),
                _SellerTable(brand: product.brand),
                const Divider(height: 32),
                const Text(
                  'About this item',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(product.description, style: const TextStyle(height: 1.5)),
              ],
            ),
          ),
          if (similar.isNotEmpty) ...[
            const SectionTitle('Similar items'),
            ProductStrip(products: similar, tag: 'similar-${product.id}'),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _SellerTable extends StatelessWidget {
  const _SellerTable({required this.brand});

  final String brand;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final link = TextStyle(color: Theme.of(context).colorScheme.primary);

    return Table(
      columnWidths: const {0: FixedColumnWidth(96)},
      children: [
        for (final row in [
          ('Ships from', 'Cartly'),
          ('Sold by', brand),
          ('Returns', '30-day refund / replacement'),
          ('Payment', 'Secure transaction'),
        ])
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(row.$1, style: TextStyle(color: muted)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(row.$2, style: row.$1 == 'Sold by' ? link : null),
              ),
            ],
          ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? AppColors.teal : Colors.black26,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
