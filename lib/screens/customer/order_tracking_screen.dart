import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;
import '../../theme/app_theme.dart';
import '../../services/firebase_service.dart';
import '../../models/order_model.dart';
import '../../widgets/web_shell.dart';

String _orderCodeFromId(String docId) {
  final rng = math.Random(docId.hashCode.abs());
  const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  final alpha = List.generate(4, (_) => letters[rng.nextInt(letters.length)]).join();
  final nums = List.generate(4, (_) => rng.nextInt(10)).join();
  return 'AL$alpha$nums';
}

class OrderTrackingScreen extends StatefulWidget {
  final String? orderId;
  const OrderTrackingScreen({super.key, this.orderId});

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final service = FirebaseService();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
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
                      // ── Top Breadcrumb & Navigation ─────────────────────────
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
                            'Order History & Live Tracking',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Header Title ────────────────────────────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'REAL-TIME DELIVERY PIPELINE',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.accentDark,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Order Status & Tracking',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            ),
                            onPressed: () => context.go('/categories'),
                            icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                            label: Text(
                              'Rent More Gear',
                              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),

                      // ── Orders Stream ───────────────────────────────────────
                      StreamBuilder<List<OrderModel>>(
                        stream: service.getCustomerOrders(uid),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 60),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final orders = snapshot.data ?? [];

                          if (orders.isEmpty) {
                            return _buildEmptyState(context);
                          }

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: orders.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 24),
                            itemBuilder: (context, i) {
                              final order = orders[i];
                              return _CustomerOrderCard(order: order, service: service);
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
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.receipt_long_outlined, size: 40, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 20),
          Text(
            'No Active Orders Yet',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Explore our equipment catalog and rent sound systems, staging, tents, or lighting for your event.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
            onPressed: () => context.go('/categories'),
            child: Text(
              'Browse Equipment Catalog',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerOrderCard extends StatelessWidget {
  final OrderModel order;
  final FirebaseService service;

  const _CustomerOrderCard({required this.order, required this.service});

  @override
  Widget build(BuildContext context) {
    final orderCode = _orderCodeFromId(order.id);
    final isRejected = order.status.toLowerCase() == 'rejected';
    final isDelivered = order.trackingStep >= 4 && !isRejected;
    final isCompleted = order.trackingStep >= 5 && !isRejected;

    // Step definitions
    final steps = [
      {'label': 'PLACED', 'title': 'Request Sent'},
      {'label': 'CONFIRMED', 'title': 'Vendor Accepted'},
      {'label': 'PREPARED', 'title': 'Gear Packed'},
      {'label': 'OUT FOR DELIVERY', 'title': 'On The Way'},
      {'label': 'DELIVERED', 'title': 'Setup at Venue'},
      {'label': 'COMPLETED', 'title': 'Event Finished'},
    ];

    final currentStep = order.trackingStep.clamp(0, 5);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Order Card Header ───────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'ORDER #$orderCode',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildStatusBadge(order.status, isRejected),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Ordered on ${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} at ${order.createdAt.hour.toString().padLeft(2, '0')}:${order.createdAt.minute.toString().padLeft(2, '0')}',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total Amount',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    Text(
                      '₹${order.total.toStringAsFixed(0)}',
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

          // ── Stepper Pipeline ────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DELIVERY PROGRESS TRACKER',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 20),

                // 6-Step Horizontal Progress Bar
                Row(
                  children: List.generate(steps.length, (idx) {
                    final isDone = idx <= currentStep && !isRejected;
                    final isCurrent = idx == currentStep && !isRejected;
                    final isLast = idx == steps.length - 1;

                    return Expanded(
                      child: Row(
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isRejected && isCurrent
                                      ? const Color(0xFFEF4444)
                                      : isDone
                                          ? AppColors.primary
                                          : const Color(0xFFF1F5F9),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isDone ? AppColors.accent : const Color(0xFFCBD5E1),
                                    width: isCurrent ? 2.5 : 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: isDone
                                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                                      : Text(
                                          '${idx + 1}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF94A3B8),
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                steps[idx]['label']!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: isDone ? FontWeight.w800 : FontWeight.w600,
                                  color: isDone ? AppColors.textPrimary : const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                height: 3,
                                margin: const EdgeInsets.only(bottom: 24, left: 4, right: 4),
                                color: idx < currentStep && !isRejected
                                    ? AppColors.accent
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                ),

                // Tracking Note
                if (order.trackingNote.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0x1006B6D4),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0x3006B6D4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline_rounded, color: AppColors.accentDark, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Vendor Note: ${order.trackingNote}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const Divider(height: 36, color: Color(0xFFF1F5F9)),

                // ── Ordered Items List ────────────────────────────────────────
                Text(
                  'BOOKED EQUIPMENT ITEMS',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 12),
                ...order.items.map((item) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '${item.name} (Qty: ${item.quantity})',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${(item.price * item.quantity).toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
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
    );
  }

  Widget _buildStatusBadge(String status, bool isRejected) {
    Color bg = const Color(0xFFFEF3C7);
    Color fg = const Color(0xFF92400E);
    String label = status;

    if (isRejected) {
      bg = const Color(0xFFFEE2E2);
      fg = const Color(0xFF991B1B);
    } else if (status.toLowerCase() == 'confirmed') {
      bg = const Color(0xFFE0F2FE);
      fg = const Color(0xFF0369A1);
    } else if (status.toLowerCase() == 'delivered' || status.toLowerCase() == 'completed') {
      bg = const Color(0xFFDCFCE7);
      fg = const Color(0xFF166534);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
