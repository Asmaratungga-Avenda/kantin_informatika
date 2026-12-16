import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../model/draft_pesanan.dart';
import '../model/item_antrean.dart';
import 'basis_lokal.dart';

class SumberLokalPesanan {
  static const _cacheAntreanWebKey = 'kantin.antrean_pesanan';

  Future<void> antrekan({
    required String kunci,
    required DraftPesanan draft,
  }) async {
    if (kIsWeb) {
      final daftar = await _bacaDaftarWeb();
      if (daftar.any((item) => item['kunci_idempoten'] == kunci)) return;
      daftar.add({
        'id': daftar.isEmpty ? 1 : (daftar.last['id'] as int) + 1,
        'kunci_idempoten': kunci,
        'muatan': jsonEncode(draft.toJson()),
        'status': 'menunggu',
        'percobaan': 0,
        'pesan_galat': null,
        'dibuat_pada': DateTime.now().millisecondsSinceEpoch,
      });
      await _tulisDaftarWeb(daftar);
      return;
    }

    final db = await BasisDataLokal.buka();
    await db.insert('antrean_pesanan', {
      'kunci_idempoten': kunci,
      'muatan': jsonEncode(draft.toJson()),
      'status': 'menunggu',
      'percobaan': 0,
      'dibuat_pada': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<ItemAntrean>> ambilAntreanMenunggu() async {
    if (kIsWeb) {
      final daftar = await _bacaDaftarWeb();
      return daftar
          .where((b) => b['status'] == 'menunggu')
          .map(_barisWeb)
          .toList();
    }

    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      where: 'status = ?',
      whereArgs: ['menunggu'],
      orderBy: 'dibuat_pada ASC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  Future<List<ItemAntrean>> ambilSemua() async {
    if (kIsWeb) {
      final daftar = await _bacaDaftarWeb();
      return daftar.map(_barisWeb).toList();
    }

    final db = await BasisDataLokal.buka();
    final baris = await db.query(
      'antrean_pesanan',
      orderBy: 'dibuat_pada DESC',
    );
    return baris.map(ItemAntrean.dariBaris).toList();
  }

  Future<void> tandaiTerkirim(int id) => _ubah(id, {'status': 'terkirim'});

  Future<void> tandaiGagal(int id, String pesan) =>
      _ubah(id, {'status': 'gagal', 'pesan_galat': pesan});

  Future<void> naikkanPercobaan(int id) async {
    if (kIsWeb) {
      final daftar = await _bacaDaftarWeb();
      for (final item in daftar) {
        if (item['id'] == id) {
          item['percobaan'] = (item['percobaan'] as int) + 1;
          break;
        }
      }
      await _tulisDaftarWeb(daftar);
      return;
    }

    final db = await BasisDataLokal.buka();
    await db.rawUpdate(
      'UPDATE antrean_pesanan '
      'SET percobaan = percobaan + 1 WHERE id = ?',
      [id],
    );
  }

  Future<void> _ubah(int id, Map<String, Object?> nilai) async {
    if (kIsWeb) {
      final daftar = await _bacaDaftarWeb();
      for (final item in daftar) {
        if (item['id'] == id) {
          item.addAll(nilai);
          break;
        }
      }
      await _tulisDaftarWeb(daftar);
      return;
    }

    final db = await BasisDataLokal.buka();
    await db.update('antrean_pesanan', nilai, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> _bacaDaftarWeb() async {
    final preferences = await SharedPreferences.getInstance();
    final isi = preferences.getString(_cacheAntreanWebKey);
    if (isi == null) return [];
    return (jsonDecode(isi) as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _tulisDaftarWeb(List<Map<String, dynamic>> daftar) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_cacheAntreanWebKey, jsonEncode(daftar));
  }

  ItemAntrean _barisWeb(Map<String, dynamic> baris) =>
      ItemAntrean.dariBaris(Map<String, Object?>.from(baris));
}
