# Skema Pengujian Aplikasi Bola DuWit

## 1. Pendahuluan
Dokumen ini berisi rencana dan skema pengujian untuk aplikasi **Bola DuWit**. Tujuan dari pengujian ini adalah untuk memastikan semua fitur berjalan sesuai dengan spesifikasi dan bebas dari *bug* sebelum dirilis ke pengguna.

## 2. Lingkungan Pengujian
*   **Perangkat**: Android Smartphone / Emulator
*   **Sistem Operasi**: Android 10+
*   **Koneksi Internet**: Stabil (Wi-Fi / 4G)

## 3. Cakupan Pengujian
Pengujian mencakup dua peran pengguna utama:
1.  **Pengguna Umum (Guest/Buyer)**: Pembeli yang mencari dan membeli produk.
2.  **Mitra UMKM (Seller)**: Penjual yang mengelola toko dan produk.

---

## 4. Skenario Pengujian (Test Cases)

### A. Autentikasi (Semua Pengguna)

| ID | Fitur | Skenario Pengujian | Langkah-Langkah | Hasil yang Diharapkan | Status |
|----|-------|--------------------|-----------------|-----------------------|--------|
| A01 | Login | Login dengan kredensial valid | 1. Buka halaman Login.<br>2. Masukkan email & password valid.<br>3. Klik tombol Masuk. | Berhasil masuk ke halaman utama sesuai role. | |
| A02 | Login | Login dengan password salah | 1. Masukkan email valid.<br>2. Masukkan password salah.<br>3. Klik tombol Masuk. | Muncul pesan error "Password salah" atau sejenisnya. | |
| A03 | Login | Login dengan email tidak terdaftar | 1. Masukkan email belum terdaftar.<br>2. Klik tombol Masuk. | Muncul pesan error "User tidak ditemukan". | |
| A04 | Register | Registrasi akun baru | 1. Buka halaman Daftar.<br>2. Isi form lengkap (Nama, Email, Password, Role).<br>3. Klik Daftar. | Akun berhasil dibuat dan diarahkan ke Login/Home. | |
| A05 | Logout | Keluar dari aplikasi | 1. Masuk ke menu Profil.<br>2. Klik tombol Keluar. | Sesi berakhir dan kembali ke halaman Login. | |
| A06 | Forgot Password | Lupa kata sandi | 1. Klik "Lupa Password".<br>2. Masukkan email.<br>3. Ikuti instruksi reset. | Email reset password terkirim. | |

### B. Fitur Pembeli (Guest/Buyer)

| ID | Fitur | Skenario Pengujian | Langkah-Langkah | Hasil yang Diharapkan | Status |
|----|-------|--------------------|-----------------|-----------------------|--------|
| B01 | Beranda | Menampilkan produk | 1. Buka tab Beranda. | Daftar produk muncul dengan gambar dan harga. | |
| B02 | Pencarian | Mencari produk | 1. Klik bar pencarian di Beranda.<br>2. Ketik nama produk.<br>3. Tekan enter/cari. | Hasil pencarian relevan ditampilkan. | |
| B03 | Detail Produk | Melihat detail produk | 1. Klik salah satu produk di Beranda. | Halaman detail muncul (Deskripsi, Harga, Toko). | |
| B04 | Keranjang | Menambah ke keranjang | 1. Di detail produk, klik "Tambah ke Keranjang". | Produk masuk ke keranjang, badge notifikasi bertambah. | |
| B05 | Keranjang | Hapus dari keranjang | 1. Buka menu Keranjang.<br>2. Hapus satu item. | Item hilang dari list, total harga terupdate. | |
| B06 | Checkout | Melakukan pemesanan | 1. Pilih item di keranjang.<br>2. Klik Checkout.<br>3. Pilih metode pembayaran.<br>4. Konfirmasi. | Pesanan berhasil dibuat, status "Pending". | |
| B07 | Favorit | Menambah ke favorit | 1. Klik ikon hati pada produk. | Produk masuk ke daftar Favorit. | |
| B08 | Peta | Melihat lokasi toko | 1. Buka tab Peta. | Peta muncul dengan marker lokasi toko UMKM. | |
| B09 | Chatbot | Menggunakan Chatbot | 1. Klik ikon robot (FAB).<br>2. Kirim pesan tanya jawab. | Bot membalas dengan jawaban relevan. | |

### C. Fitur Mitra UMKM (Seller)

| ID | Fitur | Skenario Pengujian | Langkah-Langkah | Hasil yang Diharapkan | Status |
|----|-------|--------------------|-----------------|-----------------------|--------|
| C01 | Dashboard | Melihat ringkasan | 1. Buka tab Toko Saya. | Tampil ringkasan penjualan/status toko. | |
| C02 | Produk | Menambah produk baru | 1. Buka tab Produk.<br>2. Klik Tambah Produk.<br>3. Isi form (Nama, Harga, Stok, Foto).<br>4. Simpan. | Produk baru muncul di list produk. | |
| C03 | Produk | Mengedit produk | 1. Pilih produk.<br>2. Ubah harga/stok.<br>3. Simpan. | Data produk terupdate. | |
| C04 | Produk | Menghapus produk | 1. Pilih produk.<br>2. Klik Hapus.<br>3. Konfirmasi. | Produk hilang dari list. | |
| C05 | Pesanan | Menerima pesanan | 1. Buka tab Pesanan.<br>2. Pilih pesanan baru.<br>3. Ubah status (Proses/Kirim). | Status pesanan berubah di sisi Pembeli juga. | |
| C06 | Profil Toko | Mengubah status toko | 1. Buka tab Profil.<br>2. Toggle "Buka/Tutup Toko". | Status toko berubah (Buka/Tutup). | |
| C07 | Profil Toko | Edit profil UMKM | 1. Edit info toko (Nama, Alamat).<br>2. Simpan. | Info toko terupdate. | |

## 5. Catatan Tambahan
*   **UI/UX**: Pastikan tampilan responsif dan tidak ada elemen yang bertumpuk (overflow).
*   **Performa**: Pastikan loading data tidak lebih dari 3 detik pada koneksi stabil.
*   **Validasi**: Pastikan semua form input memiliki validasi (tidak boleh kosong, format email benar, dll).
