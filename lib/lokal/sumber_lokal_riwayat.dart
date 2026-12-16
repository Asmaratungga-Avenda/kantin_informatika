import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../pesanan.dart';
import 'basis_lokal.dart';

class SumberLokalRiwayat {
  static const _cacheRiwayatWebKey = 'kantin.riwayat_pesanan';

  Future<void> simpan(List<Pesanan> daftar) async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        _cacheRiwayatWebKey,
        jsonEncode({
          'daftar': daftar.map(_keJson).toList(),
          'diperbaruiPada': DateTime.now().millisecondsSinceEpoch,
        }),
      );
      return;
    }

    final db = await BasisDataLokal.buka();
    final waktu = DateTime.now().millisecondsSinceEpoch;
    final batch = db.batch();
    batch.delete('riwayat_pesanan');
    for (final pesanan in daftar) {
      batch.insert('riwayat_pesanan', {
        'id': pesanan.id,
        'nama_pembeli': pesanan.namaPembeli,
        'total': pesanan.total,
        'status': pesanan.status,
        'waktu': pesanan.waktu.toIso8601String(),
        'catatan': pesanan.catatan,
        'diperbarui_pada': waktu,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Pesanan>> baca() async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      final isi = preferences.getString(_cacheRiwayatWebKey);
      if (isi == null) return const [];
      final cache = jsonDecode(isi) as Map<String, dynamic>;
      final daftar = cache['daftar'] as List<dynamic>? ?? const [];
      return daftar
          .map((e) => Pesanan.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    final db = await BasisDataLokal.buka();
    final baris = await db.query('riwayat_pesanan', orderBy: 'waktu DESC');
    return baris
        .map(
          (b) => Pesanan(
            id: b['id'] as int,
            namaPembeli: b['nama_pembeli'] as String,
            total: b['total'] as int,
            status: b['status'] as String,
            waktu: DateTime.parse(b['waktu'] as String),
            catatan: b['catatan'] as String?,
          ),
        )
        .toList();
  }

  Future<DateTime?> waktuPembaruan() async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      final isi = preferences.getString(_cacheRiwayatWebKey);
      if (isi == null) return null;
      final cache = jsonDecode(isi) as Map<String, dynamic>;
      final waktu = cache['diperbaruiPada'] as int?;
      return waktu == null ? null : DateTime.fromMillisecondsSinceEpoch(waktu);
    }

    final db = await BasisDataLokal.buka();
    final hasil = await db.query(
      'riwayat_pesanan',
      columns: ['diperbarui_pada'],
      limit: 1,
    );
    if (hasil.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      hasil.first['diperbarui_pada'] as int,
    );
  }

  Map<String, dynamic> _keJson(Pesanan pesanan) => {
    'id': pesanan.id,
    'nama_pembeli': pesanan.namaPembeli,
    'total': pesanan.total,
    'status': pesanan.status,
    'waktu': pesanan.waktu.toIso8601String(),
    'catatan': pesanan.catatan,
  };
}
