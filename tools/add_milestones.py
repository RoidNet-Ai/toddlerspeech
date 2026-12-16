#!/usr/bin/env python3
"""Merge an authored batch of milestone items into assets/milestones.json.

Usage: python3 tools/add_milestones.py content/new/ms01.json

The batch is a JSON array of {"band": "m0_3", "en": ..., "ar": ...}. Ids are
assigned here. A batch is refused unless the band exists, both languages are
written, nothing repeats inside a band, the wording is not clinical, and the
English is American rather than British.
"""
import importlib.util
import json
import sys

spec = importlib.util.spec_from_file_location('aa', 'tools/add_activities.py')
aa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(aa)


def main(path):
    data = json.load(open('assets/milestones.json', encoding='utf-8'))
    groups = {g['band']: g for g in data['groups']}
    taken = {(g['band'], m['en'].strip().lower()) for g in data['groups'] for m in g['items']}
    top = max(int(m['id'][1:]) for g in data['groups'] for m in g['items'])
    batch = json.load(open(path, encoding='utf-8'))
    errs, added = [], []
    for i, m in enumerate(batch):
        tag = f'{path}[{i}] {m.get("en", "?")}'
        if m['band'] not in groups:
            errs.append(f'{tag}: unknown band {m["band"]}')
            continue
        for lang in ('en', 'ar'):
            if not m.get(lang, '').strip():
                errs.append(f'{tag}: empty {lang}')
        hit = aa.british_in(m['en'])
        if hit:
            errs.append(f'{tag}: British English: {hit}')
        blob = json.dumps(m, ensure_ascii=False).lower()
        for word in aa.BANNED:
            if word in blob:
                errs.append(f'{tag}: clinical wording "{word}"')
        key = (m['band'], m['en'].strip().lower())
        if key in taken:
            errs.append(f'{tag}: duplicate in {m["band"]}')
        taken.add(key)
        top += 1
        added.append({'id': f'm{top:04d}', 'en': m['en'].strip(), 'ar': m['ar'].strip(), 'band': m['band']})
    if errs:
        print('\n'.join(errs))
        print(f'{len(errs)} problems, nothing written')
        return 1
    for m in added:
        groups[m['band']]['items'].append({'id': m['id'], 'en': m['en'], 'ar': m['ar']})
    open('assets/milestones.json', 'w', encoding='utf-8').write(
        json.dumps(data, ensure_ascii=False, indent=2) + '\n')
    print(f'added {len(added)}, total {sum(len(g["items"]) for g in data["groups"])}')
    print({g['band']: len(g['items']) for g in data['groups']})
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1]))
