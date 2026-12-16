import 'galat_api.dart';
import 'lokal/sumber_lokal.dart';
import 'layanan_api.dart';
import 'hasil_menu.dart';
import 'repo_menu.dart';

class RepositoriMenuApi implements RepositoriMenu {
  RepositoriMenuApi({required this.layanan, required this.lokal});

  final LayananApi layanan;
  final SumberLokalMenu lokal;

  @override
  Future<HasilMenu> ambilMenu() async {
    try {
      final daftar = await layanan.ambilMenu();
      await lokal.simpanMenu(daftar);
      return HasilMenu(daftar: daftar, dariCache: false);
    } on GagalJaringan {
      final cadangan = await lokal.bacaMenu();
      if (cadangan.isEmpty) rethrow;

      return HasilMenu(
        daftar: cadangan,
        dariCache: true,
        diperbaruiPada: await lokal.waktuPembaruan(),
      );
    }
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    final simpanan = await lokal.bacaMenu();
    if (simpanan.isNotEmpty) {
      yield HasilMenu(
        daftar: simpanan,
        dariCache: true,
        diperbaruiPada: await lokal.waktuPembaruan(),
      );
    }

    try {
      final segar = await layanan.ambilMenu();
      await lokal.simpanMenu(segar);
      yield HasilMenu(daftar: segar, dariCache: false);
    } on GagalJaringan {
      if (simpanan.isEmpty) rethrow;
    }
  }
}
