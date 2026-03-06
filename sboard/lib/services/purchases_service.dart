import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Entitlement identifier configured in the RevenueCat dashboard.
const kEntitlementId = 'Circle Space';

const _kEntitlementCacheKey = 'cached_has_entitlement';

// ---------------------------------------------------------------------------
// RevenueCat API keys
//
// TEST KEY  — RevenueCat Test Store (single key, works on both platforms).
//             Safe to use in debug builds. NEVER ship this in production.
// PROD KEYS — Platform-specific keys from RC dashboard → Project Settings →
//             API Keys → App specific keys. Replace before release.
// ---------------------------------------------------------------------------
const _kTestApiKey = 'test_UpEnCcqmtYTXhfPiVElOZumQZCO';
const _kAppleApiKey = 'appl_REPLACE_WITH_PRODUCTION_KEY';
const _kGoogleApiKey = 'goog_REPLACE_WITH_PRODUCTION_KEY';

class PurchasesService {
  PurchasesService._();
  static final PurchasesService instance = PurchasesService._();

  /// Call once after Firebase.initializeApp().
  Future<void> init({String? userId}) async {
    // Debug → Test Store key (single key, both platforms).
    // Release → real platform-specific key.
    final apiKey = kDebugMode
        ? _kTestApiKey
        : (Platform.isIOS ? _kAppleApiKey : _kGoogleApiKey);

    final config = PurchasesConfiguration(apiKey)..appUserID = userId;

    await Purchases.configure(config);

    if (kDebugMode) {
      await Purchases.setLogLevel(LogLevel.debug);
    }

    if (userId != null) {
      await _identifyUser(userId);
    }
  }

  /// Log in / identify the user so purchase history transfers across devices.
  Future<void> _identifyUser(String userId) async {
    try {
      await Purchases.logIn(userId);
    } catch (e) {
      debugPrint('[RC] logIn error: $e');
    }
  }

  /// Call when the Firebase user signs in so RC ties purchases to the account.
  Future<void> onUserSignedIn(String userId) async {
    try {
      await Purchases.logIn(userId);
    } catch (e) {
      debugPrint('[RC] onUserSignedIn error: $e');
    }
  }

  /// Call when the user signs out so RC reverts to an anonymous identity.
  Future<void> onUserSignedOut() async {
    try {
      await Purchases.logOut();
    } catch (e) {
      debugPrint('[RC] logOut error: $e');
    }
  }

  /// Returns the current [CustomerInfo]. Throws on error.
  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  /// Whether the user has an active "Circle Space" entitlement.
  /// Falls back to cached result on network errors so users who already
  /// purchased are never blocked by a transient failure.
  Future<bool> hasActiveEntitlement() async {
    try {
      final info = await Purchases.getCustomerInfo();
      final active = info.entitlements.active.containsKey(kEntitlementId);
      _cacheEntitlement(active);
      return active;
    } catch (e) {
      debugPrint('[RC] hasActiveEntitlement error: $e — falling back to cache');
      return _readCachedEntitlement();
    }
  }

  Future<void> _cacheEntitlement(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_kEntitlementCacheKey, value);
    } catch (_) {}
  }

  Future<bool> _readCachedEntitlement() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_kEntitlementCacheKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Clear cached entitlement (call on sign-out).
  Future<void> clearEntitlementCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kEntitlementCacheKey);
    } catch (_) {}
  }

  /// Fetches the default offering from the RC dashboard.
  Future<Offering?> getCurrentOffering() async {
    try {
      final offerings = await Purchases.getOfferings();
      return offerings.current;
    } catch (e) {
      debugPrint('[RC] getCurrentOffering error: $e');
      return null;
    }
  }

  /// Purchase a [Package] and return the [PurchaseResult].
  Future<PurchaseResult> purchase(Package package) =>
      Purchases.purchase(PurchaseParams.package(package));

  /// Restore previous purchases and return updated [CustomerInfo].
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();
}
