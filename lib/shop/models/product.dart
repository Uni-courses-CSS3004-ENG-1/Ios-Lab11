import 'package:flutter/material.dart';

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.price,
    required this.discount,
    required this.rating,
    required this.reviews,
    required this.stock,
    required this.description,
    required this.images,
  });

  final int id;
  final String title;
  final String brand;
  final String category;
  final double price;
  final int discount;
  final double rating;
  final int reviews;
  final int stock;
  final String description;
  final List<String> images;

  double get listPrice => price / (1 - discount / 100);
}

class Category {
  const Category(this.id, this.name, this.icon, this.color);

  final String id;
  final String name;
  final IconData icon;
  final Color color;
}

const categories = [
  Category('electronics', 'Electronics', Icons.headphones, Color(0xFF3B82F6)),
  Category('fashion', 'Fashion', Icons.checkroom, Color(0xFFEC4899)),
  Category('home', 'Home', Icons.chair_outlined, Color(0xFF10B981)),
  Category('beauty', 'Beauty', Icons.spa_outlined, Color(0xFFA855F7)),
  Category('sports', 'Sports', Icons.sports_basketball, Color(0xFFF97316)),
];

String money(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final whole = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+$)'),
    (_) => ',',
  );
  return '\$$whole.${parts[1]}';
}

String deliveryDate(int daysFromNow) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';
  final d = DateTime.now().add(Duration(days: daysFromNow));
  return '${days[d.weekday - 1]}, ${months.split(' ')[d.month - 1]} ${d.day}';
}
