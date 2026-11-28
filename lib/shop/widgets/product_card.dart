import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../models/product.dart';
import '../pages/product_page.dart';
import 'common.dart';

const productCardHeight = 425.0;

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.heroTag});

  final Product product;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final wished = app.isWished(product);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductPage(product: product, heroTag: heroTag),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: heroTag,
                      child: ProductImage(product.images.first),
                    ),
                  ),
                  if (product.rating >= 4.6)
                    const Positioned(left: 0, top: 10, child: BestSellerTag()),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: IconButton(
                      onPressed: () => app.toggleWish(product),
                      icon: Icon(
                        wished ? Icons.favorite : Icons.favorite_border,
                        color: wished ? AppColors.red : Colors.black45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    RatingStars(
                      rating: product.rating,
                      reviews: product.reviews,
                    ),
                    const SizedBox(height: 6),
                    if (product.discount >= 10)
                      DealLine(discount: product.discount),
                    PriceTag(product.price),
                    Text(
                      'List: ${money(product.listPrice)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: muted,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const Spacer(),
                    const PlusBadge(),
                    Text(
                      'FREE delivery ${deliveryDate(2)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 36),
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () {
                          app.addToCart(product);
                          showAddedToCart(context, product);
                        },
                        child: const Text('Add to cart'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid({super.key, required this.products, required this.tag});

  final List<Product> products;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: productCardHeight,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: products.length,
        itemBuilder: (context, i) => ProductCard(
          product: products[i],
          heroTag: '$tag-${products[i].id}',
        ),
      ),
    );
  }
}

class ProductStrip extends StatelessWidget {
  const ProductStrip({super.key, required this.products, required this.tag});

  final List<Product> products;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: productCardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) => SizedBox(
          width: 175,
          child: ProductCard(
            product: products[i],
            heroTag: '$tag-${products[i].id}',
          ),
        ),
      ),
    );
  }
}
