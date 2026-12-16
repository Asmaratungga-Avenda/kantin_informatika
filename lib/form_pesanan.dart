import 'package:flutter/material.dart';

import 'menu.dart';
import 'model/draft_pesanan.dart';
import 'layanan_api.dart';
import 'galat_api.dart';
import 'lokal/sumber_lokal_pesanan.dart';
import 'repository/repositori_pesanan_api.dart';

class FormPesanan extends StatefulWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();

  String _nama = '';
  String? _catatan;
  String? _galatNama;
  String? _galatCatatan;
  bool _sedangKirim = false;

  Future<void> _kirim() async {
    if (_sedangKirim) return;
    if (!_kunciForm.currentState!.validate()) return;
    _kunciForm.currentState!.save();

    setState(() {
      _galatNama = null;
      _galatCatatan = null;
      _sedangKirim = true;
    });

    try {
      final repositori = RepositoriPesananApi(
        layanan: LayananApi(),
        lokal: SumberLokalPesanan(),
      );
      final hasil = await repositori.buatPesanan(_bangunDraft());
      if (!mounted) return;
      Navigator.pop(context, hasil);
    } on GagalValidasi catch (e) {
      if (!mounted) return;
      setState(() {
        _galatNama = e.kolom['nama_pembeli']?.first;
        _galatCatatan = e.kolom['catatan']?.first;
      });
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.pesan)));
    } finally {
      if (mounted) setState(() => _sedangKirim = false);
    }
  }

  DraftPesanan _bangunDraft() => DraftPesanan(
    namaPembeli: _nama,
    catatan: _catatan,
    item: [ItemDraft(menuId: widget.menu.id, porsi: 1)],
  );

  Future<bool> _tanyaKeluar() async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar tanpa menyimpan?'),
          content: const Text('Isian pesanan Anda akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    return jawaban ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: !_sedangKirim,
      onPopInvokedWithResult: (sudahTutup, hasil) async {
        if (sudahTutup) {
          return;
        }
        final jadiKeluar = await _tanyaKeluar();
        if (jadiKeluar && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Pesan ${widget.menu.nama}'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _kunciForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.menu.nama,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Harga: Rp${widget.menu.harga}'),
                const SizedBox(height: 16),

                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nama pembeli',
                    border: const OutlineInputBorder(),
                    errorText: _galatNama,
                  ),
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Nama pembeli wajib diisi';
                    }
                    if (nilai.trim().length < 3) {
                      return 'Nama minimal 3 huruf';
                    }
                    return null;
                  },
                  onSaved: (nilai) => _nama = nilai!.trim(),
                  onChanged: (nilai) {
                    if (_galatNama != null) {
                      setState(() => _galatNama = null);
                    }
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Catatan (opsional)',
                    border: const OutlineInputBorder(),
                    errorText: _galatCatatan,
                  ),
                  onSaved: (nilai) => _catatan = nilai?.trim(),
                  onChanged: (nilai) {
                    if (_galatCatatan != null) {
                      setState(() => _galatCatatan = null);
                    }
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _sedangKirim ? null : _kirim,
                    child: _sedangKirim
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Kirim pesanan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
