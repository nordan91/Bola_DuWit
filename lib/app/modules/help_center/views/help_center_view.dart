import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HelpCenterView extends StatelessWidget {
  const HelpCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isSeller = Get.arguments?['isSeller'] ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSeller ? 'Pusat Bantuan Penjual' : 'Pusat Bantuan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: isSeller ? _buildSellerFaq() : _buildBuyerFaq(),
      ),
    );
  }

  List<Widget> _buildBuyerFaq() {
    return const [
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
    ];
  }

  List<Widget> _buildSellerFaq() {
    return const [
      ExpansionTile(
        title: Text("Bagaimana cara menambahkan produk?"),
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
                "Masuk ke halaman 'Produk Saya' di tab UMKM, lalu tekan tombol '+' di pojok kanan bawah. Isi detail produk seperti nama, harga, stok, dan foto, lalu simpan."),
          ),
        ],
      ),
      ExpansionTile(
        title: Text("Bagaimana cara mengubah profil toko?"),
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
                "Pergi ke menu 'Profil Toko' di halaman UMKM. Anda dapat mengubah nama toko, alamat, deskripsi, dan foto profil toko di sana."),
          ),
        ],
      ),
      ExpansionTile(
        title: Text("Bagaimana cara menarik saldo penjualan?"),
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
                "Fitur penarikan saldo akan segera hadir. Saat ini, silakan hubungi admin untuk proses pencairan dana manual."),
          ),
        ],
      ),
      ExpansionTile(
        title: Text("Hubungi Dukungan Penjual"),
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
                "Butuh bantuan khusus untuk toko Anda? Hubungi tim support kami via WhatsApp di 0812-3456-7890."),
          ),
        ],
      ),
    ];
  }
}
