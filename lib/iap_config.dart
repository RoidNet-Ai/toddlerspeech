abstract final class IAPConfig {
  /// Fleet product set, matched in code, Google Play, Apple and RevenueCat.
  /// Live ids (verified 2026-12-18): Play uses these bare ids
  /// (pro_weekly ... pro_lifetime_discount, ACTIVE); Apple prefixes the
  /// bundle id and the two discount products carry an extra `.discount.`
  /// segment (com.roidnet.toddlerspeech.discount.pro_yearly_discount,
  /// com.roidnet.toddlerspeech.discount.pro_lifetime_discount);
  /// RevenueCat carries both sets. Code matches by suffix, so both
  /// shapes resolve to the same plan.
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

  /// Free tier: 202 of 569 activities (35% per age band, cap 100), the daily
  /// plan (3 activities), every milestone, the red-flag screen and up to 30
  /// logged words; a rewarded ad permanently opens 10 more activities.
  /// Pro opens the whole 569-activity library, unlimited words, no ads.
  static const int freeWords = 30;
  static const int rewardedUnlockSize = 10;
  static const int dailyPlanSize = 3;
  static const int freeMilestoneBands = 10;
}
