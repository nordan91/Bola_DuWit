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
const PRIMARY_COLOR = "1E3A8A";
const SECONDARY_COLOR = "3B82F6";
const ACCENT_COLOR = "10B981";
const WARNING_COLOR = "F59E0B";
const SUCCESS_COLOR = "22C55E";
const DANGER_COLOR = "EF4444";

// Helper functions
function createHeading(text, level) {
    const headingLevel =
        level === 1 ? HeadingLevel.HEADING_1 : level === 2 ? HeadingLevel.HEADING_2 : HeadingLevel.HEADING_3;
    return new Paragraph({
        children: [new TextRun({ text, bold: true, color: PRIMARY_COLOR })],
        heading: headingLevel,
        spacing: { before: level === 1 ? 400 : 300, after: 200 },
    });
}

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

function createBullet(text, level = 0) {
    return new Paragraph({
        children: [new TextRun({ text, size: 24 })],
        bullet: { level },
        spacing: { after: 80 },
    });
}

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
                            children: [new Paragraph({ children: [new TextRun({ text: cell, size: 22 })] })],
                            shading: { fill: index % 2 === 0 ? "FFFFFF" : "F3F4F6", type: ShadingType.SOLID },
                        })
                ),
            })
    );

    return new Table({
        rows: [headerRow, ...dataRows],
        width: { size: 100, type: WidthType.PERCENTAGE },
    });
}

function createHighlight(text, type = "info") {
    const colors = { info: ACCENT_COLOR, warning: WARNING_COLOR, success: SUCCESS_COLOR, danger: DANGER_COLOR };
    const icons = { info: "💡 ", warning: "⚠️ ", success: "✅ ", danger: "❌ " };
    return new Paragraph({
        children: [
            new TextRun({ text: icons[type], size: 24 }),
            new TextRun({ text, size: 22, bold: true, color: colors[type] }),
        ],
        spacing: { before: 100, after: 100 },
        border: { left: { style: BorderStyle.SINGLE, size: 12, color: colors[type] } },
        indent: { left: 200 },
    });
}

