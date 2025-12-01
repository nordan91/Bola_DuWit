class TransactionModel {
  String? id;
  String? totalHarga;
  String? metodePembayaran;
  String? statusTransaksi;
  String? alamatPengiriman;
  String? tanggalTransaksi;
  String? snapToken;
  List<TransactionDetail>? details;

  TransactionModel({
    this.id,
    this.totalHarga,
    this.metodePembayaran,
    this.statusTransaksi,
    this.alamatPengiriman,
    this.tanggalTransaksi,
    this.snapToken,
    this.details,
  });

  TransactionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    totalHarga = json['total_harga']?.toString();
    metodePembayaran = json['metode_pembayaran'];
    statusTransaksi = json['status_transaksi'];
    alamatPengiriman = json['alamat_pengiriman'];
    tanggalTransaksi = json['tanggal_transaksi'];
    snapToken = json['snap_token'];
    if (json['details'] != null) {
      details = <TransactionDetail>[];
      json['details'].forEach((v) {
        details!.add(TransactionDetail.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['total_harga'] = totalHarga;
    data['metode_pembayaran'] = metodePembayaran;
    data['status_transaksi'] = statusTransaksi;
    data['alamat_pengiriman'] = alamatPengiriman;
    data['tanggal_transaksi'] = tanggalTransaksi;
    data['snap_token'] = snapToken;
    if (details != null) {
      data['details'] = details!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class TransactionDetail {
  String? id;
  String? produkId;
  int? jumlah;
  String? hargaSatuan;
  String? subtotal;
  ProductSnapshot? produk;

  TransactionDetail({
    this.id,
    this.produkId,
    this.jumlah,
    this.hargaSatuan,
    this.subtotal,
    this.produk,
  });

  TransactionDetail.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    produkId = json['produk_id'];
    if (json['jumlah'] is int) {
      jumlah = json['jumlah'];
    } else if (json['jumlah'] is String) {
      jumlah = int.tryParse(json['jumlah']);
    } else {
      jumlah = 0;
    }
    hargaSatuan = json['harga_satuan']?.toString();
    subtotal = json['subtotal']?.toString();
    produk = json['produk'] != null
        ? ProductSnapshot.fromJson(json['produk'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['produk_id'] = produkId;
    data['jumlah'] = jumlah;
    data['harga_satuan'] = hargaSatuan;
    data['subtotal'] = subtotal;
    if (produk != null) {
      data['produk'] = produk!.toJson();
    }
    return data;
  }
}

class ProductSnapshot {
  String? namaProduk;
  String? urlFoto;
  String? harga;

  ProductSnapshot({this.namaProduk, this.urlFoto, this.harga});

  ProductSnapshot.fromJson(Map<String, dynamic> json) {
    namaProduk = json['nama_produk'];
    urlFoto = json['url_foto'];
    harga = json['harga']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['nama_produk'] = namaProduk;
    data['url_foto'] = urlFoto;
    data['harga'] = harga;
    return data;
  }
}
