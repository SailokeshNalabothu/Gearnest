import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../utils/catalog_data.dart';
import '../../widgets/web_shell.dart';

String _itemImageUrl(String name, String category, [List<dynamic>? images]) {
  if (images != null && images.isNotEmpty && images.first is String) {
    return images.first as String;
  }
  final n = name.toLowerCase();
  final c = category.toLowerCase();
  if (n.contains('shamiyana') || n.contains('marquee') || n.contains('tent') || c == 'tent') {
    return 'https://images.unsplash.com/photo-1519225421980-715cb0215aed?w=600&q=80';
  }
  if (n.contains('floral') || n.contains('decor') || n.contains('flower') || n.contains('backdrop') || c == 'decor') {
    return 'https://images.unsplash.com/photo-1519741497674-611481863552?w=600&q=80';
  }
  if (n.contains('pa system') || n.contains('speaker') || n.contains('sound') || n.contains('dj') || c == 'sound') {
    return 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600&q=80';
  }
  if (n.contains('microphone') || n.contains('mic')) {
    return 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?w=600&q=80';
  }
  if (n.contains('led') || n.contains('light') || n.contains('beam') || c == 'lighting') {
    return 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=600&q=80';
  }
  if (n.contains('stage') || n.contains('truss') || c == 'staging') {
    return 'https://images.unsplash.com/photo-1505236858219-8359eb29e329?w=600&q=80';
  }
  if (n.contains('chair') || n.contains('sofa') || n.contains('lounge') || c == 'furniture') {
    return 'https://images.unsplash.com/photo-1464366400600-7168b8af9bc3?w=600&q=80';
  }
  if (n.contains('projector') || n.contains('video') || n.contains('camera') || c == 'photography') {
    return 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=600&q=80';
  }
  if (n.contains('buffet') || n.contains('chafing') || n.contains('catering') || c == 'catering') {
    return 'https://images.unsplash.com/photo-1555244162-803834f70033?w=600&q=80';
  }
  return 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600&q=80';
}

class WebCategoriesScreen extends StatefulWidget {
  const WebCategoriesScreen({super.key});

  @override
  State<WebCategoriesScreen> createState() => _WebCategoriesScreenState();
}

class _WebCategoriesScreenState extends State<WebCategoriesScreen> {
  String _selectedCategory = 'All';
  String _selectedCity = 'All';
  String _pricingMode = 'All'; // 'All', 'Hourly', 'Daily'
  double _maxPrice = 10000;
  double _minRating = 0;
  String _sortBy = 'Popular';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  final _categories = [
    'All',
    'Sound',
    'Lighting',
    'Tent',
    'Staging',
    'Decor',
    'Furniture',
    'Photography',
    'Catering',
  ];

  final _cities = [
    'All',
    'Bangalore',
    'Mumbai',
    'Delhi NCR',
    'Hyderabad',
    'Chennai',
    'Pune',
  ];

