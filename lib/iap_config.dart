abstract final class IAPConfig {
  /// Fleet product set, matched in code, Google Play, Apple and RevenueCat.
  /// Prices are set from the competitor study (docs/competitor-study.md):
  /// weekly 1.99, monthly 3.99, yearly 19.99, yearly_discount 12.99,
  /// lifetime 49.99, lifetime_discount 29.99 USD.
  static const productIds = <String>[
    'pro_weekly',
    'pro_monthly',
    'pro_yearly',
    'pro_yearly_discount',
    'pro_lifetime',
    'pro_lifetime_discount',
  ];
  static const productId = 'pro_yearly_discount';
  static const entitlementId = 'pro';

  /// Free tier: the daily plan (3 activities), every milestone, the red-flag
  /// screen and up to 30 logged words. Pro opens the whole library of 200
  /// activities and unlimited words.
  static const int freeWords = 30;
  static const int dailyPlanSize = 3;
  static const int freeMilestoneBands = 10;
}
