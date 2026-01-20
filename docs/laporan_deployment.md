# Laporan Deployment
## Bola DuWit - Aplikasi Marketplace UMKM Desa Witu

**Universitas Gunadarma - 2025**

---

## 1. Informasi Deployment

| Item | Detail |
|------|--------|
| Nama Aplikasi | Bola DuWit |
| Versi | 1.0.0 |
| Tanggal Deploy | Januari 2025 |
| URL Production | https://bola-duwit.my.id |
| Status | ✅ Live |

---

## 2. Arsitektur Deployment

```
┌─────────────────────────────────────────────────────────────────┐
│                         INTERNET                                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    bola-duwit.my.id                             │
│                    (Domain + SSL)                               │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     HOSTING SERVER                              │
│  ┌───────────────┐  ┌───────────────┐  ┌───────────────┐       │
│  │   Laravel     │  │    MySQL      │  │   Storage     │       │
│  │   Backend     │  │   Database    │  │   (Files)     │       │
│  │   (API)       │  │               │  │               │       │
│  └───────────────┘  └───────────────┘  └───────────────┘       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    EXTERNAL SERVICES                            │
│  ┌───────────────┐  ┌───────────────┐                          │
│  │   Midtrans    │  │   SMTP        │                          │
│  │   (Payment)   │  │   (Email)     │                          │
│  └───────────────┘  └───────────────┘                          │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3. Konfigurasi Server

### 3.1 Spesifikasi Server
| Komponen | Spesifikasi |
|----------|-------------|
| Tipe | Shared Hosting |
| OS | Linux |
| PHP | 8.1+ |
| MySQL | 8.0 |
| Storage | 10 GB |
| Bandwidth | Unlimited |

### 3.2 Domain & SSL
| Item | Detail |
|------|--------|
| Domain | bola-duwit.my.id |
| Registrar | IDCloudHost / Niagahoster |
| SSL | Let's Encrypt (Auto-renewal) |
| Protokol | HTTPS |

---

## 4. Langkah-langkah Deployment

### 4.1 Backend (Laravel)

**Step 1: Upload Source Code**
```bash
# Clone repository ke server
git clone https://github.com/username/bola-duwit-api.git

# Masuk ke direktori
cd bola-duwit-api
```

**Step 2: Install Dependencies**
```bash
composer install --optimize-autoloader --no-dev
```

**Step 3: Konfigurasi Environment**
```bash
# Copy file environment
cp .env.example .env

# Generate app key
php artisan key:generate
```

**Step 4: Konfigurasi Database**
```env
DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=bola_duwit
DB_USERNAME=xxxxx
DB_PASSWORD=xxxxx
```

**Step 5: Migrasi Database**
```bash
php artisan migrate --seed
```

**Step 6: Konfigurasi Storage**
```bash
php artisan storage:link
chmod -R 775 storage bootstrap/cache
```

**Step 7: Optimisasi**
```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 4.2 Frontend (Flutter/Android)

**Step 1: Update API Base URL**
```dart
// lib/app/data/providers/api_provider.dart
static const String baseUrl = 'https://bola-duwit.my.id/api';
```

**Step 2: Build APK**
```bash
flutter build apk --release
```

**Step 3: Distribusi**
- APK tersedia di: `build/app/outputs/flutter-apk/app-release.apk`
- Distribusi manual via Google Drive / langsung install

---

## 5. Konfigurasi Layanan Eksternal

### 5.1 Midtrans (Payment Gateway)
| Item | Value |
|------|-------|
| Environment | Sandbox |
| Server Key | SB-Mid-server-xxxxx |
| Client Key | SB-Mid-client-xxxxx |
| Callback URL | https://bola-duwit.my.id/api/midtrans/callback |

### 5.2 SMTP (Email)
| Item | Value |
|------|-------|
| Driver | SMTP |
| Host | smtp.gmail.com |
| Port | 587 |
| Encryption | TLS |

---

## 6. Monitoring & Maintenance

### 6.1 Log Files
| Log | Lokasi |
|-----|--------|
| Laravel Log | storage/logs/laravel.log |
| Error Log | error_log (hosting) |

### 6.2 Backup
| Item | Frekuensi |
|------|-----------|
| Database | Harian (auto) |
| Files | Mingguan |

### 6.3 Maintenance Tasks
- Clear cache: `php artisan cache:clear`
- Clear logs: Truncate `storage/logs/laravel.log`
- Update dependencies: `composer update`

---

## 7. Troubleshooting

### 7.1 Masalah Umum

| Masalah | Solusi |
|---------|--------|
| 500 Internal Server Error | Cek `storage/logs/laravel.log` |
| CORS Error | Pastikan config CORS benar |
| Upload gagal | Cek permission folder `storage` |
| Database error | Cek koneksi di `.env` |

### 7.2 Restart Services
```bash
# Clear all cache
php artisan optimize:clear

# Rebuild cache
php artisan optimize
```

---

## 8. Endpoints API

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | /api/login | Login user |
| POST | /api/register | Register user |
| GET | /api/produk | List produk |
| GET | /api/umkm | List UMKM |
| POST | /api/transaksi | Buat transaksi |
| GET | /api/cart | Get keranjang |

**Base URL:** `https://bola-duwit.my.id/api`

---

## 9. Checklist Deployment

- [x] Domain terdaftar dan aktif
- [x] SSL Certificate terpasang
- [x] Source code ter-upload
- [x] Database termigrasi
- [x] Environment variables terkonfigurasi
- [x] Storage link terbuat
- [x] Midtrans terkonfigurasi
- [x] APK ter-build
- [x] Testing production
- [x] Dokumentasi lengkap

---

## 10. Kontak Support

| Role | Nama | Kontak |
|------|------|--------|
| Developer | [Nama Anda] | [Email] |
| Supervisor | [Nama Dosen] | [Email] |

---

*Dokumen ini dibuat sebagai bagian dari dokumentasi deployment tugas akhir.*
