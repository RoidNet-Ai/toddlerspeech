import json, pathlib

base = pathlib.Path('/tmp/app1/assets')

# --- milestones: CDC Act Early / ASHA, added to the thin bands -------------
add = {
 'm0_3': [
   ('m0105', 'Cries differently for hunger, pain and tiredness',
    'يبكي بطرق مختلفة للجوع والألم والتعب'),
   ('m0106', 'Makes vowel-like sounds such as ooh and aah',
    'يصدر أصوات حروف علة مثل أوه وآه'),
 ],
 'm3_6': [
   ('m0207', 'Laughs out loud', 'يضحك بصوت عالٍ'),
   ('m0208', 'Blows bubbles and plays with spit',
    'ينفخ فقاعات ويلعب بالريق'),
 ],
 'm6_9': [
   ('m0306', 'Repeats syllables such as baba and dada',
    'يكرر مقاطع مثل بابا ودادا'),
   ('m0307', 'Makes sounds to get your attention',
    'يصدر أصواتاً لجذب انتباهك'),
 ],
 'm9_12': [
   ('m0407', 'Imitates the tune of your speech, babbling with sentence melody',
    'يقلد نغمة كلامك فيثرثر بلحن الجملة'),
   ('m0408', 'Understands bye-bye before saying it',
    'يفهم معنى وداعاً قبل أن يقولها'),
 ],
 'm12_15': [
   ('m0506', 'Points to one body part when asked',
    'يشير إلى جزء واحد من الجسم عند الطلب'),
   ('m0507', 'Follows a direction given with a gesture, such as give it to me',
    'يتبع توجيهاً مع إشارة مثل أعطني إياه'),
 ],
 'm15_18': [
   ('m0606', 'Says 10 or more words', 'يقول 10 كلمات أو أكثر'),
   ('m0607', 'Pulls you by the hand to show you something',
    'يجذبك من يدك ليريك شيئاً'),
 ],
 'm18_24': [
   ('m0707', 'Uses words to ask for things, not only to name them',
    'يستخدم الكلمات لطلب الأشياء لا لتسميتها فقط'),
   ('m0708', 'Joins two words to comment, such as big dog',
    'يجمع كلمتين للتعليق مثل كلب كبير'),
 ],
 'm24_30': [
   ('m0806', 'Uses little words such as in and on',
    'يستخدم كلمات صغيرة مثل في وعلى'),
   ('m0807', 'Repeats words heard in the room',
    'يكرر كلمات سمعها في الغرفة'),
 ],
 'm30_36': [
   ('m0906', 'Asks for things by name instead of pointing',
    'يطلب الأشياء بأسمائها بدلاً من الإشارة'),
   ('m0907', 'Uses plurals such as shoes and dogs',
    'يستخدم الجمع مثل أحذية وكلاب'),
 ],
 'm36_48': [
   ('m1007', 'Joins sentences with and', 'يربط الجمل بحرف الواو'),
   ('m1008', 'Talks to other children, not only to adults',
    'يتحدث مع الأطفال لا مع الكبار فقط'),
   ('m1009', 'Most sounds are clear, with slips on r, l and s',
    'معظم الأصوات واضحة مع أخطاء في الراء واللام والسين'),
 ],
}

m = json.load(open(base / 'milestones.json'))
for g in m['groups']:
    for mid, en, ar in add.get(g['band'], []):
        g['items'].append({'id': mid, 'en': en, 'ar': ar})

# --- red flags: what to do next, and where the list comes from -------------
advice = {
 'r01': ('Book a hearing test first, and ask your paediatrician for the referral this week.',
         'ابدأ بفحص السمع، واطلب الإحالة من طبيب الأطفال هذا الأسبوع.'),
 'r02': ('Say it at the next visit and ask whether a speech and language assessment is needed.',
         'اذكر ذلك في الزيارة القادمة واسأل إن كان تقييم النطق واللغة لازماً.'),
 'r03': ('Ask for a developmental review. Gestures come before words, so they matter early.',
         'اطلب مراجعة تطورية. الإشارات تسبق الكلمات، ولهذا أهميتها مبكرة.'),
 'r04': ('Ask for a speech and language evaluation now rather than waiting for three years.',
         'اطلب تقييم النطق واللغة الآن بدلاً من الانتظار إلى ثلاث سنوات.'),
 'r05': ('Ask for a speech and language evaluation at this age. Do not wait for the next birthday.',
         'اطلب تقييم النطق واللغة في هذا العمر، ولا تنتظر عيد الميلاد القادم.'),
 'r06': ('This one is urgent. Call your paediatrician today and say that your child lost skills.',
         'هذه علامة عاجلة. اتصل بطبيب الأطفال اليوم وقل إن طفلك فقد مهارات كان يفعلها.'),
 'r07': ('Check hearing, then ask for a developmental review of the response to name.',
         'افحص السمع، ثم اطلب مراجعة تطورية لاستجابته لاسمه.'),
 'r08': ('Ask whether a hearing test and a developmental check are needed together.',
         'اسأل إن كان فحص السمع والمراجعة التطورية لازماً معاً.'),
 'r09': ('Ask for a speech assessment. Most children are understood by strangers by four.',
         'اطلب تقييم نطق. معظم الأطفال يفهمهم الغرباء بوضوح في الرابعة.'),
 'r10': ('Raise both language and interaction in the same visit, and ask for one assessment that covers both.',
         'اذكر اللغة والتفاعل في الزيارة نفسها، واطلب تقييماً يغطي الاثنين.'),
 'r11': ('Ask for a developmental assessment and mention shared attention, not only words.',
         'اطلب تقييماً تطورياً واذكر الانتباه المشترك لا الكلمات فقط.'),
 'r12': ('Ask for a feeding assessment alongside the speech referral.',
         'اطلب تقييم بلع وتغذية مع إحالة النطق.'),
}
for f in m['redFlags']:
    en, ar = advice[f['id']]
    f['advice'] = {'en': en, 'ar': ar}
