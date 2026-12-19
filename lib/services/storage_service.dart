import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/grocery_item.dart';
import '../models/user_model.dart';
import '../utils/validators.dart';

class AppError implements Exception {
  final String message;
  const AppError(this.message);
}

class StorageService {
  final SharedPreferencesAsync prefs;
  StorageService([SharedPreferencesAsync? preferences])
    : prefs = preferences ?? SharedPreferencesAsync();

  // Hanya kunci yang belum pernah disimpan berarti daftar kosong.
  // Bila JSON rusak, hentikan pemuatan agar data lama tidak tertimpa.
  Future<List<T>> _read<T>(
    String key,
    T Function(Map<String, dynamic>) decode,
    String Function(T) id,
  ) async {
    try {
      final raw = await prefs.getString(key);
      if (raw == null) return [];
      final rows = jsonDecode(raw) as List;
      final result = rows
          .map((row) => decode(row as Map<String, dynamic>))
          .toList();
      if (result.map(id).toSet().length != result.length) {
        throw const FormatException();
      }
      return result;
    } catch (_) {
      throw const AppError(
        'Data lokal tidak dapat dibaca. Data lama tetap disimpan.',
      );
    }
  }

  Future<List<UserModel>> users() async {
    final result = await _read(
      'user_profiles',
      UserModel.fromJson,
      (u) => u.id,
    );
    if (result.any(
          (u) =>
              u.id.isEmpty ||
              Validators.email(u.email) != null ||
              Validators.name(u.fullName) != null,
        ) ||
        result.map((u) => u.email.toLowerCase()).toSet().length !=
            result.length) {
      throw const AppError('Data profil tidak valid.');
    }
    return result;
  }

  Future<void> saveUsers(List<UserModel> users) =>
      prefs.setString('user_profiles', jsonEncode(users));

  Future<List<GroceryItem>> items(String owner) async {
    final list = await _read(
      'grocery_items_$owner',
      GroceryItem.fromJson,
      (item) => item.id,
    );
    if (list.any((item) => item.userId != owner)) {
      throw const AppError('Pemilik daftar tidak sesuai.');
    }
    return list;
  }

  Future<void> saveItems(String owner, List<GroceryItem> items) =>
      prefs.setString('grocery_items_$owner', jsonEncode(items));
}
