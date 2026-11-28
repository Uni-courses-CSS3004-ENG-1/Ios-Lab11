import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../data/catalog.dart';
import '../models/product.dart';
import '../widgets/cart_button.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';

enum SortBy { featured, priceLow, priceHigh, rating }

const _sortNames = {
  SortBy.featured: 'Featured',
  SortBy.priceLow: 'Price: Low to High',
  SortBy.priceHigh: 'Price: High to Low',
  SortBy.rating: 'Avg. Customer Review',
};

class ExplorePage extends StatefulWidget {
  const ExplorePage({
    super.key,
    this.initialCategory,
    this.autofocus = false,
    this.showBackButton = false,
  });

  final String? initialCategory;
  final bool autofocus;
  final bool showBackButton;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  late String _category = widget.initialCategory ?? '';
  String _query = '';
  SortBy _sort = SortBy.featured;

  List<Product> get _results {
    final query = _query.toLowerCase();
    final list = catalog.where((p) {
      final inCategory = _category.isEmpty || p.category == _category;
      final matches =
          p.title.toLowerCase().contains(query) ||
          p.brand.toLowerCase().contains(query);
      return inCategory && matches;
    }).toList();

    switch (_sort) {
      case SortBy.featured:
        break;
      case SortBy.priceLow:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortBy.priceHigh:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortBy.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return Scaffold(
      appBar: storeAppBar(
        context,
        showBack: widget.showBackButton,
        titleSpacing: widget.showBackButton ? 0 : 12,
        title: TextField(
          autofocus: widget.autofocus,
          onChanged: (text) => setState(() => _query = text),
          style: const TextStyle(color: Colors.black),
          decoration: InputDecoration(
            hintText: 'Search Cartly',
            hintStyle: const TextStyle(color: Colors.black45),
            prefixIcon: const Icon(Icons.search, color: Colors.black54),
            fillColor: Colors.white,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: const [CartButton()],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                children: [
                  _chip('', 'All'),
                  for (final c in categories) _chip(c.id, c.name),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${results.length} results',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  PopupMenuButton<SortBy>(
                    initialValue: _sort,
                    onSelected: (value) => setState(() => _sort = value),
                    itemBuilder: (_) => [
                      for (final entry in _sortNames.entries)
                        PopupMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          const Icon(Icons.sort, size: 20),
                          const SizedBox(width: 4),
                          Text(_sortNames[_sort]!),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (results.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off,
                title: 'No results',
                message: 'Try a different word or category.',
              ),
            )
          else
            ProductGrid(
              products: results,
              tag: widget.showBackButton ? 'search' : 'explore',
            ),
        ],
      ),
    );
  }

  Widget _chip(String id, String label) {
    final selected = _category == id;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.navyLight,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => setState(() => _category = id),
      ),
    );
  }
}
