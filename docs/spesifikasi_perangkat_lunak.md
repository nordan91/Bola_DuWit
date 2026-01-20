# Dokumen Spesifikasi Perangkat Lunak (SRS)
## Bola DuWit - Aplikasi Marketplace UMKM Desa Witu

**Universitas Gunadarma - 2025**

---

## 1. Pendahuluan

### 1.1 Tujuan
Dokumen ini menjelaskan spesifikasi perangkat lunak untuk aplikasi Bola DuWit, sebuah platform marketplace yang menghubungkan UMKM Desa Witu dengan konsumen.

### 1.2 Ruang Lingkup
Aplikasi Bola DuWit mencakup:
- Aplikasi mobile untuk konsumen dan pelaku UMKM
- Backend API untuk pengelolaan data
- Sistem pembayaran terintegrasi

### 1.3 Definisi dan Akronim
| Istilah | Definisi |
|---------|----------|
| UMKM | Usaha Mikro Kecil dan Menengah |
| API | Application Programming Interface |
| COD | Cash on Delivery |
| SRS | Software Requirements Specification |

---

## 2. Deskripsi Umum

### 2.1 Perspektif Produk
Bola DuWit adalah aplikasi mobile berbasis Flutter yang terhubung dengan backend Laravel untuk mengelola marketplace UMKM.

### 2.2 Fungsi Produk
1. **Manajemen Pengguna** - Registrasi, login, profil
2. **Manajemen Toko UMKM** - Buka toko, kelola produk
3. **Katalog Produk** - Browsing, pencarian, filter
4. **Keranjang & Checkout** - Pembelian produk
5. **Pembayaran** - COD dan Midtrans
6. **Transaksi** - Riwayat dan status pesanan
7. **Peta Lokasi** - Lihat lokasi UMKM

### 2.3 Karakteristik Pengguna
| Pengguna | Deskripsi |
|----------|-----------|
| Guest/Konsumen | Membeli produk dari UMKM |
| UMKM | Pelaku usaha yang menjual produk |
| Admin | Mengelola dan memverifikasi UMKM |

### 2.4 Batasan
- Aplikasi membutuhkan koneksi internet
- Hanya tersedia untuk platform Android
- Pembayaran melalui Midtrans (sandbox)

---

## 3. Kebutuhan Fungsional

### 3.1 Autentikasi
| ID | Kebutuhan |
|----|-----------|
| F-01 | Sistem dapat melakukan registrasi pengguna baru |
| F-02 | Sistem dapat melakukan login dengan email dan password |
| F-03 | Sistem dapat melakukan logout |
| F-04 | Sistem dapat reset password via email |

### 3.2 Manajemen Toko (UMKM)
| ID | Kebutuhan |
|----|-----------|
| F-05 | UMKM dapat membuat profil toko |
| F-06 | UMKM dapat mengunggah foto KTP untuk verifikasi |
| F-07 | UMKM dapat menambah produk baru |
| F-08 | UMKM dapat mengedit dan menghapus produk |
| F-09 | UMKM dapat melihat daftar pesanan masuk |
| F-10 | UMKM dapat mengubah status pesanan |

### 3.3 Katalog Produk
| ID | Kebutuhan |
|----|-----------|
| F-11 | Sistem menampilkan daftar produk |
| F-12 | Pengguna dapat mencari produk |
| F-13 | Pengguna dapat melihat detail produk |
| F-14 | Pengguna dapat menambah produk ke favorit |

### 3.4 Keranjang & Checkout
| ID | Kebutuhan |
|----|-----------|
| F-15 | Pengguna dapat menambah produk ke keranjang |
| F-16 | Pengguna dapat mengubah jumlah item di keranjang |
| F-17 | Pengguna dapat menghapus item dari keranjang |
| F-18 | Pengguna dapat melakukan checkout |
| F-19 | Pengguna dapat menyimpan alamat pengiriman |
| F-20 | Pengguna dapat memilih metode pembayaran |

### 3.5 Transaksi
| ID | Kebutuhan |
|----|-----------|
| F-21 | Pengguna dapat melihat riwayat transaksi |
| F-22 | Pengguna dapat melihat detail transaksi |
| F-23 | Pengguna dapat membatalkan pesanan (pending) |
| F-24 | Pengguna dapat konfirmasi pesanan diterima |

### 3.6 Peta & Lokasi
| ID | Kebutuhan |
|----|-----------|
| F-25 | Sistem menampilkan peta lokasi UMKM |
| F-26 | Pengguna dapat memilih lokasi via peta |
| F-27 | Sistem dapat mendeteksi lokasi pengguna |

