# Toddler Speech: First Words

A parent's speech and language coach for children from birth to four years.
Flutter, offline, English and Arabic, no account.

- 200 play activities in 6 age bands and 7 goals (`assets/activities.json`)
- 53 milestones in 10 bands and 12 red-flag signs (`assets/milestones.json`)
- 140 starter first words in 11 categories (`assets/firstwords.json`)
- Daily plan of 3 activities, word tracker, streak, milestones progress
- Free tier: daily plan, all milestones, red flags, 30 words. Pro: whole
  library and unlimited words. Rewarded ad opens the library for 24 hours.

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

Source and store metadata only. Nothing uploaded, nothing submitted for
review, no GitHub Actions run. AdMob app and unit ids are not created yet, so
`lib/ads/ad_config.dart` carries empty ids and ads stay off until the AdMob
record exists.
