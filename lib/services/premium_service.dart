import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/iap_constants.dart';
import 'ad_service.dart';
import 'analytics_service.dart';

/// Manages the one-time "remove ads" purchase and exposes the resulting
/// premium entitlement to the rest of the app.
///
/// Entitlement is cached locally for instant startup UI and reconciled with the
/// store on launch via [InAppPurchase.restorePurchases].
class PremiumService extends ChangeNotifier {
  static PremiumService? _instance;
  static PremiumService get instance => _instance ??= PremiumService._();

  PremiumService._();

  static const _keyIsPremium = 'is_premium';

  final InAppPurchase _iap = InAppPurchase.instance;

  SharedPreferences? _prefs;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  bool _isPremium = false;
  bool _available = false;
  bool _purchasePending = false;
  ProductDetails? _premiumProduct;

  bool get isPremium => _isPremium;

  /// Whether the underlying store connection is available on this device.
  bool get storeAvailable => _available;

  /// Whether a purchase or restore flow is currently in progress.
  bool get purchasePending => _purchasePending;

  /// Store product details (price, title) for the premium unlock, if loaded.
  ProductDetails? get premiumProduct => _premiumProduct;

  /// Localized price string for the premium product, or null when unavailable.
  String? get premiumPrice => _premiumProduct?.price;

  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
    _isPremium = _prefs!.getBool(_keyIsPremium) ?? false;
    notifyListeners();

    _available = await _iap.isAvailable();
    if (!_available) return;

    _subscription = _iap.purchaseStream.listen(
      _onPurchaseUpdated,
      onError: (Object error) {
        AnalyticsService.instance.logEvent('premium_stream_error', {
          'message': error.toString(),
        });
      },
    );

    await _loadProducts();
    // Reconcile with the store so an entitlement survives reinstalls.
    await _iap.restorePurchases();
  }

  Future<void> _loadProducts() async {
    final response = await _iap.queryProductDetails(IapConstants.allProductIds);
    if (response.productDetails.isNotEmpty) {
      _premiumProduct = response.productDetails.firstWhere(
        (p) => p.id == IapConstants.premiumAdFreeProductId,
        orElse: () => response.productDetails.first,
      );
      notifyListeners();
    }
  }

  /// Launches the store purchase flow for the premium unlock.
  ///
  /// Returns false when the product or store is unavailable.
  Future<bool> buyPremium() async {
    if (_isPremium) return true;
    if (!_available || _premiumProduct == null) {
      await _loadProducts();
      if (!_available || _premiumProduct == null) return false;
    }

    _purchasePending = true;
    notifyListeners();

    final param = PurchaseParam(productDetails: _premiumProduct!);
    try {
      return await _iap.buyNonConsumable(purchaseParam: param);
    } catch (e) {
      _purchasePending = false;
      notifyListeners();
      AnalyticsService.instance.logEvent('premium_purchase_failed', {
        'message': e.toString(),
      });
      return false;
    }
  }

  Future<void> restorePurchases() async {
    if (!_available) return;
    _purchasePending = true;
    notifyListeners();
    await _iap.restorePurchases();
  }

  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != IapConstants.premiumAdFreeProductId) {
        if (purchase.pendingCompletePurchase) {
          await _iap.completePurchase(purchase);
        }
        continue;
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          _purchasePending = true;
          notifyListeners();
          break;
        case PurchaseStatus.purchased:
          await _grantPremium(restored: false);
          break;
        case PurchaseStatus.restored:
          await _grantPremium(restored: true);
          break;
        case PurchaseStatus.error:
          _purchasePending = false;
          notifyListeners();
          AnalyticsService.instance.logEvent('premium_purchase_failed', {
            'message': purchase.error?.message ?? 'unknown',
          });
          break;
        case PurchaseStatus.canceled:
          _purchasePending = false;
          notifyListeners();
          AnalyticsService.instance.logEvent('premium_purchase_canceled');
          break;
      }

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }
    }
  }

  Future<void> _grantPremium({required bool restored}) async {
    _purchasePending = false;
    if (!_isPremium) {
      _isPremium = true;
      _prefs ??= await SharedPreferences.getInstance();
      await _prefs!.setBool(_keyIsPremium, true);
      await AdService.instance.disposeAds();
      AnalyticsService.instance.logEvent(
        restored ? 'premium_restored' : 'premium_purchased',
      );
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
