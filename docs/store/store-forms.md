# Store record: Toddler Speech: First Words (toddlerspeech)

Updated 2026-12-18. Copy-ready answers for every store field; API-fillable fields are filled by the workflows in this repo and verified by read-back. Listing copy lives in `fastlane/metadata/`. App Review Notes live in `docs/store/review_notes.txt`.

## Identity
- Package/bundle: `com.roidnet.toddlerspeech`
- Version: 1.1.0+3 (Apple version 1.1.0, build 3)
- Names: en-US `Toddler Speech: First Words`; ar `كلام طفلي: أول الكلمات`
- Audience: parents (adults 18+). Parent-facing guide about a child aged 0-4; not a kids app, not directed at children, no Apple Kids category, no Google Play Families program.
- Category: Google Play **Parenting**; Apple primary **Education**, secondary **Lifestyle**.
- Copyright (Apple): `2026 RoidNet`
- Contact: info@roidnet.com · +905510185488 · https://roidnet.com/
- Privacy: https://roidnet.com/links/app-privacy.html
- Terms of Use (EULA): https://roidnet.com/links/app-terms.html
- Apple release type: MANUAL (Muhammad releases after approval). Availability: all territories.

## Content (verified counts)
- 569 play activities in 6 age bands (0-4 years), 75 of them written for bilingual homes.
- 115 speech and language milestones in 10 age bands; 12 red-flag signs.
- 192 suggested first words in 11 categories.
- Milestones/red flags paraphrased from CDC "Learn the Signs. Act Early." (2022 revision), credited in app. Guide only, not a diagnosis or medical device.

## Ads and purchases
- Contains ads: yes, free version only. Google AdMob, all 5 formats: banner above the bottom bar, interstitial at natural breaks, app-open on return from background, native ad labelled "Ad" in the activities list, rewarded. UMP consent before SDK start. Non-personalized ads (NPA); no App Tracking Transparency, no IDFA request, no tracking. Pro removes all ads.
- In-app purchases: yes, six products, one Pro entitlement (`pro`):
  pro_weekly $1.99/week, pro_monthly $3.99/month, pro_yearly $19.99/year,
  pro_yearly_discount $12.99/year, pro_lifetime $49.99, pro_lifetime_discount $29.99 (USD base; stores localize).
- Free tier (permanent, no card, no trial): 202 of 569 activities (35% of each age band, capped at 100 per band) + daily plan of 3 activities + all 115 milestones + all 12 red-flag signs + 30 logged words. Each rewarded ad permanently opens 10 more activities.
- Pro: all 569 activities + unlimited logged words + no ads.

## Child data
- The child's name and birth date are entered by the parent and stored on the device only. Never collected, uploaded or shared. Progress, checked milestones and logged words are local only. No child data is collected. No account.

## Google Play declarations
- Category: Parenting. Type: App.
- Target audience: 18+ (parents). Not directed at children; do not enroll in Families. If Play asks Families/child-directed questions because the content is about children, answer: target audience 18+, app is for parents, no child-directed content, ads are non-personalized.
- Content rating (IARC): all content questions No; digital purchases Yes; contains ads Yes. Expected: Everyone.
- Ads declaration: contains ads Yes.
- App access: all functionality available without account/login (free tier + rewarded unlock; Pro via store purchase). No demo account.
- Data safety:
  - Advertising ID: collected and shared with Google (AdMob) for advertising/marketing; optional where consent applies.
  - Approximate location: collected and shared with Google (AdMob) for advertising.
  - Purchase history: collected and shared with RevenueCat/Google for app functionality (Pro entitlement).
  - No personal info, no child data, no messages, photos, files, contacts, health data, browsing history or precise location is collected or shared.
  - Encrypted in transit: yes. Data deletion request: info@roidnet.com; on-device data (child name/birth date, progress, words) can be cleared in app settings/device storage.
- Health declaration: No. The app is a parent education guide: milestones and red-flag signs are general information paraphrased from CDC 2022 with advice to ask a qualified professional. It does not diagnose, treat, monitor or store health data, and collects no health information.
- Government/financial declarations: none apply.

## Apple declarations
- Primary category Education, secondary Lifestyle. Not made for kids (`isOrEverWasMadeForKids` = false).
- Age rating: 12+ (live App Store Connect, verified 2026-12-18: advertising = Yes, health/wellness topics = Yes, medical/treatment information = infrequent/mild; everything else None/No, no unrestricted web access, no UGC, no gambling). The app carries ads and parent health guidance, so 4+ would be untrue; 12+ is the honest rating and matches the dashboard.
- App Privacy (no API; prepared answers for the questionnaire):
  - Device ID: collected, **not linked** to the user, **not used for tracking**; purpose: third-party advertising (AdMob non-personalized ads).
  - Coarse Location: collected, **not linked** to the user, **not used for tracking**; purpose: third-party advertising (AdMob).
  - Purchase History: collected, **not linked** to the user, **not used for tracking**; purpose: app functionality (RevenueCat Pro entitlement).
  - Tracking: **No**. No ATT prompt, no IDFA, no data shared for cross-app/website tracking. PrivacyInfo.xcprivacy must match: NSPrivacyTracking = false.
  - No child data, name, birth date, progress or words are collected; they stay on device.
- Content rights: does not use third-party content (original activity text; CDC milestones paraphrased and credited).
- Export compliance: no non-exempt encryption (standard HTTPS only).
- Sign-in: none. Demo account: not required.
- Release type: MANUAL.

## Pricing (see docs/competitor-study.md)
Best-value set from the 2026-12-18 competitor study: yearly $19.99 and discounted yearly $12.99 sit far below ChatterPath ($39/6 months), Spokle (AU$199/year), Speech Blubs (up to $59.99/year) and SpeakEasy ($119-200/year), with a permanent free tier and no card. Weekly $1.99, monthly $3.99, lifetime $49.99, discounted lifetime $29.99.
