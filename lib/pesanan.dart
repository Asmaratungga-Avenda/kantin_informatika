// lib/model/pesanan.dart
class Pesanan {
  const Pesanan({
    required this.id,
    required this.namaPembeli,
    required this.total,
    required this.status,
    required this.waktu,
    this.catatan,
  });

  final int id;
  final String namaPembeli;
  final int total;
  final String status;
  final DateTime waktu;
  final String? catatan;

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(
      id: json['id'] as int,
      namaPembeli: json['nama_pembeli'] as String,
      total: json['total'] as int,
      status: json['status'] as String,
      waktu: DateTime.parse(json['waktu'] as String),
      catatan: json['catatan'] as String?,
    );
  }
}
