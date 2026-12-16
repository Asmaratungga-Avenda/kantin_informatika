import '../model/draft_pesanan.dart';
import '../model/hasil_kirim.dart';

abstract interface class RepositoriPesanan {
  Future<HasilKirim> buatPesanan(DraftPesanan draft);
}
