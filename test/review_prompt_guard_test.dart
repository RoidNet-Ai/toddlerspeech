import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:toddlerspeech/app_config.dart';
import 'package:toddlerspeech/review_prompt.dart';

/// Guard for the final rating rule (Muhammad, 2026-12-18): ask only
/// after a value moment (today's plan finished), once per 90 days, cap
/// 3 ever, official UI with a 3-second timeout, silent skip, and a
/// manual settings button where every press responds.
void main() {
  const dayMs = 24 * 60 * 60 * 1000;
  const now = 200 * dayMs;

  test('eligible only after the value moment', () {
    expect(
      reviewPromptEligible(
        planCompleted: false,
        shownCount: 0,
        lastShownMs: 0,
        nowMs: now,
      ),
      isFalse,
    );
    expect(
      reviewPromptEligible(
        planCompleted: true,
        shownCount: 0,
        lastShownMs: 0,
        nowMs: now,
      ),
      isTrue,
    );
  });

  test('at most once per 90 days', () {
    expect(
      reviewPromptEligible(
        planCompleted: true,
        shownCount: 1,
        lastShownMs: now - 89 * dayMs,
        nowMs: now,
      ),
      isFalse,
    );
    expect(
      reviewPromptEligible(
        planCompleted: true,
        shownCount: 1,
        lastShownMs: now - 90 * dayMs,
        nowMs: now,
      ),
      isTrue,
    );
  });

  test('hard cap of 3 ever', () {
    expect(
      reviewPromptEligible(
        planCompleted: true,
        shownCount: 3,
        lastShownMs: 0,
        nowMs: now,
      ),
      isFalse,
    );
  });

  test('every manual press responds: official once, then store page', () {
    expect(
      ratePressAction(officialTriedThisSession: false),
      RatePressAction.officialUi,
    );
    expect(
      ratePressAction(officialTriedThisSession: true),
      RatePressAction.storePage,
    );
  });

  test('appStoreId is filled so the iOS rate button can open', () {
    expect(AppConfig.appStoreId, isNotEmpty);
    expect(int.tryParse(AppConfig.appStoreId), isNotNull);
  });

  test('no launch/second-open rating trigger anywhere in lib', () {
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final text = entity.readAsStringSync();
      expect(
        text.contains('opens == 2') || text.contains('open_count'),
        isFalse,
        reason: '${entity.path} has a launch rating trigger',
      );
      if (!entity.path.endsWith('review_prompt.dart')) {
        expect(
          text.contains('requestReview'),
          isFalse,
          reason: '${entity.path} requests a review outside the guard',
        );
      }
    }
  });

  test('official UI is timeout-guarded and the store page is the fallback',
      () {
    final text = File('lib/review_prompt.dart').readAsStringSync();
    expect(text, contains('Duration(seconds: 3)'));
    expect(text, contains('openStoreListing'));
    expect(text, contains('planCompletedThisSession'));
  });
}
