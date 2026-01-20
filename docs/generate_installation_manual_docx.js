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
const WARNING_COLOR = "F59E0B"; // Amber
const CODE_BG = "F3F4F6"; // Light gray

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

// Helper: Create code block
function createCodeBlock(lines) {
    return lines.map(
        (line) =>
            new Paragraph({
                children: [
                    new TextRun({
                        text: line,
                        font: "Consolas",
                        size: 20,
                        color: "1F2937",
                    }),
                ],
                shading: { fill: CODE_BG, type: ShadingType.SOLID },
                spacing: { after: 40 },
                indent: { left: 200 },
            })
    );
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

// Helper: Create note/warning box
function createNote(text, type = "info") {
    const colors = {
        info: ACCENT_COLOR,
        warning: WARNING_COLOR,
        important: PRIMARY_COLOR,
    };
    const icons = {
        info: "📝 Catatan: ",
        warning: "⚠️ Perhatian: ",
        important: "❗ Penting: ",
    };

    return new Paragraph({
        children: [
            new TextRun({ text: icons[type], bold: true, color: colors[type] }),
            new TextRun({ text, italics: true, size: 22 }),
        ],
        spacing: { before: 100, after: 150 },
        border: {
            left: { style: BorderStyle.SINGLE, size: 12, color: colors[type] },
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
                                    text: "Installation Manual - Bola DuWit",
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
                            text: "INSTALLATION MANUAL",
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
                createParagraph("1. Pendahuluan"),
                createParagraph("   1.1 Tentang Dokumen Ini"),
                createParagraph("   1.2 Lingkup Instalasi"),
                createParagraph("   1.3 Persyaratan Sistem"),
                createParagraph("2. Instalasi untuk Pengguna (End User)"),
                createParagraph("   2.1 Instalasi Aplikasi Android"),
                createParagraph("   2.2 Pengaturan Awal"),
                createParagraph("   2.3 Verifikasi Instalasi"),
                createParagraph("3. Instalasi untuk Developer"),
                createParagraph("   3.1 Persiapan Environment"),
                createParagraph("   3.2 Clone Repository"),
                createParagraph("   3.3 Instalasi Dependencies"),
                createParagraph("   3.4 Konfigurasi API"),
                createParagraph("   3.5 Menjalankan Aplikasi"),
                createParagraph("4. Deployment Backend (Laravel)"),
                createParagraph("   4.1 Spesifikasi Server"),
                createParagraph("   4.2 Upload Source Code"),
                createParagraph("   4.3 Konfigurasi Environment"),
                createParagraph("   4.4 Konfigurasi Database"),
                createParagraph("   4.5 Konfigurasi Layanan Eksternal"),
                createParagraph("5. Build & Release APK"),
                createParagraph("   5.1 Persiapan Release"),
                createParagraph("   5.2 Build APK"),
                createParagraph("   5.3 Distribusi APK"),
                createParagraph("6. Troubleshooting"),
                createParagraph("7. Referensi & Kontak"),
                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 1: PENDAHULUAN ============
                createHeading("1. PENDAHULUAN", 1),

                createHeading("1.1 Tentang Dokumen Ini", 2),
                createParagraph(
                    "Dokumen ini merupakan panduan instalasi lengkap untuk aplikasi Bola DuWit. Dokumen ini ditujukan untuk pengguna akhir yang ingin menginstal aplikasi di perangkat Android, developer yang ingin mengembangkan aplikasi, dan administrator yang akan melakukan deployment backend."
                ),

                createHeading("1.2 Lingkup Instalasi", 2),
                createParagraph("Instalasi aplikasi Bola DuWit mencakup tiga bagian utama:"),
                createBullet("Instalasi End User - Pemasangan aplikasi Android untuk pengguna umum"),
                createBullet("Instalasi Developer - Setup environment pengembangan Flutter"),
                createBullet("Deployment Backend - Pemasangan server Laravel dan database"),

                createHeading("1.3 Persyaratan Sistem", 2),
                createParagraph("Persyaratan untuk Pengguna (Android):", { bold: true }),
                createTable(
                    ["Komponen", "Spesifikasi Minimum"],
                    [
                        ["Platform", "Android 5.0 (Lollipop) API 21 atau lebih baru"],
                        ["RAM", "2 GB"],
                        ["Penyimpanan", "100 MB ruang kosong"],
                        ["Lainnya", "GPS, Koneksi Internet"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),
                createParagraph("Persyaratan untuk Developer:", { bold: true }),
                createTable(
                    ["Komponen", "Spesifikasi"],
                    [
                        ["Flutter SDK", "3.0.0 atau lebih baru"],
                        ["Dart SDK", "3.0.0 atau lebih baru"],
                        ["Android Studio", "2022.x atau lebih baru"],
                        ["Java JDK", "11 atau 17"],
                        ["Git", "2.x"],
                        ["RAM", "8 GB (disarankan 16 GB)"],
                        ["Storage", "10 GB ruang kosong"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),
                createParagraph("Persyaratan untuk Server Backend:", { bold: true }),
                createTable(
                    ["Komponen", "Spesifikasi"],
                    [
                        ["Tipe", "Shared Hosting / VPS"],
                        ["OS", "Linux (Ubuntu/CentOS)"],
                        ["PHP", "8.1 atau lebih baru"],
                        ["MySQL", "8.0 atau lebih baru"],
                        ["Composer", "2.x"],
                        ["Storage", "10 GB"],
                        ["SSL", "Let's Encrypt / SSL Certificate"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 2: INSTALASI END USER ============
                createHeading("2. INSTALASI UNTUK PENGGUNA (END USER)", 1),

                createHeading("2.1 Instalasi Aplikasi Android", 2),
                createParagraph("Metode 1: Melalui Google Play Store (Jika tersedia)", { bold: true }),
                createBullet("Buka Google Play Store di perangkat Android"),
                createBullet('Cari "Bola DuWit" di kolom pencarian'),
                createBullet("Klik tombol Install"),
                createBullet("Tunggu proses unduh dan instalasi selesai"),
                createBullet("Klik Open untuk membuka aplikasi"),

                new Paragraph({ spacing: { after: 100 } }),
                createParagraph("Metode 2: Instalasi Manual (APK)", { bold: true }),
                createBullet("Unduh file APK dari sumber resmi yang disediakan"),
                createBullet("Buka Settings > Security di perangkat Android"),
                createBullet('Aktifkan "Unknown Sources" atau "Install unknown apps"'),
                createBullet("Buka File Manager dan navigate ke lokasi file APK"),
                createBullet("Klik file APK untuk memulai instalasi"),
                createBullet("Klik Install pada dialog konfirmasi"),
                createBullet("Tunggu proses instalasi selesai"),

                createNote(
                    'Untuk Android 8.0 ke atas, Anda perlu memberikan izin "Install unknown apps" untuk aplikasi File Manager yang digunakan.',
                    "info"
                ),

                createHeading("2.2 Pengaturan Awal", 2),
                createParagraph("Setelah aplikasi terinstal, lakukan pengaturan awal:"),
                createBullet("Buka aplikasi Bola DuWit"),
                createBullet("Berikan izin yang diminta:"),
                createBullet("Lokasi - Untuk fitur peta dan lokasi toko", 1),
                createBullet("Kamera - Untuk upload foto produk (UMKM)", 1),
                createBullet("Storage - Untuk menyimpan file gambar", 1),
                createBullet("Pastikan koneksi internet tersedia"),
                createBullet("Buat akun baru atau login dengan akun yang sudah ada"),

                createHeading("2.3 Verifikasi Instalasi", 2),
                createParagraph("Pastikan instalasi berhasil dengan mengecek:"),
                createBullet("Aplikasi dapat dibuka tanpa error"),
                createBullet("Halaman splash screen muncul dengan logo Bola DuWit"),
                createBullet("Halaman login/register dapat diakses"),
                createBullet("Produk dapat ditampilkan di halaman beranda"),
                createBullet("Peta dapat menampilkan lokasi toko"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 3: INSTALASI DEVELOPER ============
                createHeading("3. INSTALASI UNTUK DEVELOPER", 1),

                createHeading("3.1 Persiapan Environment", 2),
                createParagraph("Step 1: Install Flutter SDK", { bold: true }),
                createBullet("Download Flutter SDK dari flutter.dev"),
                createBullet("Extract ke folder yang diinginkan (contoh: C:\\flutter)"),
                createBullet("Tambahkan path Flutter ke Environment Variables:"),
                ...createCodeBlock([
                    "# Windows (PowerShell)",
                    '$env:Path += ";C:\\flutter\\bin"',
                    "",
                    "# Atau tambahkan permanent di System Environment Variables",
                ]),

                createParagraph("Step 2: Install Android Studio", { bold: true }),
                createBullet("Download dan install Android Studio dari developer.android.com"),
                createBullet("Install Android SDK melalui SDK Manager"),
                createBullet("Install Android Emulator atau gunakan perangkat fisik"),
                createBullet("Accept Android licenses:"),
                ...createCodeBlock(["flutter doctor --android-licenses"]),

                createParagraph("Step 3: Verifikasi Instalasi Flutter", { bold: true }),
                ...createCodeBlock([
                    "flutter doctor",
                    "",
                    "# Output yang diharapkan:",
                    "[✓] Flutter (Channel stable, 3.x.x)",
                    "[✓] Android toolchain",
                    "[✓] Android Studio",
                    "[✓] Connected device",
                ]),

                createHeading("3.2 Clone Repository", 2),
                createParagraph("Clone project dari repository:"),
                ...createCodeBlock([
                    "# Clone repository",
                    "git clone https://github.com/username/bola-duwit.git",
                    "",
                    "# Masuk ke direktori project",
                    "cd bola-duwit",
                ]),

                createHeading("3.3 Instalasi Dependencies", 2),
                createParagraph("Install semua package yang dibutuhkan:"),
                ...createCodeBlock([
                    "# Install Flutter dependencies",
                    "flutter pub get",
                    "",
                    "# Verifikasi dependencies",
                    "flutter pub outdated",
                ]),

                createParagraph("Dependencies utama yang akan diinstall:", { bold: true }),
                createTable(
                    ["Package", "Versi", "Fungsi"],
                    [
                        ["get", "^4.6.6", "State management & routing"],
                        ["http", "^1.2.1", "HTTP client"],
                        ["get_storage", "^2.1.1", "Local storage"],
                        ["google_fonts", "^6.2.1", "Custom fonts"],
                        ["image_picker", "^1.1.2", "Image picker"],
                        ["cached_network_image", "^3.3.0", "Image caching"],
                        ["flutter_map", "^6.0.0", "Map widget"],
                        ["geolocator", "^10.1.0", "GPS location"],
                        ["webview_flutter", "^4.13.0", "WebView untuk payment"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("3.4 Konfigurasi API", 2),
                createParagraph("Edit file konfigurasi API untuk mengarahkan ke server:"),
                ...createCodeBlock([
                    "// lib/app/data/providers/api_provider.dart",
                    "",
                    "class ApiProvider extends GetConnect {",
                    "  // Development",
                    "  static const String baseUrl = 'http://localhost:8000/api';",
                    "",
                    "  // Production",
                    "  // static const String baseUrl = 'https://bola-duwit.my.id/api';",
                    "}",
                ]),

                createNote(
                    "Pastikan mengganti baseUrl ke URL production saat build release APK.",
                    "warning"
                ),

                createHeading("3.5 Menjalankan Aplikasi", 2),
                createParagraph("Jalankan aplikasi di emulator atau device:"),
                ...createCodeBlock([
                    "# Cek device yang tersedia",
                    "flutter devices",
                    "",
                    "# Jalankan di default device",
                    "flutter run",
                    "",
                    "# Jalankan di device spesifik",
                    "flutter run -d <device_id>",
                    "",
                    "# Jalankan dengan hot reload",
                    "flutter run --hot",
                ]),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 4: DEPLOYMENT BACKEND ============
                createHeading("4. DEPLOYMENT BACKEND (LARAVEL)", 1),

                createHeading("4.1 Spesifikasi Server", 2),
                createTable(
                    ["Komponen", "Spesifikasi"],
                    [
                        ["Tipe", "Shared Hosting / VPS"],
                        ["OS", "Linux"],
                        ["PHP", "8.1+"],
                        ["MySQL", "8.0"],
                        ["Storage", "10 GB"],
                        ["Domain", "bola-duwit.my.id"],
                        ["SSL", "Let's Encrypt"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("4.2 Upload Source Code", 2),
                createParagraph("Method 1: Git Clone"),
                ...createCodeBlock([
                    "# SSH ke server",
                    "ssh user@server",
                    "",
                    "# Clone repository",
                    "git clone https://github.com/username/bola-duwit-api.git",
                    "",
                    "# Masuk ke direktori",
                    "cd bola-duwit-api",
                ]),

                createParagraph("Method 2: FTP Upload"),
                createBullet("Compress folder project menjadi ZIP"),
                createBullet("Upload via FTP client (FileZilla)"),
                createBullet("Extract di server melalui File Manager hosting"),

                createHeading("4.3 Konfigurasi Environment", 2),
                createParagraph("Install dependencies dan konfigurasi:"),
                ...createCodeBlock([
                    "# Install Composer dependencies",
                    "composer install --optimize-autoloader --no-dev",
                    "",
                    "# Copy environment file",
                    "cp .env.example .env",
                    "",
                    "# Generate application key",
                    "php artisan key:generate",
                    "",
                    "# Create storage symbolic link",
                    "php artisan storage:link",
                    "",
                    "# Set permissions",
                    "chmod -R 775 storage bootstrap/cache",
                ]),

                createHeading("4.4 Konfigurasi Database", 2),
                createParagraph("Edit file .env:"),
                ...createCodeBlock([
                    "APP_NAME=BolaDuWit",
                    "APP_ENV=production",
                    "APP_DEBUG=false",
                    "APP_URL=https://bola-duwit.my.id",
                    "",
                    "DB_CONNECTION=mysql",
                    "DB_HOST=localhost",
                    "DB_PORT=3306",
                    "DB_DATABASE=bola_duwit",
                    "DB_USERNAME=your_username",
                    "DB_PASSWORD=your_password",
                ]),

                createParagraph("Jalankan migrasi database:"),
                ...createCodeBlock([
                    "# Migrasi dan seed database",
                    "php artisan migrate --seed",
                    "",
                    "# Optimisasi untuk production",
                    "php artisan config:cache",
                    "php artisan route:cache",
                    "php artisan view:cache",
                ]),

                createHeading("4.5 Konfigurasi Layanan Eksternal", 2),
                createParagraph("Midtrans Payment Gateway:", { bold: true }),
                ...createCodeBlock([
                    "MIDTRANS_SERVER_KEY=SB-Mid-server-xxxxx",
                    "MIDTRANS_CLIENT_KEY=SB-Mid-client-xxxxx",
                    "MIDTRANS_IS_PRODUCTION=false",
                    "MIDTRANS_IS_SANITIZED=true",
                    "MIDTRANS_IS_3DS=true",
                ]),

                createParagraph("SMTP Email:", { bold: true }),
                ...createCodeBlock([
                    "MAIL_MAILER=smtp",
                    "MAIL_HOST=smtp.gmail.com",
                    "MAIL_PORT=587",
                    "MAIL_USERNAME=your_email@gmail.com",
                    "MAIL_PASSWORD=your_app_password",
                    "MAIL_ENCRYPTION=tls",
                ]),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 5: BUILD & RELEASE APK ============
                createHeading("5. BUILD & RELEASE APK", 1),

                createHeading("5.1 Persiapan Release", 2),
                createParagraph("Sebelum build release, pastikan:"),
                createBullet("API baseUrl sudah mengarah ke URL production"),
                createBullet("App version sudah diupdate di pubspec.yaml"),
                createBullet("Keystore sudah disiapkan untuk signing"),

                createParagraph("Buat keystore untuk signing:"),
                ...createCodeBlock([
                    "keytool -genkey -v -keystore upload-keystore.jks \\",
                    "  -keyalg RSA -keysize 2048 -validity 10000 \\",
                    "  -alias upload",
                ]),

                createParagraph("Buat file key.properties di folder android:"),
                ...createCodeBlock([
                    "storePassword=<password>",
                    "keyPassword=<password>",
                    "keyAlias=upload",
                    "storeFile=../upload-keystore.jks",
                ]),

                createHeading("5.2 Build APK", 2),
                createParagraph("Build APK release:"),
                ...createCodeBlock([
                    "# Build APK release",
                    "flutter build apk --release",
                    "",
                    "# Build APK split per ABI (ukuran lebih kecil)",
                    "flutter build apk --split-per-abi",
                    "",
                    "# Lokasi output",
                    "# build/app/outputs/flutter-apk/app-release.apk",
                ]),

                createHeading("5.3 Distribusi APK", 2),
                createParagraph("Opsi distribusi APK:"),
                createBullet("Google Play Store - Upload ke Play Console"),
                createBullet("Direct Download - Upload ke Google Drive/server"),
                createBullet("Firebase App Distribution - Untuk beta testing"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 6: TROUBLESHOOTING ============
                createHeading("6. TROUBLESHOOTING", 1),

                createHeading("6.1 Masalah Instalasi End User", 2),
                createTable(
                    ["Masalah", "Solusi"],
                    [
                        [
                            "App not installed",
                            "Pastikan storage cukup dan Unknown Sources aktif",
                        ],
                        [
                            "Parse error",
                            "Download ulang APK, mungkin file corrupt",
                        ],
                        [
                            "App stops/crash",
                            "Pastikan Android version compatible (min API 21)",
                        ],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("6.2 Masalah Development", 2),
                createTable(
                    ["Masalah", "Solusi"],
                    [
                        [
                            "flutter pub get failed",
                            "Cek koneksi internet, run flutter clean",
                        ],
                        [
                            "Gradle build failed",
                            "Update Gradle version, check Android SDK",
                        ],
                        [
                            "Device not found",
                            "Enable USB debugging, install drivers",
                        ],
                        [
                            "API connection error",
                            "Cek baseUrl dan CORS config di backend",
                        ],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("6.3 Masalah Deployment Backend", 2),
                createTable(
                    ["Masalah", "Solusi"],
                    [
                        [
                            "500 Internal Server Error",
                            "Cek storage/logs/laravel.log",
                        ],
                        [
                            "CORS Error",
                            "Pastikan config/cors.php sudah benar",
                        ],
                        [
                            "Upload failed",
                            "Cek permission folder storage (775)",
                        ],
                        [
                            "Database connection error",
                            "Cek kredensial di file .env",
                        ],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),
                createParagraph("Command untuk troubleshooting Laravel:"),
                ...createCodeBlock([
                    "# Clear semua cache",
                    "php artisan optimize:clear",
                    "",
                    "# Rebuild cache",
                    "php artisan optimize",
                    "",
                    "# Check logs",
                    "tail -f storage/logs/laravel.log",
                ]),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 7: REFERENSI & KONTAK ============
                createHeading("7. REFERENSI & KONTAK", 1),

                createHeading("7.1 Dokumentasi Resmi", 2),
                createBullet("Flutter: https://docs.flutter.dev"),
                createBullet("Laravel: https://laravel.com/docs"),
                createBullet("GetX: https://pub.dev/packages/get"),
                createBullet("Midtrans: https://docs.midtrans.com"),

                createHeading("7.2 Repository Project", 2),
                createBullet("Frontend (Flutter): https://github.com/username/bola-duwit"),
                createBullet("Backend (Laravel): https://github.com/username/bola-duwit-api"),
                createBullet("Documentation: https://github.com/username/bola-duwit/docs"),

                createHeading("7.3 Kontak Support", 2),
                createTable(
                    ["Role", "Kontak"],
                    [
                        ["Developer", "developer@bola-duwit.my.id"],
                        ["Technical Support", "support@bola-duwit.my.id"],
                        ["Website", "https://bola-duwit.my.id"],
                    ]
                ),

                new Paragraph({ spacing: { after: 400 } }),

                // ============ CHECKLIST ============
                createHeading("CHECKLIST INSTALASI", 1),

                createParagraph("End User:", { bold: true }),
                createBullet("☐ APK terunduh dari sumber resmi"),
                createBullet("☐ Unknown Sources diaktifkan"),
                createBullet("☐ Instalasi berhasil tanpa error"),
                createBullet("☐ Izin aplikasi diberikan"),
                createBullet("☐ Registrasi/Login berhasil"),

                createParagraph("Developer:", { bold: true }),
                createBullet("☐ Flutter SDK terinstall"),
                createBullet("☐ Android Studio terinstall"),
                createBullet("☐ flutter doctor tidak ada error"),
                createBullet("☐ Repository ter-clone"),
                createBullet("☐ Dependencies terinstall"),
                createBullet("☐ Aplikasi berjalan di emulator/device"),

                createParagraph("Backend:", { bold: true }),
                createBullet("☐ Server memenuhi spesifikasi"),
                createBullet("☐ Source code ter-upload"),
                createBullet("☐ Composer dependencies terinstall"),
                createBullet("☐ Environment terkonfigurasi"),
                createBullet("☐ Database termigrasi"),
                createBullet("☐ Storage link terbuat"),
                createBullet("☐ SSL certificate aktif"),
                createBullet("☐ API endpoint bisa diakses"),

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
    fs.writeFileSync("docs/Installation_Manual_Bola_DuWit.docx", buffer);
    console.log("✅ Document created successfully: docs/Installation_Manual_Bola_DuWit.docx");
});
