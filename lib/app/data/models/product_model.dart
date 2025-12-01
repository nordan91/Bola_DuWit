import 'dart:convert';
import 'package:bola_duwit/app/data/models/umkm_profile_model.dart';

List<Product> productFromJson(String str) =>
    List<Product>.from(json.decode(str).map((x) => Product.fromJson(x)));

class Product {
  final String id;
  final String namaProduk;
  final String? deskripsi;
  final String harga;
  final int stok;
  final String? kategori;
  final String? urlFoto;
  final String umkmId;
  final UmkmProfile? umkmProfile;

  Product({
    required this.id,
    required this.namaProduk,
    this.deskripsi,
    required this.harga,
    required this.stok,
    this.kategori,
    this.urlFoto,
    required this.umkmId,
    this.umkmProfile,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json["id"],
        namaProduk: json["nama_produk"],
        deskripsi: json["deskripsi"],
        harga: json["harga"],
        stok: json["stok"],
        kategori: json["kategori"],
        urlFoto: json["url_foto"] != null
            ? json["url_foto"].startsWith('http')
                ? json["url_foto"] // Already a full URL
                : "https://bola-duwit.my.id${json["url_foto"]}" // Relative path, prepend base URL
            : null,
        umkmId: json["umkm_id"],
        // MENGGANTI "umkm_profile" menjadi "umkm" agar sesuai dengan respons API
        umkmProfile:
            json["umkm"] == null ? null : UmkmProfile.fromJson(json["umkm"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "nama_produk": namaProduk,
        "deskripsi": deskripsi,
        "harga": harga,
        "stok": stok,
        "kategori": kategori,
        "url_foto": urlFoto,
        "umkm_id": umkmId,
        "umkm": umkmProfile?.toJson(),
      };
}
