import 'dart:math' as math;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// Maps Firebase/platform exceptions into clear, user-friendly auth messages.
String friendlyAuthError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'Incorrect email or password. Please check your credentials.',
      'invalid-email' => 'Please enter a valid email address.',
      'user-disabled' => 'This account has been disabled. Contact support.',
      'email-already-in-use' =>
        'An account with this email already exists. Try signing in instead.',
      'weak-password' =>
        'Choose a stronger password (at least 6 characters).',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'Network error. Check your internet connection and retry.',
      'popup-closed-by-user' ||
      'cancelled-popup-request' =>
        'Sign-in popup was closed before finishing.',
      'account-exists-with-different-credential' =>
        'An account already exists with this email using another sign-in method.',
      'operation-not-allowed' =>
        'This sign-in provider is not enabled yet in Firebase Console.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
  return 'Something went wrong. Please try again.';
}

/// Brand mark emblem used across GearNest authentication headers.
class AuthBrandEmblem extends StatelessWidget {
  final double size;
  final bool darkSurface;

  const AuthBrandEmblem({
    super.key,
    this.size = 44,
    this.darkSurface = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF06B6D4), Color(0xFF2563EB)],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: darkSurface
              ? Colors.white.withValues(alpha: 0.22)
              : AppColors.accent.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF06B6D4).withValues(alpha: 0.34),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.camera_rounded,
            color: Colors.white,
            size: size * 0.54,
          ),
          Positioned(
            right: size * 0.16,
            top: size * 0.16,
            child: Container(
              width: size * 0.16,
              height: size * 0.16,
              decoration: const BoxDecoration(
                color: Color(0xFF67E8F9),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Crisp vector Google 'G' mark (no external network image dependency).
class GoogleMarkIcon extends StatelessWidget {
  final double size;
  const GoogleMarkIcon({super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleGPainter(),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.19;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );

    void arc(double startDeg, double sweepDeg, Color color) {
      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(
        rect,
        startDeg * math.pi / 180,
        sweepDeg * math.pi / 180,
        false,
        paint,
      );
    }

    arc(-45, 95, const Color(0xFF4285F4)); // Blue right
    arc(45, 95, const Color(0xFF34A853)); // Green bottom
    arc(135, 90, const Color(0xFFFBBC05)); // Yellow left
    arc(220, 95, const Color(0xFFEA4335)); // Red top

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.5,
        size.height * 0.41,
        size.width * 0.46,
        stroke * 0.94,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp vector GitHub mark for dark/light surfaces.
class GitHubMarkIcon extends StatelessWidget {
  final double size;
  final Color color;
  const GitHubMarkIcon({
    super.key,
    this.size = 18,
    this.color = const Color(0xFF0F172A),
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GitHubMarkPainter(color),
    );
  }
}

class _GitHubMarkPainter extends CustomPainter {
  final Color color;
  _GitHubMarkPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    final path = Path()
      ..moveTo(12 * s, 1.5 * s)
      ..cubicTo(6.2 * s, 1.5 * s, 1.5 * s, 6.2 * s, 1.5 * s, 12 * s)
      ..cubicTo(1.5 * s, 16.65 * s, 4.5 * s, 20.55 * s, 8.7 * s, 21.95 * s)
      ..cubicTo(9.2 * s, 22.05 * s, 9.4 * s, 21.75 * s, 9.4 * s, 21.48 * s)
      ..lineTo(9.4 * s, 19.65 * s)
      ..cubicTo(6.48 * s, 20.28 * s, 5.87 * s, 18.42 * s, 5.87 * s, 18.42 * s)
      ..cubicTo(5.4 * s, 17.2 * s, 4.7 * s, 16.88 * s, 4.7 * s, 16.88 * s)
      ..cubicTo(3.75 * s, 16.24 * s, 4.78 * s, 16.25 * s, 4.78 * s, 16.25 * s)
      ..cubicTo(5.83 * s, 16.32 * s, 6.39 * s, 17.32 * s, 6.39 * s, 17.32 * s)
      ..cubicTo(7.32 * s, 18.92 * s, 8.83 * s, 18.46 * s, 9.43 * s, 18.18 * s)
      ..cubicTo(9.52 * s, 17.51 * s, 9.8 * s, 17.05 * s, 10.1 * s, 16.79 * s)
      ..cubicTo(7.77 * s, 16.53 * s, 5.32 * s, 15.63 * s, 5.32 * s, 11.62 * s)
      ..cubicTo(5.32 * s, 10.48 * s, 5.73 * s, 9.55 * s, 6.4 * s, 8.82 * s)
      ..cubicTo(6.29 * s, 8.55 * s, 5.93 * s, 7.47 * s, 6.5 * s, 6.01 * s)
      ..cubicTo(6.5 * s, 6.01 * s, 7.38 * s, 5.73 * s, 9.4 * s, 7.08 * s)
      ..cubicTo(10.24 * s, 6.85 * s, 11.12 * s, 6.73 * s, 12 * s, 6.73 * s)
      ..cubicTo(12.88 * s, 6.73 * s, 13.76 * s, 6.85 * s, 14.6 * s, 7.08 * s)
      ..cubicTo(16.62 * s, 5.73 * s, 17.5 * s, 6.01 * s, 17.5 * s, 6.01 * s)
      ..cubicTo(18.07 * s, 7.47 * s, 17.71 * s, 8.55 * s, 17.6 * s, 8.82 * s)
      ..cubicTo(18.27 * s, 9.55 * s, 18.68 * s, 10.48 * s, 18.68 * s, 11.62 * s)
      ..cubicTo(18.68 * s, 15.64 * s, 16.22 * s, 16.52 * s, 13.88 * s, 16.78 * s)
      ..cubicTo(14.26 * s, 17.1 * s, 14.6 * s, 17.74 * s, 14.6 * s, 18.72 * s)
      ..lineTo(14.6 * s, 21.48 * s)
      ..cubicTo(14.6 * s, 21.75 * s, 14.79 * s, 22.06 * s, 15.3 * s, 21.95 * s)
      ..cubicTo(19.5 * s, 20.55 * s, 22.5 * s, 16.65 * s, 22.5 * s, 12 * s)
      ..cubicTo(22.5 * s, 6.2 * s, 17.8 * s, 1.5 * s, 12 * s, 1.5 * s)
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _GitHubMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Side-by-side Google & GitHub OAuth buttons.
class AuthOAuthRow extends StatelessWidget {
  final bool loading;
  final VoidCallback onGoogle;
  final VoidCallback onGithub;

  const AuthOAuthRow({
    super.key,
    required this.loading,
    required this.onGoogle,
    required this.onGithub,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OAuthTile(
            label: 'Google',
            icon: const GoogleMarkIcon(size: 18),
            onTap: loading ? null : onGoogle,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _OAuthTile(
            label: 'GitHub',
            icon: const GitHubMarkIcon(size: 18),
            onTap: loading ? null : onGithub,
          ),
        ),
      ],
    );
  }
}

class _OAuthTile extends StatefulWidget {
  final String label;
  final Widget icon;
  final VoidCallback? onTap;

  const _OAuthTile({
    required this.label,
    required this.icon,
    this.onTap,
  });

  @override
  State<_OAuthTile> createState() => _OAuthTileState();
}

class _OAuthTileState extends State<_OAuthTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          widget.onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 42,
        decoration: BoxDecoration(
          color: _hovered ? const Color(0xFFF8FAFC) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hovered ? const Color(0xFF94A3B8) : const Color(0xFFE2E8F0),
            width: 1.3,
          ),
          boxShadow: _hovered
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onTap,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                widget.icon,
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    widget.label,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hairline divider with centered uppercase micro-label.
class AuthDivider extends StatelessWidget {
  final String text;
  const AuthDivider({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: Color(0xFFE2E8F0), height: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            text,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF94A3B8),
              letterSpacing: 1.0,
            ),
          ),
        ),
        const Expanded(child: Divider(color: Color(0xFFE2E8F0), height: 1)),
      ],
    );
  }
}

