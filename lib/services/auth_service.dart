import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../models/user_model.dart';
import '../utils/validators.dart';
import 'storage_service.dart';

// Jalankan pekerjaan berat di isolate lain agar animasi tetap lancar.
Future<List<int>> _derive((String, List<int>) input) async {
  final algorithm = Argon2id(
    parallelism: 1,
    memory: 19 * 1024,
    iterations: 2,
    hashLength: 32,
  );
  final key = await algorithm.deriveKey(
    secretKey: SecretKey(utf8.encode(input.$1)),
    nonce: input.$2,
  );
  return key.extractBytes();
}

class AuthService {
  final StorageService storage;
  final FlutterSecureStorage secure;
  AuthService(
    this.storage, {
    this.secure = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    ),
  });
  static const _session = 'active_user';
  static const _invalid = AppError('Email atau kata sandi salah.');

  Future<UserModel?> restore() async {
    final id = await secure.read(key: _session);
    if (id == null) return null;
    final user = (await storage.users()).where((u) => u.id == id).firstOrNull;
    if (user == null || !await secure.containsKey(key: 'auth_$id')) return null;
    return user;
  }

  void _validate(
    List<UserModel> users,
    String name,
    String email, [
    String? except,
  ]) {
    final error = Validators.name(name) ?? Validators.email(email);
    if (error != null) throw AppError(error);
    if (users.any((u) => u.email.toLowerCase() == email && u.id != except)) {
      throw const AppError('Email sudah terdaftar.');
    }
  }

  Future<void> register(String name, String address, String password) async {
    final users = await storage.users();
    final email = address.trim().toLowerCase();
    _validate(users, name, email);
    final error = Validators.password(password);
    if (error != null) throw AppError(error);
    final id = const Uuid().v4();
    final random = Random.secure();
    final salt = List.generate(16, (_) => random.nextInt(256));
    final hash = await compute(_derive, (password, salt));
    await secure.write(
      key: 'auth_$id',
      value: jsonEncode({
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
      }),
    );
    users.add(
      UserModel(
        id: id,
        fullName: name.trim(),
        email: email,
        createdAt: DateTime.now(),
      ),
    );
    await storage.saveUsers(users);
  }

  Future<UserModel> login(String address, String password) async {
    final email = address.trim().toLowerCase();
    final user = (await storage.users())
        .where((u) => u.email == email)
        .firstOrNull;
    if (user == null) throw _invalid;
    final data = await secure.read(key: 'auth_${user.id}');
    if (data == null) throw _invalid;
    final record = jsonDecode(data);
    final hash = await compute(_derive, (
      password,
      base64Decode(record['salt']) as List<int>,
    ));
    if (Hash(hash) != Hash(base64Decode(record['hash']))) {
      throw _invalid;
    }
    await secure.write(key: _session, value: user.id);
    return user;
  }

  Future<UserModel> update(String name, String address) async {
    final id = await secure.read(key: _session);
    final users = await storage.users();
    final index = users.indexWhere((u) => u.id == id);
    if (index < 0) throw const AppError('Sesi berakhir. Silakan masuk lagi.');
    final email = address.trim().toLowerCase();
    _validate(users, name, email, id);
    users[index] = users[index].copyWith(fullName: name.trim(), email: email);
    await storage.saveUsers(users);
    return users[index];
  }

  Future<void> logout() => secure.delete(key: _session);
}
