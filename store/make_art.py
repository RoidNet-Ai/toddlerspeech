#!/usr/bin/env python3
"""Store art for Toddler Speech.

The screens in the frames are the app's own: test/capture_test.dart pumps the
real pages at a phone viewport and writes test/goldens/*.png. This script only
composes them on the approved template: brand gradient, two soft glows, the
uppercase keyword pill, an ExtraBold headline with one accent word, a bold
subline, and the app's own screen bleeding off the bottom edge.

Every count in a frame comes from store/counts.json, written by
test/counts_test.dart from the app's own content, so a number cannot drift from
the app. EN + AR, iPhone, iPad and Play sets. Nothing is uploaded.
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402
import palette as P  # noqa: E402
import palette as P  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
COUNTS = json.load(open(f"{ROOT}/store/counts.json", encoding="utf-8"))


def fill(text):
    return text.format(**COUNTS) if isinstance(text, str) else text


# Every colour below is a constant in lib/app_config.dart: the warm cream the app
# draws on, the burnt orange it uses for the one thing that matters, and its own
# ink. Nothing typed here, so this sheet cannot wear another app's palette.
STORE = P.store_palette(('surfaceLight', 'containerHighLight',
                         'primaryLight', 'primaryLight', 'onSurfaceLight'))

FRAMES = {
    'en': [
        ('today_en', 'DAILY PLAN',
         [[('Three things to do', False)], [('today', True)]],
         'One activity is enough. It fits what you already do.'),
        ('activities_en', '{n} ACTIVITIES',
         [[('Play that grows', False), (' words', True)]],
         'Filter by age band or by the skill you want to grow.'),
        ('milestones_en', 'MILESTONES',
         [[('See what comes', False), (' next', True)]],
         '{m} speech milestones, from the first coo to four years.'),
        ('words_en', 'FIRST WORDS',
         [[('Log the', False)], [('first word', True)]],
         'Every new word, the day you hear it.'),
        ('flags_en', 'SPEECH DELAY',
         [[('Know when to', False), (' ask', True)]],
         '12 signs worth a professional check, each with what to do next.'),
        ('detail_en', 'SPEECH SOUNDS',
         [[('Sounds,', False), (' step by step', True)]],
         'Why it works, how to do it, one tip.'),
        ('progress_en', 'PROGRESS',
         [[('Watch the words add', False)], [('up', True)]],
         "The week's words, the streak and the milestones you ticked."),
        ('settings_en', 'YOUR CHILD',
         [[('Made for', False), (' your child', True)]],
         'Age band, reminder and language in one place.'),
        ('welcome_en', 'START HERE',
         [[('Set up in', False), (' a minute', True)]],
         'A name and a birthday, and the plan is yours. No account.'),
        ('terms_en', 'PRIVATE',
         [[('Stays on', False), (' your phone', True)]],
         'No sign-up, no cloud, and the terms in plain words.'),
    ],
    'ar': [
        ('today_ar', 'خطة اليوم',
         [[('ثلاثة أشياء', False), (' اليوم', True)]],
         'نشاط واحد يكفي، ويناسب ما تفعله أصلًا.'),
        ('activities_ar', '{n} نشاط',
         [[('لعب ينمّي', False), (' الكلمات', True)]],
         'صنّف حسب العمر أو حسب المهارة التي تريد تنميتها.'),
        ('milestones_ar', 'المراحل',
         [[('اعرف ما يأتي', False), (' بعدها', True)]],
         '{m} مرحلة لغوية من أول مناغاة إلى أربع سنوات.'),
        ('words_ar', 'أول الكلمات',
         [[('سجّل', False), (' الكلمة الأولى', True)]],
         'كل كلمة جديدة في يوم سماعها.'),
        ('flags_ar', 'تأخر الكلام',
         [[('اعرف متى', False), (' تسأل', True)]],
         '12 علامة تستحق مراجعة مختص، ولكل واحدة ما تفعله بعدها.'),
        ('detail_ar', 'أصوات الكلام',
         [[('الأصوات', False), (' خطوة بخطوة', True)]],
         'لماذا يفيد، وكيف تفعله، ونصيحة واحدة.'),
        ('progress_ar', 'التقدم',
         [[('شاهد الكلمات', False), (' تتراكم', True)]],
         'كلمات الأسبوع والأيام المتتابعة والمراحل التي أشّرتها.'),
        ('settings_ar', 'طفلك',
         [[('مصمم', False), (' لطفلك', True)]],
         'المرحلة والتذكير واللغة في مكان واحد.'),
        ('welcome_ar', 'ابدأ هنا',
         [[('إعداد', False), (' في دقيقة', True)]],
         'اسم وتاريخ ميلاد، وتصبح الخطة لطفلك. بلا حساب.'),
        ('terms_ar', 'خاص',
         [[('يبقى', False), (' على هاتفك', True)]],
         'بلا تسجيل وبلا سحابة، والشروط بكلمات واضحة.'),
    ],
}

SUBS = {
    'en': ('Toddler Speech', 'Words, on schedule',
           f"{COUNTS['n']} activities · {COUNTS['m']} milestones"),
    'ar': ('كلام الصغار', 'الكلمات في وقتها',
           f"{COUNTS['n']} نشاط · {COUNTS['m']} مرحلة"),
}


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert('RGB').save(path, 'PNG', compress_level=3)
    print(f'{os.path.relpath(path, ROOT)}  {img.width}x{img.height}')


def main():
    for lang in ('en', 'ar'):
        loc = 'en-US' if lang == 'en' else 'ar-SA'
        play = 'en-US' if lang == 'en' else 'ar'
        shots = []
        for name, *_ in FRAMES[lang]:
            path = f'{ROOT}/test/goldens/{name}.png'
            if not os.path.exists(path):
                raise SystemExit(f'missing capture {path}: run flutter test test/capture_test.dart')
            shots.append(Image.open(path).convert('RGB'))

        for i, (shot, (_, pill, lines, sub)) in enumerate(zip(shots, FRAMES[lang]), start=1):
            pill, sub = fill(pill), fill(sub)
            runs = [[(fill(t), a) for t, a in line] for line in lines]
            save(K.compose(shot, 1320, 2868, STORE, pill, runs, sub, lang),
                 f'{ROOT}/fastlane/screenshots/{loc}/designed/{i:02d}.png')
            save(K.compose(shot, 1179, 2556, STORE, pill, runs, sub, lang),
                 f'{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/{i:02d}.png')
            save(K.compose(shot, 2064, 2752, STORE, pill, runs, sub, lang, bleed=0.72),
                 f'{ROOT}/fastlane/screenshots/{loc}/ipad13/{i:02d}.png')
            if i <= 8:
                save(K.compose(shot, 1080, 1920, STORE, pill, runs, sub, lang, bleed=0.78),
                     f'{ROOT}/fastlane/metadata/android/{play}/images/phoneScreenshots/{i:02d}.png')

        brand, tagline, chips = SUBS[lang]
        save(K.header_img(3840, 1646, STORE, lang, [brand], tagline,
                          [f"{COUNTS['n']} activities", f"{COUNTS['m']} milestones", 'Both languages']
                          if lang == 'en' else
                          [f"{COUNTS['n']} نشاط", f"{COUNTS['m']} مرحلة", 'لغتان'],
                          shots),
             f'{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png')
        save(K.search_img(3840, 2560, STORE, lang, tagline,
                          f"{COUNTS['n']} activities · {COUNTS['m']} milestones · offline"
                          if lang == 'en' else
                          f"{COUNTS['n']} نشاط · {COUNTS['m']} مرحلة · بلا إنترنت",
                          brand, shots),
             f'{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png')
        save(K.feature_img(1024, 500, STORE, lang, [brand, 'Toddler Speech' if lang == 'en' else 'كلام الصغار'],
                           f"{COUNTS['n']} activities · {COUNTS['m']} milestones" if lang == 'en'
                           else f"{COUNTS['n']} نشاط · {COUNTS['m']} مرحلة", shots[0]),
             f'{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png')


if __name__ == '__main__':
    main()
