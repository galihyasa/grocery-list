import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_list/main.dart';
import 'package:grocery_list/models/user_model.dart';
import 'package:grocery_list/screens/main_navigation_screen.dart';
import 'package:grocery_list/services/auth_service.dart';
import 'package:grocery_list/services/storage_service.dart';
import 'package:grocery_list/theme/app_theme.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'support.dart';

const capture = bool.fromEnvironment('PREVIEW');
final boundary = GlobalKey();

Future<void> screenshot(WidgetTester t, String name) async {
  if (!capture) return;
  await t.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      final widget = element.widget as Image;
      await precacheImage(widget.image, element);
    }
  });
  await t.pumpAndSettle();
  await t.runAsync(() async {
    final frame =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await frame.toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await Directory('build/previews').create(recursive: true);
    await File('build/previews/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder.last);
  await t.pumpAndSettle();
  await t.tap(finder.last);
  await t.pumpAndSettle();
}

Future<void> showHome(
  WidgetTester t, {
  double width = 390,
  double height = 844,
  bool filled = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, height);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  final storage = StorageService();
  if (filled) {
    final base = rice(day: DateTime.now());
    await storage.saveItems('a', [
      base,
      rice(id: '2', day: DateTime.now()).copyWith(
        name: 'Susu',
        category: 'Minuman',
        unit: 'Kotak',
        unitPrice: 12000,
      ),
      rice(id: '3', day: DateTime.now()).copyWith(
        name: 'Apel',
        unit: 'Kg',
        quantity: 1,
        unitPrice: 28000,
        category: 'Buah-buahan',
        isPurchased: true,
      ),
    ]);
  }
  await t.pumpWidget(
    RepaintBoundary(
      key: boundary,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme(),
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: MainNavigationScreen(
          auth: AuthService(storage),
          user: UserModel(
            id: 'a',
            fullName: 'Galih Putrawan',
            email: 'galih@example.id',
            createdAt: DateTime.now(),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    if (capture) {
      for (final font in {
        'Plus Jakarta Sans': 'assets/fonts/PlusJakartaSans.ttf',
        'MaterialIcons': 'fonts/MaterialIcons-Regular.otf',
      }.entries) {
        await (FontLoader(
          font.key,
        )..addFont(rootBundle.load(font.value))).load();
      }
    }
  });
  setUp(fakeDevice);
  testWidgets('Splash tanpa sesi, login dan validasi registrasi', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: GroceryApp(auth: AuthService(StorageService())),
      ),
    );
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    await screenshot(t, 'login');
    await tap(t, find.text('Masuk'));
    expect(find.text('Email wajib diisi'), findsOneWidget);
    await tap(t, find.text('Daftar Sekarang'));
    await screenshot(t, 'register');
    await t.enterText(find.byType(TextFormField).at(2), 'abcdefgh');
    await t.enterText(find.byType(TextFormField).last, 'abcd');
    await tap(t, find.text('Daftar'));
    expect(find.text('Kata sandi tidak sama'), findsOneWidget);
  });
  testWidgets('Pencarian, filter, total, centang, profil dan keluar', (
    t,
  ) async {
    await showHome(t, filled: true);
    await screenshot(t, 'beranda');
    expect(find.text('Rp82.000'), findsOneWidget);
    expect(find.text('1 dari 3 barang sudah dibeli'), findsOneWidget);
    await t.tap(find.byType(Checkbox).first);
    await t.pumpAndSettle();
    expect(
      t.widget<Text>(find.text('Beras')).style?.decoration,
      TextDecoration.lineThrough,
    );
    await tap(t, find.text('Belum Dibeli'));
    expect(find.text('Beras'), findsNothing);
    expect(find.text('Susu'), findsOneWidget);
    expect(find.text('Rp82.000'), findsOneWidget);
    await tap(t, find.text('Semua'));
    await t.enterText(find.byType(TextField), 'BeRaS');
    await t.pumpAndSettle();
    expect(find.text('Susu'), findsNothing);
    await t.enterText(find.byType(TextField), 'xyz');
    await t.pumpAndSettle();
    expect(find.text('Barang tidak ditemukan'), findsOneWidget);
    await tap(t, find.byTooltip('Hapus pencarian'));
    await tap(t, find.text('Kalender'));
    await screenshot(t, 'kalender');
    expect(find.text('Beras'), findsOneWidget);
    await tap(t, find.text('Profil'));
    await screenshot(t, 'profil');
    expect(find.text('Tambah Barang'), findsNothing);
    await tap(t, find.text('Edit Profil'));
    await screenshot(t, 'edit-profil');
    await tap(t, find.byType(BackButton));
    await t.pumpAndSettle();
    await tap(t, find.text('Tentang Aplikasi'));
    await tap(t, find.text('Tutup'));
    await tap(t, find.text('Keluar'));
    await tap(t, find.text('Keluar'));
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.byType(MainNavigationScreen), findsNothing);
  });
  testWidgets('Tambah, edit, batal hapus dan hapus dari detail', (t) async {
    await showHome(t);
    await screenshot(t, 'kosong');
    await tap(t, find.text('Tambah Barang'));
    await screenshot(t, 'tambah');
    await tap(t, find.text('Simpan Barang'));
    expect(find.text('Nama wajib diisi'), findsOneWidget);
    await t.enterText(find.byType(TextFormField).first, 'Tomat');
    await tap(t, find.byTooltip('Tambah jumlah'));
    await t.enterText(find.byType(TextFormField).last, '15000');
    await t.pumpAndSettle();
    expect(find.text('Rp30.000'), findsOneWidget);
    await tap(t, find.text('Simpan Barang'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await tap(t, find.text('Tomat'));
    await screenshot(t, 'detail');
    await tap(t, find.text('Edit Barang'));
    await screenshot(t, 'edit');
    await t.enterText(find.byType(TextFormField).first, 'Bayam');
    await tap(t, find.text('Simpan Perubahan'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Bayam'), findsOneWidget);
    await tap(t, find.text('Hapus Barang'));
    await tap(t, find.text('Batal'));
    expect(find.text('Bayam'), findsOneWidget);
    await tap(t, find.text('Hapus Barang'));
    await tap(t, find.text('Hapus'));
    expect(find.text('Daftar belanjamu masih kosong'), findsOneWidget);
  });
  testWidgets('Layar kecil, jadwal masa depan dan sinkronisasi kedua tab', (
    t,
  ) async {
    await showHome(t, width: 320, height: 600);
    await tap(t, find.text('Kalender'));
    await tap(t, find.byTooltip('Bulan berikutnya'));
    await tap(t, find.text('14'));
    await tap(t, find.text('Tambah Barang'));
    await t.enterText(find.byType(TextFormField).first, 'Sawi');
    await t.enterText(find.byType(TextFormField).last, '8000');
    await tap(t, find.text('Simpan Barang'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    final item = (await StorageService().items('a')).single;
    expect(item.shoppingDate.day, 14);
    expect(
      item.shoppingDate.month,
      DateTime(DateTime.now().year, DateTime.now().month + 1).month,
    );
    expect(find.text('Rp8.000'), findsWidgets);
    await tap(t, find.text('Beranda'));
    expect(find.text('Rp8.000'), findsWidgets);
    await tap(t, find.text('Profil'));
    expect(find.text('Rp8.000'), findsOneWidget);
  });
  testWidgets('Sesi aktif membuka beranda dan perubahan profil bertahan', (
    t,
  ) async {
    final auth = AuthService(StorageService());
    final user = UserModel(
      id: 'akun',
      fullName: 'Galih',
      email: 'galih@example.id',
      createdAt: DateTime.now(),
    );
    await auth.storage.saveUsers([user]);
    await auth.secure.write(key: 'active_user', value: user.id);
    await auth.secure.write(key: 'auth_akun', value: 'rekaman tes');
    await auth.storage.saveItems('akun', [
      rice(owner: 'akun', day: DateTime.now()),
    ]);
    await t.pumpWidget(GroceryApp(auth: auth));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(find.text('Halo, Galih!'), findsOneWidget);
    await tap(t, find.text('Profil'));
    await tap(t, find.text('Edit Profil'));
    await t.enterText(find.byType(TextFormField).first, 'Kadek');
    await t.enterText(find.byType(TextFormField).last, 'kadek@example.id');
    await tap(t, find.text('Simpan Perubahan'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    expect(find.text('Kadek'), findsOneWidget);
    await tap(t, find.text('Beranda'));
    expect(find.text('Halo, Kadek!'), findsOneWidget);
    expect((await auth.restore())!.email, 'kadek@example.id');
    expect((await auth.storage.items('akun')).single.name, 'Beras');
  });

  testWidgets('Edit tanggal lewat pemilih lalu centang dari kalender', (
    t,
  ) async {
    await showHome(t, filled: true);
    final target = DateTime.now().day == 12 ? 13 : 12;
    await tap(t, find.text('Beras'));
    await tap(t, find.text('Edit Barang'));
    await tap(t, find.byIcon(Icons.calendar_month_outlined));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tap(
      t,
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$target'),
      ),
    );
    final labels = MaterialLocalizations.of(
      t.element(find.byType(DatePickerDialog)),
    );
    await tap(t, find.text(labels.okButtonLabel));
    await tap(t, find.text('Simpan Perubahan'));
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await tap(t, find.byType(BackButton));
    await tap(t, find.text('Kalender'));
    expect(find.text('Rp52.000'), findsOneWidget);
    await tap(t, find.text('$target'));
    expect(find.text('Beras'), findsOneWidget);
    expect(find.text('Susu'), findsNothing);
    await tap(t, find.byType(Checkbox));
    await tap(t, find.text('Beranda'));
    expect(find.text('2 dari 3 barang sudah dibeli'), findsOneWidget);
    expect(find.text('Rp82.000'), findsOneWidget);
  });
}
