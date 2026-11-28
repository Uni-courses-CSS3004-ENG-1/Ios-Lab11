import 'package:flutter/material.dart';

import '../../labs/labs_page.dart';
import '../../theme/app_theme.dart';
import '../app_state.dart';
import '../widgets/common.dart';
import 'orders_page.dart';
import 'wishlist_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _editName(BuildContext context) async {
    final app = AppScope.of(context);
    final controller = TextEditingController(text: app.userName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Enter your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null && name.trim().isNotEmpty) app.setUserName(name);
  }

  Future<void> _openLabs(BuildContext context) async {
    final app = AppScope.of(context);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LabsPage()),
    );
    app.reloadUserName();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return AnnotatedRegion(
      value: statusBarStyle(context),
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            HeaderBackground(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.paddingOf(context).top + 20,
                  12,
                  24,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.black,
                      child: Text(
                        app.userName.characters.first.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hello,',
                            style: TextStyle(color: headerText(context)),
                          ),
                          Text(
                            app.userName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: headerText(context),
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const PlusBadge(),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Edit name',
                      onPressed: () => _editName(context),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: headerText(context),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: GridView.count(
                padding: EdgeInsets.zero,
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.6,
                children: [
                  _ActionTile(
                    icon: Icons.inventory_2_outlined,
                    label: 'Your Orders',
                    count: app.orders.length,
                    onTap: () => _open(context, const OrdersPage()),
                  ),
                  _ActionTile(
                    icon: Icons.favorite_border,
                    label: 'Wishlist',
                    count: app.wishlist.length,
                    onTap: () => _open(context, const WishlistPage()),
                  ),
                  _ActionTile(
                    icon: Icons.shopping_cart_outlined,
                    label: 'In your cart',
                    count: app.cartCount,
                    onTap: null,
                  ),
                  _ActionTile(
                    icon: Icons.person_outline,
                    label: 'Edit name',
                    onTap: () => _editName(context),
                  ),
                ],
              ),
            ),
            const SectionTitle('Settings'),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  SwitchListTile(
                    key: const Key('accountDarkModeSwitch'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text('Dark Mode'),
                    value: app.isDarkMode,
                    onChanged: app.setDarkMode,
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.language),
                    title: Text('Language'),
                    trailing: Text('English'),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.location_on_outlined),
                    title: Text('Delivery city'),
                    trailing: Text('Almaty'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              key: const Key('labsTile'),
              dense: true,
              visualDensity: VisualDensity.compact,
              leading: Icon(Icons.science_outlined, size: 18, color: muted),
              title: Text('Labs', style: TextStyle(color: muted)),
              onTap: () => _openLabs(context),
            ),
            Center(
              child: Text(
                'Cartly · version 1.0',
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
  });

  final IconData icon;
  final String label;
  final int? count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(icon, color: AppColors.orange),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (count != null)
                      Text(
                        '$count',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
