import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

class GroceryProgress extends StatelessWidget {
  final int done, total;
  const GroceryProgress(this.done, this.total, {super.key});
  @override
  Widget build(BuildContext context) {
    final value = total == 0 ? 0.0 : done / total;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$done dari $total barang sudah dibeli',
                style: secondary,
              ),
            ),
            Text(
              '${(100 * value).round()}%',
              style: strong.copyWith(color: AppColors.purple, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: const Duration(milliseconds: 320),
          builder: (_, progress, _) => LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: AppColors.light,
            color: AppColors.purple,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ],
    );
  }
}
