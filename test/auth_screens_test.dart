import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gearnest/screens/auth/login_screen.dart';
import 'package:gearnest/screens/auth/signup_screen.dart';
import 'package:gearnest/screens/web/web_login_screen.dart';
import 'package:gearnest/screens/web/web_signup_screen.dart';

void _expectWithinViewport(
  WidgetTester tester,
  Finder finder,
  double viewportHeight,
) {
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(viewportHeight));
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('WebLoginScreen fits 100% within 1280x660 laptop viewport without scroll',
      (tester) async {
    const height = 660.0;
    tester.view.physicalSize = const Size(1280, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: WebLoginScreen()));
    await tester.pumpAndSettle();

    _expectWithinViewport(tester, find.text('Welcome Back'), height);
    _expectWithinViewport(tester, find.text('Create an account'), height);
    _expectWithinViewport(tester, find.text('LIVE DISPATCH TELEMETRY'), height);
    _expectWithinViewport(tester, find.text('Avg Dispatch'), height);
  });

  testWidgets('WebSignupScreen fits within 1280x660 viewport for Customer & Vendor',
      (tester) async {
    const height = 660.0;
    tester.view.physicalSize = const Size(1280, height);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: WebSignupScreen()));
    await tester.pumpAndSettle();

    expect(find.text('RENTER EXPERIENCE'), findsOneWidget);
    expect(find.text('Shop Name'), findsNothing);
    _expectWithinViewport(tester, find.text('Create Account').first, height);
    _expectWithinViewport(tester, find.text('Sign In').last, height);

    await tester.tap(find.text('Vendor'));
    await tester.pumpAndSettle();

    expect(find.text('VENDOR PARTNER PORTAL'), findsOneWidget);
    expect(find.text('Shop Name'), findsOneWidget);
    expect(find.text('Pincode of the Area'), findsOneWidget);
    _expectWithinViewport(tester, find.text('Create Account').first, height);
    _expectWithinViewport(tester, find.text('Sign In').last, height);
  });

  testWidgets('WebLoginScreen renders cleanly on narrow screen too',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: WebLoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('Mobile LoginScreen and SignUpScreen render without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsWidgets);

    await tester.tap(find.text('Vendor'));
    await tester.pumpAndSettle();
    expect(find.text('Shop Name'), findsOneWidget);
    expect(find.text('Pincode of the Area'), findsOneWidget);
  });
}
