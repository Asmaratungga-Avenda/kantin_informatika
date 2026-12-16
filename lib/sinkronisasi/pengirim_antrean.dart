import '../lokal/sumber_lokal_pesanan.dart';
import '../galat_api.dart';
import '../layanan_api.dart';
import '../model/ringkasan.dart';

class PengirimAntrean {
  PengirimAntrean({required this.layanan, required this.lokal});

  final LayananApi layanan;
  final SumberLokalPesanan lokal;
  bool _sedangJalan = false;

  Future<Ringkasan> jalankan() async {
    if (_sedangJalan) return const Ringkasan.kosong();
    _sedangJalan = true;

    var terkirim = 0;
    var gagal = 0;
    var ditunda = 0;

    try {
      final antrean = await lokal.ambilAntreanMenunggu();
      for (final item in antrean) {
        try {
          await layanan.kirimPesanan(
            item.draft,
            kunciIdempoten: item.kunciIdempoten,
          );
          await lokal.tandaiTerkirim(item.id);
          terkirim++;
        } on GagalJaringan {
          await lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;
        } on GagalServer {
          await lokal.naikkanPercobaan(item.id);
          ditunda++;
          break;
        } on GagalApi catch (e) {
          await lokal.tandaiGagal(item.id, e.pesan);
          gagal++;
        }
      }
    } finally {
      _sedangJalan = false;
    }

    return Ringkasan(terkirim: terkirim, gagal: gagal, ditunda: ditunda);
  }
}
