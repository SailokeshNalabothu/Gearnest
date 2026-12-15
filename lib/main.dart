import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'router.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

Future<String?> _initializeFirebase() async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    return null;
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') return null;
    debugPrint('Firebase initialization error: ${e.message ?? e.code}');
    return e.message ?? e.code;
  } catch (e, stack) {
    debugPrint('Firebase initialization failure: $e\n$stack');
    return e.toString();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled async error: $error\n$stack');
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: AppColors.background,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline_rounded,
                      color: AppColors.danger, size: 36),
                  const SizedBox(height: 12),
                  const Text(
                    'Something went wrong rendering this view',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    details.exceptionAsString(),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  };

  final initError = await _initializeFirebase();
  runApp(GearNestApp(initError: initError));

  if (initError == null) {
    // Initialize notifications asynchronously so browser permission prompts
    // never block initial rendering.
    unawaited(NotificationService().initialize());
  }
}

class GearNestApp extends StatefulWidget {
  final String? initError;
  const GearNestApp({super.key, this.initError});

  @override
  State<GearNestApp> createState() => _GearNestAppState();
}

class _GearNestAppState extends State<GearNestApp> {
  String? _initError;
  bool _retrying = false;

  @override
  void initState() {
    super.initState();
    _initError = widget.initError;
  }

  Future<void> _retryInit() async {
    setState(() => _retrying = true);
    final err = await _initializeFirebase();
    if (!mounted) return;
    if (err == null) {
      unawaited(NotificationService().initialize());
    }
    setState(() {
      _initError = err;
      _retrying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_initError != null) {
      return MaterialApp(
        title: 'GearNest',
        theme: ThemeData.light(useMaterial3: true),
        debugShowCheckedModeBanner: false,
        home: _StartupErrorScreen(
          error: _initError!,
          retrying: _retrying,
          onRetry: _retryInit,
        ),
      );
    }

    return MaterialApp.router(
      title: 'GearNest',
      theme: AppTheme.theme,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}

class _StartupErrorScreen extends StatelessWidget {
  final String error;
  final bool retrying;
  final VoidCallback onRetry;

  const _StartupErrorScreen({
    required this.error,
    required this.retrying,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_rounded,
                      color: AppColors.accent, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to initialize GearNest',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: retrying ? null : onRetry,
                    icon: retrying
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(retrying ? 'Retrying...' : 'Retry Connection'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: Colors.white,
                    ),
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
