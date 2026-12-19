import 'package:flutter/material.dart';

import '../models/grocery_item.dart';
import '../services/grocery_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../widgets/category_thumbnail.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/custom_button.dart';
import 'grocery_form_screen.dart';

class GroceryDetailScreen extends StatefulWidget {
  final GroceryItem item;
  final GroceryService service;
  const GroceryDetailScreen({
    required this.item,
    required this.service,
    super.key,
  });
  @override
  State<GroceryDetailScreen> createState() => _GroceryDetailScreenState();
}

class _GroceryDetailScreenState extends State<GroceryDetailScreen> {
  late GroceryItem item = widget.item;
  bool deleting = false;
  Future<void> remove() async {
    if (!await confirm(
          context,
          'Hapus Barang?',
          'Apakah kamu yakin ingin menghapus barang ini dari daftar belanja?',
          'Hapus',
        ) ||
        !mounted) {
      return;
    }
    setState(() => deleting = true);
    try {
      await widget.service.remove(item.id);
      if (mounted) {
        Navigator.pop(context);
        message(context, 'Barang berhasil dihapus');
      }
    } catch (e) {
      if (mounted) {
        setState(() => deleting = false);
        message(context, errorText(e));
      }
    }
  }

  Widget line(String name, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Text(name, style: secondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: bold ? subtitle.copyWith(color: AppColors.purple) : strong,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Detail Barang')),
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(child: CategoryThumbnail(item.category, size: 126)),
          const SizedBox(height: 16),
          Text(item.name, style: heading, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: panel(
                color: item.isPurchased
                    ? AppColors.green.withValues(alpha: .15)
                    : AppColors.light,
              ),
              child: Text(
                item.isPurchased ? 'Sudah Dibeli' : 'Belum Dibeli',
                style: strong.copyWith(
                  color: item.isPurchased
                      ? const Color(0xff14713b)
                      : AppColors.dark,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            decoration: panel(),
            child: Column(
              children: [
                line('Kategori', item.category),
                line('Jumlah', '${item.quantity} ${item.unit}'),
                line('Harga satuan', rupiah(item.unitPrice)),
                line('Tanggal belanja', dateText(item.shoppingDate)),
                const Divider(),
                line('Subtotal', rupiah(item.subtotal), bold: true),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ActionButton(
            'Edit Barang',
            deleting
                ? null
                : () async {
                    final changed = await openGroceryForm(
                      context,
                      widget.service,
                      item: item,
                    );
                    if (changed != null && mounted) {
                      setState(() => item = changed);
                    }
                  },
            icon: Icons.edit_outlined,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: deleting ? null : remove,
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus Barang'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.red,
              minimumSize: const Size(0, 52),
            ),
          ),
        ],
      ),
    ),
  );
}
