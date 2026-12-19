import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:grocery_list/models/grocery_item.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void fakeDevice() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  FlutterSecureStorage.setMockInitialValues({});
}

GroceryItem rice({String owner = 'a', String id = '1', DateTime? day}) =>
    GroceryItem(
      id: id,
      userId: owner,
      name: 'Beras',
      category: 'Bahan Pokok',
      quantity: 2,
      unit: 'Kg',
      unitPrice: 15000,
      shoppingDate: day ?? DateTime(2026, 12, 19),
      createdAt: DateTime(2026, 11, 5),
    );
