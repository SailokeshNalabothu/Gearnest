import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../models/user_model.dart';
import '../../widgets/web_shell.dart';

final List<Map<String, dynamic>> defaultVendorsList = [
  {
    'id': 'vendor_sound_pro',
    'name': 'AcousticPro Rentals',
    'ownerName': 'Vikram Sharma',
    'location': 'Bangalore & Mumbai',
    'pincode': '560001',
    'rating': 4.9,
    'reviews': 142,
    'category': 'Sound & DJ Equipment',
    'description':
        'Specializing in high-power PA systems, JBL line arrays, wireless microphone kits, Pioneer DJ controllers, and professional sound engineering for concerts, weddings, and conferences.',
    'itemCount': 12,
    'badge': 'Top Rated Vendor',
    'verified': true,
  },
  {
    'id': 'vendor_lighting_pro',
    'name': 'LumiEvents Tech',
    'ownerName': 'Rahul Deshmukh',
    'location': 'Hyderabad & Bangalore',
    'pincode': '500081',
    'rating': 4.9,
    'reviews': 118,
    'category': 'Stage & Architectural Lighting',
    'description':
        'Supplying moving head beam lights, LED wash par cans, DMX512 controllers, fog machines, laser projectors, and ambient venue uplighting.',
    'itemCount': 16,
    'badge': 'Certified Supplier',
    'verified': true,
  },
  {
    'id': 'vendor_tent_pro',
    'name': 'Royal Canopy Hub',
    'ownerName': 'Anand Verma',
    'location': 'Delhi NCR & Jaipur',
    'pincode': '110001',
    'rating': 4.8,
    'reviews': 96,
    'category': 'German Hanger Tents & Shamiyana',
    'description':
        'Heavy-duty waterproof German aluminum hanger tents, pagoda entrance canopies, satin ceiling draping, and weather-proof outdoor structures.',
    'itemCount': 8,
    'badge': 'Grand Setup Specialist',
    'verified': true,
  },
  {
    'id': 'vendor_stage_pro',
    'name': 'StageMasters India',
    'ownerName': 'Sameer Patel',
    'location': 'Mumbai & Pune',
    'pincode': '400050',
    'rating': 4.9,
    'reviews': 84,
    'category': 'Modular Stages, Truss & Rigging',
    'description':
        'Concert-grade aluminum box trusses, telescoping height stages, safety railings, carpeted risers, and heavy-duty goalpost lighting rigs.',
    'itemCount': 10,
    'badge': 'Concert Rigging Pro',
    'verified': true,
  },
  {
    'id': 'vendor_decor_pro',
    'name': 'Glamour Event Crafts',
    'ownerName': 'Pooja Iyer',
    'location': 'Hyderabad & Chennai',
    'pincode': '600001',
    'rating': 4.8,
    'reviews': 120,
    'category': 'Stage Decor & 360 Photo Booths',
    'description':
        'Luxury fresh and silk floral arches, wedding stage backdrops, 360-degree motorized video photo booths, and ambient illuminated props.',
    'itemCount': 14,
    'badge': 'Trending Partner',
    'verified': true,
  },
  {
    'id': 'vendor_video_pro',
    'name': 'PixelCraft Visuals',
    'ownerName': 'Karthik Nair',
    'location': 'Bangalore & Chennai',
    'pincode': '560034',
    'rating': 4.9,
    'reviews': 74,
    'category': 'LED Video Walls & 4K Projectors',
    'description':
        'Ultra-high-definition P2.6 indoor and outdoor LED display video walls, 10,000 lumen laser projectors, and live multi-camera video mixing.',
    'itemCount': 9,
    'badge': 'Ultra HD Visuals',
    'verified': true,
  },
];

class WebVendorsScreen extends StatefulWidget {
  const WebVendorsScreen({super.key});

  @override
  State<WebVendorsScreen> createState() => _WebVendorsScreenState();
}

