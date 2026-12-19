import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class GroceryHeader extends StatelessWidget {
  const GroceryHeader({super.key});
  @override
  Widget build(BuildContext context) {
    final height = (MediaQuery.sizeOf(context).height * .265).clamp(
      176.0,
      285.0,
    );
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/header.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AppBar(
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              centerTitle: false,
              titleSpacing: 20,
              title: Row(
                children: [
                  Image.asset('assets/icons/logo.png', height: 31),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text('Grocery List', style: TextStyle(fontSize: 20)),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: 42,
            child: Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 13, 4),
              decoration: BoxDecoration(
                color: AppColors.purple.withValues(alpha: .86),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 14,
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.purple,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Daftar Belanja',
                    style: strong.copyWith(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 30,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