---

## 4. Kebutuhan Non-Fungsional

### 4.1 Performa
| ID | Kebutuhan |
|----|-----------|
| NF-01 | Aplikasi harus merespon dalam < 3 detik |
| NF-02 | Aplikasi dapat menangani 100+ pengguna simultan |

### 4.2 Keamanan
| ID | Kebutuhan |
|----|-----------|
| NF-03 | Password disimpan dalam bentuk hash |
| NF-04 | API menggunakan autentikasi token (Bearer) |
| NF-05 | Komunikasi menggunakan HTTPS |

### 4.3 Usability
| ID | Kebutuhan |
|----|-----------|
| NF-06 | Antarmuka mudah dipahami pengguna awam |
| NF-07 | Aplikasi mendukung Bahasa Indonesia |

### 4.4 Reliability
| ID | Kebutuhan |
|----|-----------|
| NF-08 | Sistem tersedia 99% waktu operasional |
| NF-09 | Data tersimpan di database terpisah |

---

## 5. Spesifikasi Teknis

### 5.1 Arsitektur Sistem
```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Mobile App     │────▶│   REST API      │────▶│   Database      │
│  (Flutter)      │◀────│   (Laravel)     │◀────│   (MySQL)       │
└─────────────────┘     └─────────────────┘     └─────────────────┘
                               │
                               ▼
                        ┌─────────────────┐
                        │   Midtrans      │
                        │   (Payment)     │
                        └─────────────────┘
```

### 5.2 Teknologi yang Digunakan

**Frontend (Mobile):**
| Komponen | Teknologi |
|----------|-----------|
| Framework | Flutter 3.x |
| State Management | GetX |
| HTTP Client | GetConnect |
| Maps | flutter_map + OpenStreetMap |
| Image Caching | cached_network_image |

**Backend (API):**
| Komponen | Teknologi |
|----------|-----------|
| Framework | Laravel 10.x |
| Database | MySQL 8.0 |
| Authentication | Laravel Sanctum |
| File Storage | Local Storage |
| Payment | Midtrans API |

**Infrastruktur:**
| Komponen | Teknologi |
|----------|-----------|
| Hosting | Shared Hosting / VPS |
| Domain | bola-duwit.my.id |
| SSL | Let's Encrypt |

### 5.3 Minimum Requirements

**Server:**
- PHP 8.1+
- MySQL 8.0+
- RAM 1GB+
- Storage 10GB+

**Client (Android):**
- Android 5.0 (API 21) ke atas
- RAM 2GB+
- Storage 100MB+
- GPS & Internet

---

## 6. Antarmuka Pengguna

### 6.1 Halaman Utama
- Daftar produk dengan kategori
- Search bar
- Banner promo
- Bottom navigation

### 6.2 Halaman UMKM
- Dashboard statistik
- Manajemen produk
- Daftar pesanan
- Profil toko

### 6.3 Halaman Checkout
- Alamat pengiriman tersimpan
- Pilihan metode pembayaran
- Ringkasan pesanan

---

## 7. Diagram

### 7.1 Use Case Diagram
```
                    ┌─────────────────────────────────┐
                    │         Bola DuWit              │
                    │                                 │
    ┌───────┐       │  ┌─────────────────────────┐   │
    │       │       │  │ Registrasi & Login      │   │
    │ Guest │───────┼──│ Lihat Produk            │   │
    │       │       │  │ Tambah ke Keranjang     │   │
    └───────┘       │  │ Checkout & Bayar        │   │
                    │  │ Lihat Riwayat Transaksi │   │
                    │  └─────────────────────────┘   │
    ┌───────┐       │                                 │
    │       │       │  ┌─────────────────────────┐   │
    │ UMKM  │───────┼──│ Kelola Profil Toko      │   │
    │       │       │  │ Tambah/Edit Produk      │   │
    └───────┘       │  │ Kelola Pesanan          │   │
                    │  └─────────────────────────┘   │
    ┌───────┐       │                                 │
    │       │       │  ┌─────────────────────────┐   │
    │ Admin │───────┼──│ Verifikasi UMKM         │   │
    │       │       │  │ Kelola Pengguna         │   │
    └───────┘       │  └─────────────────────────┘   │
                    │                                 │
                    └─────────────────────────────────┘
```

---

## 8. Revisi Dokumen

| Versi | Tanggal | Perubahan |
|-------|---------|-----------|
| 1.0 | Januari 2025 | Dokumen awal |

---

*Dokumen ini dibuat sebagai bagian dari proposal tugas akhir.*
