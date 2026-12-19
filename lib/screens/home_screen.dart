import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/grocery_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/grocery_header.dart';
import '../widgets/grocery_item_tile.dart';
import '../widgets/grocery_progress.dart';

class HomeScreen extends StatefulWidget {
  final GroceryService service;
  final UserModel user;
  const HomeScreen({required this.service, required this.user, super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final search = TextEditingController();
  int filter = 0;
  static const filters = ['Semua', 'Belum Dibeli', 'Sudah Dibeli'];
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.service.items;
    final query = search.text.trim().toLowerCase();
    final shown = all
        .where(
          (item) =>
              item.name.toLowerCase().contains(query) &&
              (filter == 0 || item.isPurchased == (filter == 2)),
        )
        .toList();
    return ListView.builder(
      key: const PageStorageKey('home'),
      padding: EdgeInsets.zero,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: shown.isEmpty ? 2 : shown.length + 1,
      itemBuilder: (context, index) {
        if (index > 0) {
          if (shown.isEmpty) {
            return EmptyState(filtered: all.isNotEmpty || query.isNotEmpty);
          }
          final item = shown[index - 1];
          return GroceryItemTile(item, widget.service, key: ValueKey(item.id));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const GroceryHeader(),
            Padding(
              padding: pad,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Halo, ${widget.user.fullName.split(' ').first}!',
                        style: strong.copyWith(color: AppColors.purple),
                      ),
                      Text(
                        dateText(DateTime.now()),
                        style: secondary.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('Daftar Belanja', style: heading.copyWith(fontSize: 28)),
                  const SizedBox(height: 14),
                  GroceryProgress(purchasedCount(all), all.length),
                  const SizedBox(height: 18),
                  TextField(
                    controller: search,
                    onChanged: (_) => setState(() {}),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Cari barang...',
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: () => setState(search.clear),
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 0; i < filters.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              visualDensity: VisualDensity.compact,
                              showCheckmark: false,
                              side: BorderSide.none,
                              shape: const StadiumBorder(),
                              backgroundColor: AppColors.background,
                              selectedColor: AppColors.purple,
                              label: Text(filters[i]),
                              labelStyle: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: filter == i
                                    ? Colors.white
                                    : const Color(0xff595960),
                              ),
                              selected: filter == i,
                              onSelected: (_) => setState(() => filter = i),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
