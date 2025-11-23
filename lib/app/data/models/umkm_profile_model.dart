import 'dart:convert';

UmkmProfile umkmProfileFromJson(String str) => UmkmProfile.fromJson(json.decode(str));

String umkmProfileToJson(UmkmProfile data) => json.encode(data.toJson());

class UmkmProfile {
    final String id;
    final String namaToko;
    final String? deskripsi;
    final String alamat;
    final String? kontakWa;
    final bool terverifikasi;
    final String statusToko;
    final String userId;

    UmkmProfile({
        required this.id,
        required this.namaToko,
        this.deskripsi,
        required this.alamat,
        this.kontakWa,
        required this.terverifikasi,
        required this.statusToko,
        required this.userId,
    });

    factory UmkmProfile.fromJson(Map<String, dynamic> json) => UmkmProfile(
        id: json["id"],
        namaToko: json["nama_toko"],
        deskripsi: json["deskripsi"],
        alamat: json["alamat"],
        kontakWa: json["kontak_wa"],
        terverifikasi: json["terverifikasi"],
        statusToko: json["status_toko"],
        userId: json["user_id"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "nama_toko": namaToko,
        "deskripsi": deskripsi,
        "alamat": alamat,
        "kontak_wa": kontakWa,
        "terverifikasi": terverifikasi,
        "status_toko": statusToko,
        "user_id": userId,
    };
}
