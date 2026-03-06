import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import 'services/purchases_service.dart';
import 'theme.dart';
import 'screens/auth_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell_screen.dart';

class SBoardApp extends StatelessWidget {
  const SBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SBoard',
      debugShowCheckedModeBanner: false,
      theme: SBoardTheme.light,
      // iOS: give lists and scroll views the native rubber-band bounce.
      // Android: retain the default clamping overscroll glow.
      scrollBehavior: const _AdaptiveScrollBehavior(),
      // Prevent system-level font scaling from breaking fixed-height layouts.
      // Clamps between 0.85× and 1.20× — covers accessibility without overflow.
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: mediaQuery.textScaler.clamp(
              minScaleFactor: 0.85,
              maxScaleFactor: 1.20,
            ),
          ),
          child: child!,
        );
      },
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const _SplashScreen();
          }
          if (snapshot.hasData) {
            return const _EntitlementGate();
          }
          return const AuthScreen();
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Platform-adaptive scroll behaviour
// iOS / macOS  →  BouncingScrollPhysics (rubber-band overscroll per HIG)
// Android / other → ClampingScrollPhysics (M3 overscroll glow)
// ---------------------------------------------------------------------------
class _AdaptiveScrollBehavior extends ScrollBehavior {
  const _AdaptiveScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return switch (getPlatform(context)) {
      TargetPlatform.iOS || TargetPlatform.macOS =>
        const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
      _ => const ClampingScrollPhysics(),
    };
  }
}

// ---------------------------------------------------------------------------
// Entitlement gate — listens to RevenueCat CustomerInfo updates in real-time
// and decides whether to show the app or the paywall.
// ---------------------------------------------------------------------------

class _EntitlementGate extends StatefulWidget {
  const _EntitlementGate();

  @override
  State<_EntitlementGate> createState() => _EntitlementGateState();
}

class _EntitlementGateState extends State<_EntitlementGate> {
  bool? _hasEntitlement;
  bool? _needsOnboarding;

  @override
  void initState() {
    super.initState();
    _init();
    Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdate);
  }

  @override
  void dispose() {
    Purchases.removeCustomerInfoUpdateListener(_onCustomerInfoUpdate);
    super.dispose();
  }

  Future<void> _init() async {
    final seen = await hasSeenOnboarding();
    if (mounted) setState(() => _needsOnboarding = !seen);
    await _checkEntitlement();
  }

  void _onCustomerInfoUpdate(CustomerInfo info) {
    if (mounted) {
      setState(() {
        _hasEntitlement =
            info.entitlements.active.containsKey(kEntitlementId);
      });
    }
  }

  Future<void> _checkEntitlement() async {
    final active = await PurchasesService.instance.hasActiveEntitlement();
    if (mounted) setState(() => _hasEntitlement = active);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasEntitlement == null || _needsOnboarding == null) {
      return const _SplashScreen();
    }

    // Show onboarding on first launch before anything else
    if (_needsOnboarding!) {
      return OnboardingScreen(
        onComplete: () => setState(() => _needsOnboarding = false),
      );
    }

    if (_hasEntitlement!) return const ShellScreen();

    return _HardPaywallGate(
      onPurchased: () => setState(() => _hasEntitlement = true),
    );
  }
}

// ---------------------------------------------------------------------------
// Hard paywall — no close button, user must subscribe to continue.
// Uses the RC PaywallView widget which renders your dashboard paywall.
// ---------------------------------------------------------------------------

class _HardPaywallGate extends StatelessWidget {
  final VoidCallback onPurchased;

  const _HardPaywallGate({required this.onPurchased});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaywallView(
        displayCloseButton: false,
        onPurchaseCompleted: (customerInfo, _) {
          if (customerInfo.entitlements.active.containsKey(kEntitlementId)) {
            onPurchased();
          }
        },
        onRestoreCompleted: (customerInfo) {
          if (customerInfo.entitlements.active.containsKey(kEntitlementId)) {
            onPurchased();
          }
        },
        onPurchaseError: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Purchase failed: ${error.message}'),
              backgroundColor: Colors.red.shade600,
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Splash shown while checking auth / entitlement status.
// Uses CircularProgressIndicator.adaptive() so iOS shows a CupertinoActivityIndicator.
// ---------------------------------------------------------------------------
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator.adaptive()),
    );
  }
}
