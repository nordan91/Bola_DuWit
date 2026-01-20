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
const GRAY_COLOR = "6B7280";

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

function createStatusBadge(status) {
    const colors = {
        "Tidak Diimplementasi": DANGER_COLOR,
        "Diimplementasi Sebagian": WARNING_COLOR,
        "Diimplementasi Penuh": SUCCESS_COLOR,
        "Alternatif Diterapkan": SECONDARY_COLOR,
        Ditunda: GRAY_COLOR,
    };
    return new Paragraph({
        children: [
            new TextRun({
                text: `[${status}]`,
                bold: true,
                color: colors[status] || GRAY_COLOR,
                size: 22,
            }),
        ],
        spacing: { after: 80 },
    });
}

function createNote(text, type = "info") {
    const colors = { info: ACCENT_COLOR, warning: WARNING_COLOR, important: PRIMARY_COLOR };
    const icons = { info: "📝 ", warning: "⚠️ ", important: "❗ " };
    return new Paragraph({
        children: [
            new TextRun({ text: icons[type], size: 24 }),
            new TextRun({ text, italics: true, size: 22, color: colors[type] }),
        ],
        spacing: { before: 100, after: 150 },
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
                            children: [
                                new TextRun({ text: "Implementation Limitation - Bola DuWit", size: 20, color: "666666", italics: true }),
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
                    children: [new TextRun({ text: "IMPLEMENTATION", bold: true, size: 72, color: PRIMARY_COLOR })],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({
                    children: [new TextRun({ text: "LIMITATION", bold: true, size: 72, color: PRIMARY_COLOR })],
                    alignment: AlignmentType.CENTER,
                    spacing: { after: 400 },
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
                new Paragraph({ spacing: { after: 600 } }),
                new Paragraph({
                    children: [
                        new TextRun({
                            text: "Dokumen Perbedaan antara Desain dan Implementasi",
                            size: 26,
                            italics: true,
                            color: GRAY_COLOR,
                        }),
                    ],
                    alignment: AlignmentType.CENTER,
                }),
                new Paragraph({ spacing: { after: 400 } }),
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
                createParagraph("2. Ringkasan Perbandingan"),
                createParagraph("3. Fitur yang Tidak Diimplementasi"),
                createParagraph("4. Fitur yang Diimplementasi Sebagian"),
                createParagraph("5. Perubahan dari Desain Awal"),
                createParagraph("6. Keterbatasan Teknis"),
                createParagraph("7. Workaround dan Alternatif"),
                createParagraph("8. Rencana Pengembangan Masa Depan"),
                createParagraph("9. Kesimpulan"),
                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 1: PENDAHULUAN ============
                createHeading("1. PENDAHULUAN", 1),

                createHeading("1.1 Tujuan Dokumen", 2),
                createParagraph(
                    "Dokumen Implementation Limitation ini disusun untuk mendokumentasikan perbedaan antara desain awal (requirement specification) dengan implementasi akhir aplikasi Bola DuWit. Dokumen ini penting untuk memberikan transparansi kepada pemangku kepentingan mengenai apa yang sudah dan belum terimplementasi."
                ),

                createHeading("1.2 Latar Belakang", 2),
                createParagraph(
                    "Dalam proses pengembangan perangkat lunak, seringkali terdapat perbedaan antara rencana awal dengan hasil akhir. Hal ini dapat disebabkan oleh berbagai faktor seperti keterbatasan waktu, sumber daya, kompleksitas teknis yang tidak terduga, atau perubahan prioritas."
                ),

                createHeading("1.3 Referensi Dokumen", 2),
                createTable(
                    ["Dokumen", "Deskripsi"],
                    [
                        ["Spesifikasi Perangkat Lunak (SRS)", "Dokumen requirement awal"],
                        ["User Manual", "Panduan penggunaan aplikasi"],
                        ["Installation Manual", "Panduan instalasi"],
                        ["API Documentation", "Dokumentasi endpoint API"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 2: RINGKASAN PERBANDINGAN ============
                createHeading("2. RINGKASAN PERBANDINGAN", 1),

                createHeading("2.1 Statistik Implementasi", 2),
                createTable(
                    ["Kategori", "Jumlah", "Persentase"],
                    [
                        ["Fitur Diimplementasi Penuh", "22", "73%"],
                        ["Fitur Diimplementasi Sebagian", "5", "17%"],
                        ["Fitur Tidak Diimplementasi", "3", "10%"],
                        ["Total Fitur yang Direncanakan", "30", "100%"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("2.2 Status per Modul", 2),
                createTable(
                    ["Modul", "Status", "Catatan"],
                    [
                        ["Autentikasi", "✅ Lengkap", "Login, Register, Reset Password"],
                        ["Katalog Produk", "✅ Lengkap", "Browse, Search, Filter"],
                        ["Keranjang & Checkout", "✅ Lengkap", "Add, Edit, Remove, Checkout"],
                        ["Pembayaran", "✅ Lengkap", "COD dan Midtrans"],
                        ["Manajemen UMKM", "✅ Lengkap", "Profile, Products, Orders"],
                        ["Peta & Lokasi", "✅ Lengkap", "Map view, Location picker"],
                        ["Favorit", "✅ Lengkap", "Add/Remove favorites"],
                        ["Transaksi", "✅ Lengkap", "History, Status tracking"],
                        ["Notifikasi", "⚠️ Sebagian", "Hanya in-app notification"],
                        ["Admin Panel", "⚠️ Sebagian", "Basic functions only"],
                        ["Chat", "❌ Tidak Ada", "Ditunda ke fase berikutnya"],
                        ["Multi-bahasa", "❌ Tidak Ada", "Hanya Bahasa Indonesia"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 3: FITUR TIDAK DIIMPLEMENTASI ============
                createHeading("3. FITUR YANG TIDAK DIIMPLEMENTASI", 1),

                // Feature 1
                createHeading("3.1 Push Notification", 2),
                createStatusBadge("Tidak Diimplementasi"),
                createTable(
                    ["Aspek", "Detail"],
                    [
                        ["Desain Awal", "Notifikasi push untuk pesanan baru, status update, dan promo"],
                        ["Status Implementasi", "Tidak diimplementasi"],
                        ["Alasan", "Membutuhkan setup Firebase Cloud Messaging dan backend tambahan"],
                        ["Dampak", "Pengguna harus membuka aplikasi untuk cek update"],
                        ["Prioritas Pengembangan", "Tinggi - Direncanakan untuk versi 1.1"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 2
                createHeading("3.2 Fitur Chat Langsung", 2),
                createStatusBadge("Tidak Diimplementasi"),
                createTable(
                    ["Aspek", "Detail"],
                    [
                        ["Desain Awal", "Chat real-time antara pembeli dan penjual"],
                        ["Status Implementasi", "Tidak diimplementasi"],
                        ["Alasan", "Kompleksitas tinggi, butuh WebSocket dan infrastructure tambahan"],
                        ["Dampak", "Komunikasi dilakukan di luar aplikasi (WhatsApp, dll)"],
                        ["Prioritas Pengembangan", "Medium - Direncanakan untuk versi 1.2"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 3
                createHeading("3.3 Multi-Language Support", 2),
                createStatusBadge("Tidak Diimplementasi"),
                createTable(
                    ["Aspek", "Detail"],
                    [
                        ["Desain Awal", "Dukungan Bahasa Indonesia dan Bahasa Inggris"],
                        ["Status Implementasi", "Hanya Bahasa Indonesia"],
                        ["Alasan", "Target pasar lokal, tidak prioritas untuk MVP"],
                        ["Dampak", "Pengguna internasional tidak dapat menggunakan aplikasi dengan nyaman"],
                        ["Prioritas Pengembangan", "Rendah - Dipertimbangkan untuk masa depan"],
                    ]
                ),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 4: FITUR DIIMPLEMENTASI SEBAGIAN ============
                createHeading("4. FITUR YANG DIIMPLEMENTASI SEBAGIAN", 1),

                // Feature 1
                createHeading("4.1 Sistem Notifikasi", 2),
                createStatusBadge("Diimplementasi Sebagian"),
                createParagraph("Desain Awal:", { bold: true }),
                createBullet("Push notification untuk semua aktivitas"),
                createBullet("Email notification untuk transaksi penting"),
                createBullet("In-app notification dengan badge counter"),

                createParagraph("Implementasi Aktual:", { bold: true }),
                createBullet("✅ In-app notification (terbatas)"),
                createBullet("✅ Email untuk reset password"),
                createBullet("❌ Push notification"),
                createBullet("❌ Badge counter pada icon"),

                createNote("Email notification untuk transaksi dan promo akan ditambahkan di versi berikutnya", "info"),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 2
                createHeading("4.2 Admin Dashboard", 2),
                createStatusBadge("Diimplementasi Sebagian"),
                createParagraph("Desain Awal:", { bold: true }),
                createBullet("Dashboard statistik lengkap dengan grafik"),
                createBullet("Manajemen pengguna dengan filter dan search"),
                createBullet("Laporan keuangan dan export data"),
                createBullet("Sistem moderasi konten"),

                createParagraph("Implementasi Aktual:", { bold: true }),
                createBullet("✅ Verifikasi UMKM (approve/reject)"),
                createBullet("✅ Suspend/Unsuspend UMKM"),
                createBullet("✅ Lihat daftar transaksi"),
                createBullet("❌ Dashboard statistik visual"),
                createBullet("❌ Export laporan keuangan"),
                createBullet("❌ Moderasi konten produk"),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 3
                createHeading("4.3 Sistem Pembayaran", 2),
                createStatusBadge("Diimplementasi Sebagian"),
                createParagraph("Desain Awal:", { bold: true }),
                createBullet("COD (Cash on Delivery)"),
                createBullet("Midtrans (semua metode pembayaran)"),
                createBullet("E-Wallet langsung (GoPay, OVO, Dana)"),
                createBullet("Virtual Account semua bank"),

                createParagraph("Implementasi Aktual:", { bold: true }),
                createBullet("✅ COD"),
                createBullet("✅ Midtrans (mode Sandbox)"),
                createBullet("⚠️ E-Wallet dan VA tersedia melalui Midtrans (bukan integrasi langsung)"),

                createNote("Midtrans masih dalam mode Sandbox. Perlu upgrade ke Production untuk live payment.", "warning"),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 4
                createHeading("4.4 Sistem Rating & Review", 2),
                createStatusBadge("Diimplementasi Sebagian"),
                createParagraph("Desain Awal:", { bold: true }),
                createBullet("Rating bintang (1-5) untuk produk"),
                createBullet("Review text dengan foto"),
                createBullet("Balasan dari penjual"),
                createBullet("Filter review berdasarkan rating"),

                createParagraph("Implementasi Aktual:", { bold: true }),
                createBullet("⚠️ Struktur database sudah disiapkan"),
                createBullet("❌ UI untuk rating belum diimplementasikan"),
                createBullet("❌ Fitur review belum tersedia"),

                new Paragraph({ spacing: { after: 200 } }),

                // Feature 5
                createHeading("4.5 Reporting & Analytics UMKM", 2),
                createStatusBadge("Diimplementasi Sebagian"),
                createParagraph("Desain Awal:", { bold: true }),
                createBullet("Grafik penjualan harian/mingguan/bulanan"),
                createBullet("Produk terlaris dengan visualisasi"),
                createBullet("Demografi pembeli"),
                createBullet("Export laporan ke PDF/Excel"),

                createParagraph("Implementasi Aktual:", { bold: true }),
                createBullet("✅ Total transaksi dan pendapatan"),
                createBullet("✅ Daftar produk terlaris (text)"),
                createBullet("❌ Grafik visual"),
                createBullet("❌ Export laporan"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 5: PERUBAHAN DARI DESAIN AWAL ============
                createHeading("5. PERUBAHAN DARI DESAIN AWAL", 1),

                createHeading("5.1 Perubahan Arsitektur", 2),
                createTable(
                    ["Komponen", "Desain Awal", "Implementasi Akhir", "Alasan Perubahan"],
                    [
                        ["Maps Provider", "Google Maps", "OpenStreetMap (flutter_map)", "Menghindari biaya API Google Maps"],
                        ["Autentikasi", "JWT Token", "Laravel Sanctum", "Lebih mudah diintegrasikan dengan Laravel"],
                        ["State Management", "Provider", "GetX", "Lebih simpel dan all-in-one solution"],
                        ["Image Storage", "Cloud Storage (S3)", "Local Server Storage", "Menyederhanakan deployment"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("5.2 Perubahan Fitur", 2),
                createTable(
                    ["Fitur", "Desain Awal", "Implementasi Akhir", "Alasan Perubahan"],
                    [
                        ["Kategori Produk", "Multi-level kategori", "Single level kategori", "Menyederhanakan UX"],
                        ["Pengiriman", "Integrasi kurir (JNE, dll)", "Manual oleh UMKM", "Kompleksitas integrasi API kurir"],
                        ["Verifikasi UMKM", "Verifikasi otomatis", "Verifikasi manual oleh Admin", "Keamanan dan kontrol"],
                        ["Alamat Pengiriman", "Integrasi RajaOngkir", "Input manual dengan peta", "Menghindari biaya API tambahan"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("5.3 Perubahan UI/UX", 2),
                createBullet("Bottom navigation diubah dari 5 tab menjadi role-based (berbeda untuk Guest dan UMKM)"),
                createBullet("Checkout flow disederhanakan dari 3 step menjadi single page"),
                createBullet("Product detail page ditambahkan fitur image zoom yang tidak ada di desain awal"),
                createBullet("Chatbot ditambahkan sebagai fitur bonus yang tidak ada di requirement awal"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 6: KETERBATASAN TEKNIS ============
                createHeading("6. KETERBATASAN TEKNIS", 1),

                createHeading("6.1 Platform", 2),
                createTable(
                    ["Keterbatasan", "Deskripsi", "Dampak"],
                    [
                        ["Android Only", "Aplikasi hanya tersedia untuk Android", "Pengguna iOS tidak dapat menggunakan aplikasi"],
                        ["Minimum SDK 21", "Membutuhkan Android 5.0+", "Device lama tidak support"],
                        ["No Offline Mode", "Membutuhkan koneksi internet", "Tidak bisa digunakan tanpa internet"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("6.2 Performa", 2),
                createTable(
                    ["Keterbatasan", "Deskripsi", "Dampak"],
                    [
                        ["Image Loading", "Gambar besar dapat memperlambat loading", "UX kurang optimal pada koneksi lambat"],
                        ["Pagination", "Belum optimal untuk data sangat besar", "Scroll lag jika produk sangat banyak"],
                        ["Memory Usage", "Tidak ada memory optimization khusus", "Possible memory leak pada penggunaan lama"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("6.3 Security", 2),
                createTable(
                    ["Keterbatasan", "Deskripsi", "Dampak"],
                    [
                        ["Rate Limiting", "Belum diimplementasikan", "Potensi abuse API"],
                        ["Input Validation", "Validasi basic saja", "Potensi injection attack"],
                        ["SSL Pinning", "Tidak ada SSL pinning di mobile", "Potensi MITM attack"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("6.4 Scalability", 2),
                createBullet("Database: Single MySQL instance, belum ada replication"),
                createBullet("Server: Shared hosting, bukan dedicated server"),
                createBullet("Storage: Local storage, akan penuh jika produk sangat banyak"),
                createBullet("CDN: Belum menggunakan CDN untuk asset delivery"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 7: WORKAROUND DAN ALTERNATIF ============
                createHeading("7. WORKAROUND DAN ALTERNATIF", 1),

                createHeading("7.1 Alternatif yang Diterapkan", 2),
                createTable(
                    ["Masalah", "Solusi Ideal", "Workaround yang Diterapkan"],
                    [
                        [
                            "Push Notification",
                            "Firebase Cloud Messaging",
                            "Chatbot reminder dan email notification untuk transaksi penting",
                        ],
                        ["Chat Langsung", "In-app real-time chat", "Menampilkan nomor WhatsApp penjual untuk komunikasi"],
                        ["Integrasi Kurir", "API RajaOngkir/JNE", "Input manual ongkos kirim oleh UMKM"],
                        ["Google Maps", "Google Maps API berbayar", "OpenStreetMap gratis dengan flutter_map"],
                        [
                            "Offline Mode",
                            "Local database sync",
                            "Menampilkan pesan error yang jelas saat offline",
                        ],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("7.2 Trade-offs yang Diambil", 2),

                createParagraph("1. Gratis vs Berbayar", { bold: true }),
                createBullet("Menggunakan OpenStreetMap (gratis) daripada Google Maps (berbayar)"),
                createBullet("Impact: Fitur maps mungkin kurang lengkap, tapi menghemat biaya operasional"),

                createParagraph("2. Simplicity vs Feature-rich", { bold: true }),
                createBullet("Menyederhanakan checkout flow daripada multi-step wizard"),
                createBullet("Impact: UX lebih simple, tapi kurang fleksibel untuk kasus kompleks"),

                createParagraph("3. Speed vs Security", { bold: true }),
                createBullet("Belum implementasi SSL pinning untuk mempercepat development"),
                createBullet("Impact: Development lebih cepat, tapi security perlu diperkuat kemudian"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 8: RENCANA PENGEMBANGAN ============
                createHeading("8. RENCANA PENGEMBANGAN MASA DEPAN", 1),

                createHeading("8.1 Roadmap Versi Berikutnya", 2),
                createTable(
                    ["Versi", "Target", "Fitur Utama"],
                    [
                        ["v1.1", "Q2 2025", "Push Notification, Rating & Review"],
                        ["v1.2", "Q3 2025", "Chat Langsung, Enhanced Analytics"],
                        ["v1.3", "Q4 2025", "iOS Version, Multi-language"],
                        ["v2.0", "Q1 2026", "Integrasi Kurir, AI Recommendation"],
                    ]
                ),

                new Paragraph({ spacing: { after: 200 } }),

                createHeading("8.2 Prioritas Perbaikan", 2),
                createParagraph("Prioritas Tinggi (Segera):", { bold: true }),
                createBullet("Implementasi push notification"),
                createBullet("Upgrade Midtrans ke mode Production"),
                createBullet("Menambahkan rate limiting di API"),
                createBullet("Unit testing untuk core features"),

                createParagraph("Prioritas Medium (3-6 bulan):", { bold: true }),
                createBullet("Fitur rating dan review"),
                createBullet("Dashboard analytics dengan grafik"),
                createBullet("Chat langsung antara pembeli-penjual"),
                createBullet("Export laporan untuk UMKM"),

                createParagraph("Prioritas Rendah (6-12 bulan):", { bold: true }),
                createBullet("Dukungan iOS"),
                createBullet("Multi-language support"),
                createBullet("Integrasi kurir otomatis"),
                createBullet("AI-powered product recommendation"),

                new Paragraph({ children: [new PageBreak()] }),

                // ============ BAB 9: KESIMPULAN ============
                createHeading("9. KESIMPULAN", 1),

                createParagraph(
                    "Dokumen Implementation Limitation ini menunjukkan bahwa aplikasi Bola DuWit telah berhasil mengimplementasikan sebagian besar fitur inti yang direncanakan (73%). Meskipun terdapat beberapa fitur yang tidak atau sebagian terimplementasi, aplikasi tetap dapat berfungsi dengan baik untuk tujuan utamanya yaitu sebagai marketplace UMKM."
                ),

                createHeading("9.1 Ringkasan Keterbatasan Utama", 2),
                createBullet("Push notification belum tersedia - pengguna harus aktif membuka aplikasi"),
                createBullet("Chat langsung belum ada - komunikasi melalui WhatsApp"),
                createBullet("Rating & Review belum lengkap - akan ditambahkan di versi berikutnya"),
                createBullet("Midtrans masih Sandbox - perlu upgrade untuk production"),
                createBullet("Platform Android only - iOS belum didukung"),

                createHeading("9.2 Justifikasi", 2),
                createParagraph(
                    "Keterbatasan-keterbatasan di atas merupakan keputusan yang diambil secara sadar dengan mempertimbangkan:"
                ),
                createBullet("Keterbatasan waktu pengembangan untuk memenuhi deadline tugas akhir"),
                createBullet("Fokus pada fitur inti (MVP) yang essential untuk fungsi marketplace"),
                createBullet("Pertimbangan biaya untuk fitur-fitur yang memerlukan layanan berbayar"),
                createBullet("Kompleksitas teknis yang membutuhkan waktu lebih untuk implementasi yang proper"),

                createHeading("9.3 Komitmen Pengembangan", 2),
                createParagraph(
                    "Semua fitur yang belum terimplementasi telah didokumentasikan dan dimasukkan ke dalam roadmap pengembangan. Tim development berkomitmen untuk terus mengembangkan aplikasi Bola DuWit dan menyelesaikan fitur-fitur yang tersisa dalam versi-versi berikutnya."
                ),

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
                    children: [new TextRun({ text: "Terakhir diperbarui: Januari 2025", size: 20, italics: true, color: "9CA3AF" })],
                    alignment: AlignmentType.CENTER,
                }),
            ],
        },
    ],
});

// Generate and save the document
Packer.toBuffer(doc).then((buffer) => {
    fs.writeFileSync("docs/Implementation_Limitation_Bola_DuWit.docx", buffer);
    console.log("✅ Document created successfully: docs/Implementation_Limitation_Bola_DuWit.docx");
});
