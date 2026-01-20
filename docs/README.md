# API Documentation Index

Base URL: `https://bola-duwit.my.id/api/`

---

## Documentation by Role

| Document | Description | Auth Required |
|----------|-------------|---------------|
| [API_PUBLIC.md](./API_PUBLIC.md) | Registration, Login, Password Reset, Webhooks | ❌ No |
| [API_GUEST.md](./API_GUEST.md) | Cart, Transactions, Favorites, Products | ✅ Guest role |
| [API_UMKM.md](./API_UMKM.md) | Profile, Products, Orders, Statistics | ✅ UMKM role |
| [API_ADMIN.md](./API_ADMIN.md) | User Management, Transactions, Payments | ✅ Admin role |

---

## Quick Reference

### Authentication Header
```
Authorization: Bearer {your_token}
```

### Response Format
```json
{
  "success": true,
  "message": "Description",
  "data": { ... }
}
```

---

## Endpoint Summary

### Public (No Auth)
| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/users` | Register |
| POST | `/users/login` | Login |
| POST | `/users/forgot-password` | Request reset |
| POST | `/users/reset-password` | Reset password |
| POST | `/midtrans/webhook` | Payment webhook |

### Guest
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/cart` | Get cart |
| POST | `/cart` | Add to cart |
| PATCH | `/cart/{id}` | Update quantity |
| DELETE | `/cart/{id}` | Remove item |
| GET | `/transaksi` | List orders |
| POST | `/transaksi` | Checkout |
| GET | `/favorites` | Get favorites |
| POST | `/products/{id}/favorite` | Toggle favorite |
| GET | `/produk` | Browse products |
| GET | `/addresses` | Get addresses |
| POST | `/addresses` | Add address |
| PUT | `/addresses/{id}` | Update address |
| DELETE | `/addresses/{id}` | Delete address |
| POST | `/addresses/{id}/set-primary` | Set primary |

### UMKM
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/umkm/profile` | Get profile |
| POST | `/umkm/profile` | Create profile |
| PUT | `/umkm/profile` | Update profile |
| POST | `/umkm/toggle-store` | Open/close store |
| GET | `/produk` | List products |
| POST | `/produk` | Create product |
| PUT | `/produk/{id}` | Update product |
| DELETE | `/produk/{id}` | Delete product |
| GET | `/umkm/orders` | Get orders |
| PUT | `/umkm/orders/{id}/status` | Update status |
| GET | `/umkm/products/statistics` | Get stats |

### Admin
| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/admin/pending-umkm` | Pending list |
| POST | `/admin/approve-umkm/{id}` | Approve |
| POST | `/admin/reject-umkm/{id}` | Reject |
| POST | `/admin/suspend-umkm/{id}` | Suspend |
| POST | `/admin/unsuspend-umkm/{id}` | Unsuspend |
| GET | `/admin/transactions` | All orders |
| PUT | `/admin/transactions/{id}/status` | Update status |
| POST | `/admin/transactions/{id}/release-funds` | Release |
| POST | `/admin/payments/{tid}/umkm/{uid}/upload-proof` | Payment proof |

---

## Database Tables

See [API_DOCUMENTATION.md](../API_DOCUMENTATION.md#tables-and-fields) for complete table schemas.

---

## Transaction Status Flow

```
menunggu → diproses → dikirim → selesai
    ↓
dibatalkan
```

| Status | Description | Updated By |
|--------|-------------|------------|
| menunggu | Waiting for processing | System |
| diproses | Being processed | UMKM / Midtrans |
| dikirim | Shipped | UMKM |
| selesai | Completed | Guest / Admin |
| dibatalkan | Cancelled | Guest / Midtrans |
