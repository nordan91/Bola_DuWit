import 'package:bola_duwit/app/data/providers/api_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class ProductStatisticsView extends StatefulWidget {
  const ProductStatisticsView({super.key});

  @override
  State<ProductStatisticsView> createState() => _ProductStatisticsViewState();
}

class _ProductStatisticsViewState extends State<ProductStatisticsView> {
  // Color palette
  static const Color _primaryRed = Color(0xFFD93636);
  static const Color _accentOrange = Color(0xFFF97316);
  static const Color _successGreen = Color(0xFF10B981);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _royalPurple = Color(0xFF8B5CF6);
  static const Color _pinkAccent = Color(0xFFEC4899);
  static const Color _darkText = Color(0xFF1F2937);
  static const Color _subtleGray = Color(0xFF6B7280);

  final ApiProvider _api = Get.find<ApiProvider>();

  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _statisticsData;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _api.getProductStatistics();

      // Debug logging
      debugPrint('===== STATISTICS API RESPONSE =====');
      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Status Text: ${response.statusText}');
      debugPrint('Body: ${response.body}');
      debugPrint('Is OK: ${response.isOk}');
      debugPrint('====================================');

      if (response.isOk && response.body != null) {
        final data = response.body;
        if (data['success'] == true && data['data'] != null) {
          setState(() {
            _statisticsData = data['data'];
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = data['message'] ?? 'Gagal memuat statistik';
            _isLoading = false;
          });
        }
      } else {
        // Handle specific error cases
        String errorMsg = 'Gagal memuat statistik';

        if (response.statusCode == 404) {
          final body = response.body;
          if (body != null && body['error'] == 'UMKM profile not found') {
            errorMsg =
                'Profil UMKM tidak ditemukan.\nPastikan Anda login sebagai UMKM dan sudah membuat profil toko.';
          } else {
            errorMsg = 'Endpoint statistik tidak ditemukan';
          }
        } else if (response.statusCode == 401) {
          errorMsg = 'Sesi login telah berakhir.\nSilakan login kembali.';
        } else if (response.statusCode == 403) {
          errorMsg = 'Anda tidak memiliki akses ke fitur ini.';
        } else if (response.statusText != null) {
          errorMsg = response.statusText!;
        }

        setState(() {
          _errorMessage = errorMsg;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Statistics Exception: $e');
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_primaryRed, Color(0xFFEF6B6B)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(28),
                      topRight: Radius.circular(28),
                    ),
                  ),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: _primaryRed),
            SizedBox(height: 16),
            Text('Memuat statistik...', style: TextStyle(color: _subtleGray)),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: _subtleGray, fontSize: 14),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadStatistics,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_statisticsData == null) {
      return const Center(child: Text('Tidak ada data'));
    }

    final summary = _statisticsData!['summary'] as Map<String, dynamic>? ?? {};
    final products = _statisticsData!['products'] as List? ?? [];
    final topProducts =
        _statisticsData!['top_products'] as Map<String, dynamic>? ?? {};

    return RefreshIndicator(
      onRefresh: _loadStatistics,
      color: _primaryRed,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary Cards Row
          _buildSummarySection(summary),

          const SizedBox(height: 20),

          // Top Products Section
          if (topProducts.isNotEmpty) ...[
            _buildTopProductsSection(topProducts),
            const SizedBox(height: 20),
          ],

          // Products List
          if (products.isNotEmpty) _buildProductsListSection(products),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Statistik Produk',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Performa produk Anda',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _loadStatistics,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(Map<String, dynamic> summary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Ringkasan', Icons.analytics_outlined),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.visibility_outlined,
                label: 'Total Views',
                value: _formatNumber(summary['total_views'] ?? 0),
                gradient: [_infoBlue, const Color(0xFF60A5FA)],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.favorite_outline,
                label: 'Favorit',
                value: _formatNumber(summary['total_favorites'] ?? 0),
                gradient: [_pinkAccent, const Color(0xFFF472B6)],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.shopping_bag_outlined,
                label: 'Terjual',
                value: _formatNumber(summary['total_sold'] ?? 0),
                gradient: [_successGreen, const Color(0xFF34D399)],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                icon: Icons.trending_up,
                label: 'Konversi',
                value: _formatPercent(summary['avg_conversion_rate']),
                gradient: [_royalPurple, const Color(0xFFA78BFA)],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required String value,
    required List<Color> gradient,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradient[0].withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsSection(Map<String, dynamic> topProducts) {
    final mostViewed = topProducts['most_viewed'] as Map<String, dynamic>?;
    final mostFavorited =
        topProducts['most_favorited'] as Map<String, dynamic>?;
    final bestSeller = topProducts['best_seller'] as Map<String, dynamic>?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Produk Terbaik', Icons.emoji_events_outlined),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              if (mostViewed != null)
                _buildTopProductRow(
                  icon: Icons.visibility,
                  iconColor: _infoBlue,
                  title: 'Paling Banyak Dilihat',
                  productName: mostViewed['nama_produk'] ?? '-',
                  value: '${mostViewed['view_count'] ?? 0} views',
                ),
              if (mostViewed != null && mostFavorited != null)
                const Divider(height: 24),
              if (mostFavorited != null)
                _buildTopProductRow(
                  icon: Icons.favorite,
                  iconColor: _pinkAccent,
                  title: 'Paling Disukai',
                  productName: mostFavorited['nama_produk'] ?? '-',
                  value: '${mostFavorited['favorite_count'] ?? 0} favorit',
                ),
              if (mostFavorited != null && bestSeller != null)
                const Divider(height: 24),
              if (bestSeller != null)
                _buildTopProductRow(
                  icon: Icons.shopping_cart,
                  iconColor: _successGreen,
                  title: 'Produk Terlaris',
                  productName: bestSeller['nama_produk'] ?? '-',
                  value: '${bestSeller['sold_count'] ?? 0} terjual',
                  isHighlight: true,
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopProductRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String productName,
    required String value,
    bool isHighlight = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: _subtleGray,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                productName,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: _darkText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isHighlight
                ? _successGreen.withValues(alpha: 0.1)
                : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: isHighlight ? _successGreen : _subtleGray,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsListSection(List products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('Semua Produk', Icons.inventory_2_outlined),
        const SizedBox(height: 12),
        ...products.map((product) =>
            _buildProductStatCard(Map<String, dynamic>.from(product))),
      ],
    );
  }

  Widget _buildProductStatCard(Map<String, dynamic> product) {
    final conversionRate = _parseNumber(product['conversion_rate']);
    final isGoodConversion = conversionRate >= 15;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product name
          Row(
            children: [
              // Product image or placeholder
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [_primaryRed, _accentOrange],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                clipBehavior: Clip.antiAlias,
                child: product['url_foto'] != null
                    ? Image.network(
                        product['url_foto'],
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.inventory_2,
                          color: Colors.white,
                          size: 20,
                        ),
                      )
                    : const Icon(
                        Icons.inventory_2,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  product['nama_produk'] ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: _darkText,
                  ),
                ),
              ),
              // Conversion badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isGoodConversion
                      ? _successGreen.withValues(alpha: 0.1)
                      : _accentOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isGoodConversion
                          ? Icons.trending_up
                          : Icons.trending_flat,
                      color: isGoodConversion ? _successGreen : _accentOrange,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatPercent(conversionRate),
                      style: TextStyle(
                        color: isGoodConversion ? _successGreen : _accentOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Stats row
          Row(
            children: [
              _buildStatItem(
                icon: Icons.visibility_outlined,
                value: _formatNumber(product['view_count'] ?? 0),
                label: 'Views',
                color: _infoBlue,
              ),
              _buildStatItem(
                icon: Icons.favorite_outline,
                value: _formatNumber(product['favorite_count'] ?? 0),
                label: 'Favorit',
                color: _pinkAccent,
              ),
              _buildStatItem(
                icon: Icons.shopping_bag_outlined,
                value: _formatNumber(product['sold_count'] ?? 0),
                label: 'Terjual',
                color: _successGreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: _darkText,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: _subtleGray,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_primaryRed, _accentOrange],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: _darkText,
          ),
        ),
      ],
    );
  }

  /// Safely parse a number from dynamic value (handles String, int, double)
  num _parseNumber(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value;
    if (value is String) {
      return num.tryParse(value) ?? 0;
    }
    return 0;
  }

  /// Format number for display
  String _formatNumber(dynamic number) {
    final num parsed = _parseNumber(number);
    final formatter = NumberFormat.compact(locale: 'id');
    return formatter.format(parsed);
  }

  /// Format percentage with 1 decimal place
  String _formatPercent(dynamic value) {
    final num parsed = _parseNumber(value);
    return '${parsed.toStringAsFixed(1)}%';
  }
}
