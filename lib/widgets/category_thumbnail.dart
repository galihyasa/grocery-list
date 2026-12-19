import 'package:flutter/material.dart';

import '../models/grocery_item.dart';

class CategoryThumbnail extends StatelessWidget {
  final String category;
  final double size;
  const CategoryThumbnail(this.category, {this.size = 42, super.key});
  @override
  Widget build(BuildContext context) => ClipOval(
    child: Image.asset(
      'assets/images/${categories.indexOf(category)}.jpg',
      width: size,
      height: size,
      fit: BoxFit.cover,
    ),
  );
}
