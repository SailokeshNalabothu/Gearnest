import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';
import 'web_shared.dart';

class WebSignupScreen extends StatefulWidget {
  const WebSignupScreen({super.key});

  @override
  State<WebSignupScreen> createState() => _WebSignupScreenState();
}

class _WebSignupScreenState extends State<WebSignupScreen>
    with SingleTickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _shopNameCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _loading = false;
  bool _obscure = true;
  String _role = 'Customer';
  String _passwordValue = '';
  String? _error;

  late final AnimationController _animCtrl;
  late final Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeIn = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOutCubic);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _shopNameCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final isVendor = _role == 'Vendor';
      await FirebaseService().signUp(
        _emailCtrl.text.trim(),
        _passCtrl.text,
        _nameCtrl.text.trim(),
        _role,
        location: 'Bangalore',
        shopName: isVendor ? _shopNameCtrl.text.trim() : null,
        pincode: isVendor ? _pincodeCtrl.text.trim() : null,
      );
      if (!mounted) return;
      context.go(isVendor ? '/vendor-dashboard' : '/home');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _handleOAuth({required bool isGoogle}) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await FirebaseService().signInWithOAuth(
        isGoogle: isGoogle,
        defaultRole: _role,
        fallbackName: _nameCtrl.text.trim(),
        defaultLocation: 'Bangalore',
      );
      if (profile == null || !mounted) return;
      context.go(profile.role == 'Vendor' ? '/vendor-dashboard' : '/home');
    } catch (e) {
      if (mounted) setState(() => _error = friendlyAuthError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVendor = _role == 'Vendor';

    return FadeTransition(
      opacity: _fadeIn,
      child: WebAuthScaffold(
        isLoginMode: false,
        showcaseContent: _SignupStudioShowcase(isVendor: isVendor),
        formContent: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (context, cardConstraints) {
              final twoCols = cardConstraints.maxWidth >= 360;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          'Create Account',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.7,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.auto_awesome_rounded,
                              size: 10,
                              color: Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'FREE',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0284C7),
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Select your role and start booking or listing gear today.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  AuthRoleSelector(
                    role: _role,
                    onChanged: (r) => setState(() => _role = r),
                  ),
                  const SizedBox(height: 10),
                  AuthOAuthRow(
                    loading: _loading,
                    onGoogle: () => _handleOAuth(isGoogle: true),
                    onGithub: () => _handleOAuth(isGoogle: false),
                  ),
                  const SizedBox(height: 9),
                  const AuthDivider(text: 'OR REGISTER WITH EMAIL'),
                  const SizedBox(height: 9),
                  if (_error != null) ...[
                    AuthErrorBanner(message: _error!),
                    const SizedBox(height: 10),
                  ],
                  _PairRow(
                    sideBySide: twoCols,
                    first: WebFormField(
                      label: 'Full Name',
                      hint: 'John Doe',
                      controller: _nameCtrl,
                      icon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v?.trim().isEmpty ?? true)
                          ? 'Name is required'
                          : null,
                    ),
                    second: WebFormField(
                      label: 'Email Address',
                      hint: 'you@example.com',
                      controller: _emailCtrl,
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return 'Email is required';
                        if (!text.contains('@')) return 'Invalid email';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  WebFormField(
                    label: 'Password',
                    hint: 'Min. 6 characters',
                    controller: _passCtrl,
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscure,
                    textInputAction:
                        isVendor ? TextInputAction.next : TextInputAction.done,
                    onSubmitted: isVendor ? null : (_) => _signup(),
                    onChanged: (v) => setState(() => _passwordValue = v),
                    suffix: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: const Color(0xFF94A3B8),
                        size: 18,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Password is required';
                      if (v.length < 6) return 'Use at least 6 characters';
                      return null;
                    },
                  ),
                  PasswordStrengthBar(password: _passwordValue),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: isVendor
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: _PairRow(
                              sideBySide: twoCols,
                              first: WebFormField(
                                label: 'Shop Name',
                                hint: 'SoundPro Rentals',
                                controller: _shopNameCtrl,
                                icon: Icons.storefront_outlined,
                                textInputAction: TextInputAction.next,
                                validator: (v) => isVendor &&
                                        (v?.trim().isEmpty ?? true)
                                    ? 'Shop name required'
                                    : null,
                              ),
                              second: WebFormField(
                                label: 'Pincode of the Area',
                                hint: '560001',
                                controller: _pincodeCtrl,
                                icon: Icons.pin_drop_outlined,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _signup(),
                                validator: (v) {
                                  if (!isVendor) return null;
                                  final text = v?.trim() ?? '';
                                  if (text.isEmpty) return 'Pincode required';
                                  if (!RegExp(r'^\d{4,8}$').hasMatch(text)) {
                                    return '4–8 digits';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 12),
                  AuthPrimaryButton(
                    label: 'Create Account',
                    loading: _loading,
                    onPressed: _signup,
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => context.go('/login'),
                            child: Text(
                              'Sign In',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _PairRow extends StatelessWidget {
  final bool sideBySide;
  final Widget first;
  final Widget second;

  const _PairRow({
    required this.sideBySide,
    required this.first,
    required this.second,
  });

  @override
  Widget build(BuildContext context) {
    if (!sideBySide) {
      return Column(
        children: [
          first,
          const SizedBox(height: 10),
          second,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 10),
        Expanded(child: second),
      ],
    );
  }
}

class _SignupStudioShowcase extends StatelessWidget {
  final bool isVendor;
  const _SignupStudioShowcase({required this.isVendor});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: Column(
                    key: ValueKey(isVendor),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isVendor
                                  ? const Color(0xFF818CF8)
                                  : const Color(0xFF38BDF8))
                              .withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(7),
                          border: Border.all(
                            color: (isVendor
                                    ? const Color(0xFF818CF8)
                                    : const Color(0xFF38BDF8))
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          isVendor
                              ? 'VENDOR PARTNER PORTAL'
                              : 'RENTER EXPERIENCE',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: isVendor
                                ? const Color(0xFFA5B4FC)
                                : const Color(0xFF67E8F9),
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        isVendor
                            ? 'Turn Idle Inventory\ninto Steady Revenue.'
                            : 'Book Verified Gear\nin Minutes.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 33,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.12,
                          letterSpacing: -1.2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isVendor
                            ? 'Manage hourly and daily pricing, accept incoming bookings with one click, and dispatch with live customer tracking.'
                            : 'Browse cameras, audio rigs, lighting, and staging from verified local hubs with transparent escrow checkout.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: const Color(0xFF94A3B8),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _PersonaPreviewCard(isVendor: isVendor),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _OnboardingStepsFooter(isVendor: isVendor),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PersonaPreviewCard extends StatelessWidget {
  final bool isVendor;
  const _PersonaPreviewCard({required this.isVendor});

  @override
  Widget build(BuildContext context) {
    final items = isVendor
        ? const [
            (
              Icons.inventory_2_outlined,
              'Zero Upfront Listing Fees',
              'Publish unlimited equipment with hourly & 24h day rates.'
            ),
            (
              Icons.bolt_rounded,
              '1-Click Order Dispatch',
              'Confirm requests and update delivery milestones in real time.'
            ),
            (
              Icons.insights_rounded,
              'Live Fleet & Earnings Analytics',
              'Track utilization, ratings, and return pickups from one dashboard.'
            ),
          ]
        : const [
            (
              Icons.timer_outlined,
              'Hourly & 24-Hour Flexible Passes',
              'Pay only for the exact shoot window you actually need.'
            ),
            (
              Icons.verified_outlined,
              'Vetted Local Studios & Vendors',
              'Compare real availability, specs, and ratings across nearby hubs.'
            ),
            (
              Icons.shield_outlined,
              'Escrow & Live Delivery Telemetry',
              'PIN-verified handoff and instant vendor chat built in.'
            ),
          ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.11)),
      ),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 11),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: (isVendor
                            ? const Color(0xFF6366F1)
                            : const Color(0xFF06B6D4))
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: (isVendor
                              ? const Color(0xFF818CF8)
                              : const Color(0xFF38BDF8))
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(
                    items[i].$1,
                    size: 16,
                    color: isVendor
                        ? const Color(0xFFA5B4FC)
                        : const Color(0xFF67E8F9),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].$2,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        items[i].$3,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11.5,
                          color: const Color(0xFF94A3B8),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OnboardingStepsFooter extends StatelessWidget {
  final bool isVendor;
  const _OnboardingStepsFooter({required this.isVendor});

  @override
  Widget build(BuildContext context) {
    final thirdStep = isVendor ? 'List Gear' : 'Book & Track';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white.withValues(alpha: 0.09)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          const _StepTag(num: '01', label: 'Create Profile', active: true),
          Icon(Icons.chevron_right_rounded,
              size: 16, color: Colors.white.withValues(alpha: 0.3)),
          const _StepTag(num: '02', label: 'Verify Role'),
          Icon(Icons.chevron_right_rounded,
              size: 16, color: Colors.white.withValues(alpha: 0.3)),
          _StepTag(num: '03', label: thirdStep),
        ],
      ),
    );
  }
}

class _StepTag extends StatelessWidget {
  final String num;
  final String label;
  final bool active;

  const _StepTag({
    required this.num,
    required this.label,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          num,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color:
                active ? const Color(0xFF67E8F9) : const Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: active ? FontWeight.w700 : FontWeight.w600,
            color: active ? Colors.white : const Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }
}
