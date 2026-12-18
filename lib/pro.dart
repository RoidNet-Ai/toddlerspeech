import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ads/fullscreen_ads.dart';
import 'app_config.dart';
import 'iap_config.dart';
import 'upgrade/pro_store.dart';
import 'ui_shared.dart';
import 'package:url_launcher/url_launcher.dart';

class StoreBenefit {
  const StoreBenefit({required this.en, required this.ar});
  final String en, ar;
}

class StoreOffer {
  const StoreOffer({
    required this.id,
    required this.price,
    required this.benefits,
    required this.openPurchase,
  });
  final String id, price;
  final List<StoreBenefit> benefits;
  final Future<void> Function() openPurchase;
}

/// What the paid tier actually contains. The activity count is read from
/// the real content (proLibraryCountProvider), so the sheet cannot drift
/// from the library. Nothing here sells what the free tier already has:
/// the progress report is free for everyone and is not listed.
List<StoreBenefit> _benefitsFor(int? activities) => <StoreBenefit>[
  StoreBenefit(
    en: activities == null
        ? 'Every activity, every age band'
        : 'All $activities activities, every age band',
    ar: activities == null
        ? 'كل الأنشطة ولكل الأعمار'
        : 'كل الأنشطة ($activities) ولكل الأعمار',
  ),
  StoreBenefit(en: 'Unlimited words', ar: 'كلمات بلا حد'),
  StoreBenefit(en: 'Remove all ads', ar: 'إزالة كل الإعلانات'),
  StoreBenefit(
    en: 'Restore on your other devices',
    ar: 'الاستعادة على أجهزتك الأخرى',
  ),
];

/// How many activities the library holds. main.dart overrides it with the
/// real content, so the paywall counts them instead of typing a number that
/// drifts the moment the library grows.
final proLibraryCountProvider = Provider<int?>((ref) => null);

/// The real store. It answers with a price the store formatted and nothing
/// else: with no SDK key, no product or no network the list stays empty and
/// no paywall can open.
final proOffersProvider = FutureProvider<List<StoreOffer>>((ref) async {
  final store = ProStore.instance;
  await store.start();
  if (!store.configured) return const [];
  final offers = <StoreOffer>[];
  for (final id in IAPConfig.productIds) {
    final price = await store.priceFor(id);
    if (price == null || price.trim().isEmpty) continue;
    offers.add(
      StoreOffer(
        id: id,
        // Store prices can carry Arabic-Indic digits by locale; the
        // app always shows Latin digits.
        price: latinDigits(price),
        benefits: _benefitsFor(ref.watch(proLibraryCountProvider)),
        openPurchase: () async {
          await store.buy(id);
        },
      ),
    );
  }
  return offers;
});

/// What rewarded ads have opened, permanently: each earned ad adds
/// [IAPConfig.rewardedUnlockSize] locked activities, or that many extra
/// word slots when the ad was watched from the word limit. There is no
/// expiry and no whole-library window: the counts only grow, and the
/// open/locked numbers on screen follow them. Stored on device; a
/// broken cache fails closed (counts stay at what this session earned).
class RewardedState {
  const RewardedState({this.activities = 0, this.words = 0});
  final int activities;
  final int words;

  RewardedState plusActivities(int n) =>
      RewardedState(activities: activities + n, words: words);
  RewardedState plusWords(int n) =>
      RewardedState(activities: activities, words: words + n);

  @override
  bool operator ==(Object other) =>
      other is RewardedState &&
      other.activities == activities &&
      other.words == words;

  @override
  int get hashCode => Object.hash(activities, words);
}

final rewardedUnlocksProvider =
    NotifierProvider<RewardedUnlocksNotifier, RewardedState>(
      RewardedUnlocksNotifier.new,
    );

class RewardedUnlocksNotifier extends Notifier<RewardedState> {
  static const _key = 'roidnet.rewarded_counts.v2';
  bool _earnedThisSession = false;

  @override
  RewardedState build() {
    _restore();
    return const RewardedState();
  }

  Future<void> _restore() async {
    try {
      final raw = await SharedPreferencesAsync().getString(_key);
      if (raw == null || raw.isEmpty || _earnedThisSession) return;
      final parts = raw.split(':');
      if (parts.length != 2) return;
      final activities = int.tryParse(parts[0]) ?? 0;
      final words = int.tryParse(parts[1]) ?? 0;
      if (activities < 0 || words < 0) return;
      state = RewardedState(activities: activities, words: words);
    } catch (_) {
      // A broken cache must not unlock anything: fail closed.
    }
  }

  Future<void> _save() async {
    try {
      await SharedPreferencesAsync().setString(
        _key,
        '${state.activities}:${state.words}',
      );
    } catch (_) {
      // The session unlock still applies even if persistence fails.
    }
  }

  /// One earned rewarded ad from an activity surface: +10 activities.
  Future<void> unlockActivities() async {
    _earnedThisSession = true;
    state = state.plusActivities(IAPConfig.rewardedUnlockSize);
    await _save();
  }

