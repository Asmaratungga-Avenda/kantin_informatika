import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/galat_api.dart';
import 'package:kantin_informatika/layanan_api.dart';
import 'package:kantin_informatika/lokal/sumber_lokal.dart';
import 'package:kantin_informatika/menu.dart';
import 'package:kantin_informatika/repo_menu_api.dart';

void main() {
  const menu = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );
  final waktuCache = DateTime(2026, 12, 10);

  test('menyimpan menu dari server ke cache lokal', () async {
    final lokal = _SumberLokalPalsu();
    final repositori = RepositoriMenuApi(
      layanan: _LayananPalsu(() async => [menu]),
      lokal: lokal,
    );

    final hasil = await repositori.ambilMenu();

    expect(hasil.daftar, [menu]);
    expect(hasil.dariCache, isFalse);
    expect(lokal.menuTersimpan, [menu]);
  });

  test('menggunakan cache saat server tidak dapat dihubungi', () async {
    final repositori = RepositoriMenuApi(
      layanan: _LayananPalsu(() async => throw GagalJaringan('offline')),
      lokal: _SumberLokalPalsu(menuTersimpan: [menu], waktu: waktuCache),
    );

    final hasil = await repositori.ambilMenu();

    expect(hasil.daftar, [menu]);
    expect(hasil.dariCache, isTrue);
    expect(hasil.diperbaruiPada, waktuCache);
  });

  test('meneruskan galat jika server mati dan cache kosong', () async {
    final repositori = RepositoriMenuApi(
      layanan: _LayananPalsu(() async => throw GagalJaringan('offline')),
      lokal: _SumberLokalPalsu(),
    );

    await expectLater(repositori.ambilMenu(), throwsA(isA<GagalJaringan>()));
  });

  if (kIsWeb) {
    test('menyimpan dan membaca menu dari browser storage', () async {
      final lokal = SumberLokalMenu();

      await lokal.simpanMenu([menu]);

      expect(await lokal.bacaMenu(), [menu]);
      expect(await lokal.waktuPembaruan(), isNotNull);
    });
  }
}

class _LayananPalsu extends LayananApi {
  _LayananPalsu(this.ambil);

  final Future<List<Menu>> Function() ambil;

  @override
  Future<List<Menu>> ambilMenu() => ambil();
}

class _SumberLokalPalsu extends SumberLokalMenu {
  _SumberLokalPalsu({this.menuTersimpan = const [], this.waktu});

  List<Menu> menuTersimpan;
  final DateTime? waktu;

  @override
  Future<void> simpanMenu(List<Menu> daftar) async {
    menuTersimpan = daftar;
  }

  @override
  Future<List<Menu>> bacaMenu() async => menuTersimpan;

  @override
  Future<DateTime?> waktuPembaruan() async => waktu;
}
