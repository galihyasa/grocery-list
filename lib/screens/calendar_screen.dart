import 'package:flutter/material.dart';

import '../models/grocery_item.dart';
import '../services/grocery_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/grocery_item_tile.dart';

class CalendarScreen extends StatelessWidget {
  final GroceryService service;
  final DateTime day;
  final ValueChanged<DateTime> select;
  const CalendarScreen({
    required this.service,
    required this.day,
    required this.select,
    super.key,
  });

  void move(int offset) {
    final next = DateTime(day.year, day.month + offset);
    final last = DateUtils.getDaysInMonth(next.year, next.month);
    select(DateTime(next.year, next.month, day.day.clamp(1, last)));
  }

  Widget monthGrid() {
    // weekday bernilai 1 pada Senin. Awali baris dengan sel kosong bila perlu.
    final start = DateTime(day.year, day.month).weekday - 1;
    final length = DateUtils.getDaysInMonth(day.year, day.month);
    final marked = service.items.map((i) => dayKey(i.shoppingDate)).toSet();
    final today = DateTime.now();
    return Column(
      key: ValueKey(day.month),
      children: [
        Row(
          children: [
            for (final label in [
              'Sen',
              'Sel',
              'Rab',
              'Kam',
              'Jum',
              'Sab',
              'Min',
            ])
              Expanded(
                child: Center(
                  child: Text(label, style: secondary.copyWith(fontSize: 12)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (int week = 0; week < start + length; week += 7)
          Row(
            children: [
              for (int i = week; i < week + 7; i++)
                Expanded(
                  child: i < start || i >= start + length
                      ? const SizedBox()
                      : cell(
                          DateTime(day.year, day.month, i - start + 1),
                          today,
                          marked,
                        ),
                ),
            ],
          ),
      ],
    );
  }

  Widget cell(DateTime date, DateTime today, Set<String> marked) {
    final selected = DateUtils.isSameDay(day, date);
    final isToday = DateUtils.isSameDay(today, date);
    final hasItems = marked.contains(dayKey(date));
    return Semantics(
      selected: selected,
      label: '${dateText(date)}${hasItems ? ', ada jadwal' : ''}',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => select(date),
        child: SizedBox(
          height: 44,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 35,
                height: 35,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.purple : Colors.transparent,
                  border: isToday
                      ? Border.all(color: AppColors.purple, width: 1.4)
                      : null,
                ),
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : isToday
                        ? AppColors.purple
                        : AppColors.ink,
                    fontWeight: selected || isToday
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
              if (hasItems)
                const CircleAvatar(
                  radius: 2.5,
                  backgroundColor: AppColors.purple,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = service.onDate(day);
    final done = purchasedCount(items);
    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Belanja')),
      body: ListView.builder(
        key: const PageStorageKey('calendar'),
        padding: EdgeInsets.zero,
        itemCount: items.isEmpty ? 2 : items.length + 1,
        itemBuilder: (_, index) {
          if (index > 0) {
            return items.isEmpty
                ? const EmptyState(calendar: true)
                : GroceryItemTile(
                    items[index - 1],
                    service,
                    key: ValueKey(items[index - 1].id),
                  );
          }
          return Padding(
            padding: pad,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                  decoration: panel().copyWith(
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Bulan sebelumnya',
                            onPressed: day.year == 1900 && day.month == 1
                                ? null
                                : () => move(-1),
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          Expanded(
                            child: Text(
                              dateText(day, 'MMMM yyyy'),
                              style: subtitle,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Bulan berikutnya',
                            onPressed: day.year == 2100 && day.month == 12
                                ? null
                                : () => move(1),
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 240),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 220),
                          child: monthGrid(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: Text(dateText(day), style: subtitle)),
                    TextButton(
                      onPressed: () =>
                          select(DateUtils.dateOnly(DateTime.now())),
                      child: const Text('Hari ini'),
                    ),
                  ],
                ),
                Text(
                  '${items.length} barang  •  $done sudah dibeli  •  ${items.length - done} belum dibeli',
                  style: secondary,
                ),
                const SizedBox(height: 12),
              ],
            ),
          );
        },
      ),
    );
  }
}