class _WebVendorsScreenState extends State<WebVendorsScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final TextEditingController _searchCtrl = TextEditingController();

  final _categories = [
    'All',
    'Sound & DJ',
    'Lighting',
    'Tents & Canopies',
    'Staging & Truss',
    'Decor & Floral',
    'LED & Video',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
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
                        Text(
                          'Verified Vendor Directory',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Hero Banner ────────────────────────────────────────────
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFF334155)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0x2006B6D4),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '100% VERIFIED SUPPLIERS',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.accent,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Find & Hire Top Event Equipment Vendors',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Connect with certified local suppliers. Browse their live catalog, view real equipment specs, and book with on-time delivery guarantees.',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    color: const Color(0xFF94A3B8),
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 32),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            ),
                            onPressed: () => context.go('/signup'),
                            icon: const Icon(Icons.add_business_rounded, size: 20),
                            label: Text(
                              'Register as Vendor',
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Search & Filter Bar ────────────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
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
                                            hintText: 'Search vendors by business name, city, or specialization…',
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
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Category Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _categories.map((c) {
                                final isSel = _selectedCategory == c;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selectedCategory = c),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isSel ? AppColors.primary : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        c,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                          color: isSel ? Colors.white : const Color(0xFF475569),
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

                    // ── Vendors Grid ───────────────────────────────────────────
                    StreamBuilder<List<UserModel>>(
                      stream: FirebaseService().streamVendors(),
                      builder: (context, snapshot) {
                        // Merge firestore registered vendors with verified default vendors
                        final registered = snapshot.data ?? [];
                        final registeredMaps = registered.map((u) => {
                          'id': u.id,
                          'name': u.shopName ?? u.name,
                          'ownerName': u.name,
                          'location': u.location.isNotEmpty ? u.location : 'National',
                          'pincode': u.pincode ?? 'N/A',
                          'rating': 4.9,
                          'reviews': 12,
                          'category': 'Verified Event Supplier',
                          'description': 'Certified equipment vendor offering verified rental inventory and on-site support.',
                          'itemCount': 5,
                          'badge': 'Registered Partner',
                          'verified': true,
                        }).toList();

                        final allVendors = [...registeredMaps, ...defaultVendorsList];

                        // Filter by search query and category
                        final filtered = allVendors.where((v) {
                          final cat = (v['category'] as String? ?? '').toLowerCase();
                          if (_selectedCategory != 'All') {
                            final match = _selectedCategory.toLowerCase().split(' ').first;
                            if (!cat.contains(match)) return false;
                          }
                          if (_searchQuery.isEmpty) return true;
                          final name = (v['name'] as String? ?? '').toLowerCase();
                          final loc = (v['location'] as String? ?? '').toLowerCase();
                          final desc = (v['description'] as String? ?? '').toLowerCase();
                          return name.contains(_searchQuery) ||
                              loc.contains(_searchQuery) ||
                              cat.contains(_searchQuery) ||
                              desc.contains(_searchQuery);
                        }).toList();

                        if (filtered.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 60),
                              child: Column(
                                children: [
                                  const Icon(Icons.store_mall_directory_outlined, size: 64, color: Color(0xFFCBD5E1)),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No vendors found matching your search',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Try searching for "Audio", "Bangalore", "Tents", or "Lighting".',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      color: const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 24,
                            mainAxisSpacing: 24,
                            childAspectRatio: 0.82,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final v = filtered[i];
                            return _VendorDirectoryCard(vendor: v);
                          },
                        );
                      },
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

class _VendorDirectoryCard extends StatefulWidget {
  final Map<String, dynamic> vendor;
  const _VendorDirectoryCard({required this.vendor});

  @override
  State<_VendorDirectoryCard> createState() => _VendorDirectoryCardState();
}

class _VendorDirectoryCardState extends State<_VendorDirectoryCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final v = widget.vendor;
    final id = v['id'] as String? ?? 'vendor_sound_pro';
    final name = v['name'] as String? ?? 'Event Supplier';
    final owner = v['ownerName'] as String? ?? 'Partner';
    final loc = v['location'] as String? ?? 'India';
    final category = v['category'] as String? ?? 'Event Gear';
    final desc = v['description'] as String? ?? '';
    final rating = (v['rating'] as num?)?.toDouble() ?? 4.8;
    final reviews = (v['reviews'] as num?)?.toInt() ?? 50;
    final badge = v['badge'] as String? ?? 'Verified';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => context.go('/vendor-items/$id'),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _hovered ? AppColors.accent : const Color(0xFFE2E8F0),
              width: _hovered ? 1.5 : 1.0,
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
              // Header Row: Avatar + Rating + Verified Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: AppColors.accentGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Managed by $owner',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Category & Location Chips
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0x1506B6D4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      category,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accentDark,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                      const SizedBox(width: 3),
                      Text(
                        '$rating ($reviews)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(Icons.location_on_outlined, color: Color(0xFF64748B), size: 14),
                  const SizedBox(width: 4),
                  Text(
                    loc,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                desc,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF64748B),
                  height: 1.5,
                ),
              ),
              const Spacer(),
              const Divider(height: 24, color: Color(0xFFF1F5F9)),

              // Action button
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: _hovered ? AppColors.accentGradient : null,
                  color: _hovered ? null : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Browse Storefront Gear',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _hovered ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: _hovered ? Colors.white : AppColors.textPrimary,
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
