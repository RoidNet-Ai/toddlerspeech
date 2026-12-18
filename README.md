# Toddler Speech: First Words

A parent's speech and language coach for children from birth to four years.
Flutter, offline, English and Arabic, no account.

- 569 play activities in 6 age bands (0-4 years) and 7 goals, 75 of them for
  bilingual homes (`assets/activities.json`)
- 115 milestones in 10 bands and 12 red-flag signs (`assets/milestones.json`)
- 192 starter first words in 11 categories (`assets/firstwords.json`)
- Daily plan of 3 activities, word tracker, streak, milestones progress
- Free tier (permanent, no card): 202 of 569 activities (35% per age band,
  cap 100), daily plan of 3, all milestones, red flags, 30 logged words.
  Each rewarded ad permanently opens 10 more activities. Pro: whole library,
  unlimited words, no ads. Free version shows non-personalized AdMob ads
  (all 5 formats); no ATT/tracking. Parent-facing for adults 18+, not a
  kids app.

## Layout

- `lib/speech.dart` - data models, band rules, daily plan, saved state (pure, tested)
- `lib/main.dart` - screens (today, activities, milestones, words, settings)
- `lib/pro.dart` - paywall, offers, rewarded unlocks
- `lib/ads/` - AdMob wiring (banner, interstitial, app-open, rewarded, native)
- `tools/` - store, RevenueCat and App Store Connect scripts
- `docs/` - competitor study, store forms, review notes
- `store/listing.md` - listing copy map; copy itself in `fastlane/metadata/`

## Checks

```
flutter analyze
flutter test
python3 tools/rules_guard.py
python3 tools/l10n_content_gate.py
```

## State

Version 1.1.0+3 (Apple 1.1.0 build 3), release MANUAL. Verified 2026-12-18:
the Google Play app exists with EN+AR listings, six ACTIVE Pro products and
an internal-track draft (no production release); the App Store Connect app
exists structurally with name/subtitles/privacy URL and part of the product
set (no build submitted); the RevenueCat project exists with entitlement
`pro` and both store apps. Nothing has been sent for review or released.
Store answers: `docs/store/store-forms.md`; review notes:
`docs/store/review_notes.txt`; pricing: `docs/competitor-study.md`.