  final _sortOptions = ['Popular', 'Price: Low–High', 'Price: High–Low', 'Rating'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'All';
      _selectedCity = 'All';
      _pricingMode = 'All';
      _maxPrice = 10000;
      _minRating = 0;
      _sortBy = 'Popular';
      _searchQuery = '';
      _searchCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    // ── Breadcrumb + Header ─────────────────────────────────────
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
                        Text(
                          'Browse Equipment Catalog',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Top Search & Quick Category Bar ─────────────────────────
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: AppColors.softShadow,
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    children: [
                                      const SizedBox(width: 14),
                                      const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: TextField(
                                          controller: _searchCtrl,
                                          onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 14,
                                            color: AppColors.textPrimary,
                                          ),
                                          decoration: InputDecoration(
                                            hintText: 'Search equipment name, specs, city or vendor…',
                                            hintStyle: GoogleFonts.plusJakartaSans(
                                              color: const Color(0xFF94A3B8),
                                              fontSize: 14,
                                            ),
                                            border: InputBorder.none,
                                            isDense: true,
                                          ),
                                        ),
                                      ),
                                      if (_searchQuery.isNotEmpty)
                                        IconButton(
                                          icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF94A3B8)),
                                          onPressed: () {
                                            _searchCtrl.clear();
                                            setState(() => _searchQuery = '');
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Pricing Mode Selector
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: ['All Rates', 'Hourly (/hr)', '24h Day Pass'].map((mode) {
                                    final isSel = (_pricingMode == 'All' && mode == 'All Rates') ||
                                        (_pricingMode == 'Hourly' && mode == 'Hourly (/hr)') ||
                                        (_pricingMode == 'Daily' && mode == '24h Day Pass');
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          if (mode == 'All Rates') _pricingMode = 'All';
                                          if (mode == 'Hourly (/hr)') _pricingMode = 'Hourly';
                                          if (mode == '24h Day Pass') _pricingMode = 'Daily';
                                        });
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isSel ? Colors.white : Colors.transparent,
                                          borderRadius: BorderRadius.circular(8),
                                          boxShadow: isSel
                                              ? const [
                                                  BoxShadow(
                                                    color: Color(0x0F0F172A),
                                                    blurRadius: 4,
                                                    offset: Offset(0, 2),
                                                  )
                                                ]
                                              : [],
                                        ),
                                        child: Text(
                                          mode,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                            color: isSel ? AppColors.accentDark : const Color(0xFF64748B),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Category pill strip
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _categories.map((cat) {
                                final isSelected = _selectedCategory == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedCategory = cat),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 150),
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: isSelected ? AppColors.primary : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        cat,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 13,
                                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                          color: isSelected ? Colors.white : const Color(0xFF475569),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── 2-Column: Sidebar Filters + Items Grid ───────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Filter Sidebar
                        SizedBox(
                          width: 260,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                              boxShadow: AppColors.softShadow,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Filters',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _resetFilters,
                                      child: Text(
                                        'Reset All',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 28, color: Color(0xFFF1F5F9)),

                                // City Filter
                                Text(
                                  'EVENT LOCATION',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ..._cities.map((city) {
                                  final isSel = _selectedCity == city;
                                  return GestureDetector(
                                    onTap: () => setState(() => _selectedCity = city),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      margin: const EdgeInsets.only(bottom: 4),
                                      decoration: BoxDecoration(
                                        color: isSel ? const Color(0x1506B6D4) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            size: 16,
                                            color: isSel ? AppColors.accent : const Color(0xFF94A3B8),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            city,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                              color: isSel ? AppColors.accentDark : AppColors.textPrimary,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (isSel) const Icon(Icons.check_rounded, size: 16, color: AppColors.accent),
                                        ],
                                      ),
                                    ),
                                  );
                                }),

                                const Divider(height: 28, color: Color(0xFFF1F5F9)),

                                // Max Price Slider
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'MAX BUDGET',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF94A3B8),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      '₹${_maxPrice.toInt()}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.accentDark,
                                      ),
                                    ),
                                  ],
                                ),
                                Slider(
                                  value: _maxPrice,
                                  min: 500,
                                  max: 10000,
                                  divisions: 19,
                                  activeColor: AppColors.accent,
                                  inactiveColor: const Color(0xFFE2E8F0),
                                  onChanged: (v) => setState(() => _maxPrice = v),
                                ),

                                const Divider(height: 28, color: Color(0xFFF1F5F9)),

                                // Minimum Rating
                                Text(
                                  'MINIMUM RATING',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF94A3B8),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ...[0.0, 4.5, 4.0].map((rating) {
                                  final isSel = _minRating == rating;
                                  final label = rating == 0.0 ? 'Any Rating' : '$rating+ Stars';
                                  return GestureDetector(
                                    onTap: () => setState(() => _minRating = rating),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                                      margin: const EdgeInsets.only(bottom: 4),
                                      decoration: BoxDecoration(
                                        color: isSel ? const Color(0x1506B6D4) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.star_rounded,
                                            size: 16,
                                            color: rating > 0 ? const Color(0xFFF59E0B) : const Color(0xFF94A3B8),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            label,
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                              color: isSel ? AppColors.accentDark : AppColors.textPrimary,
                                            ),
                                          ),
                                          const Spacer(),
                                          if (isSel) const Icon(Icons.check_rounded, size: 16, color: AppColors.accent),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 28),

                        // Right: Catalog Stream & Products Grid
                        Expanded(
                          child: StreamBuilder<List<Map<String, dynamic>>>(
                            stream: FirebaseService().streamEquipmentItems(),
                            builder: (context, snapshot) {
                              var items = (snapshot.data != null && snapshot.data!.isNotEmpty)
                                  ? snapshot.data!
                                  : defaultCatalogItems;

                              // 1. Category filter
                              if (_selectedCategory != 'All') {
                                items = items.where((i) {
                                  final c = (i['category'] as String?)?.toLowerCase() ?? '';
                                  return c == _selectedCategory.toLowerCase();
                                }).toList();
                              }

                              // 2. City filter
                              if (_selectedCity != 'All') {
                                items = items.where((i) {
                                  final loc = (i['location'] as String?)?.toLowerCase() ?? '';
                                  return loc.contains(_selectedCity.toLowerCase());
                                }).toList();
                              }

                              // 3. Search query
                              if (_searchQuery.isNotEmpty) {
                                items = items.where((i) {
                                  final name = (i['name'] as String? ?? '').toLowerCase();
                                  final desc = (i['description'] as String? ?? '').toLowerCase();
                                  final cat = (i['category'] as String? ?? '').toLowerCase();
                                  final vendor = (i['vendorName'] as String? ?? '').toLowerCase();
                                  final loc = (i['location'] as String? ?? '').toLowerCase();
                                  return name.contains(_searchQuery) ||
                                      desc.contains(_searchQuery) ||
                                      cat.contains(_searchQuery) ||
                                      vendor.contains(_searchQuery) ||
                                      loc.contains(_searchQuery);
                                }).toList();
                              }

                              // 4. Budget filter
                              items = items.where((i) {
                                final amt = (i['priceAmount'] as num?)?.toDouble() ??
                                    (i['pricePerDay'] as num?)?.toDouble() ??
                                    1000.0;
                                return amt <= _maxPrice;
                              }).toList();

                              // 5. Rating filter
                              if (_minRating > 0) {
                                items = items.where((i) {
                                  final r = (i['rating'] as num?)?.toDouble() ?? 0.0;
                                  return r >= _minRating;
                                }).toList();
                              }

                              // 6. Sorting
                              if (_sortBy == 'Price: Low–High') {
                                items.sort((a, b) {
                                  final pA = (a['pricePerDay'] ?? a['priceAmount'] ?? 0) as num;
                                  final pB = (b['pricePerDay'] ?? b['priceAmount'] ?? 0) as num;
                                  return pA.compareTo(pB);
                                });
                              } else if (_sortBy == 'Price: High–Low') {
                                items.sort((a, b) {
                                  final pA = (a['pricePerDay'] ?? a['priceAmount'] ?? 0) as num;
                                  final pB = (b['pricePerDay'] ?? b['priceAmount'] ?? 0) as num;
                                  return pB.compareTo(pA);
                                });
                              } else if (_sortBy == 'Rating') {
                                items.sort((a, b) {
                                  final rA = (a['rating'] ?? 0) as num;
                                  final rB = (b['rating'] ?? 0) as num;
                                  return rB.compareTo(rA);
                                });
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Sort header
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Showing ${items.length} verified item${items.length == 1 ? '' : 's'}',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            'Sort by:',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 13,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ..._sortOptions.map((s) => Padding(
                                                padding: const EdgeInsets.only(left: 6),
                                                child: GestureDetector(
                                                  onTap: () => setState(() => _sortBy = s),
                                                  child: Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                    decoration: BoxDecoration(
                                                      color: _sortBy == s ? AppColors.accent : const Color(0xFFF1F5F9),
                                                      borderRadius: BorderRadius.circular(16),
                                                    ),
                                                    child: Text(
                                                      s,
                                                      style: GoogleFonts.plusJakartaSans(
                                                        fontSize: 12,
                                                        fontWeight: _sortBy == s ? FontWeight.w700 : FontWeight.w500,
                                                        color: _sortBy == s ? Colors.white : const Color(0xFF475569),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              )),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  if (items.isEmpty)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 80),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: Column(
                                        children: [
                                          const Icon(Icons.search_off_rounded, size: 64, color: Color(0xFFCBD5E1)),
                                          const SizedBox(height: 16),
                                          Text(
                                            'No matching equipment found',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Try selecting "All" categories or increasing your budget slider.',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 14,
                                              color: const Color(0xFF64748B),
                                            ),
                                          ),
                                          const SizedBox(height: 20),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: AppColors.primary,
                                              foregroundColor: Colors.white,
                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                            ),
                                            onPressed: _resetFilters,
                                            child: Text('Reset Filters', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
                                          ),
                                        ],
                                      ),
                                    )
                                  else
                                    GridView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 20,
                                        mainAxisSpacing: 20,
                                        childAspectRatio: 0.70,
                                      ),
                                      itemCount: items.length,
                                      itemBuilder: (_, i) => _WebProductCard(item: items[i]),
                                    ),
                                ],
                              );
                            },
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

