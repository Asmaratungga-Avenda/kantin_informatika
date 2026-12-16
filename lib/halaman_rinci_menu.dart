import 'package:flutter/material.dart';
import 'menu.dart';
import 'form_pesanan.dart';
import 'model/hasil_kirim.dart';

class HalamanRinciMenu extends StatefulWidget {
  const HalamanRinciMenu({super.key, required this.menu});

  final Menu menu;

  @override
  State<HalamanRinciMenu> createState() => _HalamanRinciMenuState();
}

class _HalamanRinciMenuState extends State<HalamanRinciMenu> {
  int _porsiDipesan = 0;

  Future<void> _bukaForm() async {
    final hasil = await Navigator.of(context).push<HasilKirim>(
      MaterialPageRoute<HasilKirim>(
        builder: (context) => FormPesanan(menu: widget.menu),
      ),
    );

    // Sesudah await, halaman ini bisa saja sudah tertutup.
    if (!mounted) {
      return;
    }
    if (hasil == null) {
      return; // pengguna menekan tombol kembali, tidak jadi memesan
    }
    setState(() {
      _porsiDipesan = _porsiDipesan + 1; // Each successful order adds 1 order
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.menu.nama)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kategori: ${widget.menu.kategori}'),
            Text('Harga: Rp${widget.menu.harga}'),
            Text(widget.menu.catatan ?? 'Tanpa catatan'),
            Text(widget.menu.tersedia ? 'Tersedia' : 'Sedang habis'),
            const SizedBox(height: 24),
            Text('Sudah dipesan: $_porsiDipesan porsi'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: widget.menu.tersedia ? _bukaForm : null,
              child: const Text('Pesan'),
            ),
          ],
        ),
      ),
    );
  }
}
