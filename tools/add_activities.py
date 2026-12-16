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


# British spellings and idioms that must not reach this app's English: it sells
# in the United States. Patterns, not bare words, because a British noun is
# often a normal American verb: "lift" is both, and a word-boundary sweep once
# turned "lift them into the crib" into "elevator them into the crib" in eleven
# places. Anything in a batch that matches one of these is refused, so the
# author has to choose the American form deliberately.
BRITISH = [
    (r'\bnapp(y|ies)\b', 'diaper'),
    (r'\bdumm(y|ies)\b', 'pacifier'),
    (r'\bpram\b', 'stroller'),
    (r'\bcots?\b', 'crib'),
    (r'\bmumm(y|ies)\b|\bmum\b', 'mom'),
    (r'\bcolour', 'color'),
    (r'\bfavourite', 'favorite'),
    (r'\borganis', 'organize'),
    (r'\brealis', 'realize'),
    (r'\bpractis', 'practice'),
    (r'\bcentre\b', 'center'),
    (r'\bneighbour', 'neighbor'),
    (r'\brubbish\b', 'trash'),
    (r'\bbiscuits?\b', 'cookie'),
    (r'\btorch\b', 'flashlight'),
    (r'\btrousers\b', 'pants'),
    (r'\bplaster\b', 'bandage'),
    (r'\bnursery\b', 'daycare'),
    (r'\b(the|a|an|your|our|this|that|toy|pretend|little) shops?\b', 'store'),
    (r'\bround the corner\b', 'around the corner'),
    (r'\bat the weekend\b', 'on the weekend'),
    (r'\bfortnight\b', 'two weeks'),
    (r'\bcar park\b', 'parking lot'),
    (r'\bpavement\b', 'sidewalk'),
    (r'\btrainers\b', 'sneakers'),
    (r'\bpetrol\b', 'gas'),
    (r'\bchemist\b', 'pharmacy'),
    (r'\baubergine\b', 'eggplant'),
    (r'\bcourgette\b', 'zucchini'),
    (r'\bpyjamas\b', 'pajamas'),
    (r'\btyres?\b', 'tire'),
    (r'\bgrey\b', 'gray'),
    (r'\bpaediatric', 'pediatric'),
    (r'\borthopaedic', 'orthopedic'),
    (r'\bA&E\b', 'the emergency room'),
    (r'\bGP\b', 'doctor'),
    (r'\bprogramme\b', 'program'),
    (r'\bholiday\b', 'vacation'),
    (r'\blorries\b|\blorry\b', 'truck'),
    (r'\bjumper\b', 'sweater'),
    # The verb-collision cases: only the noun use is British.
    (r'\b(take|use|in) the lift\b', 'elevator'),
    (r'\bpost (a|the) letter\b', 'mail the letter'),
]


def british_in(text):
    """Return the first British form found in an English string, or None."""
    for pattern, want in BRITISH:
        m = re.search(pattern, text, flags=re.I)
        if m:
            return f'"{m.group(0)}" should be {want}'
    return None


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
        for field in ('title', 'why', 'tip'):
            hit = british_in(a[field]['en'])
            if hit:
                errs.append(f'{tag}: British English in {field}: {hit}')
        for step in a['steps']['en']:
            hit = british_in(step)
            if hit:
                errs.append(f'{tag}: British English in a step: {hit}')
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
