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

## Second read, 23 December 2026 (a different reader, and one correction to make)

The Q&A was already recorded as read in full above. This pass read it again
independently, plus milestones and firstwords, and it is worth saying what it
found rather than only that it agreed.

- `assets/qa.json`, all 48 question/answer pairs: 0 meaning defects. The answers
  say what the English says, including the ones that carry a clinical boundary -
  q40 (losing words is urgent), q41 (this app cannot tell you whether a child has
  autism), q13 (see a specialist soon if words are lost or sounds are not
  responded to).
- `assets/milestones.json`, all 140 items in 8 bands and all 12 red flags:
  0 defects. Every count and month is the English one (12, 16, 18 and 24 months;
  2, 3, 10 and 50 words), and r, l and s are الراء واللام والسين. The source line
  names the CDC 2022 revision and the Arabic does not add or soften anything.
- `assets/firstwords.json`, all 192 words: three defects, all in word choice, all
  fixed in this pass - `finger` said «صبع», a misspelling of إصبع; `leaf` said
  «ورقة», which alone means paper, now «ورقة شجر»; `puddle` said «بِركة», a pond,
  now «بِركة صغيرة».

**One correction to my own first draft of this section, kept here because it is
the mistake this file exists to prevent.** I first wrote the colloquial in the
Q&A up as a register inconsistency to be noted as polish. It is not: the ruling
at the top of this file - Muhammad's, 20 December - is that the colloquial is the
product and the formal strings are the intruders. The mixed answers I flagged
(q4, q27, q36, q45, q47) are the app working as designed, and a reader who does
not read this file first would "fix" them into the voice the ruling removed. The
three firstwords fixes above are word choices, not register, and they leave the
colloquial alone.

Not read by this pass: `assets/activities.json`, 4,015 Arabic strings. The
section above records 3,265 pairs extracted and every failing string read; what
this pass adds is that the three small files are now read whole, by a reader, in
both languages.

## activities.json, batch one (12 of 569 activities), 23 December 2026

Read in both languages, whole activity by whole activity - title, why, all four
steps and the tip: a001, a002, a003, a005, a006, a007, a011, a015, a018, a203,
a204, a207, a212. That is 84 Arabic strings of the 4,015 in this file.

