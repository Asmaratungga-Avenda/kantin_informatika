import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../menu.dart';
import 'basis_lokal.dart';

class SumberLokalMenu {
  static const _cacheMenuWebKey = 'kantin.menu.cache';

  Future<void> simpanMenu(List<Menu> daftar) async {
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      final tersimpan = await preferences.setString(
        _cacheMenuWebKey,
        jsonEncode({
          'daftar': daftar
              .map(
                (menu) => {
                  'id': menu.id,
                  'nama': menu.nama,
                  'harga': menu.harga,
                  'kategori': menu.kategori,
                  'tersedia': menu.tersedia,
                  'catatan': menu.catatan,
                },
              )
              .toList(),
          'diperbaruiPada': DateTime.now().millisecondsSinceEpoch,
        }),
      );
      if (!tersimpan) {
        throw StateError('Cache menu tidak dapat disimpan di browser');
      }
      return;
    }

    final db = await BasisDataLokal.buka();
    final waktu = DateTime.now().millisecondsSinceEpoch;

    final batch = db.batch();
    batch.delete('menu');
    for (final m in daftar) {
      batch.insert('menu', {
        'id': m.id,
        'nama': m.nama,
        'harga': m.harga,
        'kategori': m.kategori,
        'tersedia': m.tersedia ? 1 : 0,
        'catatan': m.catatan,
        'diperbarui_pada': waktu,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<List<Menu>> bacaMenu() async {
    if (kIsWeb) {
      final cache = await _bacaCacheWeb();
      final daftar = cache?['daftar'] as List<dynamic>?;
      if (daftar == null) return const [];
      return daftar
          .map(
            (baris) => Menu.fromJson(Map<String, dynamic>.from(baris as Map)),
          )
          .toList();
    }

    final db = await BasisDataLokal.buka();
    final baris = await db.query('menu', orderBy: 'kategori, nama');
    return baris.map(_dariBaris).toList();
  }

  Future<DateTime?> waktuPembaruan() async {
    if (kIsWeb) {
      final cache = await _bacaCacheWeb();
      final waktu = cache?['diperbaruiPada'] as int?;
      if (waktu == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(waktu);
    }

    final db = await BasisDataLokal.buka();
    final hasil = await db.query(
      'menu',
      columns: ['diperbarui_pada'],
      limit: 1,
    );
    if (hasil.isEmpty) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      hasil.first['diperbarui_pada'] as int,
    );
  }

  Future<Map<String, dynamic>?> _bacaCacheWeb() async {
    final preferences = await SharedPreferences.getInstance();
    final isi = preferences.getString(_cacheMenuWebKey);
    if (isi == null) return null;
    return jsonDecode(isi) as Map<String, dynamic>;
  }

  Menu _dariBaris(Map<String, Object?> b) => Menu(
    id: b['id'] as int,
    nama: b['nama'] as String,
    harga: b['harga'] as int,
    kategori: b['kategori'] as String,
    tersedia: (b['tersedia'] as int) == 1,
    catatan: b['catatan'] as String?,
  );
}