m['sources'] = {
  'en': 'Milestones and red flags follow the CDC Learn the Signs. Act Early. checklist (2022 revision) and ASHA guidance on speech and language from birth to four. They are a guide, not a diagnosis.',
  'ar': 'المراحل والعلامات مأخوذة من قائمة CDC «اعرف العلامات. تحرّك مبكراً» (مراجعة 2022) وإرشادات ASHA للنطق واللغة من الولادة إلى أربع سنوات. وهي دليل لا تشخيص.',
}
json.dump(m, open(base / 'milestones.json', 'w'), ensure_ascii=False, indent=1)

# --- starter words --------------------------------------------------------
cand = [
 ('people', 'grandma', 'جدة'), ('people', 'grandpa', 'جد'),
 ('people', 'uncle', 'عم'), ('people', 'aunt', 'خالة'),
 ('people', 'cousin', 'ابن عم'), ('people', 'baby', 'بيبي'),
 ('body', 'hair', 'شعر'), ('body', 'teeth', 'أسنان'),
 ('body', 'tummy', 'بطن'), ('body', 'toes', 'أصابع القدم'),
 ('food', 'grapes', 'عنب'), ('food', 'carrot', 'جزر'),
 ('food', 'soup', 'شوربة'), ('food', 'honey', 'عسل'),
 ('food', 'candy', 'حلوى'), ('food', 'ice cream', 'مثلجات'),
 ('animals', 'sheep', 'خروف'), ('animals', 'duck', 'بطة'),
 ('animals', 'frog', 'ضفدع'), ('animals', 'bee', 'نحلة'),
 ('animals', 'horse', 'حصان'), ('animals', 'mouse', 'فأر'),
 ('home', 'chair', 'كرسي'), ('home', 'spoon', 'ملعقة'),
 ('home', 'towel', 'منشفة'), ('home', 'soap', 'صابون'),
 ('home', 'blanket', 'بطانية'),
 ('outside', 'tree', 'شجرة'), ('outside', 'rain', 'مطر'),
 ('outside', 'moon', 'قمر'), ('outside', 'cloud', 'سحابة'),
 ('outside', 'bus', 'باص'),
 ('toys', 'balloon', 'بالون'), ('toys', 'puzzle', 'بازل'),
 ('toys', 'blocks', 'مكعبات'), ('toys', 'crayon', 'قلم تلوين'),
 ('describing', 'hot', 'حار'), ('describing', 'cold', 'بارد'),
 ('describing', 'big', 'كبير'), ('describing', 'small', 'صغير'),
 ('describing', 'dirty', 'وسخ'), ('describing', 'clean', 'نظيف'),
 ('describing', 'fast', 'سريع'), ('describing', 'slow', 'بطيء'),
 ('actions', 'open', 'افتح'), ('actions', 'close', 'أغلق'),
 ('actions', 'give', 'أعطني'), ('actions', 'take', 'خذ'),
 ('actions', 'push', 'ادفع'), ('actions', 'jump', 'اقفز'),
 ('actions', 'dance', 'ارقص'), ('actions', 'sleep', 'نم'),
 ('actions', 'wash', 'اغسل'), ('actions', 'help', 'ساعدني'),
]
w = json.load(open(base / 'firstwords.json'))
have = {x['en'].lower() for x in w['words']}
n = len(w['words'])
added = 0
for cat, en, ar in cand:
    if en.lower() in have or added >= 40:
        continue
    n += 1
    w['words'].append({'id': f'w{n:03d}', 'cat': cat, 'en': en, 'ar': ar})
    have.add(en.lower())
    added += 1
json.dump(w, open(base / 'firstwords.json', 'w'), ensure_ascii=False, indent=1)

print('milestones', sum(len(g['items']) for g in m['groups']),
      'flags', len(m['redFlags']), 'words', len(w['words']), 'added words', added)
