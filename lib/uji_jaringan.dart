import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'konfigurasi.dart';

Future<void> ujiJaringan() async {
  final alamat = Uri.parse('$alamatDasar/api/menu');

  try {
    final tanggapan = await http.get(
      alamat,
      headers: const {'Accept': 'application/json'},
    );

    debugPrint('STATUS : ${tanggapan.statusCode}');
    debugPrint('TUBUH : ${tanggapan.body}');
  } catch (e) {
    debugPrint('GALAT JARINGAN : $e');
  }
}