/// Error banner shown above auth forms.
class AuthErrorBanner extends StatelessWidget {
  final String message;
  const AuthErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFB91C1C),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Live 4-segment password strength meter for signup flows.
class PasswordStrengthBar extends StatelessWidget {
  final String password;
  const PasswordStrengthBar({super.key, required this.password});

  int _score(String p) {
    if (p.isEmpty) return 0;
    if (p.length < 6) return 1;
    var s = 1;
    if (p.length >= 8) s++;
    if (RegExp(r'[A-Z]').hasMatch(p) && RegExp(r'[a-z]').hasMatch(p)) s++;
    if (RegExp(r'[0-9]').hasMatch(p) || RegExp(r'[^A-Za-z0-9]').hasMatch(p)) {
      s++;
    }
    return s.clamp(1, 4);
  }

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();
    final score = _score(password);
    final (label, color) = switch (score) {
      1 => ('Too short', AppColors.danger),
      2 => ('Fair', AppColors.warning),
      3 => ('Good', const Color(0xFF0EA5E9)),
      _ => ('Strong', AppColors.success),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: List.generate(4, (idx) {
                final active = idx < score;
                return Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    height: 4,
                    margin: EdgeInsets.only(right: idx < 3 ? 5 : 0),
                    decoration: BoxDecoration(
                      color: active ? color : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean dual-card persona selector ('Customer' vs 'Vendor').
class AuthRoleSelector extends StatelessWidget {
  final String role;
  final ValueChanged<String> onChanged;

  const AuthRoleSelector({
    super.key,
    required this.role,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _RoleOption(
            value: 'Customer',
            title: 'Customer',
            subtitle: 'Rent gear & track',
            icon: Icons.person_outline_rounded,
            selected: role == 'Customer',
            onTap: () => onChanged('Customer'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _RoleOption(
            value: 'Vendor',
            title: 'Vendor',
            subtitle: 'List studio & earn',
            icon: Icons.storefront_outlined,
            selected: role == 'Vendor',
            onTap: () => onChanged('Vendor'),
          ),
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  final String value;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _RoleOption({
    required this.value,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFF0FDFF) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? AppColors.accent : const Color(0xFFE2E8F0),
              width: selected ? 1.8 : 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : Colors.white,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color:
                        selected ? AppColors.primary : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: selected ? AppColors.accent : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: selected ? AppColors.accent : const Color(0xFFCBD5E1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// High-contrast Obsidian + Cyan primary CTA button.
class AuthPrimaryButton extends StatefulWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  @override
  State<AuthPrimaryButton> createState() => _AuthPrimaryButtonState();
}

class _AuthPrimaryButtonState extends State<AuthPrimaryButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.loading || widget.onPressed == null;
    return MouseRegion(
      cursor: disabled ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        width: double.infinity,
        height: 45,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: disabled
                ? const [Color(0xFF94A3B8), Color(0xFF94A3B8)]
                : (_hovered
                    ? const [Color(0xFF0F172A), Color(0xFF0284C7)]
                    : const [Color(0xFF0F172A), Color(0xFF0E7490)]),
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: disabled
              ? const []
              : [
                  BoxShadow(
                    color: const Color(0xFF0E7490)
                        .withValues(alpha: _hovered ? 0.36 : 0.22),
                    blurRadius: _hovered ? 18 : 12,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: disabled ? null : widget.onPressed,
            child: Center(
              child: widget.loading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 18,
                          color: Color(0xFF67E8F9),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared studio-grade mobile auth shell with dark obsidian hero header and floating form card.
class MobileAuthScaffold extends StatelessWidget {
  final String badgeLabel;
  final String title;
  final String subtitle;
  final Widget? topTrailing;
  final Widget child;

  const MobileAuthScaffold({
    super.key,
    required this.badgeLabel,
    required this.title,
    required this.subtitle,
    this.topTrailing,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Dark obsidian studio top backdrop
          Container(
            height: 290,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF060A14),
                  Color(0xFF0D1527),
                  Color(0xFF0E223D),
                ],
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -40,
                  top: -40,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF06B6D4).withValues(alpha: 0.25),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: -50,
                  bottom: -30,
                  child: Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF6366F1).withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AuthBrandEmblem(size: 40, darkSurface: true),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'GearNest',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -0.4,
                            ),
                          ),
                          Text(
                            badgeLabel,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF67E8F9),
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (topTrailing != null) topTrailing!,
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: -0.8,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: const Color(0xFFCBD5E1),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 1.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140F172A),
                          blurRadius: 28,
                          offset: Offset(0, 14),
                        ),
                      ],
                    ),
                    child: child,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 14,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Protected by Firebase Auth · Encrypted Session',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
