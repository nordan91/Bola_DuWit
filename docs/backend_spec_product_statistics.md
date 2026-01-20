# 📋 Spesifikasi Teknis: Statistik Produk UMKM
## Backend Laravel API

**Tanggal:** 27 Desember 2024  
**Untuk:** Backend Developer

---

## 1. Gambaran Umum

Fitur ini memungkinkan UMKM melihat statistik performa produk mereka, termasuk:
- Jumlah views (berapa kali produk dilihat)
- Jumlah favorit (berapa kali di-wishlist)
- Jumlah terjual
- Conversion rate

---

## 2. Perubahan Database

### 2.1 Migration: Tambah Kolom di Tabel `products`

```php
// database/migrations/xxxx_add_statistics_to_products_table.php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->unsignedBigInteger('view_count')->default(0)->after('stok');
            $table->unsignedBigInteger('favorite_count')->default(0)->after('view_count');
        });
    }

    public function down(): void
    {
        Schema::table('products', function (Blueprint $table) {
            $table->dropColumn(['view_count', 'favorite_count']);
        });
    }
};
```

### 2.2 Update Model Product

```php
// app/Models/Product.php

protected $fillable = [
    // ... existing fields
    'view_count',
    'favorite_count',
];

protected $casts = [
    'view_count' => 'integer',
    'favorite_count' => 'integer',
];
```

---

## 3. Endpoint API Baru

### 3.1 Increment View Count

**Endpoint:** `POST /api/products/{id}/view`

**Deskripsi:** Dipanggil setiap kali user membuka halaman detail produk

**Request:**
```http
POST /api/products/123/view
Authorization: Bearer {token} (optional)
```

**Response (200 OK):**
```json
{
  "success": true,
  "view_count": 156
}
```

**Implementasi:**
```php
// routes/api.php
Route::post('/products/{id}/view', [ProductController::class, 'incrementView']);

// app/Http/Controllers/ProductController.php
public function incrementView($id)
{
    $product = Product::findOrFail($id);
    $product->increment('view_count');
    
    return response()->json([
        'success' => true,
        'view_count' => $product->view_count
    ]);
}
```

---

### 3.2 Toggle Favorite (Update)

**Endpoint:** `POST /api/products/{id}/favorite`

**Deskripsi:** Toggle favorit produk dan update counter di tabel products

**Request:**
```http
POST /api/products/123/favorite
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "is_favorite": true,
  "favorite_count": 32
}
```

**Implementasi:**
```php
// routes/api.php
Route::post('/products/{id}/favorite', [ProductController::class, 'toggleFavorite']);

// app/Http/Controllers/ProductController.php
public function toggleFavorite($id)
{
    $product = Product::findOrFail($id);
    $user = auth()->user();
    
    // Cek apakah sudah di-favorite (buat tabel favorites jika perlu)
    $favorite = Favorite::where('user_id', $user->id)
                        ->where('product_id', $id)
                        ->first();
    
    if ($favorite) {
        $favorite->delete();
        $product->decrement('favorite_count');
        $isFavorite = false;
    } else {
        Favorite::create([
            'user_id' => $user->id,
            'product_id' => $id
        ]);
        $product->increment('favorite_count');
        $isFavorite = true;
    }
    
    return response()->json([
        'success' => true,
        'is_favorite' => $isFavorite,
        'favorite_count' => $product->favorite_count
    ]);
}
```

---

### 3.3 Statistik Produk UMKM

**Endpoint:** `GET /api/umkm/products/statistics`

**Deskripsi:** Mendapatkan statistik semua produk milik UMKM yang login

**Request:**
```http
GET /api/umkm/products/statistics
Authorization: Bearer {token}
```

**Response (200 OK):**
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
    "products": [
      {
        "id": "1",
        "nama_produk": "Bakso Urat Spesial",
        "url_foto": "https://...",
        "view_count": 245,
        "favorite_count": 32,
        "sold_count": 28,
        "conversion_rate": 11.4
      },
      {
        "id": "2",
        "nama_produk": "Es Teh Manis",
        "url_foto": "https://...",
        "view_count": 189,
        "favorite_count": 15,
        "sold_count": 45,
        "conversion_rate": 23.8
      }
    ],
    "top_products": {
      "most_viewed": {
        "id": "1",
        "nama_produk": "Bakso Urat Spesial",
        "view_count": 245
      },
      "most_favorited": {
        "id": "1",
        "nama_produk": "Bakso Urat Spesial",
        "favorite_count": 32
      },
      "best_seller": {
        "id": "2",
        "nama_produk": "Es Teh Manis",
        "sold_count": 45
      }
    }
  }
}
```

**Implementasi:**
```php
// routes/api.php
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/umkm/products/statistics', [UmkmController::class, 'productStatistics']);
});

