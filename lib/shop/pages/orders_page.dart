import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../models/product.dart';
import '../widgets/common.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = AppScope.of(context).orders;

    return Scaffold(
      appBar: storeAppBar(context, title: const Text('Your Orders')),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'No orders yet',
              message: 'Orders you place will show up here.',
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final order in orders)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.local_shipping_outlined,
                                color: Color(0xFF16A34A),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Arriving ${deliveryDate(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF16A34A),
                                  ),
                                ),
                              ),
                              Text(money(order.total)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 64,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final id in order.items.keys)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: SizedBox.square(
                                        dimension: 64,
                                        child: ProductImage(
                                          productById(id).images.first,
                                          padding: 6,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
