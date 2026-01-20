# API Documentation - Public (No Auth)

Base URL: `https://bola-duwit.my.id/api/`

> These endpoints do **not** require authentication.

---

## Authentication

### Register
**POST** `/users`

**Request Body:**
```json
{
  "nama": "John Doe",
  "email": "john@example.com",
  "kata_sandi": "password123",
  "nomor_hp": "081234567890",
  "role": "guest"
}
```

**Role options:** `guest`, `umkm`

---

### Login
**POST** `/users/login`

**Request Body:**
```json
{
  "email": "john@example.com",
  "kata_sandi": "password123"
}
```

**Success Response:** User data with authentication token

**Error Responses:**
| Status | Message |
|--------|---------|
| 401 | Invalid credentials |
| 403 | Akun sedang menunggu persetujuan admin |
| 403 | Akun telah ditolak |
| 403 | Akun telah ditangguhkan |

---

## Password Reset

### Request Reset Link
**POST** `/users/forgot-password`

**Request Body:**
```json
{
  "email": "john@example.com"
}
```

User receives email with reset link (expires in 1 hour).

---

### Reset Password (API)
**POST** `/users/reset-password`

**Request Body:**
```json
{
  "email": "john@example.com",
  "reset_token": "token-from-email",
  "new_password": "newpassword123",
  "new_password_confirmation": "newpassword123"
}
```

---

### Reset Password (Web)
**GET** `/reset-password?token={token}&email={email}`

Displays HTML form for password reset.

---

## Webhooks

### Midtrans Payment Webhook
**POST** `/midtrans/webhook`

Handles payment notifications from Midtrans.

**Actions:**
| Midtrans Status | Transaction Update |
|-----------------|-------------------|
| `settlement`, `capture` | → `diproses` |
| `deny`, `cancel`, `expire`, `failure` | → `dibatalkan` |

---

## Common Response Format

```json
{
  "success": true,
  "message": "Description",
  "data": { ... }
}
```

**Error Response:**
```json
{
  "success": false,
  "message": "Error description",
  "data": null
}
```

---

## Status Codes

| Code | Description |
|------|-------------|
| 200 | Success |
| 201 | Created |
| 400 | Bad Request |
| 401 | Unauthorized |
| 403 | Forbidden |
| 404 | Not Found |
| 422 | Validation Error |
| 500 | Server Error |