  /// One earned rewarded ad from the word limit: +10 word slots.
  Future<void> unlockWords() async {
    _earnedThisSession = true;
    state = state.plusWords(IAPConfig.rewardedUnlockSize);
    await _save();
  }
}

/// True when the paid tier is active. Screens that hold content back listen to
/// this so a purchase shows up everywhere at once.
bool proActive() => ProStore.instance.pro;

/// The entitlement as a provider, so a purchase rebuilds every screen that
/// reads the rotation instead of waiting for the next launch.
final proActiveProvider = NotifierProvider<ProActiveNotifier, bool>(
  ProActiveNotifier.new,
);

class ProActiveNotifier extends Notifier<bool> {
  @override
  bool build() {
    final store = ProStore.instance;
    void listener() => state = store.pro;
    store.addListener(listener);
    ref.onDispose(() => store.removeListener(listener));
    return store.pro;
  }
}

Future<void> openProOffer(BuildContext context, WidgetRef ref) async {
  final List<StoreOffer> offers =
      ref.read(proOffersProvider).asData?.value ??
      await ref.read(proOffersProvider.future);
  if (!context.mounted) return;
  // Always open: a dead tap when the store has no prices yet (emulator, no
  // Play account) reads as a broken app. The page shows benefits, the
  // unavailable message, rewarded unlock and restore.
  await _openPaywallThenDiscount(context, offers);
}

/// Muhammad's paywall rule (all apps): the first paywall shows the regular
/// products; closing it immediately shows the discount offer with the real
/// discount products and prices; closing that goes back home. Buying, or
/// unlocking with a rewarded ad, skips the discount page.
Future<void> _openPaywallThenDiscount(
  BuildContext context,
  List<StoreOffer> offers,
) async {
  final regular = offers
      .where((o) => !o.id.contains('discount'))
      .toList(growable: false);
  final discounts = offers
      .where((o) => o.id.contains('discount'))
      .toList(growable: false);
  final done = await _openOffer(
    context,
    regular.isEmpty ? offers : regular,
  );
  if (done == true || !context.mounted || proActive()) return;
  // With no store prices at all the discount page still opens (benefits +
  // unavailable message) so the flow is the same everywhere; with prices
  // it carries only the real yearly_discount / lifetime_discount products.
  await _openOffer(context, discounts, isDiscount: true);
}

StoreOffer? purchasableOffer(List<StoreOffer>? offers) => offers
    ?.where(
      (o) =>
          IAPConfig.productIds.contains(o.id) &&
          o.price.trim().isNotEmpty &&
          o.benefits.isNotEmpty &&
          o.benefits.every(
            (b) =>
                b.en.trim().isNotEmpty &&
                b.ar.trim().isNotEmpty &&
                !RegExp(r'[A-Za-z]').hasMatch(b.ar),
          ),
    )
    .firstOrNull;

final purchaseIntroProvider = Provider<PurchaseIntro>(
  (ref) => PurchaseIntro(
    () => ref.read(proOffersProvider).asData?.value,
    () => ref.read(prefsProvider),
  ),
);

class PurchaseIntro {
  PurchaseIntro(this.offers, this.preferences);
  final List<StoreOffer>? Function() offers;
  final SharedPreferencesAsync Function() preferences;
  static const seenKey = 'roidnet.store_intro_seen.v1';
  bool shownThisSession = false;

  Future<void> finish(BuildContext context) async {
    if (shownThisSession) return;
    if (proActive()) return;
    final offer = purchasableOffer(offers());
    if (offer == null) return;
    try {
      final prefs = preferences();
      if (await prefs.getBool(seenKey) == true ||
          shownThisSession ||
          !context.mounted) {
        return;
      }
      shownThisSession = true;
      await prefs.setBool(seenKey, true);
    } catch (_) {
      // If the one-time state cannot be saved, don't interrupt a free flow.
      return;
    }
    if (!context.mounted) return;
    final all = offers() ?? [offer];
    await _openPaywallThenDiscount(context, all);
  }
}

/// Returns true when the user bought Pro or unlocked with a rewarded ad,
/// so no discount page follows a completed action.
Future<bool?> _openOffer(
  BuildContext context,
  List<StoreOffer> offers, {
  bool isDiscount = false,
}) async {
  ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
  return Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      builder: (_) => ProPage(offers: offers, isDiscount: isDiscount),
    ),
  );
}


// Only render this tile after a real paid feature is implemented. Ready access
// continues into the feature; a locked tap opens the full-version route.
class PaidFeatureTile extends ConsumerWidget {
  const PaidFeatureTile({
    super.key,
    required this.title,
    required this.unlocked,
    required this.onOpen,
  });
  final String title;
  final bool unlocked;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (unlocked) return ListTile(title: Text(title), onTap: onOpen);
    final offers = ref.watch(proOffersProvider).asData?.value ?? const [];
    if (offers.isEmpty) return const SizedBox.shrink();
    return ListTile(
      title: Text(title),
      leading: const Icon(Icons.lock_outline),
      onTap: () => _openOffer(context, offers),
    );
  }
}

