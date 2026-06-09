/// In-app purchase product identifiers.
///
/// Create a matching non-consumable product with this exact ID in both the
/// Google Play Console and App Store Connect before release.
class IapConstants {
  IapConstants._();

  /// One-time non-consumable unlock that removes all ads.
  static const premiumAdFreeProductId = 'premium_ad_free';

  static Set<String> get allProductIds => {premiumAdFreeProductId};
}
