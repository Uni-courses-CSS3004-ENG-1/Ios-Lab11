import 'dart:async';

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../data/catalog.dart';
import '../models/product.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'explore_page.dart';
import 'product_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _openExplore(BuildContext context, {String? category}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExplorePage(
          initialCategory: category,
          autofocus: category == null,
          showBackButton: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final deals = [...catalog]
      ..sort((a, b) => b.discount.compareTo(a.discount));
    final topRated = [...catalog]..sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            foregroundColor: headerText(context),
            systemOverlayStyle: statusBarStyle(context),
            title: const BrandLogo(),
            actions: const [CartButton()],
            flexibleSpace: const HeaderBackground(),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(62),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: _SearchBox(onTap: () => _openExplore(context)),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _DeliverStrip(name: app.userName)),
          SliverToBoxAdapter(
            child: _DealsCarousel(products: deals.take(3).toList()),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 104,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: [
                  for (final category in categories)
                    _CategoryBubble(
                      category: category,
                      onTap: () => _openExplore(context, category: category.id),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 340,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  for (final category in categories)
                    _TopPicksCard(
                      category: category,
                      onMore: () =>
                          _openExplore(context, category: category.id),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SectionTitle(
              "Today's deals",
              action: 'See all deals',
              onAction: () => _openExplore(context, category: ''),
            ),
          ),
          SliverToBoxAdapter(
            child: ProductStrip(products: deals.take(8).toList(), tag: 'deals'),
          ),
          const SliverToBoxAdapter(child: SectionTitle('Best Sellers')),
          SliverToBoxAdapter(
            child: ProductStrip(
              products: topRated.take(8).toList(),
              tag: 'top',
            ),
          ),
          const SliverToBoxAdapter(child: SectionTitle('Recommended for you')),
          const ProductGrid(products: catalog, tag: 'home'),
        ],
      ),
    );
  }
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
          color: headerText(context),
        ),
        children: const [
          TextSpan(text: 'cartly'),
          TextSpan(
            text: '.',
            style: TextStyle(color: AppColors.orange),
          ),
        ],
      ),
    );
  }
}

class _DeliverStrip extends StatelessWidget {
  const _DeliverStrip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final color = headerText(context);

    return Container(
      color: isDark(context) ? AppColors.navySoft : AppColors.deliverStrip,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(Icons.location_on_outlined, color: color, size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'Deliver to $name - Almaty 050000',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: color),
        ],
      ),
    );
  }
}

class _TopPicksCard extends StatelessWidget {
  const _TopPicksCard({required this.category, required this.onMore});

  final Category category;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final picks = catalog
        .where((p) => p.category == category.id)
        .take(4)
        .toList();

    return SizedBox(
      width: 280,
      child: Card(
        margin: const EdgeInsets.fromLTRB(0, 4, 10, 4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Top picks in ${category.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: GridView.count(
                  padding: EdgeInsets.zero,
                  crossAxisCount: 2,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.95,
                  children: [
                    for (final p in picks)
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductPage(
                              product: p,
                              heroTag: 'pick-${p.id}',
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Hero(
                                  tag: 'pick-${p.id}',
                                  child: ProductImage(
                                    p.images.first,
                                    padding: 6,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                ),
                onPressed: onMore,
                child: const Text('See more'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: const Key('homeSearchBox'),
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: const SizedBox(
          height: 46,
          child: Row(
            children: [
              SizedBox(width: 12),
              Icon(Icons.search, color: Colors.black54),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Search Cartly',
                  style: TextStyle(color: Colors.black45, fontSize: 16),
                ),
              ),
              Icon(Icons.photo_camera_outlined, color: Colors.black54),
              SizedBox(width: 14),
              Icon(Icons.mic_none, color: Colors.black54),
              SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _DealsCarousel extends StatefulWidget {
  const _DealsCarousel({required this.products});

  final List<Product> products;

  @override
  State<_DealsCarousel> createState() => _DealsCarouselState();
}

class _DealsCarouselState extends State<_DealsCarousel> {
  static const _gradients = [
    [Color(0xFF0F766E), Color(0xFF14B8A6)],
    [Color(0xFF7C3AED), Color(0xFFC084FC)],
    [Color(0xFFEA580C), Color(0xFFFBBF24)],
  ];

  final _controller = PageController(viewportFraction: 0.92);
  late final Timer _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final next = (_page + 1) % widget.products.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _controller,
            itemCount: widget.products.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (context, i) => _DealBanner(
              product: widget.products[i],
              colors: _gradients[i % _gradients.length],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < widget.products.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.orange : Colors.black26,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DealBanner extends StatelessWidget {
  const _DealBanner({required this.product, required this.colors});

  final Product product;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final heroTag = 'banner-${product.id}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ProductPage(product: product, heroTag: heroTag),
            ),
          ),
          child: Ink(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'DEAL · UP TO ${product.discount}% OFF',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Shop now ›',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox.square(
                      dimension: 132,
                      child: Hero(
                        tag: heroTag,
                        child: ProductImage(product.images.first, padding: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBubble extends StatelessWidget {
  const _CategoryBubble({required this.category, required this.onTap});

  final Category category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: category.color.withValues(alpha: 0.15),
              child: Icon(category.icon, color: category.color, size: 28),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
