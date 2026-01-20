import 'dart:convert';

class SavedAddress {
  final String id;
  final String? userId;
  final String nama;
  final String telepon;
  final String alamatLengkap;
  final String? detailLainnya;
  final double? latitude;
  final double? longitude;
  final String? label; // "Rumah", "Kantor", or null
  final bool isPrimary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SavedAddress({
    required this.id,
    this.userId,
    required this.nama,
    required this.telepon,
    required this.alamatLengkap,
    this.detailLainnya,
    this.latitude,
    this.longitude,
    this.label,
    this.isPrimary = false,
    this.createdAt,
    this.updatedAt,
  });

  /// Get full address for display
  String get fullAddress {
    final parts = <String>[alamatLengkap];
    if (detailLainnya != null && detailLainnya!.isNotEmpty) {
      parts.add(detailLainnya!);
    }
    return parts.join(', ');
  }

  /// Get display name with phone
  String get displayHeader => '$nama | $telepon';

  /// Check if location is set
  bool get hasLocation => latitude != null && longitude != null;

  SavedAddress copyWith({
    String? id,
    String? userId,
    String? nama,
    String? telepon,
    String? alamatLengkap,
    String? detailLainnya,
    double? latitude,
    double? longitude,
    String? label,
    bool? isPrimary,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SavedAddress(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      alamatLengkap: alamatLengkap ?? this.alamatLengkap,
      detailLainnya: detailLainnya ?? this.detailLainnya,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      label: label ?? this.label,
      isPrimary: isPrimary ?? this.isPrimary,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to API request body
  Map<String, dynamic> toApiBody() => {
        'nama': nama,
        'telepon': telepon,
        'alamat_lengkap': alamatLengkap,
        if (detailLainnya != null && detailLainnya!.isNotEmpty)
          'detail_lainnya': detailLainnya,
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
        if (label != null) 'label': label,
        'is_primary': isPrimary,
      };

  factory SavedAddress.fromJson(Map<String, dynamic> json) => SavedAddress(
        id: json['id'].toString(),
        userId: json['user_id']?.toString(),
        nama: json['nama'] ?? '',
        telepon: json['telepon'] ?? '',
        alamatLengkap: json['alamat_lengkap'] ?? '',
        detailLainnya: json['detail_lainnya'],
        latitude: json['latitude'] != null
            ? double.tryParse(json['latitude'].toString())
            : null,
        longitude: json['longitude'] != null
            ? double.tryParse(json['longitude'].toString())
            : null,
        label: json['label'],
        isPrimary: json['is_primary'] == true || json['is_primary'] == 1,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'])
            : null,
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'])
            : null,
      );

  String toJsonString() => jsonEncode(toApiBody());
}
