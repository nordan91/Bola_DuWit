const {
    Document,
    Packer,
    Paragraph,
    TextRun,
    HeadingLevel,
    Table,
    TableRow,
    TableCell,
    WidthType,
    BorderStyle,
    AlignmentType,
    PageBreak,
    Header,
    Footer,
    PageNumber,
    NumberFormat,
    convertInchesToTwip,
    ShadingType,
} = require("docx");
const fs = require("fs");

// Color scheme
const PRIMARY_COLOR = "1E3A8A"; // Dark blue
const SECONDARY_COLOR = "3B82F6"; // Blue
const ACCENT_COLOR = "10B981"; // Green
const TABLE_HEADER_BG = "E0E7FF"; // Light blue

// Helper: Create styled heading
function createHeading(text, level) {
    const headingLevel =
        level === 1
            ? HeadingLevel.HEADING_1
            : level === 2
                ? HeadingLevel.HEADING_2
                : HeadingLevel.HEADING_3;

    return new Paragraph({
        children: [new TextRun({ text, bold: true, color: PRIMARY_COLOR })],
        heading: headingLevel,
        spacing: { before: level === 1 ? 400 : 300, after: 200 },
    });
}

// Helper: Create paragraph
function createParagraph(text, options = {}) {
    return new Paragraph({
        children: [
            new TextRun({
                text,
                size: options.size || 24,
                bold: options.bold || false,
                italics: options.italics || false,
                color: options.color || "000000",
            }),
        ],
        spacing: { after: 120 },
        alignment: options.alignment || AlignmentType.JUSTIFIED,
    });
}

// Helper: Create bullet point
function createBullet(text, level = 0) {
    return new Paragraph({
        children: [new TextRun({ text, size: 24 })],
        bullet: { level },
        spacing: { after: 80 },
    });
}

// Helper: Create numbered list
function createNumbered(text, level = 0) {
    return new Paragraph({
        children: [new TextRun({ text, size: 24 })],
        numbering: { reference: "my-numbering", level },
        spacing: { after: 80 },
    });
}

// Helper: Create table with header
function createTable(headers, rows) {
    const headerRow = new TableRow({
        children: headers.map(
            (h) =>
                new TableCell({
                    children: [
                        new Paragraph({
                            children: [new TextRun({ text: h, bold: true, color: "FFFFFF" })],
                            alignment: AlignmentType.CENTER,
                        }),
                    ],
                    shading: { fill: PRIMARY_COLOR, type: ShadingType.SOLID },
                    width: { size: 100 / headers.length, type: WidthType.PERCENTAGE },
                })
        ),
    });

    const dataRows = rows.map(
        (row, index) =>
            new TableRow({
                children: row.map(
                    (cell) =>
                        new TableCell({
                            children: [
                                new Paragraph({
                                    children: [new TextRun({ text: cell, size: 22 })],
                                }),
                            ],
                            shading: {
                                fill: index % 2 === 0 ? "FFFFFF" : "F3F4F6",
                                type: ShadingType.SOLID,
                            },
                        })
                ),
            })
    );

    return new Table({
        rows: [headerRow, ...dataRows],
        width: { size: 100, type: WidthType.PERCENTAGE },
    });
}

// Helper: Create note/info box
function createNote(text) {
    return new Paragraph({
        children: [
            new TextRun({ text: "📝 Catatan: ", bold: true, color: ACCENT_COLOR }),
            new TextRun({ text, italics: true, size: 22 }),
        ],
        spacing: { before: 100, after: 150 },
        border: {
            left: { style: BorderStyle.SINGLE, size: 12, color: ACCENT_COLOR },
        },
        indent: { left: 200 },
    });
}

