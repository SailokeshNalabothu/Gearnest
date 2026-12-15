import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../services/cart_service.dart';
import '../../utils/catalog_data.dart';
import '../../widgets/web_shell.dart';

class WebEquipmentDetailScreen extends StatefulWidget {
  final String id;
  const WebEquipmentDetailScreen({super.key, required this.id});

  @override
  State<WebEquipmentDetailScreen> createState() => _WebEquipmentDetailScreenState();
}

class _WebEquipmentDetailScreenState extends State<WebEquipmentDetailScreen> {
  int _selectedImage = 0;
  int _quantity = 1;
  int _hours = 4;
  int _days = 1;
  String _rentalType = 'hourly'; // 'hourly' or 'daily'
  Map<String, dynamic>? _itemData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItem();
  }

  Future<void> _loadItem() async {
    final item = await FirebaseService().getEquipmentById(widget.id);
    if (mounted) {
      setState(() {
        _itemData = item ??
            defaultCatalogItems.firstWhere(
              (e) => e['id'] == widget.id,
              orElse: () => defaultCatalogItems.first,
            );
        _isLoading = false;
      });
    }
  }

  double get _hourlyRate => (_itemData?['hourlyRate'] as num?)?.toDouble() ?? 200.0;
  double get _dailyRate =>
      (_itemData?['pricePerDay'] as num?)?.toDouble() ??
      (_itemData?['priceAmount'] as num?)?.toDouble() ??
      1500.0;

  double get _calculatedTotal {
    if (_rentalType == 'hourly') {
      return _hourlyRate * _hours * _quantity;
    }
    return _dailyRate * _days * _quantity;
  }

  void _addToCart() {
    if (_itemData == null) return;
    final name = _itemData!['name'] as String? ?? 'Equipment';
    final vendorId = _itemData!['vendorId'] as String? ?? 'vendor_default';
    final images = _itemData!['images'] as List<dynamic>? ?? [];
    final img = images.isNotEmpty ? images.first as String : '';

    CartService().addItem(CartItem(
      id: widget.id,
      name: name,
      price: _rentalType == 'hourly' ? _hourlyRate : _dailyRate,
      qty: _quantity,
      days: _rentalType == 'daily' ? _days : 1,
      hours: _rentalType == 'hourly' ? _hours : 0,
      rentalType: _rentalType,
      vendorId: vendorId,
      imageUrl: img,
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              'Added $name (${_rentalType == 'hourly' ? '$_hours hrs' : '$_days days'}) to cart!',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        action: SnackBarAction(
          label: 'View Cart',
          textColor: Colors.white,
          onPressed: () => context.go('/cart'),
        ),
      ),
    );
  }

  void _bookNow() {
    _addToCart();
    context.go('/cart');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _itemData == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final name = _itemData!['name'] as String? ?? 'Equipment';
    final category = _itemData!['category'] as String? ?? 'General';
    final description = _itemData!['description'] as String? ?? 'High quality rental equipment for your event.';
    final rating = (_itemData!['rating'] as num?)?.toDouble() ?? 4.8;
    final reviews = (_itemData!['reviews'] as num?)?.toInt() ?? 95;
    final vendorName = _itemData!['vendorName'] as String? ?? 'Verified Partner';
    final location = _itemData!['location'] as String? ?? 'Major Hub';
    final images = List<String>.from(_itemData!['images'] as List? ?? [
      'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800&q=80',
    ]);
    final specs = Map<String, dynamic>.from(_itemData!['specs'] as Map? ?? {
      'Availability': 'Immediate Dispatch',
      'Power': 'Standard AC 220V',
      'Support': 'Setup Assistance Included',
    });

    return SingleChildScrollView(
      child: Column(
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppColors.webBodyMaxWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Breadcrumb ─────────────────────────────────────────────
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => context.go('/home'),
                          child: Text(
                            'Home',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF94A3B8)),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/categories'),
                          child: Text(
                            'Browse',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF94A3B8)),
                        ),
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // ── 2-Column Product Layout ────────────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: High-Res Gallery & Specs
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Main Big Image
                              Container(
                                height: 440,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: AppColors.softShadow,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(24),
                                  child: Image.network(
                                    images[_selectedImage.clamp(0, images.length - 1)],
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: const Color(0xFFF1F5F9),
                                      child: const Icon(Icons.image_outlined, color: Color(0xFF94A3B8), size: 64),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),

                              // Thumbnails Strip
                              if (images.length > 1)
                                Row(
                                  children: images.asMap().entries.map((e) {
                                    final idx = e.key;
                                    final url = e.value;
                                    final isSelected = _selectedImage == idx;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 12),
                                      child: GestureDetector(
                                        onTap: () => setState(() => _selectedImage = idx),
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 150),
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(14),
                                            border: Border.all(
                                              color: isSelected ? AppColors.accent : const Color(0xFFE2E8F0),
                                              width: isSelected ? 2.5 : 1.0,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(12),
                                            child: Image.network(
                                              url,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => Container(
                                                color: const Color(0xFFF1F5F9),
                                                child: const Icon(Icons.image_outlined,
                                                    color: Color(0xFF94A3B8), size: 24),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              const SizedBox(height: 32),

                              // Description Section
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(28),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: AppColors.softShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Equipment Overview',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      description,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        color: const Color(0xFF475569),
                                        height: 1.7,
                                      ),
                                    ),
                                    const Divider(height: 32, color: Color(0xFFF1F5F9)),

                                    // Technical Specifications
                                    Text(
                                      'Technical Specifications',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    ...specs.entries.map((entry) => Padding(
                                          padding: const EdgeInsets.only(bottom: 10),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 6,
                                                height: 6,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.accent,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                '${entry.key}: ',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  '${entry.value}',
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 13,
                                                    color: const Color(0xFF64748B),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),

                        // Right: Booking Configuration & Checkout Card
                        Expanded(
                          flex: 5,
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(color: const Color(0xFFE2E8F0)),
                                  boxShadow: AppColors.softShadow,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Category + Rating
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: const Color(0x1506B6D4),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            category,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.accentDark,
                                            ),
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
                                            const SizedBox(width: 4),
                                            Text(
                                              '$rating ($reviews verified reviews)',
                                              style: GoogleFonts.plusJakartaSans(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),

                                    // Product Title
                                    Text(
                                      name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.textPrimary,
                                        height: 1.25,
                                      ),
                                    ),
                                    const SizedBox(height: 12),

                                    // Vendor info chip
                                    Row(
                                      children: [
                                        const Icon(Icons.verified_rounded, color: AppColors.accent, size: 16),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Supplied by $vendorName · $location',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 32, color: Color(0xFFF1F5F9)),

                                    // ── Rental Type Selection (Hourly vs 24h Daily) ──
                                    Text(
                                      'SELECT RENTAL RATE PLAN',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF94A3B8),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        // Hourly Option
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(() => _rentalType = 'hourly'),
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 150),
                                              padding: const EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: _rentalType == 'hourly' ? const Color(0x1206B6D4) : const Color(0xFFF8FAFC),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: _rentalType == 'hourly' ? AppColors.accent : const Color(0xFFE2E8F0),
                                                  width: _rentalType == 'hourly' ? 2 : 1,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Hourly Rate',
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: const Color(0xFF64748B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '₹${_hourlyRate.toInt()} / hr',
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w900,
                                                      color: AppColors.accentDark,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),

                                        // 24h Day Pass Option
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () => setState(() => _rentalType = 'daily'),
                                            child: AnimatedContainer(
                                              duration: const Duration(milliseconds: 150),
                                              padding: const EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: _rentalType == 'daily' ? const Color(0x1206B6D4) : const Color(0xFFF8FAFC),
                                                borderRadius: BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: _rentalType == 'daily' ? AppColors.accent : const Color(0xFFE2E8F0),
                                                  width: _rentalType == 'daily' ? 2 : 1,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '24-Hour Pass (Day)',
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: const Color(0xFF64748B),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '₹${_dailyRate.toInt()} / day',
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w900,
                                                      color: AppColors.textPrimary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),

                                    // Duration Duration Chips
                                    if (_rentalType == 'hourly') ...[
                                      Text(
                                        'RENTAL DURATION (HOURS)',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF94A3B8),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [2, 4, 6, 8, 12, 18, 24].map((h) {
                                          final isSel = _hours == h;
                                          return GestureDetector(
                                            onTap: () => setState(() => _hours = h),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                              decoration: BoxDecoration(
                                                color: isSel ? AppColors.primary : const Color(0xFFF1F5F9),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '$h Hours',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                                                  color: isSel ? Colors.white : const Color(0xFF475569),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ] else ...[
                                      Text(
                                        'RENTAL DURATION (DAYS)',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: const Color(0xFF94A3B8),
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 8,
                                        children: [1, 2, 3, 5, 7, 14].map((d) {
                                          final isSel = _days == d;
                                          return GestureDetector(
                                            onTap: () => setState(() => _days = d),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                              decoration: BoxDecoration(
                                                color: isSel ? AppColors.primary : const Color(0xFFF1F5F9),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '$d Day${d > 1 ? 's' : ''}',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 12,
                                                  fontWeight: isSel ? FontWeight.w700 : FontWeight.w600,
                                                  color: isSel ? Colors.white : const Color(0xFF475569),
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                    const SizedBox(height: 20),

                                    // Quantity Selector
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Quantity of Units:',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF1F5F9),
                                            borderRadius: BorderRadius.circular(10),
                                            border: Border.all(color: const Color(0xFFE2E8F0)),
                                          ),
                                          child: Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.remove_rounded, size: 16),
                                                onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                                              ),
                                              Text(
                                                '$_quantity',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.add_rounded, size: 16),
                                                onPressed: () => setState(() => _quantity++),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 32, color: Color(0xFFF1F5F9)),

                                    // Price Breakdown Box
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _rentalType == 'hourly'
                                                    ? '₹${_hourlyRate.toInt()} × $_hours hrs × $_quantity'
                                                    : '₹${_dailyRate.toInt()} × $_days day${_days > 1 ? 's' : ''} × $_quantity',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 13,
                                                  color: const Color(0xFF64748B),
                                                ),
                                              ),
                                              Text(
                                                '₹${_calculatedTotal.toStringAsFixed(0)}',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Estimated Total (excl. 10% tax):',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                              Text(
                                                '₹${_calculatedTotal.toStringAsFixed(0)}',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                  color: AppColors.accentDark,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 24),

                                    // Action Buttons
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: AppColors.primary,
                                              side: const BorderSide(color: AppColors.primary, width: 1.5),
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                            ),
                                            onPressed: _addToCart,
                                            child: Text(
                                              'Add to Cart',
                                              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.accent,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                            ),
                                            onPressed: _bookNow,
                                            child: Text(
                                              'Instant Book Now',
                                              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 14),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const WebFooter(),
        ],
      ),
    );
  }
}
