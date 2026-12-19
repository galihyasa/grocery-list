import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/services/grocery_service.dart';
import 'package:grocery_list/services/storage_service.dart';

import 'support.dart';

void main() {
  setUp(fakeDevice);
  test('CRUD, nama sama, centang dua arah dan buka ulang daftar', () async {
    final service = GroceryService(StorageService(), 'a');
    await service.load();
    await service.save(rice());
    await service.save(rice(id: '2'));
    await service.save(rice().copyWith(quantity: 5));
    expect(service.items.length, 2);
    expect(totalCost(service.items), 105000);
    await service.toggle(service.items.first);
    final restored = GroceryService(StorageService(), 'a');
    await restored.load();
    expect(restored.items.first.isPurchased, isTrue);
    await restored.toggle(restored.items.first);
    expect(purchasedCount(restored.items), 0);
    await restored.remove('2');
    expect((await StorageService().items('a')).single.subtotal, 75000);
  });
  test(
    'Ubah tanggal memindahkan agenda dan total hari tanpa mengubah total akun',
    () async {
      final service = GroceryService(StorageService(), 'a');
      await service.load();
      final before = DateTime(2023, 2, 28), after = DateTime(2030, 3, 1);
      await service.save(rice(day: before));
      await service.save(rice(id: '2', day: after));
      expect(totalCost(service.onDate(before)), 30000);
      await service.save(rice(day: after));
      expect(service.onDate(before), isEmpty);
      expect(totalCost(service.onDate(after)), 60000);
      expect(service.items.length, 2);
    },
  );
  test('JSON rusak atau terduplikasi tidak dihapus', () async {
    final storage = StorageService();
    final data = rice();
    await storage.saveItems('a', [data, data]);
    await expectLater(storage.items('a'), throwsA(isA<AppError>()));
    await storage.prefs.setString('grocery_items_a', '[rusak');
    await expectLater(storage.items('a'), throwsA(isA<AppError>()));
    expect(await storage.prefs.getString('grocery_items_a'), '[rusak');
  });
  test('Tolak barang milik pengguna lain', () async {
    final service = GroceryService(StorageService(), 'b');
    await service.load();
    await expectLater(service.save(rice()), throwsA(isA<AppError>()));
    expect(service.items, isEmpty);
  });
}
