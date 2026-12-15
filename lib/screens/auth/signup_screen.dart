import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/firebase_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_widgets.dart';
import '../../widgets/widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _shopNameCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();

  String _role = 'Customer';
  String _passwordValue = '';
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _phoneCtrl.dispose();
    _locationCtrl.dispose();
    _shopNameCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final isVendor = _role == 'Vendor';
      await FirebaseService().signUp(
        _emailCtrl.text.trim(),
        _passCtrl.text.trim(),
        _nameCtrl.text.trim(),
        _role,
        phone: _phoneCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        shopName: isVendor ? _shopNameCtrl.text.trim() : null,
        pincode: isVendor ? _pincodeCtrl.text.trim() : null,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(isVendor ? '/vendor-dashboard' : '/home');
    } catch (e) {
      final msg = friendlyAuthError(e);
      if (mounted) {
        setState(() => _error = msg);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.danger),
        );
      }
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
        defaultLocation: _locationCtrl.text.trim().isNotEmpty
            ? _locationCtrl.text.trim()
            : 'Not set',
      );
      if (profile == null || !mounted) return;
      context.go(profile.role == 'Vendor' ? '/vendor-dashboard' : '/home');
    } catch (e) {
      final msg = friendlyAuthError(e);
      if (mounted) {
        setState(() => _error = msg);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVendor = _role == 'Vendor';

    return MobileAuthScaffold(
      badgeLabel: 'NEW ACCOUNT',
      title: 'Create Account',
      subtitle: 'Join GearNest today as a renter or vendor',
      topTrailing: GestureDetector(
        onTap: () => context.go('/login'),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Text(
            'Sign In',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account Type',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 13.5,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            AuthRoleSelector(
              role: _role,
              onChanged: (r) => setState(() => _role = r),
            ),
            const SizedBox(height: 16),
            AuthOAuthRow(
              loading: _loading,
              onGoogle: () => _handleOAuth(isGoogle: true),
              onGithub: () => _handleOAuth(isGoogle: false),
            ),
            const SizedBox(height: 16),
            const AuthDivider(text: 'OR REGISTER WITH EMAIL'),
            const SizedBox(height: 16),
            if (_error != null) ...[
              AuthErrorBanner(message: _error!),
              const SizedBox(height: 14),
            ],
            AppInput(
              label: 'Full Name',
              hint: 'John Doe',
              controller: _nameCtrl,
              validator: (v) =>
                  v == null || v.isEmpty ? 'Please enter your name' : null,
              prefix: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Email Address',
              hint: 'you@example.com',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v == null || !v.contains('@')
                  ? 'Please enter a valid email'
                  : null,
              prefix: const Icon(
                Icons.mail_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Phone Number',
              hint: '+1 (555) 000-0000',
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty
                  ? 'Please enter your phone number'
                  : null,
              prefix: const Icon(
                Icons.phone_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Location',
              hint: 'City, Country',
              controller: _locationCtrl,
              validator: (v) => v == null || v.isEmpty
                  ? 'Please enter your location'
                  : null,
              prefix: const Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(height: 14),
            AppInput(
              label: 'Password',
              hint: '••••••••',
              controller: _passCtrl,
              obscureText: _obscure,
              onChanged: (v) => setState(() => _passwordValue = v),
              validator: (v) => v == null || v.length < 6
                  ? 'Password must be at least 6 characters'
                  : null,
              prefix: const Icon(
                Icons.lock_outline_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              suffix: IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            PasswordStrengthBar(password: _passwordValue),
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: isVendor
                  ? Column(
                      children: [
                        const SizedBox(height: 14),
                        AppInput(
                          label: 'Shop Name',
                          hint: 'e.g. SoundPro Rentals',
                          controller: _shopNameCtrl,
                          validator: (v) => isVendor && (v == null || v.isEmpty)
                              ? 'Please enter your shop name'
                              : null,
                          prefix: const Icon(
                            Icons.store_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AppInput(
                          label: 'Pincode of the Area',
                          hint: 'e.g. 123456',
                          controller: _pincodeCtrl,
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (!isVendor) return null;
                            if (v == null || v.isEmpty) {
                              return 'Please enter your pincode';
                            }
                            if (!RegExp(r'^\d+$').hasMatch(v)) {
                              return 'Please enter a valid numeric pincode';
                            }
                            if (v.length < 4 || v.length > 8) {
                              return 'Pincode must be between 4 and 8 digits';
                            }
                            return null;
                          },
                          prefix: const Icon(
                            Icons.pin_drop_outlined,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 22),
            AuthPrimaryButton(
              label: 'Create Account',
              loading: _loading,
              onPressed: _handleSignUp,
            ),
            const SizedBox(height: 18),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/login'),
                    child: Text(
                      'Sign In',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
