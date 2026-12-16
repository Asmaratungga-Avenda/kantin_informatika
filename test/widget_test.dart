// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kantin_informatika/galat_api.dart';
import 'package:kantin_informatika/hasil_menu.dart';
import 'package:kantin_informatika/halaman_menu.dart';
import 'package:kantin_informatika/menu.dart';
import 'package:kantin_informatika/repo_menu.dart';

void main() {
  testWidgets('Menu cache tetap tampil saat server tidak tersedia', (
    WidgetTester tester,
  ) async {
    final repositori = _RepositoriPalsu(
      hasil: HasilMenu(daftar: [_menu], dariCache: true),
    );

    await tester.pumpWidget(
      MaterialApp(home: HalamanMenu(repositori: repositori)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(
      find.text('Menampilkan menu tersimpan di perangkat'),
      findsOneWidget,
    );
  });

  testWidgets('Galat tampil saat server mati dan cache kosong', (
    WidgetTester tester,
  ) async {
    final repositori = _RepositoriPalsu(
      galat: GagalJaringan('Tidak ada sambungan ke server'),
    );

    await tester.pumpWidget(
      MaterialApp(home: HalamanMenu(repositori: repositori)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada sambungan ke server'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

const _menu = Menu(
  id: 1,
  nama: 'Nasi Goreng',
  harga: 15000,
  kategori: 'makanan',
  tersedia: true,
);

class _RepositoriPalsu implements RepositoriMenu {
  _RepositoriPalsu({this.hasil, this.galat});

  final HasilMenu? hasil;
  final GagalJaringan? galat;

  @override
  Future<HasilMenu> ambilMenu() async => hasil!;

  @override
  Stream<HasilMenu> pantauMenu() async* {
    if (galat != null) throw galat!;
    yield hasil!;
  }
}
