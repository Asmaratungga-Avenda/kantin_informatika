import 'package:flutter/material.dart';

class PesanKosong extends StatelessWidget {
  const PesanKosong({super.key, required this.pesan});

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.menu_book, size: 48, color: Colors.grey),
          const SizedBox(height: 16),
          Text(pesan),
        ],
      ),
    );
  }
}
