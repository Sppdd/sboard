import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';

import '../services/purchases_service.dart';
import '../theme.dart';

/// Presents the RevenueCat Paywall using the native RC SDK.
///
/// Returns `true` if the user completed a purchase or restore.
Future<bool> showPaywall(
  BuildContext context, {
  bool dismissible = true,
}) async {
  final result = await RevenueCatUI.presentPaywall(
    displayCloseButton: dismissible,
  );
  return result == PaywallResult.purchased || result == PaywallResult.restored;
}

/// Presents the paywall only when the user lacks the Circle Space entitlement.
/// Returns `true` if a purchase/restore occurred.
Future<bool> showPaywallIfNeeded(BuildContext context) async {
  final result = await RevenueCatUI.presentPaywallIfNeeded(kEntitlementId);
  return result == PaywallResult.purchased || result == PaywallResult.restored;
}

// ---------------------------------------------------------------------------
// PaywallView widget — use this when you need the paywall embedded in the
// widget tree (e.g. as a hard gate screen).
// ---------------------------------------------------------------------------

/// A full-screen [PaywallView] wrapped in a [Scaffold].
/// Pass [displayCloseButton] = false for a hard gate.
class PaywallScreen extends StatelessWidget {
  final VoidCallback? onPurchased;
  final bool displayCloseButton;

  const PaywallScreen({
    super.key,
    this.onPurchased,
    this.displayCloseButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PaywallView(
        displayCloseButton: displayCloseButton,
        onPurchaseCompleted: (customerInfo, _) {
          if (customerInfo.entitlements.active.containsKey(kEntitlementId)) {
            onPurchased?.call();
            if (displayCloseButton && Navigator.canPop(context)) {
              Navigator.pop(context, true);
            }
          }
        },
        onRestoreCompleted: (customerInfo) {
          if (customerInfo.entitlements.active.containsKey(kEntitlementId)) {
            onPurchased?.call();
            if (displayCloseButton && Navigator.canPop(context)) {
              Navigator.pop(context, true);
            }
          }
        },
        onDismiss: displayCloseButton
            ? () {
                if (Navigator.canPop(context)) Navigator.pop(context, false);
              }
            : null,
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
// Fallback manual paywall — used only when no RC paywall is configured yet
// in the RevenueCat dashboard.
// ---------------------------------------------------------------------------

class FallbackPaywallSheet extends StatefulWidget {
  final VoidCallback? onPurchased;

  const FallbackPaywallSheet({super.key, this.onPurchased});

  static Future<bool> show(
    BuildContext context, {
    VoidCallback? onPurchased,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FallbackPaywallSheet(onPurchased: onPurchased),
    );
    return result == true;
  }

  @override
  State<FallbackPaywallSheet> createState() => _FallbackPaywallSheetState();
}

class _FallbackPaywallSheetState extends State<FallbackPaywallSheet> {
  Offering? _offering;
  bool _loading = true;
  bool _purchasing = false;
  String? _error;
  Package? _selected;

  @override
  void initState() {
    super.initState();
    _loadOffering();
  }

  Future<void> _loadOffering() async {
    final offering = await PurchasesService.instance.getCurrentOffering();
    if (mounted) {
      setState(() {
        _offering = offering;
        _loading = false;
        _selected = offering?.annual ?? offering?.monthly ?? offering?.lifetime;
      });
    }
  }

  Future<void> _purchase() async {
    if (_selected == null) return;
    setState(() {
      _purchasing = true;
      _error = null;
    });
    try {
      final result = await PurchasesService.instance.purchase(_selected!);
      if (result.customerInfo.entitlements.active
          .containsKey(kEntitlementId)) {
        widget.onPurchased?.call();
        if (mounted) Navigator.of(context).pop(true);
      }
    } on PurchasesErrorCode catch (e) {
      if (e != PurchasesErrorCode.purchaseCancelledError) {
        setState(() => _error = 'Purchase failed. Please try again.');
      }
    } catch (_) {
      setState(() => _error = 'Purchase failed. Please try again.');
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  Future<void> _restore() async {
    setState(() {
      _purchasing = true;
      _error = null;
    });
    try {
      final info = await PurchasesService.instance.restorePurchases();
      if (info.entitlements.active.containsKey(kEntitlementId)) {
        widget.onPurchased?.call();
        if (mounted) Navigator.of(context).pop(true);
      } else {
        setState(() => _error = 'No active subscription found.');
      }
    } catch (_) {
      setState(() => _error = 'Restore failed. Please try again.');
    } finally {
      if (mounted) setState(() => _purchasing = false);
    }
  }

  String _labelFor(Package p) {
    switch (p.packageType) {
      case PackageType.monthly:
        return 'Monthly';
      case PackageType.annual:
        return 'Yearly  •  Best Value';
      case PackageType.lifetime:
        return 'Lifetime';
      default:
        return p.storeProduct.title;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: _loading
              ? const Center(child: CircularProgressIndicator.adaptive())
              : _offering == null
                  ? _NoOfferingsView(
                      onClose: () => Navigator.pop(context),
                    )
                  : _buildContent(scrollController),
        );
      },
    );
  }

  Widget _buildContent(ScrollController scrollController) {
    final packages = _offering!.availablePackages;
    return SingleChildScrollView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [SBoardTheme.primary, SBoardTheme.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(Icons.auto_awesome,
                  color: Colors.white, size: 40),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Circle Space',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: SBoardTheme.primary,
                  ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Unlock the full AI Mirror experience',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade500,
                  ),
            ),
          ),
          const SizedBox(height: 32),
          ..._features.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: SBoardTheme.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(f.icon,
                        color: SBoardTheme.primary, size: 16),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      f.label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          ...packages.map((p) {
            final isSelected = _selected == p;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => setState(() => _selected = p),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? SBoardTheme.primary.withValues(alpha: 0.07)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? SBoardTheme.primary
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _labelFor(p),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              p.storeProduct.priceString,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle,
                            color: SBoardTheme.primary),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: FilledButton(
              onPressed: (_purchasing || _selected == null) ? null : _purchase,
              child: _purchasing
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      _selected?.packageType == PackageType.lifetime
                          ? 'Get Lifetime Access'
                          : 'Start Subscription',
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: _purchasing ? null : _restore,
              child: Text(
                'Restore Purchases',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
            ),
          ),
          Center(
            child: Text(
              'Cancel anytime. Subscription auto-renews.',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoOfferingsView extends StatelessWidget {
  final VoidCallback onClose;
  const _NoOfferingsView({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'No offerings found.\nPlease configure products in the RevenueCat dashboard.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(onPressed: onClose, child: const Text('Close')),
          ],
        ),
      ),
    );
  }
}

class _Feature {
  final IconData icon;
  final String label;
  const _Feature(this.icon, this.label);
}

const _features = [
  _Feature(Icons.videocam_outlined, 'Unlimited AI Mirror sessions'),
  _Feature(Icons.auto_stories_outlined, 'Memories & progress tracking'),
  _Feature(Icons.insights_outlined, 'Detailed session analytics'),
  _Feature(Icons.devices_outlined, 'Multi-device sync'),
  _Feature(Icons.support_agent_outlined, 'Priority support'),
];
