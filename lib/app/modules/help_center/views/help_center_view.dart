import 'package:flutter/material.dart';

class HelpCenterView extends StatelessWidget {
  const HelpCenterView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pusat Bantuan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ExpansionTile(
            title: Text("Bagaimana cara berbelanja?"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                    "Anda dapat mencari produk melalui halaman utama atau menggunakan fitur pencarian. Klik produk untuk melihat detailnya, lalu tambahkan ke keranjang atau langsung beli."),
              ),
            ],
          ),
          ExpansionTile(
            title: Text("Bagaimana cara menjadi penjual?"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                    "Daftarkan akun Anda dengan memilih peran sebagai 'Penjual (UMKM)'. Setelah mendaftar, lengkapi profil toko Anda di halaman profil dan tunggu persetujuan dari admin."),
              ),
            ],
          ),
          ExpansionTile(
            title: Text("Hubungi Kami"),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                    "Jika Anda memerlukan bantuan lebih lanjut, silakan hubungi kami melalui email di support@boladuwit.com."),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
