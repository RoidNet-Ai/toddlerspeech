import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';

/// Store rating request, value-moment rule (Muhammad, 2026-12-18),
/// adapted from yds lib/core/review_prompt.dart: ask only after a real
/// value moment (here: the parent finished today's whole plan), never
/// at first open, never at launch, never during a task. No incentives
/// and no satisfaction pre-screening. Official Google/Apple UI first
/// with a 3-second timeout; if it does not respond, skip silently —
/// the manual rate button in settings opens the store page. It must
/// never block the app. At most once per 90 days and at most 3 times
/// ever, persisted before requesting.
bool reviewPromptEligible({
  required bool planCompleted,
  required int shownCount,
  required int lastShownMs,
  required int nowMs,
}) {
  if (!planCompleted) return false;
  if (shownCount >= 3) return false;
  const ninetyDaysMs = 90 * 24 * 60 * 60 * 1000;
  if (lastShownMs > 0 && nowMs - lastShownMs < ninetyDaysMs) return false;
  return true;
}

/// Set by the activity flow the moment finishing an activity completes
/// today's whole plan, so the prompt can only ever follow that value
/// moment in this session — never a cold launch onto a finished plan.
bool planCompletedThisSession = false;

Future<void> maybeAskReviewAfterValue({required bool planCompleted}) async {
  try {
    final prefs = SharedPreferencesAsync();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final eligible = reviewPromptEligible(
      planCompleted: planCompleted,
      shownCount: await prefs.getInt('review_prompt_count') ?? 0,
      lastShownMs: await prefs.getInt('review_prompt_last_ms') ?? 0,
      nowMs: nowMs,
    );
    if (!eligible) return;
    await prefs.setInt(
      'review_prompt_count',
      (await prefs.getInt('review_prompt_count') ?? 0) + 1,
    );
    await prefs.setInt('review_prompt_last_ms', nowMs);
    final r = InAppReview.instance;
    final available = await r.isAvailable().timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );
    if (!available) return;
    await r.requestReview().timeout(
      const Duration(seconds: 3),
      onTimeout: () {},
    );
  } catch (_) {
    // Rating request is best-effort only; never block the app.
  }
}

/// Place on the Today screen when the whole plan is done. Fires a few
/// seconds after the finished plan is on screen, only while that
/// screen is still current and only when the plan was completed in
/// this session (so it never covers the paywall, an ad or a task, and
/// never fires at launch).
class ValueMomentReviewTrigger extends StatefulWidget {
  const ValueMomentReviewTrigger({super.key});

  @override
  State<ValueMomentReviewTrigger> createState() =>
      _ValueMomentReviewTriggerState();
}

class _ValueMomentReviewTriggerState extends State<ValueMomentReviewTrigger> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 6), () async {
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      if (!planCompletedThisSession) return;
      planCompletedThisSession = false;
      await maybeAskReviewAfterValue(planCompleted: true);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// What one press of the manual rate button does. Every press must
/// respond: the first press of a session tries the official in-app
/// review UI; a repeat press, or any failure/timeout of the official
/// UI, opens the app's own store page instead of doing nothing.
enum RatePressAction { officialUi, storePage }

RatePressAction ratePressAction({required bool officialTriedThisSession}) =>
    officialTriedThisSession
    ? RatePressAction.storePage
    : RatePressAction.officialUi;

bool _officialTriedThisSession = false;

Uri get _storePageUrl => defaultTargetPlatform == TargetPlatform.iOS
    ? Uri.https('apps.apple.com', '/app/id${AppConfig.appStoreId}')
    : AppConfig.playStore;

Future<void> _openStorePage() async {
  final r = InAppReview.instance;
  try {
    await r
        .openStoreListing(appStoreId: AppConfig.appStoreId)
        .timeout(const Duration(seconds: 3));
    return;
  } catch (_) {
    // Fall through to the plain store URL.
  }
  try {
    await launchUrl(_storePageUrl, mode: LaunchMode.externalApplication);
  } catch (_) {
    // Nothing else can be done; never crash from a rate button.
  }
}

/// Manual "Rate this app" button (settings). Every press responds:
/// official UI once per session with a 3-second timeout, then the
/// store page on unresponsiveness, error or a repeat press.
Future<void> openRateApp() async {
  if (ratePressAction(officialTriedThisSession: _officialTriedThisSession) ==
      RatePressAction.storePage) {
    await _openStorePage();
    return;
  }
  _officialTriedThisSession = true;
  try {
    final r = InAppReview.instance;
    final available = await r.isAvailable().timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );
    if (!available) {
      await _openStorePage();
      return;
    }
    var responded = true;
    await r.requestReview().timeout(
      const Duration(seconds: 3),
      onTimeout: () => responded = false,
    );
    if (!responded) await _openStorePage();
  } catch (_) {
    await _openStorePage();
  }
}
