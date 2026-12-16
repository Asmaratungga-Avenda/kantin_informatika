import 'package:flutter/material.dart';

import 'galat_api.dart';
import 'layanan_api.dart';
import 'lokal/sumber_lokal_pesanan.dart';
import 'lokal/sumber_lokal_riwayat.dart';
import 'pesanan.dart';

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  final _layanan = LayananApi();
  final _lokalPesanan = SumberLokalPesanan();
  final _lokalRiwayat = SumberLokalRiwayat();
  List<Pesanan> _riwayatServer = const [];
  List<dynamic> _antrean = const [];
  bool _memuat = true;
  String? _pesanGalat;
  bool _dariCache = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _memuat = true;
      _pesanGalat = null;
    });

    final cache = await _lokalRiwayat.baca();
    final antrean = await _lokalPesanan.ambilSemua();
    if (!mounted) return;
    setState(() {
      _riwayatServer = cache;
      _antrean = antrean;
      _dariCache = cache.isNotEmpty;
    });

    try {
      final segar = await _layanan.ambilRiwayatPesanan();
      await _lokalRiwayat.simpan(segar);
      if (!mounted) return;
      setState(() {
        _riwayatServer = segar;
        _antrean = antrean;
        _dariCache = false;
      });
    } on GagalApi catch (e) {
      if (!mounted) return;
      if (cache.isEmpty) {
        setState(() => _pesanGalat = e.pesan);
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarAntrean = _antrean.cast();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        actions: [
          IconButton(
            tooltip: 'Segarkan',
            onPressed: _muat,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _memuat && daftarAntrean.isEmpty && _riwayatServer.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muat,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  if (_dariCache)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Menampilkan riwayat tersimpan di perangkat',
                      ),
                    ),
                  if (_pesanGalat != null)
                    Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(_pesanGalat!),
                      ),
                    ),
                  for (final item in daftarAntrean) _kartuAntrean(item),
                  for (final pesanan in _riwayatServer)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long),
                        title: Text('#${pesanan.id} - ${pesanan.namaPembeli}'),
                        subtitle: Text(
                          '${pesanan.status} - Rp${pesanan.total}',
                        ),
                      ),
                    ),
                  if (daftarAntrean.isEmpty &&
                      _riwayatServer.isEmpty &&
                      _pesanGalat == null)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Belum ada riwayat pesanan')),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _kartuAntrean(dynamic item) {
    final status = item.status as String;
    final gagal = status == 'gagal';
    final terkirim = status == 'terkirim';
    final warna = gagal
        ? Colors.red.shade50
        : terkirim
        ? Colors.green.shade50
        : Colors.amber.shade100;
    final label = gagal
        ? 'Gagal'
        : terkirim
        ? 'Terkirim'
        : 'Menunggu terkirim';
    final sebab = gagal ? item.pesanGalat as String? : null;

    return Card(
      color: warna,
      child: ListTile(
        leading: Icon(
          gagal
              ? Icons.error_outline
              : terkirim
              ? Icons.check_circle_outline
              : Icons.schedule,
        ),
        title: Text(item.ringkasan as String),
        subtitle: Text(sebab == null ? label : '$label: $sebab'),
      ),
    );
  }
}
