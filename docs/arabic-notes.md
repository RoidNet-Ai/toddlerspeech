# Arabic notes - Toddlerspeech (speech and language for parents)

Read this before adding or changing an Arabic string in this app.

## The voice, and the ruling behind it

This app is written in Gulf colloquial on purpose. Muhammad ruled on 20 December
2026 that the colloquial is the product and the formal strings are the intruders,
for three reasons: coherence is the defect and the smaller fix wins; warmth is
the selling point, because a parent reading about a child who is not talking yet
is frightened and formal Arabic is the voice of a leaflet; and Gulf colloquial
is the most widely understood colloquial in the Arab world.

**Do not make it more Gulf than it already is.** Where a word is Gulf-only and an
equally warm pan-Arab word exists, take the pan-Arab one. خلوا and مو stay.
Anything that would sound foreign to a Levantine or Egyptian parent gets the
neutral warm alternative. The test is whether it sounds like a person talking,
not like a textbook.

The count that made this arguable rather than a matter of taste, measured across
assets/ and lib/ before the pass:

- colloquial forms: قولوا 464, خلوا 207, خلّوا 58, مو 51, استخدموا 28, سوو 6,
  عشان 6, تأكدوا 2, الحين 2
- formal forms: يجب أن 6, يمكنك 10, يمكنكم 1, حيث 4, قد يكون 1

So roughly 800 colloquial forms against about 22 formal ones. The formal ones
were the intruders, and they were moved in commit 3dd8542.

## The words this app turns on

- record / log: not used - the app has no log
- activity = النشاط
- word = الكلمة, sounds = الأصوات
- try / do it = جرّبوا, سووها
- wait = انتظروا
- must / should = لازم, never يجب أن

## How the audit was done, and what it did not do

The structural detector (numbers, sentence counts, negation) was run on this app
and is useless here: 169 flags, 15 read, 15 false, 0% precision. It compares
digits where the English spells numbers out, and it does not know مو as a
negation. Do not run it on a dialect app. What was actually read: the Q&A section
in full, and the flagged activity strings.

## Open items

None. The register is settled; the remaining formal strings in the activities
file, if any, follow the same rule.

## How much was looked at

3265 pairs were extracted into the review set, out of 4912 Arabic strings
in this repo - about 66%. The pair set was checked by rule - garbled words,
Latin letters inside Arabic, the same thing called two names - and every string
that failed a check was read against its English before it changed; those are
the ones in the sections above. The rest of the pair set, and every string
outside it, was not read by a reader.
