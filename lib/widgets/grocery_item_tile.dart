import 'package:flutter/material.dart';

import '../models/grocery_item.dart';
import '../screens/grocery_detail_screen.dart';
import '../services/grocery_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/currency_formatter.dart';
import 'category_thumbnail.dart';
import 'custom_button.dart';

class GroceryItemTile extends StatelessWidget {
  final GroceryItem item;
  final GroceryService service;
  const GroceryItemTile(this.item, this.service, {super.key});
  @override
  Widget build(BuildContext context) {
    final done = item.isPurchased;
    final price = rupiah(item.subtotal);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    GroceryDetailScreen(item: item, service: service),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 13, 8, 13),
              child: Row(
                children: [
                  Checkbox(
                    value: done,
                    semanticLabel: 'Beli ${item.name}',
                    onChanged: (_) async {
                      try {
                        await service.toggle(item);
                      } catch (e) {
                        if (context.mounted) message(context, errorText(e));
                      }
                    },
                  ),
                  CategoryThumbnail(
                    item.category,
                    size: MediaQuery.sizeOf(context).width < 360 ? 34 : 42,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: subtitle.copyWith(
                            fontSize: 15,
                            color: done ? AppColors.muted : AppColors.ink,
                            decoration: done
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.quantity} ${item.unit.toLowerCase()} × ${rupiah(item.unitPrice)}',
                          style: secondary.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * .30,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            price,
                            style: strong.copyWith(
                              fontSize: 15,
                              color: done ? AppColors.muted : AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          dateText(item.shoppingDate, 'd MMM yyyy'),
                          style: secondary.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(indent: 12, endIndent: 8),
        ],
      ),
    );
  }
}
