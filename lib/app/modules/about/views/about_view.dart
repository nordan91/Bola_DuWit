import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Aplikasi'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Image.asset('assets/images/logo.png', height: 150),
          ),
          const SizedBox(height: 24),
          const Text(
            'Bola DuWit',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Belanja Online Ala Duren Sawit',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          const Text(
            'Versi 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          const Text(
            'Bola DuWit adalah platform digital yang bertujuan untuk memberdayakan dan mempromosikan Usaha Mikro, Kecil, dan Menengah (UMKM) di wilayah Duren Sawit dan sekitarnya. Kami menyediakan pasar online yang mudah diakses bagi para pengusaha lokal untuk menjangkau lebih banyak pelanggan.',
            textAlign: TextAlign.justify,
            style: TextStyle(height: 1.5),
          ),
        ],
      ),
    );
  }
}
