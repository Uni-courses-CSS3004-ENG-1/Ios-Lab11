import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import 'data/catalog.dart';
import 'models/product.dart';

class Order {
  Order({required this.items, required this.total, required this.date});

  final Map<int, int> items;
  final double total;
  final DateTime date;
}

class AppState extends ChangeNotifier {
  AppState(this.storage)
    : isDarkMode = storage.loadDarkMode(),
      userName = storage.loadUserName(),
      cart = storage.loadCart(),
      wishlist = storage.loadWishlist() {
    cart.removeWhere((id, _) => !catalog.any((p) => p.id == id));
    wishlist.removeWhere((id) => !catalog.any((p) => p.id == id));
  }

  final StorageService storage;
  bool isDarkMode;
  String userName;
  final Map<int, int> cart;
  final Set<int> wishlist;
  final List<Order> orders = [];

  int get cartCount => cart.values.fold(0, (sum, qty) => sum + qty);

  double get cartTotal => cart.entries.fold(
    0,
    (sum, item) => sum + productById(item.key).price * item.value,
  );

  void setDarkMode(bool value) {
    isDarkMode = value;
    notifyListeners();
    storage.saveDarkMode(value);
  }

  void setUserName(String name) {
    userName = name.trim();
    notifyListeners();
    storage.saveUserName(userName);
  }

  void reloadUserName() {
    userName = storage.loadUserName();
    notifyListeners();
  }

  void addToCart(Product product, [int quantity = 1]) {
    setQuantity(product, (cart[product.id] ?? 0) + quantity);
  }

  void setQuantity(Product product, int quantity) {
    if (quantity <= 0) {
      cart.remove(product.id);
    } else {
      cart[product.id] = quantity;
    }
    notifyListeners();
    storage.saveCart(cart);
  }

  bool isWished(Product product) => wishlist.contains(product.id);

  void toggleWish(Product product) {
    if (!wishlist.remove(product.id)) wishlist.add(product.id);
    notifyListeners();
    storage.saveWishlist(wishlist);
  }

  void placeOrder() {
    orders.insert(
      0,
      Order(items: Map.of(cart), total: cartTotal, date: DateTime.now()),
    );
    cart.clear();
    notifyListeners();
    storage.saveCart(cart);
  }
}

Product productById(int id) => catalog.firstWhere((p) => p.id == id);

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
