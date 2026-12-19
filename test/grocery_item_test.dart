import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/models/grocery_item.dart';
import 'package:grocery_list/services/grocery_service.dart';
import 'package:grocery_list/utils/currency_formatter.dart';
import 'package:grocery_list/utils/validators.dart';

import 'support.dart';

void main() {
  test(
    'Tanggal lokal dan seluruh atribut bertahan saat dikonversi ke JSON',
    () {
      final item = rice(day: DateTime(2026, 3, 5, 23, 59));
      expect(item.toJson()['shoppingDate'], '2026-03-05');
      expect(
        GroceryItem.fromJson(jsonDecode(jsonEncode(item))).toJson(),
        item.toJson(),
      );
    },
  );
  test('Subtotal, status dan total Rupiah sesuai contoh tugas', () {
    final items = [
      rice(),
      rice(id: '2').copyWith(
        name: 'Susu',
        unitPrice: 12000,
        unit: 'Kotak',
        isPurchased: true,
      ),
      rice(id: '3').copyWith(name: 'Telur', quantity: 1, unitPrice: 28000),
    ];
    expect(items.first.subtotal, 30000);
    expect(purchasedCount(items), 1);
    expect(rupiah(totalCost(items)), 'Rp82.000');
  });
  test('Validasi nama, email, kata sandi dan bilangan bulat', () {
    expect(Validators.name('   '), isNotNull);
    for (final value in [
      '',
      'halo',
      '@contoh.com',
      'aku@.com',
      'a..b@test.id',
    ]) {
      expect(Validators.email(value), isNotNull);
    }
    expect(Validators.password('1234567'), isNotNull);
    for (final value in ['', '-1', '1.5', 'ab']) {
      expect(Validators.quantity(value), isNotNull);
      expect(Validators.price(value), isNotNull);
    }
    expect(Validators.quantity('0'), isNotNull);
    expect(Validators.price('0'), isNull);
  });
}
