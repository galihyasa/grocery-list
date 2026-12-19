import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import 'custom_button.dart';

class GrocerySummary extends StatelessWidget {
  final int cost;
  final VoidCallback add;
  const GrocerySummary(this.cost, this.add, {super.key});
  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Color(0x0b291353),
          offset: Offset(0, -5),
          blurRadius: 15,
        ),
      ],
    ),
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Total Perkiraan Biaya',
                style: TextStyle(fontSize: 12, color: Color(0xff686873)),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  rupiah(cost),
                  style: heading.copyWith(fontSize: 23),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: (MediaQuery.sizeOf(context).width * .47).clamp(145.0, 205.0),
          child: ActionButton('Tambah Barang', add, icon: Icons.add_rounded),
        ),
      ],
    ),
  );
}
