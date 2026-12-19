import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/services/auth_service.dart';
import 'package:grocery_list/services/storage_service.dart';
import 'package:grocery_list/models/user_model.dart';

import 'support.dart';

void main() {
  setUp(fakeDevice);
  test(
    'Registrasi, login, sesi, logout, profil dan isolasi dua akun',
    () async {
      final auth = AuthService(StorageService());
      const pass = 'sandiUji123';
      await auth.register('Galih', ' A@example.id ', pass);
      expect(await auth.restore(), isNull);
      await expectLater(
        auth.register('Toni', 'a@example.id', pass),
        throwsA(isA<AppError>()),
      );
      await expectLater(
        auth.login('a@example.id', 'sandiKeliru'),
        throwsA(isA<AppError>()),
      );
      final a = await auth.login('A@example.id', pass);
      expect(UserModel.fromJson(a.toJson()).email, 'a@example.id');
      await auth.storage.saveItems(a.id, [rice(owner: a.id)]);
      final reopened = AuthService(StorageService());
      expect((await reopened.restore())?.id, a.id);
      await reopened.logout();
      expect(await auth.restore(), isNull);
      await auth.register('Ayu', 'b@example.id', pass);
      final b = await auth.login('b@example.id', pass);
      expect(await auth.storage.items(b.id), isEmpty);
      await expectLater(
        auth.update('Ayu', 'a@example.id'),
        throwsA(isA<AppError>()),
      );
      await auth.logout();
      await auth.login(a.email, pass);
      final edited = await auth.update('Kadek', 'baru@example.id');
      expect(edited.id, a.id);
      await auth.logout();
      final again = await auth.login('baru@example.id', pass);
      expect(again.fullName, 'Kadek');
      expect((await auth.storage.items(again.id)).single.name, 'Beras');
      final first = await auth.secure.read(key: 'auth_${a.id}');
      final second = await auth.secure.read(key: 'auth_${b.id}');
      expect(jsonDecode(first!)['salt'], isNot(jsonDecode(second!)['salt']));
      expect(first, isNot(contains(pass)));
      expect(
        await auth.storage.prefs.getString('user_profiles'),
        isNot(contains(pass)),
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
