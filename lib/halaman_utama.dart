import 'package:flutter/material.dart';
import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'halaman_menu.dart';
import 'halaman_riwayat.dart';
import 'layanan_api.dart';
import 'lokal/sumber_lokal_pesanan.dart';
import 'sinkronisasi/pengirim_antrean.dart';

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeksTab = 0;
  late final StreamSubscription<List<ConnectivityResult>> _langganan;
  late final PengirimAntrean _pengirim;

  @override
  void initState() {
    super.initState();
    _pengirim = PengirimAntrean(
      layanan: LayananApi(),
      lokal: SumberLokalPesanan(),
    );
    _pengirim.jalankan();
    _langganan = Connectivity().onConnectivityChanged.listen((hasil) {
      final adaJaringan = !hasil.contains(ConnectivityResult.none);
      if (adaJaringan) {
        _pengirim.jalankan();
      }
    });
  }

  @override
  void dispose() {
    _langganan.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: [
        const HalamanMenu(),
        const HalamanRiwayat(),
        const Center(child: Text('Halaman akun')),
      ][_indeksTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() => _indeksTab = indeks);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(
            icon: Icon(Icons.shopping_cart),
            label: 'Riwayat',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Kantin Informatika')),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/tentang');
              },
            ),
          ],
        ),
      ),
    );
  }
}