class _WebProductCard extends StatefulWidget {
  final Map<String, dynamic> item;
  const _WebProductCard({required this.item});

  @override
  State<_WebProductCard> createState() => _WebProductCardState();
}

class _WebProductCardState extends State<_WebProductCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final name = widget.item['name'] as String? ?? 'Equipment';
    final category = widget.item['category'] as String? ?? 'General';
    final hourlyRate = (widget.item['hourlyRate'] as num?)?.toDouble() ?? 200.0;
    final dailyRate = (widget.item['pricePerDay'] as num?)?.toDouble() ??
        (widget.item['priceAmount'] as num?)?.toDouble() ??
        1500.0;
    final rating = (widget.item['rating'] as num?)?.toDouble() ?? 4.8;
    final reviews = (widget.item['reviews'] as num?)?.toInt() ?? 80;
    final id = widget.item['id'] as String? ?? 'gear-1';
    final location = widget.item['location'] as String? ?? 'Verified Vendor';
    final vendorName = widget.item['vendorName'] as String? ?? 'Pro Partner';
    final imageUrl = _itemImageUrl(name, category, widget.item['images'] as List<dynamic>?);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/equipment-detail/$id'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.identity()..scale(_hovered ? 1.02 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered ? AppColors.accent.withValues(alpha: 0.5) : const Color(0xFFE2E8F0),
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.15),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    )
                  ]
                : AppColors.softShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Thumbnail
              Expanded(
                flex: 5,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: const Color(0xFFF1F5F9),
                          child: const Icon(Icons.image_outlined, color: Color(0xFF94A3B8), size: 40),
                        ),
                      ),
                    ),
                    // Category Badge
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          category,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    // Rating Badge
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                            const SizedBox(width: 3),
                            Text(
                              '$rating',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Details
              Expanded(
                flex: 6,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 6),

                      // Vendor & Location
                      Row(
                        children: [
                          const Icon(Icons.verified_rounded, color: AppColors.accent, size: 14),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '$vendorName · $location',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      // Price Block (Hourly + Daily)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF1F5F9)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hourly Rate',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                Text(
                                  '₹${hourlyRate.toInt()}/hr',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.accentDark,
                                  ),
                                ),
                              ],
                            ),
                            Container(width: 1, height: 24, color: const Color(0xFFE2E8F0)),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Full Day (24h)',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF94A3B8),
                                  ),
                                ),
                                Text(
                                  '₹${dailyRate.toInt()}/day',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Action Button
                      Container(
                        width: double.infinity,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: _hovered ? AppColors.accentGradient : null,
                          color: _hovered ? null : AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Rent Equipment',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
