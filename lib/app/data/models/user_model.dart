import 'dart:convert';

User userFromJson(String str) => User.fromJson(json.decode(str));

String userToJson(User data) => json.encode(data.toJson());

class User {
    final String id;
    final String nama;
    final String email;
    final String? nomorHp;
    final String role;
    final String status;
    final DateTime createdAt;
    final DateTime updatedAt;
    final String? token;

    User({
        required this.id,
        required this.nama,
        required this.email,
        this.nomorHp,
        required this.role,
        required this.status,
        required this.createdAt,
        required this.updatedAt,
        this.token,
    });

    factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        nama: json["nama"],
        email: json["email"],
        nomorHp: json["nomor_hp"],
        role: json["role"],
        status: json["status"],
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        token: json["token"],
    );

    Map<String, dynamic> toJson() => {
        "id": id,
        "nama": nama,
        "email": email,
        "nomor_hp": nomorHp,
        "role": role,
        "status": status,
        "created_at": createdAt.toIso8601String(),
        "updated_at": updatedAt.toIso8601String(),
        "token": token,
    };
}
