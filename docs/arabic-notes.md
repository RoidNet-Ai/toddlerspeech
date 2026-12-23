# Arabic in toddlerspeech - what is read and what is not

## Standard

Meaning first. The worst defect in this app is a sentence that tells a parent to
do the wrong thing, not an awkward phrase. Where a milestone or a red flag
carries a fact (a month, a word count, a sound), the Arabic carries the same
fact, because parents act on these and a shifted month is a delayed referral.

## Read in full, 23 December 2026

- `assets/qa.json`: all 48 questions and all 48 answers, Arabic against English.
  0 meaning defects. One register finding, unchanged: six answers drop into
  colloquial in the middle of MSA - «بس الكلام لازم يكمل نموه شوي شوي» (q4),
  «بدي عصير» (q27), «ما تقدر تحل محل» and «خَلّوا بالكم» (q36), «لازم الأم والأب
  يشاركوا» (q45), «بس الاستجابة للاسم لازم تكبر» (q47). It reads warm rather
  than wrong, and the app addresses parents in a friendly voice, so this is
  recorded as polish and not changed.
- `assets/milestones.json`: all 140 items in 8 bands and all 12 red flags.
  0 defects. The counts and months are the English ones unchanged (12, 16, 18,
  24 months; 2, 3, 10, 50 words; r, l and s rendered as الراء واللام والسين).
  Source is the CDC "Learn the Signs. Act Early." 2022 revision, as the file says.
- `assets/firstwords.json`: all 192 words. Three defects, all in the word choice,
  all fixed:
  - `finger` said «صبع», which is a misspelling of إصبع; now «إصبع».
  - `leaf` said «ورقة», which on its own is paper; now «ورقة شجر».
  - `puddle` said «بِركة», which is a pond; now «بِركة صغيرة».

Polish, recorded and not changed: the list is colloquial in places where the rest
of the app is MSA - تعبان for tired, دكتور for doctor, صاحب for friend, شباك for
window, باص for bus, مرجيحة for swing - and «banana» is «موز» (plural) beside
singular «تفاحة» and «بيضة». For a first-words list the spoken form is the point,
so none of these is a defect.

## Not read

`assets/activities.json`: 4,015 Arabic strings in 210,322 characters, the largest
prose surface in this audit. 0 of it has been read by this reader. That is the
remaining work in this app, in batches, and the per-app notes here will carry each
batch's count as it lands.