String planLabel(BuildContext context, String id) {
  final l = context.l;
  return switch (id) {
    'pro_weekly' => l.planWeekly,
    'pro_monthly' => l.planMonthly,
    'pro_yearly' => l.planYearly,
    'pro_yearly_discount' => l.planYearlyDiscount,
    'pro_lifetime' => l.planLifetime,
    'pro_lifetime_discount' => l.planLifetimeDiscount,
    // A store product id the app does not know yet should still read as a
    // plan, never as a raw product id, because that is what a parent sees.
    _ => id.contains('lifetime')
        ? l.planLifetime
        : id.contains('week')
        ? l.planWeekly
        : id.contains('month')
        ? l.planMonthly
        : id.contains('year')
        ? l.planYearly
        : id,
  };
}

bool isSubscription(String id) => !id.contains('lifetime');

class ProPage extends ConsumerStatefulWidget {
  const ProPage({super.key, required this.offers, this.isDiscount = false});
  final List<StoreOffer> offers;
  final bool isDiscount;
  @override
  ConsumerState<ProPage> createState() => _ProPageState();
}

class _ProPageState extends ConsumerState<ProPage> {
  bool opening = false;
  String? selectedId;

  @override
  void initState() {
    super.initState();
    selectedId =
        widget.offers
            .where((o) => o.id == IAPConfig.productId)
            .firstOrNull
            ?.id ??
        widget.offers.firstOrNull?.id;
  }

  Future<void> _buy(StoreOffer offer) async {
    setState(() => opening = true);
    try {
      await offer.openPurchase();
      if (mounted && proActive()) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l.proError)));
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  Future<void> _restore() async {
    setState(() => opening = true);
    final ok = await ProStore.instance.restore();
    if (!mounted) return;
    setState(() => opening = false);
    if (ok && proActive()) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l.restoreNone)));
    }
  }

  /// The rewarded entry on the paywall always works: one earned ad
  /// permanently opens 10 more locked activities, then the page closes
  /// (no discount page after a completed unlock).
  Future<void> _watchRewarded() async {
    setState(() => opening = true);
    final outcome = await FullScreenAds.showRewarded();
    if (!mounted) return;
    setState(() => opening = false);
    switch (outcome) {
      case RewardedOutcome.earned:
        await ref.read(rewardedUnlocksProvider.notifier).unlockActivities();
        if (mounted) Navigator.of(context).pop(true);
      case RewardedOutcome.dismissed:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l.rewardedDismissed)));
      case RewardedOutcome.failed:
      case RewardedOutcome.unavailable:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l.rewardedFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final selected = widget.offers
        .where((o) => o.id == selectedId)
        .firstOrNull;
    return FocusPage(
      barTitle: widget.isDiscount ? l.discountTitle : l.upgradeTitle,
      title: widget.isDiscount ? l.discountTitle : l.proTitle,
      art: widget.isDiscount ? 'coin' : 'bookshelf',
      description: widget.isDiscount ? l.discountBody : l.proBilling,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.continueFree),
        ),
      ],
      children: [
        for (final b in (selected?.benefits.isNotEmpty ?? false)
            ? selected!.benefits
            : _benefitsFor(ref.watch(proLibraryCountProvider)))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.check),
            title: Text(ar ? b.ar : b.en),
          ),
        if (widget.offers.isEmpty) ...[
          const SizedBox(height: 12),
          Text(l.proError, style: Theme.of(context).textTheme.bodyLarge),
        ],
        const SizedBox(height: 12),
        RadioGroup<String>(
          groupValue: selectedId,
          onChanged: (v) {
            if (!opening) setState(() => selectedId = v);
          },
          child: Column(
            children: [
              for (final offer in widget.offers)
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  value: offer.id,
                  title: Text(planLabel(context, offer.id)),
                  subtitle: Text(
                    isSubscription(offer.id) ? l.planAutoRenew : l.planOneTime,
                  ),
                  secondary: Text(
                    offer.price,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: opening || selected == null
              ? null
              : () => _buy(selected),
          child: Text(l.proBuy),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: opening ? null : _watchRewarded,
          icon: const Icon(Icons.play_circle_outline),
          label: Text(l.watchAdUnlock),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: opening ? null : _restore,
          child: Text(l.restorePurchases),
        ),
        Wrap(
          spacing: 16,
          children: [
            TextButton(
              onPressed: () =>
                  launchUrl(AppConfig.terms, mode: LaunchMode.externalApplication),
              child: Text(l.terms),
            ),
            TextButton(
              onPressed: () => launchUrl(
                AppConfig.portfolioPrivacy,
                mode: LaunchMode.externalApplication,
              ),
              child: Text(l.privacy),
            ),
          ],
        ),
      ],
    );
  }
}
