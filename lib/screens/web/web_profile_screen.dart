import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/web_shell.dart';

class WebProfileScreen extends StatefulWidget {
  const WebProfileScreen({super.key});

  @override
  State<WebProfileScreen> createState() => _WebProfileScreenState();
}

class _WebProfileScreenState extends State<WebProfileScreen> {
  final FirebaseService _service = FirebaseService();

  void _showEditProfileDialog(BuildContext context, UserModel user) {
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final locationCtrl = TextEditingController(text: user.location);
    final shopCtrl = TextEditingController(text: user.shopName ?? '');
    final pinCtrl = TextEditingController(text: user.pincode ?? '');
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              'Edit Profile',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: AppColors.textPrimary,
              ),
            ),
            content: SizedBox(
              width: 440,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTextField(label: 'Full Name', controller: nameCtrl, icon: Icons.person_outline),
                    const SizedBox(height: 14),
                    _buildTextField(label: 'Phone Number', controller: phoneCtrl, icon: Icons.phone_outlined),
                    const SizedBox(height: 14),
                    _buildTextField(label: 'City / Location', controller: locationCtrl, icon: Icons.location_on_outlined),
                    if (user.role == 'Vendor') ...[
                      const SizedBox(height: 14),
                      _buildTextField(label: 'Shop / Business Name', controller: shopCtrl, icon: Icons.storefront_outlined),
                      const SizedBox(height: 14),
                      _buildTextField(label: 'Pincode', controller: pinCtrl, icon: Icons.pin_drop_outlined),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(dialogCtx),
                child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF64748B))),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                        setDialogState(() => isSaving = true);
                        try {
                          final updated = UserModel(
                            id: user.id,
                            name: nameCtrl.text.trim().isEmpty ? user.name : nameCtrl.text.trim(),
                            email: user.email,
                            phone: phoneCtrl.text.trim(),
                            location: locationCtrl.text.trim().isEmpty ? 'Not set' : locationCtrl.text.trim(),
                            role: user.role,
                            createdAt: user.createdAt,
                            shopName: shopCtrl.text.trim().isEmpty ? null : shopCtrl.text.trim(),
                            pincode: pinCtrl.text.trim().isEmpty ? null : pinCtrl.text.trim(),
                          );
                          await _service.updateUserProfile(updated);
                          if (dialogCtx.mounted) {
                            Navigator.pop(dialogCtx);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile updated successfully!'),
                                backgroundColor: Color(0xFF10B981),
                              ),
                            );
                          }
                        } catch (e) {
                          setDialogState(() => isSaving = false);
                          if (dialogCtx.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Failed to update: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      },
                child: isSaving
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Save Changes', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: controller,
            style: GoogleFonts.plusJakartaSans(fontSize: 14, color: AppColors.textPrimary),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.accent, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              isDense: true,
            ),
          ),
        ),
      ],
    );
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
                child: StreamBuilder<UserModel?>(
                  stream: _service.userProfileStream(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(80),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final user = snapshot.data ??
                        UserModel(
                          id: FirebaseAuth.instance.currentUser?.uid ?? '',
                          name: FirebaseAuth.instance.currentUser?.displayName ?? 'User',
                          email: FirebaseAuth.instance.currentUser?.email ?? '',
                          phone: '',
                          location: 'Not set',
                          createdAt: DateTime.now(),
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Breadcrumb ─────────────────────────────────────────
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
                              'My Account & Profile',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Hero Profile Header Card ───────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x3306B6D4),
                                blurRadius: 24,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  gradient: AppColors.accentGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x4006B6D4),
                                      blurRadius: 16,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          user.name,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 26,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: user.role == 'Vendor'
                                                ? const Color(0x25F59E0B)
                                                : const Color(0x2506B6D4),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: user.role == 'Vendor'
                                                  ? const Color(0xFFF59E0B)
                                                  : AppColors.accent,
                                            ),
                                          ),
                                          child: Text(
                                            user.role.toUpperCase(),
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: user.role == 'Vendor'
                                                  ? const Color(0xFFF59E0B)
                                                  : AppColors.accent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      user.email,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        color: const Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF64748B)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Member since ${DateFormat('MMMM yyyy').format(user.createdAt)}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF334155),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                ),
                                onPressed: () => _showEditProfileDialog(context, user),
                                icon: const Icon(Icons.edit_rounded, size: 16, color: AppColors.accent),
                                label: Text(
                                  'Edit Profile',
                                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // ── Main Profile Grid ──────────────────────────────────
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left: Personal Information
                            Expanded(
                              flex: 3,
                              child: Container(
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
                                      'Personal Information',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    _buildInfoRow(
                                      icon: Icons.email_outlined,
                                      label: 'Email Address',
                                      value: user.email,
                                    ),
                                    const Divider(height: 24, color: Color(0xFFF1F5F9)),
                                    _buildInfoRow(
                                      icon: Icons.phone_outlined,
                                      label: 'Contact Number',
                                      value: user.phone.isNotEmpty ? user.phone : 'Not provided yet',
                                    ),
                                    const Divider(height: 24, color: Color(0xFFF1F5F9)),
                                    _buildInfoRow(
                                      icon: Icons.location_on_outlined,
                                      label: 'Delivery / Event City',
                                      value: user.location.isNotEmpty ? user.location : 'Not set',
                                    ),
                                    if (user.role == 'Vendor') ...[
                                      const Divider(height: 24, color: Color(0xFFF1F5F9)),
                                      _buildInfoRow(
                                        icon: Icons.storefront_outlined,
                                        label: 'Shop / Brand Name',
                                        value: user.shopName ?? 'Not specified',
                                      ),
                                      const Divider(height: 24, color: Color(0xFFF1F5F9)),
                                      _buildInfoRow(
                                        icon: Icons.pin_drop_outlined,
                                        label: 'Postal Pincode',
                                        value: user.pincode ?? 'Not set',
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),

                            // Right: Account Actions & Quick Navigation
                            Expanded(
                              flex: 2,
                              child: Column(
                                children: [
                                  Container(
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
                                        Text(
                                          'Quick Actions',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        if (user.role == 'Vendor') ...[
                                          _buildActionTile(
                                            icon: Icons.dashboard_outlined,
                                            title: 'Vendor Dashboard',
                                            subtitle: 'Overview of bookings & revenue',
                                            onTap: () => context.go('/vendor-dashboard'),
                                          ),
                                          const SizedBox(height: 10),
                                          _buildActionTile(
                                            icon: Icons.add_box_outlined,
                                            title: 'Add New Equipment',
                                            subtitle: 'List gear with hourly & daily rates',
                                            onTap: () => context.go('/add-product'),
                                          ),
                                          const SizedBox(height: 10),
                                          _buildActionTile(
                                            icon: Icons.inventory_2_outlined,
                                            title: 'Manage Customer Orders',
                                            subtitle: 'Accept bookings & dispatch deliveries',
                                            onTap: () => context.go('/vendor-orders'),
                                          ),
                                        ] else ...[
                                          _buildActionTile(
                                            icon: Icons.shopping_bag_outlined,
                                            title: 'Browse Equipment Catalog',
                                            subtitle: 'Explore event rentals',
                                            onTap: () => context.go('/categories'),
                                          ),
                                          const SizedBox(height: 10),
                                          _buildActionTile(
                                            icon: Icons.receipt_long_outlined,
                                            title: 'Order History & Live Tracking',
                                            subtitle: 'Track your equipment deliveries',
                                            onTap: () => context.go('/order-tracking'),
                                          ),
                                          const SizedBox(height: 10),
                                          _buildActionTile(
                                            icon: Icons.shopping_cart_outlined,
                                            title: 'My Cart',
                                            subtitle: 'Review pending rentals',
                                            onTap: () => context.go('/cart'),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        _buildActionTile(
                                          icon: Icons.chat_bubble_outline_rounded,
                                          title: 'Vendor Chats',
                                          subtitle: 'Direct messaging',
                                          onTap: () => context.go('/chat'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Sign Out Button
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFFEE2E2)),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () async {
                                          await FirebaseAuth.instance.signOut();
                                          if (context.mounted) {
                                            context.go('/login');
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 20),
                                              const SizedBox(width: 8),
                                              Text(
                                                'Sign Out of GearNest',
                                                style: GoogleFonts.plusJakartaSans(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 14,
                                                  color: const Color(0xFFEF4444),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          const WebFooter(),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.accent, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
