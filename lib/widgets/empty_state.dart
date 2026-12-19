import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class EmptyState extends StatelessWidget {
  final bool calendar, filtered;
  const EmptyState({this.calendar = false, this.filtered = false, super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: pad,
    child: Column(
      children: [
        Image.asset(
          calendar ? 'assets/images/calendar.jpg' : 'assets/images/empty.jpg',
          height: 125,
        ),
        Text(
          calendar
              ? 'Belum ada jadwal belanja pada tanggal ini'
              : filtered
              ? 'Barang tidak ditemukan'
              : 'Daftar belanjamu masih kosong',
          style: subtitle,
          textAlign: TextAlign.center,
        ),
        if (!calendar && !filtered)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              'Yuk, tambahkan barang yang ingin kamu beli!',
              style: secondary,
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 24),
      ],
    ),
  );
}
