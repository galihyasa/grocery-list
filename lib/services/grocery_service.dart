import 'package:flutter/foundation.dart';

import '../models/grocery_item.dart';
import 'storage_service.dart';

int totalCost(Iterable<GroceryItem> items) =>
    items.fold(0, (sum, item) => sum + item.subtotal);
int purchasedCount(Iterable<GroceryItem> items) =>
    items.where((i) => i.isPurchased).length;

// Ketiga tab mengamati objek ini. Tidak ada salinan daftar khusus kalender.
class GroceryService extends ChangeNotifier {
  final StorageService storage;
  final String owner;
  GroceryService(this.storage, this.owner);
  List<GroceryItem>? _items;
  bool _saving = false;
  List<GroceryItem> get items => List.unmodifiable(_items!);
  List<GroceryItem> onDate(DateTime day) =>
      items.where((i) => dayKey(i.shoppingDate) == dayKey(day)).toList();
  Future<void> load() async {
    _items = await storage.items(owner);
    notifyListeners();
  }

  // Simpan salinan terlebih dahulu. Jika gagal, tampilan tetap sama.
  Future<void> _commit(List<GroceryItem> next) async {
    if (_saving) throw const AppError('Tunggu hingga penyimpanan selesai.');
    if (next.any((i) => i.userId != owner)) {
      throw const AppError('Pemilik barang tidak sesuai.');
    }
    _saving = true;
    try {
      await storage.saveItems(owner, next);
      _items = next;
      notifyListeners();
    } finally {
      _saving = false;
    }
  }

  Future<void> save(GroceryItem item) async {
    final next = items.toList();
    final index = next.indexWhere((i) => i.id == item.id);
    if (index < 0) {
      next.insert(0, item);
    } else {
      next[index] = item;
    }
    await _commit(next);
  }

  Future<void> toggle(GroceryItem item) =>
      save(item.copyWith(isPurchased: !item.isPurchased));
  Future<void> remove(String id) =>
      _commit(items.where((i) => i.id != id).toList());
}
