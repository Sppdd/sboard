import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../models/child_profile.dart';
import '../services/auth_service.dart';
import '../services/child_service.dart';
import '../services/purchases_service.dart';
import '../theme.dart';
import '../widgets/add_child_dialog.dart';
import 'paywall_screen.dart';

class ProfileScreen extends StatefulWidget {
  final ChildProfile? selectedChild;
  final ValueChanged<ChildProfile?> onChildChanged;

  const ProfileScreen({
    super.key,
    required this.selectedChild,
    required this.onChildChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _auth = AuthService();
  final _childService = ChildService();

  CustomerInfo? _customerInfo;
  bool _loadingInfo = true;

  static const _avatarEmojis = {
    'fox': '🦊',
    'cat': '🐱',
    'dog': '🐶',
    'rabbit': '🐰',
    'bear': '🐻',
    'owl': '🦉',
  };

  @override
  void initState() {
    super.initState();
    _loadCustomerInfo();
    Purchases.addCustomerInfoUpdateListener(_onCustomerInfoUpdate);
  }

  @override
  void dispose() {
    Purchases.removeCustomerInfoUpdateListener(_onCustomerInfoUpdate);
    super.dispose();
  }

  void _onCustomerInfoUpdate(CustomerInfo info) {
    if (mounted) setState(() => _customerInfo = info);
  }

  Future<void> _loadCustomerInfo() async {
    try {
      final info = await PurchasesService.instance.getCustomerInfo();
      if (mounted) setState(() { _customerInfo = info; _loadingInfo = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingInfo = false);
    }
  }

  bool get _isSubscribed =>
      _customerInfo?.entitlements.active.containsKey(kEntitlementId) ?? false;

  String get _planLabel {
    final entitlement = _customerInfo?.entitlements.active[kEntitlementId];
    if (entitlement == null) return 'Free';
    switch (entitlement.productIdentifier) {
      case 'monthly':
        return 'Monthly';
      case 'yearly':
        return 'Yearly';
      case 'lifetime':
        return 'Lifetime';
      default:
        return entitlement.productIdentifier;
    }
  }

  Future<void> _openPaywall() async {
    await showPaywall(context);
    _loadCustomerInfo();
  }

  Future<void> _openCustomerCenter() async {
    await RevenueCatUI.presentCustomerCenter();
    _loadCustomerInfo();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Center(
                child: Text(
                  'Profile',
                  style: GoogleFonts.splineSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Parent info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: SBoardTheme.primary.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: SBoardTheme.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: SBoardTheme.primary,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Parent Account',
                            style: GoogleFonts.splineSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            FirebaseAuth.instance.currentUser?.email ?? '',
                            style: GoogleFonts.splineSans(
                              fontSize: 13,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Subscription tile
              _SubscriptionTile(
                loading: _loadingInfo,
                isSubscribed: _isSubscribed,
                planLabel: _planLabel,
                onUpgrade: _openPaywall,
                onManage: _openCustomerCenter,
              ),

              const SizedBox(height: 28),

              // Children
              Text(
                'Children',
                style: GoogleFonts.splineSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              StreamBuilder<List<ChildProfile>>(
                stream: _childService.childrenForParent(uid),
                builder: (context, snapshot) {
                  final children = snapshot.data ?? [];

                  return Column(
                    children: [
                      ...children.map((child) {
                        final isSelected =
                            widget.selectedChild?.id == child.id;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GestureDetector(
                            onTap: () => widget.onChildChanged(child),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? SBoardTheme.primary
                                        .withValues(alpha: 0.1)
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(16),
                                border: isSelected
                                    ? Border.all(
                                        color: SBoardTheme.primary, width: 2)
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    _avatarEmojis[child.avatarAsset] ?? '🦊',
                                    style: const TextStyle(fontSize: 32),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          child.name,
                                          style: GoogleFonts.splineSans(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          'Age ${child.age}',
                                          style: GoogleFonts.splineSans(
                                            fontSize: 12,
                                            color: Colors.grey.shade500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle,
                                      color: SBoardTheme.primary,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      // Add child button
                      GestureDetector(
                        onTap: () async {
                          await showDialog(
                            context: context,
                            builder: (_) => const AddChildDialog(),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                              width: 2,
                              strokeAlign: BorderSide.strokeAlignInside,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_circle_outline,
                                color: SBoardTheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Add Child',
                                style: GoogleFonts.splineSans(
                                  color: SBoardTheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 36),

              // Sign out
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => _auth.signOut(),
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Sign Out'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade600,
                    side: BorderSide(color: Colors.red.shade200),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9999),
                    ),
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

// ---------------------------------------------------------------------------
// Subscription tile widget
// ---------------------------------------------------------------------------

class _SubscriptionTile extends StatelessWidget {
  final bool loading;
  final bool isSubscribed;
  final String planLabel;
  final VoidCallback onUpgrade;
  final VoidCallback onManage;

  const _SubscriptionTile({
    required this.loading,
    required this.isSubscribed,
    required this.planLabel,
    required this.onUpgrade,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: isSubscribed
            ? const LinearGradient(
                colors: [SBoardTheme.primary, SBoardTheme.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSubscribed ? null : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: isSubscribed
          ? _SubscribedContent(
              planLabel: planLabel, onManage: onManage)
          : _FreeContent(onUpgrade: onUpgrade),
    );
  }
}

class _SubscribedContent extends StatelessWidget {
  final String planLabel;
  final VoidCallback onManage;

  const _SubscribedContent(
      {required this.planLabel, required this.onManage});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Circle Space · $planLabel',
                style: GoogleFonts.splineSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              Text(
                'All features unlocked',
                style: GoogleFonts.splineSans(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onManage,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Manage', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }
}

class _FreeContent extends StatelessWidget {
  final VoidCallback onUpgrade;
  const _FreeContent({required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: SBoardTheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.lock_outline,
              color: SBoardTheme.primary, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Free Plan',
                style: GoogleFonts.splineSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              Text(
                'Upgrade to Circle Space',
                style: GoogleFonts.splineSans(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: onUpgrade,
          style: FilledButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            textStyle: GoogleFonts.splineSans(
                fontSize: 12, fontWeight: FontWeight.w700),
          ),
          child: const Text('Upgrade'),
        ),
      ],
    );
  }
}
