import 'package:material_ui/material_ui.dart';

enum Category {
  food('Food', Icons.restaurant, Colors.orange),
  travel('Travel', Icons.directions_bus, Colors.blue),
  bills('Bills', Icons.receipt_long, Colors.red),
  shopping('Shopping', Icons.shopping_bag, Colors.purple),
  health('Health', Icons.favorite, Colors.green),
  entertainment('Entertainment', Icons.movie, Colors.pink),
  other('Other', Icons.category, Colors.grey);

  const Category(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
