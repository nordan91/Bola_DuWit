import 'dart:convert';

UmkmProfile umkmProfileFromJson(String str) =>
    UmkmProfile.fromJson(json.decode(str));

String umkmProfileToJson(UmkmProfile data) => json.encode(data.toJson());

class UmkmProfile {
  final String id;
  final String namaToko;
  final String? deskripsi;
  final String alamat;
  final String? rt;
  final String? rw;
  final String? kontakWa;
  final bool terverifikasi;
  final String statusToko;
  final String userId;
  final String? lintang;
  final String? bujur;
  final String? nomorRekening;
  final String? namaBank;
  final String? urlFotoKtp;

  UmkmProfile({
    required this.id,
    required this.namaToko,
    this.deskripsi,
    required this.alamat,
    this.rt,
    this.rw,
    this.kontakWa,
    required this.terverifikasi,
    required this.statusToko,
    required this.userId,
    this.lintang,
    this.bujur,
    this.nomorRekening,
    this.namaBank,
    this.urlFotoKtp,
  });

  factory UmkmProfile.fromJson(Map<String, dynamic> json) => UmkmProfile(
        id: json["id"],
        namaToko: json["nama_toko"],
        deskripsi: json["deskripsi"],
        alamat: json["alamat"],
        rt: json["rt"],
        rw: json["rw"],
        kontakWa: json["kontak_wa"],
        terverifikasi: json["terverifikasi"],
        statusToko: json["status_toko"],
        userId: json["user_id"],
        lintang: json["lintang"]?.toString(),
        bujur: json["bujur"]?.toString(),
        nomorRekening: json["nomor_rekening"],
        namaBank: json["nama_bank"],
        urlFotoKtp: json["url_foto_ktp"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "nama_toko": namaToko,
        "deskripsi": deskripsi,
        "alamat": alamat,
        "rt": rt,
        "rw": rw,
        "kontak_wa": kontakWa,
        "terverifikasi": terverifikasi,
        "status_toko": statusToko,
        "user_id": userId,
        "lintang": lintang,
        "bujur": bujur,
        "nomor_rekening": nomorRekening,
        "nama_bank": namaBank,
        "url_foto_ktp": urlFotoKtp,
      };
}