// Create the document
const doc = new Document({
    numbering: {
        config: [
            {
                reference: "my-numbering",
                levels: [
                    { level: 0, format: NumberFormat.DECIMAL, text: "%1.", start: 1 },
                    { level: 1, format: NumberFormat.LOWER_LETTER, text: "%2)", start: 1 },
                ],
            },
        ],
    },
    sections: [
        {
            properties: {
                page: {
                    margin: {
                        top: convertInchesToTwip(1),
                        right: convertInchesToTwip(1),
                        bottom: convertInchesToTwip(1),
                        left: convertInchesToTwip(1.25),
                    },
                },
            },
            headers: {
                default: new Header({
                    children: [
                        new Paragraph({
                            children: [
                                new TextRun({
                                    text: "User Manual - Bola DuWit",
                                    size: 20,
                                    color: "666666",
                                    italics: true,
                                }),
                            ],
                            alignment: AlignmentType.RIGHT,
                        }),
                    ],
                }),
            },
            footers: {
                default: new Footer({
                    children: [
                        new Paragraph({
                            children: [
                                new TextRun({ text: "Halaman ", size: 20 }),
                                new TextRun({ children: [PageNumber.CURRENT], size: 20 }),
                                new TextRun({ text: " dari ", size: 20 }),
                                new TextRun({ children: [PageNumber.TOTAL_PAGES], size: 20 }),
                            ],
                            alignment: AlignmentType.CENTER,
                        }),
                    ],
                }),
            },
            children: [
                // ============ COVER PAGE ============
                new Paragraph({ spacing: { after: 1000 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "USER MANUAL",
                            bold: true,
                            size: 72,
                            color: PRIMARY_COLOR,
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 200 },
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "BOLA DUWIT",
                            bold: true,
                            size: 56,
                            color: SECONDARY_COLOR,
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 400 },
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Aplikasi Marketplace Produk Olahraga",
                            size: 32,
                            color: "4B5563",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "UMKM Desa Witu",
                            size: 32,
                            color: "4B5563",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 800 },
                }),
                new Paragraph({ spacing: { after: 800 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Versi 1.0",
                            size: 28,
                            color: "6B7280",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Januari 2025",
                            size: 28,
                            color: "6B7280",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 600 },
                }),
                new Paragraph({
                    children: [new PageBreak()],
                }),

                // ============ DAFTAR ISI ============
                createHeading("DAFTAR ISI", 1),
                new Paragraph({ spacing: { after: 200 } }),
                createParagraph("1. Pengenalan Aplikasi"),
                createParagraph("   1.1 Apa itu Bola DuWit?"),
                createParagraph("   1.2 Fitur Utama"),
                createParagraph("   1.3 Jenis Pengguna"),
                createParagraph("   1.4 Persyaratan Sistem"),
                createParagraph("2. Instalasi dan Registrasi"),
                createParagraph("   2.1 Cara Mengunduh Aplikasi"),
                createParagraph("   2.2 Registrasi Akun Baru"),
                createParagraph("   2.3 Login ke Aplikasi"),
                createParagraph("   2.4 Lupa Password"),
                createParagraph("3. Panduan untuk Pembeli (Guest)"),
                createParagraph("   3.1 Navigasi Utama"),
                createParagraph("   3.2 Beranda & Katalog Produk"),
                createParagraph("   3.3 Detail Produk"),
                createParagraph("   3.4 Keranjang Belanja"),
                createParagraph("   3.5 Proses Checkout"),
                createParagraph("   3.6 Mengelola Alamat Pengiriman"),
                createParagraph("   3.7 Fitur Favorit"),
                createParagraph("   3.8 Fitur Peta & Lokasi"),
                createParagraph("   3.9 Riwayat Transaksi"),
                createParagraph("   3.10 Chatbot Bantuan"),
                createParagraph("4. Panduan untuk Mitra UMKM"),
                createParagraph("   4.1 Proses Verifikasi Akun UMKM"),
                createParagraph("   4.2 Navigasi UMKM"),
                createParagraph("   4.3 Dashboard Toko"),
                createParagraph("   4.4 Mengelola Profil Toko"),
                createParagraph("   4.5 Mengelola Produk"),
                createParagraph("   4.6 Mengelola Pesanan"),
                createParagraph("   4.7 Statistik Produk"),
                createParagraph("5. Sistem Pembayaran"),
                createParagraph("6. Troubleshooting & FAQ"),
                createParagraph("7. Bantuan & Dukungan"),
                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 1: PENGENALAN ============
                createHeading("1. PENGENALAN APLIKASI", 1),

                createHeading("1.1 Apa itu Bola DuWit?", 2),
                createParagraph(
                    "Bola DuWit adalah aplikasi marketplace yang menghubungkan pelaku UMKM (Usaha Mikro Kecil dan Menengah) Desa Witu dengan konsumen untuk jual-beli produk olahraga. Aplikasi ini dirancang untuk mempermudah transaksi jual-beli secara digital dengan fitur-fitur modern dan mudah digunakan."
                ),

                createHeading("1.2 Fitur Utama", 2),
                createTable(
                    ["Fitur", "Deskripsi"],
                    [
                        ["Katalog Produk", "Jelajahi berbagai produk olahraga dari UMKM lokal"],
                        ["Keranjang Belanja", "Simpan produk sebelum checkout"],
                        ["Pembayaran Digital", "Bayar dengan metode COD atau Midtrans"],
                        ["Peta Lokasi", "Lihat lokasi toko UMKM di sekitar Anda"],
                        ["Favorit", "Simpan produk yang Anda sukai"],
                        ["Chatbot", "Dapatkan bantuan cepat via chatbot AI"],
                        ["Dashboard UMKM", "Kelola toko dan produk Anda"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("1.3 Jenis Pengguna", 2),
                createParagraph("Aplikasi Bola DuWit memiliki tiga jenis pengguna:"),
                createBullet("Pembeli (Guest) - Pengguna yang ingin membeli produk olahraga"),
                createBullet("Mitra UMKM - Pelaku usaha yang menjual produk melalui aplikasi"),
                createBullet("Admin - Pengelola sistem yang memverifikasi UMKM"),

                createHeading("1.4 Persyaratan Sistem", 2),
                createTable(
                    ["Komponen", "Spesifikasi Minimum"],
                    [
                        ["Platform", "Android 5.0 (Lollipop) atau lebih baru"],
                        ["RAM", "2 GB"],
                        ["Penyimpanan", "100 MB ruang kosong"],
                        ["Koneksi", "Internet stabil (WiFi/Data)"],
                        ["Lainnya", "GPS aktif untuk fitur peta"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 2: INSTALASI DAN REGISTRASI ============
                createHeading("2. INSTALASI DAN REGISTRASI", 1),

                createHeading("2.1 Cara Mengunduh Aplikasi", 2),
                createParagraph("Langkah-langkah mengunduh aplikasi Bola DuWit:"),
                createBullet("Buka Google Play Store di perangkat Android Anda"),
                createBullet('Ketik "Bola DuWit" di kolom pencarian'),
                createBullet("Klik Install pada aplikasi yang muncul"),
                createBullet("Tunggu proses unduh dan instalasi selesai"),
                createBullet("Buka aplikasi setelah instalasi berhasil"),

                createHeading("2.2 Registrasi Akun Baru", 2),
                createParagraph("Untuk pengguna yang belum memiliki akun:"),
                createBullet('Pada halaman Login, klik tombol "Daftar" atau "Register"'),
                createBullet("Isi formulir pendaftaran:"),
                createBullet("Nama Lengkap - Masukkan nama lengkap Anda", 1),
                createBullet("Email - Gunakan email yang valid dan aktif", 1),
                createBullet("Password - Minimal 8 karakter", 1),
                createBullet("Konfirmasi Password - Ulangi password yang sama", 1),
                createBullet("Pilih peran Anda: Pembeli atau Mitra UMKM"),
                createBullet('Klik tombol "Daftar"'),

                createNote(
                    "Jika mendaftar sebagai UMKM, akun Anda akan menunggu verifikasi dari admin sebelum dapat digunakan."
                ),

                createHeading("2.3 Login ke Aplikasi", 2),
                createBullet("Masukkan Email yang terdaftar"),
                createBullet("Masukkan Password Anda"),
                createBullet('Klik tombol "Masuk" atau "Login"'),

                createHeading("2.4 Lupa Password", 2),
                createParagraph("Jika Anda lupa password:"),
                createBullet('Pada halaman Login, klik "Lupa Password?"'),
                createBullet("Masukkan email yang terdaftar"),
                createBullet("Cek inbox email Anda untuk link reset password"),
                createBullet("Klik link tersebut dan buat password baru"),
                createBullet("Login dengan password baru"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 3: PANDUAN PEMBELI ============
                createHeading("3. PANDUAN UNTUK PEMBELI (GUEST)", 1),

                createHeading("3.1 Navigasi Utama", 2),
                createParagraph(
                    "Setelah login sebagai Pembeli, Anda akan melihat bottom navigation bar dengan menu:"
                ),
                createTable(
                    ["Ikon", "Menu", "Fungsi"],
                    [
                        ["🏠", "Beranda", "Halaman utama katalog produk"],
                        ["🗺️", "Peta", "Lokasi toko UMKM di sekitar Anda"],
                        ["❤️", "Favorit", "Daftar produk yang disukai"],
                        ["📋", "Transaksi", "Riwayat pembelian Anda"],
                        ["👤", "Profil", "Pengaturan akun dan alamat"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("3.2 Beranda & Katalog Produk", 2),
                createParagraph("Menjelajahi Produk:", { bold: true }),
                createBullet("Halaman Beranda menampilkan produk terbaru dan rekomendasi"),
                createBullet("Scroll ke bawah untuk melihat lebih banyak produk"),
                createBullet("Produk ditampilkan dalam bentuk kartu dengan foto, nama, harga, dan rating"),

                createParagraph("Pencarian Produk:", { bold: true }),
                createBullet("Klik ikon search (🔍) di bagian atas"),
                createBullet("Ketik kata kunci produk yang dicari"),
                createBullet("Tekan Enter atau tombol cari"),

                createHeading("3.3 Detail Produk", 2),
                createParagraph("Untuk melihat detail produk:"),
                createBullet("Klik pada produk yang ingin dilihat"),
                createBullet("Halaman detail akan menampilkan:"),
                createBullet("Foto produk (dapat di-tap untuk memperbesar)", 1),
                createBullet("Nama produk dan harga", 1),
                createBullet("Deskripsi lengkap dan stok", 1),
                createBullet("Informasi toko", 1),
                createBullet("Dari halaman ini Anda dapat menambah ke keranjang atau favorit"),

                createHeading("3.4 Keranjang Belanja", 2),
                createParagraph("Menambah Produk ke Keranjang:", { bold: true }),
                createBullet('Pada halaman detail produk, klik "Tambah ke Keranjang"'),
                createBullet("Pilih jumlah item (jika fitur tersedia)"),
                createBullet("Produk akan tersimpan di keranjang"),

                createParagraph("Mengakses & Mengelola Keranjang:", { bold: true }),
                createBullet("Klik ikon keranjang (🛒) di pojok kanan atas halaman Beranda"),
                createBullet("Ubah jumlah item dengan tombol (+) atau (-)"),
                createBullet("Hapus item dengan klik ikon hapus/trash"),

                createHeading("3.5 Proses Checkout", 2),
                createParagraph("Langkah-langkah checkout:"),
                createBullet('Dari halaman Keranjang, klik "Checkout"'),
                createBullet("Pilih atau konfirmasi alamat pengiriman"),
                createBullet("Review ringkasan pesanan"),
                createBullet("Pilih metode pembayaran (COD atau Midtrans)"),
                createBullet('Klik "Bayar Sekarang" atau "Konfirmasi Pesanan"'),

                createHeading("3.6 Mengelola Alamat Pengiriman", 2),
                createParagraph("Menambah Alamat Baru:", { bold: true }),
                createBullet("Buka menu Profil > Alamat"),
                createBullet('Klik "Tambah Alamat"'),
                createBullet(
                    "Isi formulir: nama penerima, nomor telepon, alamat lengkap (Jalan, RT/RW), kecamatan, kota, provinsi, kode pos"
                ),
                createBullet("Gunakan fitur Pilih Lokasi di Peta untuk akurasi"),
                createBullet('Klik "Simpan"'),

                createParagraph("Mengatur Alamat Utama:", { bold: true }),
                createBullet("Di halaman daftar alamat, pilih alamat yang diinginkan"),
                createBullet('Klik "Jadikan Alamat Utama" atau "Set Primary"'),

                createHeading("3.7 Fitur Favorit", 2),
                createBullet("Di halaman detail produk, klik ikon hati (❤️) untuk menambah ke favorit"),
                createBullet("Klik menu Favorit di bottom navigation untuk melihat daftar favorit"),

                createHeading("3.8 Fitur Peta & Lokasi", 2),
                createBullet("Klik menu Peta di bottom navigation"),
                createBullet("Peta interaktif akan menampilkan lokasi UMKM"),
                createBullet('Klik marker untuk melihat info toko, lalu "Lihat Toko" untuk profil lengkap'),

                createHeading("3.9 Riwayat Transaksi", 2),
                createParagraph("Transaksi dikelompokkan berdasarkan status:"),
                createTable(
                    ["Status", "Keterangan"],
                    [
                        ["Menunggu", "Belum dibayar/diproses"],
                        ["Diproses", "Sedang disiapkan penjual"],
                        ["Dikirim", "Dalam pengiriman"],
                        ["Selesai", "Transaksi berhasil"],
                        ["Dibatalkan", "Transaksi dibatalkan"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),
                createBullet('Anda dapat membatalkan pesanan dengan status "Menunggu"'),
                createBullet(
                    'Setelah barang diterima, klik "Pesanan Diterima" untuk menyelesaikan transaksi'
                ),

                createHeading("3.10 Chatbot Bantuan", 2),
                createBullet("Pada halaman Beranda, cari ikon robot melayang (🤖)"),
                createBullet("Klik ikon tersebut untuk membuka chatbot"),
                createBullet("Ketik pertanyaan atau kebutuhan Anda"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 4: PANDUAN UMKM ============
                createHeading("4. PANDUAN UNTUK MITRA UMKM", 1),

                createHeading("4.1 Proses Verifikasi Akun UMKM", 2),
                createParagraph("Setelah mendaftar sebagai UMKM:"),
                createBullet("Lengkapi profil toko Anda"),
                createBullet("Unggah foto KTP untuk verifikasi identitas"),
                createBullet("Tunggu proses verifikasi oleh admin (1-3 hari kerja)"),
                createBullet("Anda akan mendapat notifikasi jika akun disetujui"),

                createHeading("4.2 Navigasi UMKM", 2),
                createTable(
                    ["Ikon", "Menu", "Fungsi"],
                    [
                        ["📊", "Dashboard", "Ringkasan statistik toko"],
                        ["📦", "Produk", "Kelola produk Anda"],
                        ["📋", "Pesanan", "Kelola pesanan masuk"],
                        ["👤", "Profil", "Pengaturan toko dan akun"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("4.3 Dashboard Toko", 2),
                createParagraph("Halaman Dashboard menampilkan:"),
                createBullet("Status Toko (Buka/Tutup)"),
                createBullet("Total Produk aktif"),
                createBullet("Pesanan Baru yang perlu diproses"),
                createBullet("Statistik Penjualan (total transaksi, pendapatan, produk terlaris)"),

                createHeading("4.4 Mengelola Profil Toko", 2),
                createParagraph("Membuat/Mengedit Profil Toko:", { bold: true }),
                createBullet("Buka menu Profil > Profil Toko"),
                createBullet("Isi informasi: nama toko, deskripsi, foto, alamat (termasuk RT/RW)"),
                createBullet("Pilih lokasi via peta"),
                createBullet("Unggah foto KTP untuk verifikasi"),
                createBullet('Klik "Simpan"'),

                createParagraph("Mengubah Status Toko:", { bold: true }),
                createBullet('Di Dashboard atau Profil, klik toggle "Buka/Tutup Toko"'),
                createNote("Jika toko ditutup, produk Anda tidak akan muncul di katalog."),

                createHeading("4.5 Mengelola Produk", 2),
                createParagraph("Menambah Produk Baru:", { bold: true }),
                createBullet("Buka menu Produk"),
                createBullet('Klik tombol "Tambah (+)"'),
                createBullet(
                    "Isi: foto produk, nama, deskripsi, kategori, harga, dan stok"
                ),
                createBullet('Klik "Simpan"'),

                createParagraph("Mengedit/Menghapus Produk:", { bold: true }),
                createBullet("Klik produk yang ingin diubah, lalu edit informasi"),
                createBullet("Untuk menghapus, klik ikon hapus dan konfirmasi"),

                createHeading("4.6 Mengelola Pesanan", 2),
                createParagraph("Alur Status Pesanan:", { bold: true }),
                createTable(
                    ["Aksi", "Status Berubah Menjadi"],
                    [
                        ['Klik "Proses Pesanan"', "Diproses"],
                        ['Klik "Kirim Pesanan"', "Dikirim"],
                        ["Pembeli konfirmasi terima", "Selesai"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("4.7 Statistik Produk", 2),
                createBullet('Di Dashboard, klik "Lihat Statistik"'),
                createBullet(
                    "Lihat grafik penjualan, produk terlaris, total pendapatan, dan jumlah transaksi"
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 5: PEMBAYARAN ============
                createHeading("5. SISTEM PEMBAYARAN", 1),

                createHeading("5.1 Metode Pembayaran yang Tersedia", 2),
                createTable(
                    ["Metode", "Deskripsi"],
                    [
                        ["COD (Cash on Delivery)", "Bayar tunai saat barang diterima"],
                        ["Midtrans", "Pembayaran digital (transfer bank, e-wallet, kartu)"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("5.2 Pembayaran via Midtrans", 2),
                createBullet("Pilih Midtrans sebagai metode pembayaran saat checkout"),
                createBullet("Anda akan diarahkan ke halaman pembayaran Midtrans"),
                createBullet("Pilih metode: Bank Transfer, E-Wallet, atau Kartu Kredit/Debit"),
                createBullet("Ikuti instruksi pembayaran"),
                createBullet("Status pesanan akan diperbarui otomatis setelah pembayaran berhasil"),

                createHeading("5.3 Status Pembayaran", 2),
                createTable(
                    ["Status", "Keterangan"],
                    [
                        ["Pending", "Menunggu pembayaran"],
                        ["Berhasil", "Pembayaran diterima"],
                        ["Gagal", "Pembayaran tidak berhasil"],
                        ["Expired", "Batas waktu pembayaran terlewat"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 6: TROUBLESHOOTING ============
                createHeading("6. TROUBLESHOOTING & FAQ", 1),

                createHeading("6.1 Masalah Umum", 2),

                createParagraph("Aplikasi tidak bisa login:", { bold: true }),
                createBullet("Periksa kembali email dan password"),
                createBullet("Pastikan koneksi internet stabil"),
                createBullet('Gunakan fitur "Lupa Password" jika perlu'),
                createBullet("Hubungi admin jika akun UMKM belum diverifikasi"),

                createParagraph("Produk tidak muncul di katalog:", { bold: true }),
                createBullet('Pastikan status toko "Buka"'),
                createBullet("Cek daftar produk dan simpan ulang"),
                createBullet("Perbarui stok jika habis"),

                createParagraph("Pembayaran gagal:", { bold: true }),
                createBullet("Pastikan saldo/limit mencukupi"),
                createBullet("Coba ulangi dengan koneksi stabil"),
                createBullet("Buat pesanan baru jika expired"),

                createParagraph("Peta tidak menampilkan lokasi:", { bold: true }),
                createBullet("Aktifkan GPS di pengaturan perangkat"),
                createBullet("Berikan izin lokasi untuk aplikasi Bola DuWit"),

                createHeading("6.2 FAQ", 2),

                createParagraph("Q: Apakah aplikasi ini gratis?", { bold: true }),
                createParagraph("A: Ya, aplikasi Bola DuWit gratis untuk diunduh dan digunakan.", {
                    italics: true,
                }),

                createParagraph("Q: Bagaimana cara menjadi Mitra UMKM?", { bold: true }),
                createParagraph(
                    'A: Saat registrasi, pilih peran "Mitra UMKM", lengkapi profil toko, dan unggah foto KTP untuk verifikasi.',
                    { italics: true }
                ),

                createParagraph("Q: Berapa lama proses verifikasi UMKM?", { bold: true }),
                createParagraph("A: Proses verifikasi membutuhkan waktu 1-3 hari kerja.", { italics: true }),

                createParagraph("Q: Apakah bisa mengubah peran dari Pembeli ke UMKM?", { bold: true }),
                createParagraph("A: Saat ini, Anda perlu membuat akun baru dengan peran UMKM.", {
                    italics: true,
                }),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 7: BANTUAN ============
                createHeading("7. BANTUAN & DUKUNGAN", 1),

                createHeading("7.1 Pusat Bantuan", 2),
                createBullet("Buka menu Profil"),
                createBullet("Pilih Pusat Bantuan"),
                createBullet("Temukan artikel bantuan atau FAQ"),

                createHeading("7.2 Menghubungi Tim Support", 2),
                createParagraph("Jika Anda membutuhkan bantuan lebih lanjut:"),
                createBullet("Email: support@bola-duwit.my.id"),
                createBullet("Website: https://bola-duwit.my.id"),
                createBullet("Dalam Aplikasi: Profil > Hubungi Kami"),

                createHeading("7.3 Fitur Chatbot", 2),
                createBullet("Buka halaman Beranda"),
                createBullet("Klik ikon chatbot (robot melayang)"),
                createBullet("Ketik pertanyaan Anda"),

                new Paragraph({ spacing: { after: 400 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Terima kasih telah menggunakan Bola DuWit!",
                            bold: true,
                            size: 28,
                            color: PRIMARY_COLOR,
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { before: 400 },
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Aplikasi ini dibuat untuk membantu UMKM Desa Witu berkembang dan memberikan kemudahan bagi konsumen dalam berbelanja produk olahraga lokal.",
                            size: 22,
                            color: "6B7280",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({ spacing: { after: 400 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Dokumen ini merupakan bagian dari dokumentasi resmi aplikasi Bola DuWit.",
                            size: 20,
                            italics: true,
                            color: "9CA3AF",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Terakhir diperbarui: Januari 2025",
                            size: 20,
                            italics: true,
                            color: "9CA3AF",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
            ],
        },
    ],
});

// Generate and save the document
Packer.toBuffer(doc).then((buffer) => {
    fs.writeFileSync("docs/User_Manual_Bola_DuWit.docx", buffer);
    console.log("✅ Document created successfully: docs/User_Manual_Bola_DuWit.docx");
});
