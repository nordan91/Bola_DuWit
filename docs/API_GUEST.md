# API Documentation - Guest User

Base URL: `https://bola-duwit.my.id/api/`

> **Login Required**: All endpoints in this document require `Authorization: Bearer {token}` header with guest role.

---

## Cart Management

### Get Cart Items
**GET** `/cart`

Get all items in user's shopping cart.

**Response:**
```json
{
  "status": "success",
  "data": {
    "items": [
      {
        "id": "uuid",
        "produk_id": "uuid",
        "quantity": 2,
        "produk": {
          "nama_produk": "Kerajinan Bambu",
          "harga": 25000
        }
      }
    ],
    "total": 50000
  }
}
```

---

### Add to Cart
**POST** `/cart`

**Request Body:**
```json
{
  "produk_id": "uuid (required)",
  "quantity": 1
}
```

> If product already exists in cart, quantity will be added to existing item.

---

### Update Cart Item
**PATCH** `/cart/{id}`

**Request Body:**
```json
{
  "quantity": 5
}
```

---

### Remove from Cart
**DELETE** `/cart/{id}`

---

## Transactions

### Get Transaction History
**GET** `/transaksi`

Returns list of user's transactions.

---

### Create Transaction (Checkout)
**POST** `/transaksi`

Groups cart items by UMKM and creates separate transactions.

**Request Body:**
```json
{
  "alamat_pengiriman": "Jl. Sudirman No. 123",
  "metode_pembayaran": "Midtrans",
  "latitude": -6.12345678,
  "longitude": 106.12345678
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| alamat_pengiriman | string | Yes | Delivery address text |
| metode_pembayaran | string | Yes | `COD` or `Midtrans` |
| latitude | number | No | Delivery latitude (-90 to 90) |
| longitude | number | No | Delivery longitude (-180 to 180) |

**Response:** Array of transactions (one per UMKM), includes `latitude` and `longitude` if provided.

---

### Get Transaction Detail
**GET** `/transaksi/{id}`

---

### Update Transaction Status
**PUT** `/transaksi/{id}/status`

**Request Body:**
```json
{
  "status_transaksi": "selesai"
}
```

**Allowed Transitions:**
- `dikirim` → `selesai` (complete order)
- `menunggu` → `dibatalkan` (cancel pending order)

---

### Get WhatsApp Contact
**GET** `/transaksi/{id}/whatsapp`

Returns WhatsApp links to contact UMKM sellers.

---

## Favorites

### Get User Favorites
**GET** `/favorites`

Get list of user's favorite products.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "nama_produk": "Kerajinan Bambu",
      "harga": 50000,
      "url_foto": "https://bola-duwit.my.id/storage/products/image.jpg",
      "umkm": {
        "id": "uuid",
        "nama_toko": "Toko Bambu"
      }
    }
  ]
}
```

---

### Toggle Favorite
**POST** `/products/{id}/favorite`

Toggle favorite status for a product.

**Response:**
```json
{
  "success": true,
  "is_favorite": true,
  "favorite_count": 32
}
```

---

## Products

### Browse Products
**GET** `/produk`

Get products from verified UMKM with open stores.

**Query Parameters:**
- `umkm_id` (optional): Filter by UMKM

---

### Get Product Detail
**GET** `/produk/{id}`

---

### Increment View
**POST** `/products/{id}/view`

Track product view (anti-spam: 1 view per user per day).

---

## User Profile

### Get Profile
**GET** `/user/profile`

---

### Update Profile
**PUT** `/user/profile`

**Request Body:**
```json
{
  "nama": "John Doe",
  "nomor_hp": "081234567890",
  "current_password": "required if changing password",
  "new_password": "min 8 chars",
  "new_password_confirmation": "must match"
}
```

---

## User Address

### Get All Addresses
**GET** `/addresses`

Get list of user's saved addresses, sorted by primary first.

**Response:**
```json
{
  "status": "success",
  "data": [
    {
      "id": "uuid",
      "user_id": "uuid",
      "nama": "John Doe",
      "telepon": "081234567890",
      "alamat_lengkap": "Jl. Sudirman No. 123",
      "detail_lainnya": "Dekat masjid",
      "latitude": -6.12345678,
      "longitude": 106.12345678,
      "label": "Rumah",
      "is_primary": true,
      "created_at": "2026-01-14T10:00:00.000000Z",
      "updated_at": "2026-01-14T10:00:00.000000Z"
    }
  ]
}
```

---

### Add New Address
**POST** `/addresses`

**Request Body:**
```json
{
  "nama": "John Doe (required)",
  "telepon": "081234567890 (required)",
  "alamat_lengkap": "Jl. Sudirman No. 123 (required)",
  "detail_lainnya": "Dekat masjid (optional)",
  "latitude": -6.12345678,
  "longitude": 106.12345678,
  "label": "Rumah (optional)",
  "is_primary": false
}
```

> First address will automatically be set as primary.

**Response:**
```json
{
  "status": "success",
  "message": "Alamat berhasil ditambahkan",
  "data": { ... }
}
```

---

### Get Address Detail
**GET** `/addresses/{id}`

---

### Update Address
**PUT** `/addresses/{id}`

**Request Body:** (all fields optional)
```json
{
  "nama": "Jane Doe",
  "telepon": "081234567891",
  "alamat_lengkap": "Jl. Thamrin No. 456",
  "detail_lainnya": "Sebelah minimarket",
  "latitude": -6.23456789,
  "longitude": 106.23456789,
  "label": "Kantor",
  "is_primary": true
}
```

---

### Delete Address
**DELETE** `/addresses/{id}`

> If deleted address was primary, another address will be set as primary automatically.

---

### Set Primary Address
**POST** `/addresses/{id}/set-primary`

Set an address as the primary/default address.

**Response:**
```json
{
  "status": "success",
  "message": "Alamat utama berhasil diubah",
  "data": { ... }
}
```

