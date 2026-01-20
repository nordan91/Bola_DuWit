# API Documentation - Admin

Base URL: `https://bola-duwit.my.id/api/`

> **Login Required**: All endpoints require `Authorization: Bearer {token}` header with admin role.

---

## UMKM Management

### Get Pending UMKM
**GET** `/admin/pending-umkm`

List UMKM users waiting for approval.

---

### Approve UMKM
**POST** `/admin/approve-umkm/{id}`

Approve pending UMKM user.

---

### Reject UMKM
**POST** `/admin/reject-umkm/{id}`

**Request Body:**
```json
{
  "reason": "Reason for rejection (optional)"
}
```

---

### Verify UMKM Profile
**POST** `/admin/verify-profile/{id}`

Verify UMKM profile after reviewing KTP and bank details.

> **Requirements:** UMKM must have submitted `nomor_rekening` and `url_foto_ktp`

---

### Get Approved UMKM
**GET** `/admin/approved-umkm`

---

### Get Suspended UMKM
**GET** `/admin/suspended-umkm`

---

### Suspend UMKM
**POST** `/admin/suspend-umkm/{id}`

**Request Body:**
```json
{
  "reason": "Reason (required, max 500)",
  "duration_days": 30
}
```

**Effects:**
- User status → `suspended`
- Store status → `tutup`
- User cannot login

---

### Unsuspend UMKM
**POST** `/admin/unsuspend-umkm/{id}`

**Effects:**
- User status → `active`
- Store status → `buka`

---

## User Management

### Get All Users
**GET** `/admin/users`

---

### Get All UMKM Profiles
**GET** `/admin/umkm-profiles`

---

## Transaction Management

### Get All Transactions
**GET** `/admin/transactions`

**Response includes:**
- Customer details
- Product details
- UMKM info
- Fund status (`funds_held`, `can_release_funds`)

---

### Get Transactions by Status
**GET** `/admin/transactions/status/{status}`

**Status values:** `menunggu`, `diproses`, `dikirim`, `selesai`, `dibatalkan`

---

### Update Transaction Status
**PUT** `/admin/transactions/{id}/status`

**Request Body:**
```json
{
  "status_transaksi": "diproses"
}
```

---

### Release Funds to UMKM
**POST** `/admin/transactions/{id}/release-funds`

> **Requirement:** Transaction status must be `dikirim`

Changes status to `selesai` and marks funds for release.

---

## Payment Management

### Get Completed Transactions for Payment
**GET** `/admin/payments/completed-transactions`

Returns completed transactions with per-UMKM payment status.

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "uuid",
      "total_harga": 75000,
      "umkm_payment_info": [
        {
          "umkm_id": "uuid",
          "nama_toko": "Toko Bambu",
          "nomor_rekening": "1234567890",
          "nama_bank": "BCA",
          "total_pembayaran": 50000,
          "status_pembayaran": "belum_dibayarkan"
        }
      ]
    }
  ]
}
```

---

### Upload Payment Proof
**POST** `/admin/payments/{transaction_id}/umkm/{umkm_id}/upload-proof`

**Content-Type:** `multipart/form-data`

**Form Data:**
| Field | Type | Required | Description |
|-------|------|----------|-------------|
| bukti_transfer | file | ✅ | Proof image (max 2MB) |

> Transaction status must be `selesai`

---

## Transaction Status Flow

```
menunggu → diproses → dikirim → selesai
    ↓
dibatalkan
```

## Escrow System

1. **Fund Holding**: All payments held until delivery confirmed
2. **Per-UMKM Payments**: Multi-seller transactions paid individually
3. **Payment Proof**: Admin uploads proof for each UMKM
4. **Tracking**: Status tracked per UMKM in `umkm_payments` table
