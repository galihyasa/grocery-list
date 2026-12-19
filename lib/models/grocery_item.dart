const categories = [
  'Sayuran',
  'Buah-buahan',
  'Makanan',
  'Minuman',
  'Bahan Pokok',
  'Kebutuhan Rumah',
  'Perawatan Diri',
  'Lainnya',
];
const units = [
  'Pcs',
  'Kg',
  'Gram',
  'Liter',
  'Botol',
  'Kotak',
  'Bungkus',
  'Buah',
];

// Tanggal agenda adalah hari kalender lokal, tanpa jam atau zona waktu.
String dayKey(DateTime value) => DateTime(
  value.year,
  value.month,
  value.day,
).toIso8601String().split('T').first;

class GroceryItem {
  final String id, userId, name, category, unit;
  final int quantity, unitPrice;
  final bool isPurchased;
  final DateTime shoppingDate, createdAt;

  const GroceryItem({
    required this.id,
    required this.userId,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
    required this.shoppingDate,
    required this.createdAt,
    this.isPurchased = false,
  });

  int get subtotal => quantity * unitPrice;

  GroceryItem copyWith({
    String? name,
    String? category,
    int? quantity,
    String? unit,
    int? unitPrice,
    DateTime? shoppingDate,
    bool? isPurchased,
  }) => GroceryItem(
    id: id,
    userId: userId,
    createdAt: createdAt,
    name: name ?? this.name,
    category: category ?? this.category,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    unitPrice: unitPrice ?? this.unitPrice,
    shoppingDate: shoppingDate ?? this.shoppingDate,
    isPurchased: isPurchased ?? this.isPurchased,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'name': name,
    'category': category,
    'quantity': quantity,
    'unit': unit,
    'unitPrice': unitPrice,
    'isPurchased': isPurchased,
    'shoppingDate': dayKey(shoppingDate),
    'createdAt': createdAt.toIso8601String(),
  };

  factory GroceryItem.fromJson(Map<String, dynamic> json) {
    final item = GroceryItem(
      id: json['id'],
      userId: json['userId'],
      name: json['name'],
      category: json['category'],
      quantity: json['quantity'],
      unit: json['unit'],
      unitPrice: json['unitPrice'],
      isPurchased: json['isPurchased'],
      shoppingDate: DateTime.parse(json['shoppingDate']),
      createdAt: DateTime.parse(json['createdAt']),
    );
    if (item.id.isEmpty ||
        item.name.trim().isEmpty ||
        !categories.contains(item.category) ||
        !units.contains(item.unit) ||
        item.quantity < 1 ||
        item.unitPrice < 0 ||
        dayKey(item.shoppingDate) != json['shoppingDate']) {
      throw const FormatException('Data barang tidak valid.');
    }
    return item;
  }
}