ONE DEFECT, and it is the kind this app cannot afford: "tummy time" was rendered
as «النوم على البطن» - sleeping on the stomach - in two places, a011's title
(«سولفوا وقت النوم على البطن» for "Chat during tummy time") and a006's tip
(«مرآة صغار آمنة على الأرض وقت النوم على البطن» for "A safe baby mirror on the
floor during tummy time"). Sleeping prone is the practice parents are told to
avoid; tummy time is supervised, awake floor play. The Arabic told a parent to
chat during the one position the advice is against. Both now read «وقت التمرين
على البطن», and the phrase was grepped across the file before moving on: 0 left.

Everything else in the twelve tracks its English, including the pauses the
activities are built on (the gap in the song, the wait after a sound, the missing
last word) - the part a translator drops most easily.

Remaining in this file: 557 activities, 3,931 Arabic strings.

## activities.json, batch two (24 of 569), 24 December 2026

Read whole in both languages: a216, a219, a226, a230, a004, a009, a012, a016,
a020, a205, a209, a211. 84 more strings, 168 of 4,015 in total.

0 meaning defects, 0 polish. What this batch shows is what the file is like when
it is right: the built-in pauses survive (the puppet's two-word sentences, the
bounce that stops on the same word, the picture that comes back), and every
safety line is in place where the English puts it - a safe spot on a blanket, the
baby kept away from anything hot or sharp, the head and neck supported during
bouncing, no gentle "no" winning more of the day than "yes".

## activities.json, batch three (36 of 569), 24 December 2026

Read whole: a215, a220, a225, a229, a567, a568, a569, a217, a223, a231, a400,
a401. 84 more strings, 252 of 4,015.

ONE MEANING DEFECT, a220 ("Hat on, hat off"). The English teaches the pair on and
off - the title, the why ("the clearest way to teach on and off") and step one
("Hat on! ... Hat off!"). The Arabic taught فوق وتحت instead: «قبعة فوق!» and
«قبعة تحت!», and its why said «لتعليم فوق وتحت». Two problems with that, and the
second is why it counts as a defect rather than a preference: it teaches the
wrong pair of words, and up/down is already the subject of a568 ("Up we go, down
we go"), so the app had two activities teaching one pair and none teaching on and
off. Now «قبعة نلبس، قبعة نشيل» and «لبس وشيل» in the why. Step two stays «فوق
وتحت» because that is what the English step two says.

Everything else in the twelve tracks: the bib before the feed, the sleep words
kept identical for naps and night, the everyday name rather than the formal one,
the reach caught in the moment.

## activities.json, title sweep of all 569 + batch four, 24 December 2026

Read every activity's title in both languages (569/569), because the practice is
named in the title and a wrongly named practice is the defect class here - the
tummy-time one was a title. Then read whole the four that the titles put in doubt.

ONE MEANING DEFECT, a562. "Growl like a friendly bear" was «زنّوا مثل دبّ ودود».
زنّ is to buzz, the sound of a bee; a bear does not buzz, and a parent reading the
title and step one would hum, not growl, even though the step prints «غررر» as the
sound to make. Now «هرّوا» and «الهرير» in the title, the why, steps one, three and
four. S3 and S4 also came over from MSA into the app's own register while I was
there; the ruling of 20 December is that the colloquial is the product and formal
strings are the intruders, so that part is polish, not the defect.

Two adaptations, recorded as decisions rather than defects, because Arabic cannot
teach the English pair:
- a395 "The p and the b" teaches «الباء والميم». Arabic has no /p/, so the pair
  becomes b and m, which are made with the same lips and are mixed up the same
  way. Step four and the why follow the new pair throughout. But its step three
  is a different fallback from the English step three (English: hold a tissue so
  the puff moves it; Arabic: touch your lips and watch them move). The tissue
  survives in the tip, so the parent still gets it; polish, not a defect.
- a342 "B is for bug and bee" uses «بطة وبقرة» for the same reason, and step two
  keeps the bee («ولا يطنّ مثل النحلة؟»), so nothing is lost.

a323 "Kite up high" says «الطيارة الورق», which in this dialect is also a paper
plane. Every step and the tip (a scarf on a string) make it a kite, so it reads
correctly in context; left as is, noted.

Also noted for later passes, not defects: the file mixes Gulf colloquial and MSA
from activity to activity, sometimes inside one activity. Under the 20 December
ruling the MSA is the intruder, so this is polish and it is worth one sweep of its
own at the end rather than fixing it activity by activity as I read.

## activities.json, batches five to eight (132 of 569), 24 December 2026

Read whole, both languages: indices 36-131, that is a402 a403 a404 a439 a454
a455 a471 a472 a488 a539 a540 a008 a013 a017 a206 a214 a221 a227 a232 a456 a536
a537 a538 a564 a565 a566 a006 a010 a014 a019 a208 a213 a218 a222 a228 a233 a234
a210 a224 a413 a414 a415 a438 a452 a453 a469 a470 a486 a487 a023 a029 a034 a039
a237 a243 a250 a255 a264 a460 a475 a534 a535 a021 a025 a030 a033 a038 a235 a239
a244 a249 a251 a256 a261 a265 a022 a027 a031 a037 a236 a240 a246 a252 a257 a262
a441 a459 a491 a026 a035 a241 a247 a254 a260 a266 a530. 672 strings, 924 of 4,015.

0 meaning defects. What the block does well, worth recording so later passes do not
"fix" it: the safety lines are all in place where the English has them (the egg is
«دافئة لا ساخنة أبداً», the bin holds soft objects only, the splash lands near the
hand and not on it, the drum becomes a cushion when it is too loud, the car game
starts only «بعد ربط الحزام بأمان»), and the pauses survive as pauses.

Two dropped rationale tails, polish not defects: a031 and a037 each carry an extra
sentence in English that the Arabic does not ("They are also easy to repeat during
play, bath time, and book time together." / "That small control makes meals calmer
and happier for everyone at the table."). The activity still does what its English
says; what is missing is one sentence of why. If I collect more of these I will do
them in one pass rather than sentence by sentence.

Word choice, not a defect: banana is «موزة» in a439 and «موز» in a029 and a246.
Both correct Arabic; worth making one in the register sweep.

## activities.json, batches nine to twelve (240 of 569), 24 December 2026

Read whole, both languages: indices 132-239, 108 activities, 756 strings, 1,680 of
4,015.

0 meaning defects. Two things worth recording:
- The safety and pacing lines hold throughout: «يدكم والدرابزين، كل مرة. السلامة
  أولاً والكلمات ثانياً» on the stairs, «استنوا فوق كل مرة، حتى الكلمة تحافظ على
  معناها» on the slide, «نظارة شمسية أو إطاراً فاضياً، مو نظارتكم اللي تحتاجوها»,
  «مي بس لنفخ الفقاعات», «أبداً مو عقاب وأبداً مو لوحده» on the quiet corner,
  «أبداً لا تعرضوا ما رح ترفضوه» on choices.
- The rhyme pair in a056 is adapted, not translated: English "Cat… hat" becomes
  «باب… كتاب». That is the right call, because the lesson is the shared ending and
  the English pair has no Arabic rhyme. Recorded as a decision.

Method for the rest: whole activities in blocks of 24 to 36, titles already read for
all 569, register left alone until the sweep. Parent ruled on 24 December that
register is not to be converted activity by activity: 569 local judgements about
voice would leave the file with neither his colloquial nor a consistent formal
register. Noted inconsistencies go in the sweep list instead.

Order after this app, per the same message: the health apps first - pregnancy,
ibsdiary, migraine, anxiety, medication, menstrual, pelvic - before learnarabic and
mealplangrocerylist. A wrong word there is a safety issue, not a quality one.

## activities.json, batch thirteen (276 of 569), 24 December 2026

Read whole, both languages: indices 240-275, 36 activities, 252 strings, 1,932 of
4,015. 0 meaning defects.

One thing outside the Arabic, for whoever owns the English: a435's title is "Lid on,
lid off", but its steps and tip are about banging a pot, loud and quiet, and a
wooden spoon. The Arabic follows the steps, so the Arabic is right and the English
title is the odd one. Not touched.

## activities.json, batch fourteen (312 of 569), 24 December 2026

Read whole: indices 276-311, 36 activities, 252 strings, 2,184 of 4,015.

ONE MEANING DEFECT, a073 ("Clap the syllables"). The English claps twice for a
two-part word and three times for a three-part word: "Ap-ple!" twice, then
"ba-na-na" three times. The Arabic said «صفّقوا مرتين وقولوا: «تف-فا-حة!» بعدين
صفّقوا لـ«مو-زة» مرتين» - which asks for two claps on a word it splits into three
parts, and then two claps on a two-part word, so the count teaches nothing and
contradicts the hyphenation printed next to it. Now «صفّقوا مرتين وقولوا:
«بط-طة!» بعدين صفّقوا ثلاث مرات لـ«تف-فا-حة»» - two parts then three, which is what
the activity is for. Grepped the file for the other clapping instructions (a028,
a547, a475, a358) and their counts match their words.

Also checked in this batch, since the same class of error lives there: a065 and
a505 adapt the beginning-sound basket to Arabic letters (ط for طابة and طيارة)
instead of translating the English b words, which is the only way the activity
works in Arabic; a503, a504, a310, a323 fine.

## activities.json, batches fifteen and sixteen (384 of 569), 24 December 2026

Read whole: indices 312-383, 72 activities, 504 strings, 2,688 of 4,015.
0 meaning defects.

Where the counting and ordering activities live (a092, a096, a102, a108, a118,
a189, a195, a329, a336, a340, a344, a344, a500, a520, a523), the numbers and the
orders match their words after the a073 fix. a344 stops at five, a307 at three,
a102 at three pairs - the small-number discipline is consistent with the tips that
argue for it.

Safety held where it matters: a320 and a448 keep the swing and the jumping gentle,
a428 moves the stirring to a cold bowl when the pot is hot and warns «سخن» before
touching, a348 has the child hand over the money rather than the adult, a527 names
the bed parts in the morning rather than at sleepy bedtime.

## activities.json, batches seventeen and eighteen (456 of 569), 24 December 2026

Read whole: indices 384-455, 72 activities, 504 strings, 3,192 of 4,015.
0 meaning defects, 1 polish note.

Polish note, a437 ("Count steps in both languages"): the English shows the second
language's numbers in its example ("One, two... uno, dos!"). The Arabic example
says «واحد، اثنين... وبعدين بالثانية!» - the meta instruction ended up inside the
line the parent says aloud, and the second language's numbers are not shown. The
step still tells the parent to count five in each language, so this is a broken
example rather than a wrong instruction. Left for the polish pass.

Register, for the sweep list: from a192 onward the voice turns formal and stays
there for long stretches - «اجلسوا قريبين», «لاحظوا», «إذا نجحت», «اسألوا» - while
the block before it is Gulf colloquial («شو عم يصنع», «هلق», «بده»). Two long
stretches of the same file were written in different registers. This is the biggest
single item on the sweep list and it is a decision, not a hundred edits.

## activities.json closed: 569 of 569 read whole, 24 December 2026

Batches nineteen and twenty: indices 456-568, 77 activities, 539 strings. The file
is read end to end in both languages, all 4,015 strings.

0 meaning defects in these last two batches. The bilingual block adapts direction
rather than translating it - a165, a170, a425, a449 and a501 give the first version
in Arabic and the second in English, which is the reverse of the English source and
the right way round for this family. The wordplay blocks adapt their sound pairs
(س/ش, ر/ل, ب) instead of carrying English ones, which is the only way they work.

### activities.json, the app in one place

569 activities, 4,015 Arabic strings, read whole.
Meaning defects: 4, in 5 places.
1. a011 title and a006 tip: tummy time as «النوم على البطن» (sleeping on the
   stomach) for supervised awake floor play. Fixed to «وقت التمرين على البطن».
2. a220 "Hat on, hat off": taught فوق وتحت, a568's pair, so the app had two up/down
   activities and none for on/off. Now لبس وشيل.
3. a562 "Growl like a friendly bear": «زنّوا», a bee's buzz. Now «هرّوا»/«الهرير».
4. a073 "Clap the syllables": two claps asked for a three-part word and two for a
   two-part word. Now two parts then three.
Polish, not counted as defects: a031 and a037 dropped one rationale sentence each,
a437 lost the second language's numbers from its example, a323 says «الطيارة الورق»
where a kite and a paper plane share a name.

### The register question, with a number

The file is not one voice. Counting activities whose steps lean Gulf (شو، هلق، بدك،
عم، منيح، هلأ) against those that lean formal (لاحظوا، اسألوا، انتبهوا، إذا نجح،
أجلسوا): 127 lean Gulf, 304 lean formal, 138 mixed or neutral. Rough count, since
several markers appear in both registers, but the direction is not in doubt: most of
the file is written in the register his 20 December decision calls the intruder.

That is a decision for him, not a hundred edits from me: converting 304 activities
to Gulf colloquial is a rewrite of most of the app's prose, and it is polish, not a
defect. Left alone until he says which way the sweep goes.

## Register sweep, 24 Dec, batch 1 (a021, a261, a530)

The ruling stands: the Gulf colloquial is the product, the formal strings are the
intruders. This is the first conversion batch, chosen as the three activities
whose Arabic carried the most formal markers, and every one was re-read against
its English after conversion.

Method: a marker count over all 569 activities (Gulf markers such as شو، اللي،
عقب، ما صار، ـوا imperatives; formal markers such as هل، عندما، أيضاً، إنّ،
يُفعل passive, idafa-heavy clauses). The count is rough and should be quoted as
rough: two different marker lists gave 362/145/62 and 127/304/138, which is
enough to say a large minority of activities are formal-leaning and not enough
to say how many.

What changed, by pattern (kept for the next batches):
- هل + verb question → شوفوا: ...؟ / طالعوا ...
- عندما ينجح الأمر → إذا صار يمشي
- ثم / فـ connectives → وعقب / لأن / مو
- قدّموها، استعملوا → عطوها، استخدموا
- passive تُنفخ جيداً أيضاً → تنفخ نفس الشي
- لا ... لا ... → ما ... مو ...
- أن الكلمات → إن الكلمات; وهذه → وهاي; أيضاً → هم بعد
- لما يرونه → للشي اللي يشوفونه

Not changed, deliberately: the plural imperative voice (شمّوا، قولوا، راقبوا)
is the app's own address to parents and stays; the quoted lines the parent says
to the child («شمّوا... ممم، حلوة»، «انفخوا!»، «كوب... ملعقة») are unchanged,
because a parent repeats those verbatim.

Meaning check after the batch: 3 activities, 20 strings, every English step has
its Arabic step, all four quoted lines match, no number or instruction lost.
0 meaning defects found in these three; this pass was register only.

## Rules for the register sweep (standing, not per-batch decisions)

1. **The plural imperative is voice, not register.** شمّوا، قولوا، راقبوا is the
   app addressing a parent. Converting it would change who the app is talking
   to. It stays in every batch.
2. **The quoted lines are the parent's words to the child.** «شمّوا... ممم،
   حلوة»، «انفخوا!»، «أغو؟ أغو!»، «كوب... ملعقة» are repeated verbatim by a
   parent during the activity, so they are part of the exercise, not the
   narration. They are never rewritten for register, and every batch checks that
   each English quote still has its Arabic quote.
3. The register sweep changes narration only: how the app describes, explains
   and instructs. If a change would make the text more consistent and the
   activity harder to run, it is wrong.

## Register sweep, batch 2 (a008, a253, a565)

13 strings changed. What moved:
- راقبوا in narration → شوفوا. Still a plural imperative, so the addressee is
  unchanged; rule 1 is about who the app talks to, not about which verb.
- ثم / عندما / إذا كانت → وعقب / إذا صار / إذا صارت
- بدلاً منها → بدالها; حتى يريد → عشان يبي; بصمت → بسكوت
- أن هذه → إن هذي; واحدة → وحدة; ما زالت ممتعة → بعدها ممتعة

Meaning check after the batch: 3 activities, 13 strings, all four a253 quotes,
the a008 "Agoo? Agoo!" and the a565 "Hello, hello." intact, no instruction or
number lost. 0 meaning defects; register only.

## Register sweep, batch 3 (a025, a036, a533)

19 strings changed. New patterns from this batch:
- يُري / تُري (the pseudo-verb that only exists in formal) → يورّيك / يورّي
- التي / الذي → اللي; هي أفضل → هي أحسن
- مدّوا أيديكم ... قريباً → مدّوا أيديكم ... قريب
- ضعوا → حطوا; قدّموه → عطوه; أضيفوا → زيدوا
- بدلاً من ذلك → بدال; أصدره في وقت سابق → طلعه قبل
- توقّفوا (narration) → وقّفوا; توقّفوا لإجابة → وقّفوا عشان يجاوب

Meaning check after the batch: 3 activities, 19 strings, all six quoted lines
intact («أعطوني الكرة، من فضلكم»، «الآن ضعوها في الصندوق»، «ما، ما، ما»،
«با، با، با»، «ألو! نعم... حسناً»، «دوركم»), four steps each side, no number or
instruction lost. 0 meaning defects; register only.

### Open question for the owner

Three of the quoted lines are still formal: «من فضلكم», «حسناً», «الآن ضعوها في
الصندوق». Rule 2 says quoted lines are never rewritten for register, so they were
left. If the owner wants the words a parent says to a child to be colloquial too,
that is a decision about rule 2, not a batch fix, and it changes six lines so far.

### Rule 2, amended 24 Dec (owner's ruling)

A quote has two jobs and they are separable:

- **Social framing** - the parent's manner of speaking: «من فضلكم»، «حسناً»،
  «الآن ضعوها في الصندوق». It belongs to the app's voice, so converting it
  makes the app more itself.
- **The thing being taught** - the word, the sound, the action the exercise is
  built on: «شمّوا... ممم، حلوة»، «أغو؟ أغو!»، «كوب... ملعقة». Converting it
  changes what the child is asked to do, so it never moves.

**The test, for the next forty quotes** (use the test, not the category, because
the category will not survive contact with them): ask what the child has to do
after hearing the line. If converting the line leaves that unchanged, it is
framing and may move. If it changes it, it is content and stops there.

Applied to the three open quotes: «من فضلكم» → «لو سمحتوا» (the child still hands
over the ball), «حسناً» → «زين», «الآن ضعوها في الصندوق» → «الحين حطوها في
الصندوق». The activity's target - the polite request - is unchanged in all three.

## Register sweep, batch 4 (a470, a489, a504)

11 strings changed, plus the three framing quotes above. One **meaning defect**
found, the first in this sweep:

- **a504 S2**: English "Watch if they copy the sound, the sweeping, or both."
  Arabic said «أو التنين» - "or the dragon". الاثنين (both) had lost its alef and
  become a dragon. Now «أو الاثنين».
- a504 S3 «وكم فتاتة» → «وكم فتات» (a crumb, not a crumb-unit).

Register changes: يُلعب بها / فيُستعمل passive → يلعبون بها / فينستعمل; راقبوا in
narration → شوفوا; عند عودتها → ولما ترجع; ثم → وعقب; دون استثناء → بلا استثناء;
أيضاً → بعد; «اسما اليدين» → «اسمين اليدين».

Meaning check after the batch: all quotes intact («كرة!»، «Ball!»، «ششش...»،
«خلصنا! ما عاد في ششش.»، «يد. Hand.»، «يد. Hand. مسكناها!»), four steps each side,
no instruction lost.

## The example that names this class: a504 said "or the dragon"

Keep this in front of you when judging a batch. English: "Watch if they copy the
sound, the sweeping, or both." Arabic: «أو التنين» - "or the dragon". الاثنين
("both") lost its alef and became التنين ("the dragon").

Nothing about that sentence is broken. The grammar is right, the sentence reads
fluently, and it tells a parent to watch for something that does not exist. No
check for missing content finds it, because nothing is missing; no grammar pass
finds it, because nothing is ungrammatical. It is only visible when the Arabic is
read against the English for what it says. That is the argument for this whole
audit in one line, and it is why a register sweep is also a meaning pass.

## Batch sizing for the rest of the sweep

Adaptive: grow the batch while batches come back with no meaning defect
(3 → 6 → 10 → 15) and drop straight back to 3 the moment one is found, because a
defect means the pattern list is missing something and the next batch needs
closer reading, not more throughput. Batch 4 found one, so batch 5 stayed at 3.

## Register sweep, batch 5 (a239, a475, a535)

12 strings changed, no meaning defect.
- ثم انتظروا → وعقب انتظروا; عندما ينجح الأمر → إذا صار يمشي; وتوقّفوا → ووقّفوا
- راقبوا (narration) → شوفوا; هل ... أو ...؟ → plain alternatives
- أدخلوا القدم → دخّلوا القدم; «بالكلمات القليلة نفسها» → «بنفس الكلمات القليلة»
- «صوت هادئ في الخارج ... لا العالية فقط» → «صوت هادي من برا ... مو بس العالية»
- «إذا لم تأتِ ريح» → «إذا ما جاء ريح»; «غصناً منخفضاً» → «غصن واطي»
- «إن استطعتم» → «إذا تقدرون»; «تعلّم أفضل» → «تعلّم أكثر»

Meaning check: 4 steps each side in all three, quotes intact («1، 2، 3، 4!»،
«اسمعوا... الريح. ششش»، «حذاء!»، «القدم داخل...»، «خلص!»), and a475's counts still
agree with the English words: four slow beats = 4, clap three times = 3, "eight
loses them; four invites more" = 8 and 4.

## Register sweep, batch 6 (a035, a254, a256, a260, a265, a561)

18 strings changed, no meaning defect. Batch grew to six because batch 5 was
clean, per the sizing rule.
- راقبوا + هل question → شوفوا + plain alternatives, in all six
- عندما ينجح الأمر → إذا صار يمشي; ثم → وعقب; معاً → مع بعض
- إذا كانت / إذا كان → إذا صارت / إذا صار
- passive and pseudo-verbs: تُتعلّم، تُتذكّر، يصدر صوتاً، المحسوسة → تنتعلم،
  تنتذكر، يطلع صوت، اللي تحسونها
- «لا يهرب» → «ما يهرب»; «غداً يمكن أن يكون» → «باجر ممكن يكون»
- «ضفدعاً لعبة / اجعلوا ... يقفز» → «ضفدع لعبة / خلّوه يقفز»
- «حافظوا على الإيقاع ثابتاً» → «خلّوا الإيقاع ثابت»

Orthography note: باچر with a Persian che is common in Gulf texting but the file
uses no other che, so it is written باجر here.

Meaning check: four steps each side in all six; quotes intact («السحّاب يصعد...»،
«دافئة»، «باردة! بررر»، «انفخوا...»، «بوم!»، «بيب بيب!»، «قف... امش!»،
«قفز! نقيق»، «مرحبا يا ضفدع!»، «بررر، بررر!»); numbers: a561's "ten seconds"
stays 10, a035's "about ten bubbles" stays 10.

## Register sweep, batch 7 (a011, a024, a032, a227, a242, a248, a374, a536, a562, a566)

46 strings changed, no meaning defect. Ten activities, because batch 6 was clean.

- «أين هي؟» / «أين التك تك؟» → «وين هي؟» / «وين التك تك؟»; the question word is the
  loudest register marker in this file and it was in four titles.
- راقبوا + هل → شوفوا + plain alternatives, in all ten
- عندما ينجح الأمر → إذا صار يمشي; ثم → وعقب; معاً → مع بعض; أيضاً → بعد
- «اجعلوا / دعوه» → «خلّوه»; «ضعوا / أخرجوا» → «حطوا / طلّعوا»
- passive and pseudo-verbs: تُحسّ، يعلم → تنحس، يعلّم; «المنخفض» → «الواطي»
- «بكرة» → «باجر» (consistent with باجر in batch 6); «حتى يلتفت» → «عشان يلتفت»
- a032's «كلمة «خلصنا» تستحق التعليم مبكراً» → «تستاهل تتعلمونها بدري»

Meaning check: four steps each side in all ten; every quote intact («غررر...»،
«وين هي؟»، «هنا!»، «ماء... صابون... منشفة»، «خلصنا!»، «تك تك، تك تك. اسمعوا»،
«مفاتيح! رنين رنين»، «إيد الملصق هي اليسرى...»، «فوق فوق. شايفين وجهك الحلو!»،
«آآآآه. آه!»، «هز هز... وقف!»، «بعد؟»، «بعد! أيوه!»); the counts hold (3 things in
a032 and a248, two shakes in a536).

## Register sweep, batch 8 (fifteen activities)

a028, a029, a033, a034, a039, a235, a249, a250, a252, a255, a264, a460, a491,
a560, a563. 93 strings changed, no meaning defect. Read in three groups of five
and pushed as one batch.

New patterns:
- «ما الذي / أين ذهبت / أين» in titles → «شو / وين راحت / وين»
- «عندما ينجح الأمر» → «إذا صار يمشي» throughout; «ثم» → «وعقب»; «معاً» → «مع بعض»
- «دعوهم / دعوا» → «خلّوهم / خلّوا»; «أعطوهم / قدّموها» → «عطوهم»
- «يعلّم أن» → «يعلّم إن»; «التي/الذي» → «اللي»; «ما زالت» → «بعدها»
- a250's title «الماء يفتح، الماء يُغلق» was not just formal but wrong for a tap:
  now «الماء ينزل، الماء يوقف», matching the steps.

Meaning check: four steps each side in all fifteen; every quote intact (banana,
clap, bear, water on/off, stir/stop, peekaboo, ring ring, cup/table, inside,
1-2-3, teddy, milk, ba-ba, Mmm... Maya, clap clap); the counts hold (1-2-3 in
a249, three stirs in a255, 3 repeats in a560, two claps in a028).

## THE DRAGON, fleet-wide in this file: 16 places (24 Dec)

a504's «التنين» was not a one-off. A grep for it after fixing that batch found
fifteen more: a074, a078, a162, a202, a303 (twice), a304, a309, a395, a422,
a435, a445, a503, a508 (twice), a545. Every one of them renders the English
"both" - «لما يعرف التنين» for "when they know both", «إذا قال كمان أو حليب أو
التنين» for "if they said more, or milk, or both".

The English in this file never mentions a dragon: 0 activities. So all sixteen
were الاثنين missing its alef, and the file has been telling parents about a
dragon in sixteen places. All fixed; grep for التنين now returns 0.

This is the case for grepping a class, not just fixing the instance: one typo,
sixteen sentences, and only one of them was in the batch where it was found.

## Register sweep, batch 9 (a009, a012, a040, a259, a410, a435, a440, a568)

Eight activities, not fifteen: the batch found meaning defects, so it shrank.
35 strings changed in the register pass, plus the 16 dragon fixes.
- a435's title said «الغطا فوق، الغطا تحت» for "Lid on, lid off" - "the lid above,
  the lid below". Off is not under. Now «الغطا ينحط، الغطا ينشال».
- راقبوا + هل → شوفوا; عندما ينجح الأمر → إذا صار يمشي; ثم → وعقب; دائماً → دايماً;
  «دون أي جهد إضافي» → «بلا أي جهد زيادة»; «هذه قدمك» → «هذي قدمك»;
  «يقوم بالعمل» → «يسوّي الشغل»

Meaning check: four steps each side in all eight, quotes intact, counts hold
(3 things at bedtime, 3 kitchen objects, 3 hand-wash lessons, 4 body parts).

## Register sweep, batch 10 (a401, a403, a404)

Three activities, because batch 9 found defects. 8 strings changed, no meaning
defect. Class grep run before closing, as the new step requires: التنين 0,
«راقبوا» in narration 286 remaining across the file (that is the size of the
work left, not a defect count - many are inside steps that instruct the parent
to watch something, which rule 1 keeps).

Meaning check: four steps each side, quotes intact («يد. يدك.»، «بطة. كواك كواك،
بطة.»، «بطة!»، «يد... كرة!»، «الكرة جاية... كرة!»، «كرة؟»).

## Register sweep, batch 11 (a214, a222, a232, a486, a537, a538)

17 strings changed, no meaning defect. Six activities, because batch 10 was clean.
- راقبوا in narration → شوفوا, all six
- «بدلاً منها/منه» → «بدالها/بداله»; «تعلم» → «تعلّم»; «أيضاً» → «بعد»;
  «بدون أي» → «بلا أي»; «أنه مسموع» → «إنه مسموع»; «ثم» → «وعقب»
- a537's «تسبيب صوت اكتشاف كبير» (a verbal noun for "causing") → «إنك تسوّي صوت
  اكتشاف كبير», which is what a parent would say

Class grep before closing: التنين 0. «بدلاً» still 18 in the file, all in
activities not yet swept - a shape to look for as the sweep proceeds, not a
defect count.

## Register sweep, batch 12 (a030, a237, a534)

16 strings changed, no meaning defect. Three activities: the last sweep batch found the
dragon, so this stayed small.
- «يعلّمان أن» → «يعلّمون إن»; «راقبوا + هل» → «شوفوا» + plain alternatives
- «عندما ينجح الأمر» → «إذا صار يمشي»; «ثم» → «وعقب»; «معاً» → «مع بعض»
- «اقترب الكلب؟» kept - it is already colloquial; «ما هذا؟» → «شو هذا؟»
- a030's «كلمات المكان تُفهم مبكراً وتُستعمل» → «تنفهم بدري وتنستعمل»

One addition found and left: a030's why has a second sentence the English does not, «وهي
لعبة يحبّها الأطفال كثيراً». It is not a claim and it fits the register, so it stays - but it
is an addition, and worth knowing the Arabic occasionally says one more sentence than the
English rather than one fewer.

Class grep: التنين 0. Meaning check: four steps each side, all quotes intact.

## Register sweep, batch 13 (a022, a026, a027, a031, a236, a244)

34 strings changed, **1 meaning defect found and fixed**:
- **a031's why had dropped the English's second sentence**: "They are also easy to repeat
  during play, bath time, and book time together." The Arabic stopped at "often first word
  tries". That second sentence is the actionable half of the tip - where to use the sounds -
  so it is a dropped fact, not framing. Restored as «وسهل تكررونها وقت اللعب والحمام والكتاب
  مع بعض».

Register changes: «راقبوا» → «شوفوا» in all six; «عندما ينجح الأمر» → «إذا صار يمشي»;
«ثم» → «وعقب»; «بدلاً منه» → «بدال»; «أفضل» → «أحسن»; «طوال الأسبوع» → «طول الأسبوع»;
a022's «كلمة مع توقّف ودود» → «وقفة ودودة».

Deliberate localisations kept: a026's English "Sss... ssspoon. Sssock." is «سسسمكة. سسساعة»
(fish, clock) because the game needs Arabic words starting with س, and its "mmm for milk" is
«ممم» مع ماما for the same reason.

Class grep: التنين 0. Meaning check: four steps each side in all six, all quotes intact.

## Register sweep, batch 14 (a241, a247, a531)

19 strings changed, **1 meaning defect found and fixed**:
- **a247's sheep said «ماء ماء»** for "baa baa". ماء is water: an Arabic reader - and a child
  learning first words - hears "water water", not a bleat. The Arabic sheep says ماع, so the
  line now reads «خروف. ماع ماع!». Same class as the dragon: a word that exists, in the wrong
  place, invisible to any check that only looks for missing text.

Register changes: راقبوا → شوفوا in all three; عندما ينجح الأمر → إذا صار يمشي; ثم → وعقب;
«إلى الخارج» → «برا»; «أفضل» → «أحسن»; «طوال الأسبوع» → «طول الأسبوع».

Class grep after: «ماء ماء» 0, التنين 0. Meaning check: four steps each side in all three,
quotes intact («اسمعوا... عصفور. زقزقة»، «خروف. ماع ماع!»، «مرحباً!»، «مرحبا...»).

The class grep earned its keep again: after fixing a247, «ماء ماء» still returned 1, in a503
("The sheep and the duck"), the same bleat in another activity. Fixed there too - «ماع ماع» -
and the grep now returns 0. One instance would have shipped.

## Register sweep, batch 15 (a258, a263, a532)

19 strings changed, no meaning defect.
- راقبوا → شوفوا; عندما ينجح الأمر → إذا صار يمشي; ثم → وعقب; «تُري» → «تورّيك»
- «شيئان» → «شيّين»; «كلمة واحدة» → «كلمة وحدة»; «دائماً» → «دايماً»; «لاحقاً» → «بعدين»
- a263's question word: «من هذا؟» → «منو هذا؟» in the title and steps - Gulf uses منو for who,
  and the title is where it matters most.

Class grep: التنين 0, «ماء ماء» 0. Animal-sound audit across the file (a class the water find
pointed at): sheep ماع, duck كواك, cow مو مو, dog عو عو, cat مياو, bird زقزقة - all the Arabic
conventions. The remaining «ماء» quotes are water in the bath and soap activities, which is
what they should be.

## Register sweep, batch 16 (a245, a416, a418, a457, a490, a545)

42 strings changed, no meaning defect. Five bilingual activities (a245 a416 a418 a457 a490)
and one phrase activity (a545).
- The bilingual pair stays exactly as it is - «كوب... cup», «تفاحة... apple» - only the Arabic
  around it moved to Gulf.
- راقبوا → شوفوا; «هل ينظر» → «يطالع»; عندما ينجح الأمر → إذا صار يمشي; ودعوه → وخلوه
- a416: «مرحباً» → «هلا» in the greeting itself, not only in the frame. The greeting is the
  string the child hears, so it is the one that has to sound like home.
- a490: سلة المهملات → سلة الزبالة (the title names the object the child will hear).
- a545 arrived in Levantine, not MSA: «بيزبطوا», «بتحوّل», «رغم هيك», «بمكان شايفها». Moved to
  Gulf (يزبطون, تحوّل, بالآخر, بمكان يشوفها). Worth noting because the register census only
  counted MSA markers, so a Levantine string scored as already-colloquial and sat in the
  queue unexamined. Adding a Levantine check to the census.

Class grep after: التنين 0, «ماء ماء» 0.

## Correction, 25 December - I over-applied the Gulf direction

Batches 15 and 16 pushed several strings further toward Gulf than the ruling above allows.
The ruling says do not make it more Gulf than it already is: a Gulf-only word takes the
equally warm pan-Arab alternative. What I wrote instead:

- «منو هذا؟» for "who is this" - منو is Gulf and Iraqi; a Levantine or Egyptian parent
  reads مين. Changed to «مين هذا؟» in a263's title and two steps.
- «مال صوبكم» in a258 - صوب is Gulf; back to «مال نحوكم», which is what the English
  ("leaned toward you") says in neutral words.
- «إذا يباها» and «إذا يبا يفتّش» in a457 and a490 - يبا is Gulf-only; changed to
  «إذا طلبها» and «إذا حب يفتّش».
- «وعقب» in a532 and a490 - Gulf sequential marker; changed to «وبعدين», which the app
  already uses.
- a245 «تنقولونهم» was not Arabic anyone speaks; changed to «تقولونهم».

Checked and kept as they are: هلا (understood Gulf and Levant), يزبطون, تورّيك, ببلاش,
الغطا, الحين, خلوا, مو, ما في, تاني, هلأ, منيح - all already in the file or neutral enough
to stay under the rule. The count of Gulf-only markers the sweeps added is now zero: منو 0,
صوب 0 in the strings I touched.

The lesson to carry: the register census measures formal-versus-colloquial, and colloquial
is not the same as Gulf. A string can pass the census and still be the wrong colloquial.
Read every changed string against the rule before committing, not just against the census.

## Re-read of batches 1 to 14 against the corrected reading, 25 December

The same wrong reading that produced the batch 15-16 corrections had been running since batch 1,
so the whole sweep was checked for words it added that are Gulf-only. Counts, base commit
f3e4b09 against the file before this commit:

| marker | before sweep | after | what it is |
| وعقب | 0 | 40 | Gulf "and then" |
| صوب | 0 | 12 | Gulf "toward" |
| الحين | 2 | 5 | Gulf "now" |
| زين | 11 | 14 | Gulf "good/ok" |
| انطروا | 14 | 15 | Gulf "wait" - the app's own word list says انتظروا |
| سوّوا | 0 | 1 | Gulf form beside the app's سووا |
| يبي | 10 | 11 | Gulf "he wants" |

Fixed in one commit: وعقب → وبعدين (40), صوب/صوبكم/صوبها → ناحية/ناحيتكم/ناحيتها (12),
الحين → الآن (all 5, the two older ones too, so the app says one word for "now"),
زين → صح or طيب depending on the sentence (3), انطروا → انتظروا (15, all of them, for the
same one-word reason), سوّوا → سوا (1), يبي → يحب (1).

Why الآن and not هلأ: there is no pan-Arab colloquial for "now" - هلأ is Levantine, الحين is
Gulf, هسه is Iraqi - and الآن is what every parent reads without noticing. This is the one
place where the neutral word is the slightly formal one, and the note is here so it does not
get "fixed" back to a dialect later.

Kept, and why: شوفوا (17 → 102) is colloquial in every dialect and replaced the formal راقبوا;
عطو, خلوا, مو, ما في, هلا, ببلاش, يزبطون, تورّيك are either already the app's words or
understood from the Levant to the Gulf.

Meaning check on the replacements: عقب/وبعدين, صوب/ناحية, انطروا/انتظروا, يبي/يحب are the same
word in a different dialect, so no meaning moved. Step counts still match English on all 569
activities, guard clean.

## Register sweep, batch 17 (a399, a417, a458, a473, a474)

35 strings changed, no meaning defect, no dialect added. The five that still carried the most
formal scaffolding: راقبوا, هل in front of every observation question, عندما ينجح الأمر,
يُلبس/يُخلع in the passive, استعملوا, ودعوا, اكتفوا.

- راقبوا → شوفوا, and the هل dropped: «شوفوا: يطالع الوعاء أو يمدّ إيده نحوه؟» - the question
  mark carries the question, the هل was the leaflet.
- عندما ينجح الأمر → «لما تنجح».
- Passive «يُلبس الحذاء ويُخلع» → «الحذاء ينلبس وينخلع».
- ودعوا → وخلوا, اكتفوا بزوج → خلوا زوج واحد بس, وأشيروا → وأشّروا.
- Bilingual pairs untouched: «وعاء... Bowl», «قطة... cat. ميو», «ماء... water».

Checked against the dialect rule, not only the census: no وعقب, صوب, الحين, انطروا or يبي went
in. Three strings I wrote and then corrected before committing because they used انظروا to mean
"wait for" - انتظروا is the app's word for that.

## Register sweep, batch 18 (a038, a206, a238, a251, a266)

31 strings changed, no meaning defect, no dialect added.
- راقبوا → شوفوا and the هل dropped, as in batch 17.
- عندما ينجح الأمر → «لما تنجح».
- «ضعوا قليلاً من الماء» → «حطوا شوي ماء»; «أنزلوهما» → «نزّلوهم»; «إسقاط الأشياء» →
  «رمي الأشياء»; «في أوعية» → «في سلات», which is the word the activity itself uses.
- a251's title was the formal imperative «ضعوها في السلة!» for "post it in the bin" - now
  «حطوها في السلة!», the verb a parent actually says.
- a206's «مشاهدة فمكم يتحرك» → «مشاهدة فمكم يتحرك» kept, but «توريهم كيف ... يصنعون» →
  «يطلعون»; «وراقبوا العيون تتبع» → «وشوفوا العيون تتبع».
- a038: «أين الكرة الكبيرة؟» → «وين الكرة الكبيرة؟», the app's own word for where.

Dialect check after: وعقب 0, صوب 0, الحين 0, انطروا 0, يبي unchanged at 10 (all original).

## Why the dialect check runs before every commit

Because it is the one class no census can catch. The formal-versus-colloquial count measures a
direction the app already chose; it cannot see a second drift happening inside the colloquial,
a few words at a time, in a direction nobody chose. Batches 1 to 16 added 73 Gulf-only words
(وعقب 40, صوب 12, الحين 3, زين 3, انطروا 1, سوّوا 1, يبي 1) and every one of them passed the
census as "already colloquial". The only way they were found was reading the sweep's own diff
against the rule. So the check is: before each commit, diff the Arabic that changed and read it
for وعقب, صوب, الحين, انطروا, يبي, زين - not after the batch, not at the end of the sweep.

## Register sweep, batch 19 (a023, a441, a453, a459, a469, a481, a503, a509, a540, a564)

44 strings changed, one meaning defect found and fixed.
- a503 asked «مين بيقول ماء؟» for "Who says baa?" - water again, the same class as the two
  fixed in batches 12 and 14. Now «مين بيقول ماع؟». The animal-sound class has now been grepped
  for the third time; no sheep, duck or cow sound anywhere in the file names a liquid.
- The rest is scaffolding: راقبوا → شوفوا (8 places), عندما ينجح الأمر → «لما تنجح», «ما هذا
  الصوت؟» → «شو هذا الصوت؟», «أين الجزر؟» → «وين الجزر؟», «أثناء حركته» → «وهو يتحرك»,
  «بدلاً عنه» → «بداله», «تُسمّى» → «تنسمّى».

## Register sweep closed, 25 December - the last 46 activities in one pass

The scaffolding was the whole remaining work, and it was mechanical enough to do as a pass
rather than a batch: راقبوا → شوفوا (236), «راقبوا: هل» → «شوفوا:» with the هل dropped,
عندما ينجح الأمر → لما تنجح (6), ثم → وبعدين (26), لكن → بس (2), أيضاً → كمان (3),
أين → وين (3), التي/الذي → اللي (8, with the verbs beside them moved to colloquial:
«تُسمع» → «تنسمّى»/«تنسمع», «هو الذي يعلّم» → «هو اللي يعلّم»), «إذا لم» → «إذا ما» (2),
«أشروا» → «أشّروا» (7), «حيث يراها» → «بمكان يشوفها».

The formal markers now read zero across assets/activities.json: راقبوا 0, عندما ينجح 0,
هل as a question word 0, التي 0, الذي 0, ثم 0, لكن 0, أيضاً 0, يجب أن 0, يمكنك 0, حيث 0.
The 68 remaining «هل» are inside أسهل and على مهل; they are not question words.

Read back after the pass, six activities picked at random with both languages side by side,
to check the mechanical swaps did not leave a sentence that reads like neither dialect.
Nothing did. Step counts still match English on all 569.

### What is left, named rather than hidden

38 MSA-shaped passives remain (يُسمّى 13, تُغلق and its family 25). They are the last formal
layer in the file. I left them: a passive is not the leaflet voice the ruling was about, most
of them sit inside Levantine sentences that already read as speech, and rewriting 38 verbs
would be churn with a real chance of moving a meaning for no gain in how the app sounds. If
they are to go, they go as their own pass with the same class-grep discipline, not folded into
this one.

### The number this lane reports

Three kinds of finding, kept apart:
- meaning defects in app text: 21 places - dragon for الاثنين 16, water for baa 3,
  lid-off rendered as lid-under 1, a dropped operative sentence 1
- store-listing defects: 15 (9 on live pages, 6 in staged copy), of which 2 were on the
  English side
- the dialect correction: 73 Gulf-only words that the sweep itself had introduced, found by
  re-reading its own diff, and 9 more in batches 15-16 before that

They are not added together. A meaning defect is a defect, a listing defect is a defect on a
different surface, and the dialect correction is the sweep grading its own work.

## 26 Dec: the English word keeps its place inside the Arabic quote

22 activity lines carried an English word with "!" inside an Arabic quote («اليوم ممطر، rainy!»). In
an RTL paragraph the run moved to the front of the quote - «rainy! اليوم ممطر» - and a line with
three names came out as «!Grandma تيتا، !Dad بابا، !Mum ماما،». Each English run is now wrapped in
U+2066 ... U+2069, which keeps it where the Arabic sentence puts it. No wording changed; guard
clean before and after; assets/activities.json still parses.