// app/Http/Controllers/UmkmController.php
public function productStatistics()
{
    $user = auth()->user();
    $umkm = $user->umkm;
    
    if (!$umkm) {
        return response()->json(['error' => 'UMKM profile not found'], 404);
    }
    
    // Get all products with sold count from transactions
    $products = Product::where('umkm_id', $umkm->id)
        ->withCount(['transactionItems as sold_count' => function($query) {
            $query->whereHas('transaction', function($q) {
                $q->where('status', 'success');
            });
        }])
        ->get();
    
    // Calculate statistics
    $totalViews = $products->sum('view_count');
    $totalFavorites = $products->sum('favorite_count');
    $totalSold = $products->sum('sold_count');
    
    $productsData = $products->map(function($p) {
        $conversionRate = $p->view_count > 0 
            ? round(($p->sold_count / $p->view_count) * 100, 1) 
            : 0;
        
        return [
            'id' => $p->id,
            'nama_produk' => $p->nama_produk,
            'url_foto' => $p->url_foto,
            'view_count' => $p->view_count,
            'favorite_count' => $p->favorite_count,
            'sold_count' => $p->sold_count,
            'conversion_rate' => $conversionRate,
        ];
    })->sortByDesc('sold_count')->values();
    
    // Top products
    $mostViewed = $products->sortByDesc('view_count')->first();
    $mostFavorited = $products->sortByDesc('favorite_count')->first();
    $bestSeller = $products->sortByDesc('sold_count')->first();
    
    return response()->json([
        'success' => true,
        'data' => [
            'summary' => [
                'total_products' => $products->count(),
                'total_views' => $totalViews,
                'total_favorites' => $totalFavorites,
                'total_sold' => $totalSold,
                'avg_conversion_rate' => $totalViews > 0 
                    ? round(($totalSold / $totalViews) * 100, 1) 
                    : 0,
            ],
            'products' => $productsData,
            'top_products' => [
                'most_viewed' => $mostViewed ? [
                    'id' => $mostViewed->id,
                    'nama_produk' => $mostViewed->nama_produk,
                    'view_count' => $mostViewed->view_count,
                ] : null,
                'most_favorited' => $mostFavorited ? [
                    'id' => $mostFavorited->id,
                    'nama_produk' => $mostFavorited->nama_produk,
                    'favorite_count' => $mostFavorited->favorite_count,
                ] : null,
                'best_seller' => $bestSeller ? [
                    'id' => $bestSeller->id,
                    'nama_produk' => $bestSeller->nama_produk,
                    'sold_count' => $bestSeller->sold_count,
                ] : null,
            ],
        ],
    ]);
}
```

---

## 4. Tabel Favorites (Opsional)

Jika ingin menyimpan data favorit per user:

```php
// database/migrations/xxxx_create_favorites_table.php

Schema::create('favorites', function (Blueprint $table) {
    $table->id();
    $table->foreignId('user_id')->constrained()->onDelete('cascade');
    $table->foreignId('product_id')->constrained()->onDelete('cascade');
    $table->timestamps();
    
    $table->unique(['user_id', 'product_id']);
});
```

---

## 5. Langkah Implementasi

1. Jalankan migration
2. Update model Product
3. Tambahkan routes baru
4. Implementasikan controller methods
5. Test dengan Postman/Insomnia
6. Inform frontend developer bahwa API siap

---

## 6. Catatan Penting

> [!IMPORTANT]
> - Endpoint `POST /products/{id}/view` bisa dipanggil tanpa authentication (agar guest juga tercatat)
> - Counter view sebaiknya dibatasi 1x per session/IP untuk menghindari spam
> - Sold count dihitung dari transaksi dengan status `success`