// Create the document
const doc = new Document({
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
                            children: [new TextRun({ text: "Lessons Learned - Bola DuWit", size: 20, color: "666666", italics: true })],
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
                    children: [new TextRun({ text: "LESSONS LEARNED", bold: true, size: 72, color: PRIMARY_COLOR })],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 200 },
                }),
                new Paragraph({
                    children: [new TextRun({ text: "BOLA DUWIT", bold: true, size: 56, color: SECONDARY_COLOR })],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 400 },
                }),
                new Paragraph({
                    children: [new TextRun({ text: "Aplikasi Marketplace Produk Olahraga", size: 32, color: "4B5563" })],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [new TextRun({ text: "UMKM Desa Witu", size: 32, color: "4B5563" })],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 800 },
                }),
                new Paragraph({ spacing: { after: 800 } }),
                new Paragraph({
                    children: [new TextRun({ text: "Universitas Gunadarma", size: 28, color: "6B7280" })],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [new TextRun({ text: "Januari 2025", size: 28, color: "6B7280" })],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({ children: [new PageBreak()] }),

                // ============ DAFTAR ISI ============
                createHeading("DAFTAR ISI", 1),
                new Paragraph({ spacing: { after: 200 } }),
                createParagraph("1. Pendahuluan"),
                createParagraph("2. Ringkasan Proyek"),
                createParagraph("3. Tantangan dan Solusi"),
                createParagraph("   3.1 Tantangan Teknis"),
                createParagraph("   3.2 Tantangan Non-Teknis"),
                createParagraph("4. Apa yang Berjalan Baik"),
                createParagraph("5. Apa yang Perlu Diperbaiki"),
                createParagraph("6. Pengetahuan Teknis yang Diperoleh"),
                createParagraph("7. Rekomendasi untuk Pengembangan Selanjutnya"),
                createParagraph("8. Kesimpulan"),
                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 1: PENDAHULUAN ============
                createHeading("1. PENDAHULUAN", 1),
                createParagraph(
                    "Dokumen Lessons Learned ini disusun sebagai refleksi dan dokumentasi atas pengalaman yang diperoleh selama proses pengembangan aplikasi Bola DuWit. Dokumen ini mencakup berbagai tantangan yang dihadapi, solusi yang diterapkan, serta pembelajaran yang dapat diambil untuk proyek-proyek di masa depan."
                ),
                createParagraph(
                    "Tujuan dari dokumen ini adalah untuk memberikan insight berharga bagi developer, tim pengembang, dan pemangku kepentingan lainnya mengenai best practices dan lesson learned dari pengembangan aplikasi marketplace berbasis mobile."
                ),

                // ============ BAB 2: RINGKASAN PROYEK ============
                createHeading("2. RINGKASAN PROYEK", 1),
                createTable(
                    ["Aspek", "Detail"],
                    [
                        ["Nama Proyek", "Bola DuWit - Marketplace UMKM Desa Witu"],
                        ["Jenis Aplikasi", "Mobile Application (Android)"],
                        ["Teknologi Frontend", "Flutter 3.x dengan GetX State Management"],
                        ["Teknologi Backend", "Laravel 10.x dengan MySQL"],
                        ["Payment Gateway", "Midtrans"],
                        ["Durasi Pengembangan", "± 4-6 bulan"],
                        ["Tim", "Individual / Tim Kecil"],
                        ["Status", "Live Production"],
                    ]
                ),
                new Paragraph({ spacing: { after: 200 } }),

                createParagraph("Fitur Utama yang Dikembangkan:", { bold: true }),
                createBullet("Sistem autentikasi (registrasi, login, reset password)"),
                createBullet("Manajemen profil toko UMKM dengan verifikasi KTP"),
                createBullet("Katalog produk dengan pencarian dan filter"),
                createBullet("Keranjang belanja dan proses checkout"),
                createBullet("Integrasi pembayaran Midtrans"),
                createBullet("Peta lokasi UMKM menggunakan OpenStreetMap"),
                createBullet("Sistem favorit produk"),
                createBullet("Manajemen transaksi dan status pesanan"),
                createBullet("Chatbot bantuan"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 3: TANTANGAN DAN SOLUSI ============
                createHeading("3. TANTANGAN DAN SOLUSI", 1),

                createHeading("3.1 Tantangan Teknis", 2),

                // Challenge 1
                createHighlight("Integrasi Payment Gateway Midtrans", "warning"),
                createParagraph("Tantangan:", { bold: true }),
                createBullet("Kompleksitas integrasi dengan sistem pembayaran pihak ketiga"),
                createBullet("Handling callback/webhook dari Midtrans"),
                createBullet("Sinkronisasi status pembayaran real-time"),
                createParagraph("Solusi yang Diterapkan:", { bold: true }),
                createBullet("Menggunakan WebView untuk menampilkan halaman pembayaran Midtrans"),
                createBullet("Implementasi webhook endpoint di backend untuk menerima notifikasi"),
                createBullet("Menambahkan mekanisme polling status sebagai fallback"),
                createHighlight("Hasil: Pembayaran berhasil diintegrasikan dengan baik", "success"),

                new Paragraph({ spacing: { after: 150 } }),

                // Challenge 2
                createHighlight("State Management dan Sinkronisasi Data", "warning"),
                createParagraph("Tantangan:", { bold: true }),
                createBullet("Menjaga konsistensi data antara halaman yang berbeda"),
                createBullet("Update real-time pada status favorit dan keranjang"),
                createBullet("Menghindari excessive API calls"),
                createParagraph("Solusi yang Diterapkan:", { bold: true }),
                createBullet("Menggunakan GetX reactive state management"),
                createBullet("Implementasi observer pattern untuk update lintas controller"),
                createBullet("Caching data lokal dengan GetStorage"),
                createHighlight("Hasil: Data tersinkronisasi dengan baik antar halaman", "success"),

                new Paragraph({ spacing: { after: 150 } }),

                // Challenge 3
                createHighlight("Implementasi Peta dan Geolokasi", "warning"),
                createParagraph("Tantangan:", { bold: true }),
                createBullet("Akurasi lokasi GPS yang bervariasi"),
                createBullet("Performa peta dengan banyak marker"),
                createBullet("Handling permission lokasi di berbagai versi Android"),
                createParagraph("Solusi yang Diterapkan:", { bold: true }),
                createBullet("Menggunakan flutter_map dengan OpenStreetMap (gratis tanpa API key)"),
                createBullet("Implementasi location picker untuk pemilihan lokasi manual"),
                createBullet("Graceful handling ketika GPS tidak tersedia"),
                createHighlight("Hasil: Fitur peta berjalan lancar dengan performa baik", "success"),

                new Paragraph({ spacing: { after: 150 } }),

                // Challenge 4
                createHighlight("Upload dan Manajemen Gambar", "warning"),
                createParagraph("Tantangan:", { bold: true }),
                createBullet("Ukuran file gambar yang besar"),
                createBullet("Loading gambar yang lambat"),
                createBullet("Validasi dan kompresi gambar"),
                createParagraph("Solusi yang Diterapkan:", { bold: true }),
                createBullet("Menggunakan image_picker dengan opsi kompresi"),
                createBullet("Implementasi cached_network_image untuk caching"),
                createBullet("Validasi ukuran file di frontend dan backend"),
                createHighlight("Hasil: Gambar ter-load dengan cepat dan efisien", "success"),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("3.2 Tantangan Non-Teknis", 2),

                createTable(
                    ["Tantangan", "Dampak", "Solusi"],
                    [
                        ["Requirement yang berubah", "Refactoring code berulang", "Dokumentasi requirement yang jelas dan sign-off"],
                        ["Keterbatasan waktu", "Fitur tidak lengkap", "Prioritisasi fitur dengan MoSCoW method"],
                        ["Testing di berbagai device", "Bug spesifik device", "Testing di emulator dan device fisik"],
                        ["Deployment pertama kali", "Error konfigurasi server", "Dokumentasi step-by-step deployment"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 4: APA YANG BERJALAN BAIK ============
                createHeading("4. APA YANG BERJALAN BAIK", 1),

                createHighlight("Pemilihan Teknologi yang Tepat", "success"),
                createBullet("Flutter memungkinkan pengembangan yang cepat dengan hot reload"),
                createBullet("GetX menyederhanakan state management, routing, dan dependency injection"),
                createBullet("Laravel menyediakan struktur backend yang robust dan aman"),
                createBullet("Kombinasi tech stack ini sangat produktif untuk solo/tim kecil"),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("Arsitektur Modular", "success"),
                createBullet("Struktur folder yang terorganisir (modules pattern)"),
                createBullet("Separation of concerns yang jelas (MVC/MVVM)"),
                createBullet("Reusable widgets dan components"),
                createBullet("Mudah untuk maintenance dan scaling"),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("Dokumentasi API yang Lengkap", "success"),
                createBullet("Dokumentasi API tersedia untuk setiap role (Public, Guest, UMKM, Admin)"),
                createBullet("Response format yang konsisten"),
                createBullet("Error handling yang informatif"),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("UI/UX yang User-Friendly", "success"),
                createBullet("Desain modern dengan Google Fonts"),
                createBullet("Navigasi yang intuitif"),
                createBullet("Feedback visual yang jelas (loading, success, error states)"),
                createBullet("Responsive layout untuk berbagai ukuran layar"),

                // ============ BAB 5: APA YANG PERLU DIPERBAIKI ============
                createHeading("5. APA YANG PERLU DIPERBAIKI", 1),

                createHighlight("Testing Coverage Masih Rendah", "danger"),
                createBullet("Unit test belum diimplementasikan secara menyeluruh"),
                createBullet("Integration test dan E2E test belum ada"),
                createParagraph("Rekomendasi: Implementasikan TDD (Test-Driven Development) untuk fitur baru", { italics: true }),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("Error Handling Perlu Ditingkatkan", "danger"),
                createBullet("Beberapa edge case belum ter-handle dengan baik"),
                createBullet("Offline mode belum didukung sepenuhnya"),
                createParagraph("Rekomendasi: Implementasi global error handler dan offline-first approach", { italics: true }),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("Performance Optimization", "danger"),
                createBullet("Lazy loading untuk daftar produk belum optimal"),
                createBullet("Memory management perlu ditingkatkan"),
                createParagraph("Rekomendasi: Profiling dengan Flutter DevTools dan optimasi", { italics: true }),

                new Paragraph({ spacing: { after: 100 } }),

                createHighlight("Security Hardening", "danger"),
                createBullet("API rate limiting belum diimplementasikan"),
                createBullet("Input validation perlu diperkuat"),
                createParagraph("Rekomendasi: Security audit dan implementasi best practices", { italics: true }),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 6: PENGETAHUAN TEKNIS ============
                createHeading("6. PENGETAHUAN TEKNIS YANG DIPEROLEH", 1),

                createHeading("6.1 Flutter & Dart", 2),
                createBullet("Memahami widget lifecycle dan state management"),
                createBullet("Penggunaan async/await dan Future untuk operasi asinkron"),
                createBullet("Custom widgets dan reusable components"),
                createBullet("Platform-specific code handling"),
                createBullet("Build dan release APK dengan proper signing"),

                createHeading("6.2 GetX Framework", 2),
                createBullet("Reactive state management dengan Rx variables"),
                createBullet("Route management dan navigation"),
                createBullet("Dependency injection dengan Get.put() dan Get.find()"),
                createBullet("GetConnect untuk HTTP requests"),
                createBullet("GetStorage untuk persistent local storage"),

                createHeading("6.3 Laravel Backend", 2),
                createBullet("RESTful API development"),
                createBullet("Authentication dengan Laravel Sanctum"),
                createBullet("Eloquent ORM dan database relationships"),
                createBullet("File storage dan image handling"),
                createBullet("Webhook handling untuk payment gateway"),

                createHeading("6.4 DevOps & Deployment", 2),
                createBullet("Server configuration untuk production"),
                createBullet("SSL/HTTPS setup dengan Let's Encrypt"),
                createBullet("CI/CD concepts"),
                createBullet("Database migration dan seeding"),
                createBullet("Log monitoring dan debugging production issues"),

                // ============ BAB 7: REKOMENDASI ============
                createHeading("7. REKOMENDASI UNTUK PENGEMBANGAN SELANJUTNYA", 1),

                createHeading("7.1 Fitur yang Bisa Ditambahkan", 2),
                createTable(
                    ["Fitur", "Prioritas", "Kompleksitas"],
                    [
                        ["Push Notification", "Tinggi", "Medium"],
                        ["Rating & Review Produk", "Tinggi", "Low"],
                        ["Chat Langsung dengan Penjual", "Medium", "High"],
                        ["Wishlist Sharing", "Low", "Low"],
                        ["Multi-Language Support", "Low", "Medium"],
                        ["Dark Mode", "Low", "Low"],
                        ["Analytics Dashboard UMKM", "Medium", "Medium"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("7.2 Improvement Teknis", 2),
                createBullet("Implementasi unit testing dan integration testing"),
                createBullet("Setup CI/CD pipeline dengan GitHub Actions"),
                createBullet("Implementasi caching layer (Redis) di backend"),
                createBullet("Optimasi database queries dengan indexing"),
                createBullet("Implementasi rate limiting dan security headers"),
                createBullet("Monitoring dengan tools seperti Sentry atau Firebase Crashlytics"),

                createHeading("7.3 Best Practices yang Harus Dipertahankan", 2),
                createBullet("Konsistensi dalam coding style dan naming conventions"),
                createBullet("Dokumentasi code dengan comments yang jelas"),
                createBullet("Git workflow yang terstruktur (feature branches, PR review)"),
                createBullet("Regular backup database"),
                createBullet("Pemisahan environment (development, staging, production)"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 8: KESIMPULAN ============
                createHeading("8. KESIMPULAN", 1),

                createParagraph(
                    "Pengembangan aplikasi Bola DuWit memberikan banyak pembelajaran berharga dalam membangun aplikasi marketplace dari awal hingga deployment. Meskipun terdapat berbagai tantangan teknis dan non-teknis, proyek ini berhasil diselesaikan dengan fitur-fitur utama yang berfungsi dengan baik."
                ),

                createParagraph("Poin-poin Kunci:", { bold: true }),
                createBullet("Pemilihan tech stack (Flutter + Laravel) terbukti efektif untuk pengembangan cepat"),
                createBullet("Arsitektur modular memudahkan maintenance dan pengembangan fitur baru"),
                createBullet("Integrasi payment gateway memerlukan perhatian khusus pada security dan error handling"),
                createBullet("Dokumentasi yang baik sangat penting untuk onboarding dan maintenance"),
                createBullet("Testing dan security perlu menjadi fokus utama di iterasi selanjutnya"),

                new Paragraph({ spacing: { after: 200 } }),

                createParagraph(
                    "Secara keseluruhan, proyek Bola DuWit telah mencapai tujuan utamanya yaitu menyediakan platform digital bagi UMKM Desa Witu untuk memasarkan produk olahraga mereka secara online. Pembelajaran dari proyek ini akan sangat bermanfaat untuk pengembangan proyek-proyek serupa di masa depan."
                ),

                new Paragraph({ spacing: { after: 400 } }),

                // Closing
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "\"Setiap tantangan adalah kesempatan untuk belajar dan berkembang.\"",
                            size: 26,
                            italics: true,
                            color: PRIMARY_COLOR,
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                    spacing: { before: 200 },
                }),

                new Paragraph({ spacing: { after: 400 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Dokumen ini merupakan bagian dari dokumentasi proyek Bola DuWit.",
                            size: 20,
                            italics: true,
                            color: "9CA3AF",
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [
                        new TextRun({ text: "Terakhir diperbarui: Januari 2025", size: 20, italics: true, color: "9CA3AF" }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
            ],
        },
    ],
});

// Generate and save the document
Packer.toBuffer(doc).then((buffer) => {
    fs.writeFileSync("docs/Lessons_Learned_Bola_DuWit.docx", buffer);
    console.log("✅ Document created successfully: docs/Lessons_Learned_Bola_DuWit.docx");
});
