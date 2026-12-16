#!/usr/bin/env python3
"""Merge an authored batch of activities into assets/activities.json.

Usage: python3 tools/add_activities.py content/new/batch01.json

The batch is a JSON array of activities in the app's own shape, without ids:
  {"band": "b0_6", "goal": "listening", "min": 3,
   "title": {"en": ..., "ar": ...}, "why": {"en": ..., "ar": ...},
   "steps": {"en": [s1, s2, s3], "ar": [s1, s2, s3]},
   "tip": {"en": ..., "ar": ...}, "art": "sponge"}

Ids are assigned here so batches cannot collide. Everything the app and the
tests rely on is checked before a single row is written: the band and goal are
known, the picture exists in lib/art.dart, both languages are complete, there
are three steps, no title repeats inside a band, and nothing reads as clinical.
"""
import json
import re
import sys

BANDS = ['b0_6', 'b6_12', 'b12_18', 'b18_24', 'b2_3', 'b3_4']
GOALS = ['listening', 'understanding', 'firstwords', 'sounds', 'phrases',
         'conversation', 'bilingual']
BANNED = ['therapy', 'therapist', 'treatment', 'treat', 'diagnos', 'cure',
          'disorder', 'autism', 'delay', 'deficit', 'clinical', 'patient',
          'علاج', 'تشخيص', 'مرض', 'توحد', 'تأخر النطق', 'اضطراب']


def subjects():
    src = open('lib/art.dart', encoding='utf-8').read()
    block = src[src.index('const artSubjects = <String>['):]
    block = block[:block.index('];')]
    return set(re.findall(r"'([a-z0-9_-]+)'", block))


def main(path):
    art = subjects()
    data = json.load(open('assets/activities.json', encoding='utf-8'))
    acts = data['activities']
    taken = {a['id'] for a in acts}
    seen = {(a['band'], a['title']['en'].strip().lower()) for a in acts}
    nxt = max(int(a['id'][1:]) for a in acts) + 1
    batch = json.load(open(path, encoding='utf-8'))
    errs = []
    added = []
    for i, a in enumerate(batch):
        tag = f"{path}[{i}] {a.get('title', {}).get('en', '?')}"
        if a['band'] not in BANDS:
            errs.append(f'{tag}: unknown band {a["band"]}')
        if a['goal'] not in GOALS:
            errs.append(f'{tag}: unknown goal {a["goal"]}')
        if a['art'] not in art:
            errs.append(f'{tag}: no such picture {a["art"]}')
        if not isinstance(a['min'], int) or not 1 <= a['min'] <= 15:
            errs.append(f'{tag}: minutes out of range {a["min"]}')
        for field in ('title', 'why', 'tip'):
            for lang in ('en', 'ar'):
                v = a[field].get(lang, '')
                if not v or not v.strip():
                    errs.append(f'{tag}: empty {field}.{lang}')
                if field != 'title' and not v.strip().endswith(('.', '!', '؟', '۔')):
                    errs.append(f'{tag}: {field}.{lang} is not a sentence')
        for lang in ('en', 'ar'):
            steps = a['steps'].get(lang, [])
            if len(steps) != 3:
                errs.append(f'{tag}: {lang} has {len(steps)} steps, want 3')
            for s in steps:
                if not s.strip():
                    errs.append(f'{tag}: empty step in {lang}')
        blob = json.dumps(a, ensure_ascii=False).lower()
        for word in BANNED:
            if word in blob:
                errs.append(f'{tag}: clinical wording "{word}"')
        key = (a['band'], a['title']['en'].strip().lower())
        if key in seen:
            errs.append(f'{tag}: duplicate title in {a["band"]}')
        seen.add(key)
        a = dict(a)
        a['id'] = f'a{nxt:03d}'
        nxt += 1
        added.append(a)
    if errs:
        print('\n'.join(errs))
        print(f'{len(errs)} problems, nothing written')
        return 1
    acts.extend(added)
    order = {b: i for i, b in enumerate(BANDS)}
    goals = {g: i for i, g in enumerate(GOALS)}
    acts.sort(key=lambda a: (order[a['band']], goals[a['goal']], a['id']))
    data['activities'] = acts
    open('assets/activities.json', 'w', encoding='utf-8').write(
        json.dumps(data, ensure_ascii=False, indent=2) + '\n')
    from collections import Counter
    print(f'added {len(added)}, total {len(acts)}')
    print(dict(Counter(a['band'] for a in acts)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
