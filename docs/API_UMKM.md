# API Documentation - UMKM User

Base URL: `https://bola-duwit.my.id/api/`

> **Login Required**: All endpoints require `Authorization: Bearer {token}` header with umkm role.

---

## Profile Management

### Get UMKM Profile
**GET** `/umkm/profile`

---

### Create UMKM Profile
**POST** `/umkm/profile`

**Content-Type:** `multipart/form-data`

**Form Data:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| nama_toko | string | ✅ | Store name (max 100) |
| deskripsi | string | ❌ | Description (max 255) |
| alamat | string | ✅ | Address (max 255) |
| rt | string | ❌ | RT / Rukun Tetangga (max 5) |
| rw | string | ❌ | RW / Rukun Warga (max 5) |
| lintang | decimal | ❌ | Latitude (-90 to 90) |
| bujur | decimal | ❌ | Longitude (-180 to 180) |
| kontak_wa | string | ❌ | WhatsApp (max 30) |
| nomor_rekening | string | ❌ | Bank account (max 50) |
| nama_bank | string | ❌ | Bank name (max 50) |
| url_foto_ktp | file | ❌ | KTP photo (max 4MB, jpeg/png/jpg/gif) |

---

### Update UMKM Profile
**PUT** `/umkm/profile`

Same as create, all fields optional.

---

### Toggle Store Status
**POST** `/umkm/toggle-store`

> Requires `active` status.

Toggle between `buka` (open) and `tutup` (closed).

---

## Product Management

### List Products
**GET** `/produk`

Returns UMKM's own products.

---

### Create Product
**POST** `/produk`

**Content-Type:** `multipart/form-data`

**Form Data:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| nama_produk | string | ✅ | Name (max 100) |
| deskripsi | string | ❌ | Description (max 255) |
| harga | decimal | ✅ | Price (min 0) |
| stok | integer | ✅ | Stock (min 0) |
| kategori | string | ❌ | Category (max 50) |
| url_foto | file | ❌ | Photo (max 4MB) |
| url_video | string | ❌ | Video URL |

---

### Get Product Detail
**GET** `/produk/{id}`

---

### Update Product
**PUT** `/produk/{id}`

Same as create, all fields optional.

---

### Delete Product
**DELETE** `/produk/{id}`

---

## Order Management

### Get Incoming Orders
**GET** `/umkm/orders`

> Requires `active` status.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "status_transaksi": "menunggu",
      "total_harga": 75000,
      "user": {
        "nama": "John Doe",
        "nomor_hp": "081234567890"
      },
      "details": [...]
    }
  ]
}
```

---

### Update Order Status
**PUT** `/umkm/orders/{id}/status`

> Requires `active` status.

**Request Body:**
```json
{
  "status_transaksi": "diproses"
}
```

**Allowed Transitions:**
- `menunggu` → `diproses`
- `diproses` → `dikirim`

---

## Payment Proofs

### Get Payment Proofs
**GET** `/umkm/payment-proofs`

> Requires `active` status.

Get payment proofs uploaded by admin for completed transactions.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "transaction_id": "uuid",
      "total_pembayaran": 50000,
      "bukti_transfer_url": "https://bola-duwit.my.id/storage/payment_proofs/proof.jpg",
      "tanggal_pembayaran": "2025-12-05T03:20:00.000000Z",
      "admin_pembayaran": "Admin Name"
    }
  ]
}
```

---

## Product Statistics

### Get Statistics
**GET** `/umkm/products/statistics`

> Available for both pending and active UMKM.

**Response:**
```json
{
  "success": true,
  "data": {
    "summary": {
      "total_products": 12,
      "total_views": 1250,
      "total_favorites": 89,
      "total_sold": 156,
      "avg_conversion_rate": 12.5
    },
    "products": [...],
    "top_products": {
      "most_viewed": {...},
      "most_favorited": {...},
      "best_seller": {...}
    }
  }
}
```
