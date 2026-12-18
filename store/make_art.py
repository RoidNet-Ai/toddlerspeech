#!/usr/bin/env python3
"""Store art for Toddler Speech (com.roidnet.toddlerspeech).

The template, the measured block, the device placement, the icon sizes and the
banner layouts live in RoidNet-Ai/roidnet-workflows under store-sheet. This repo
supplies only what is its own: its palette names, its copy, its captures and its
mark, in store/sheet_config.py and store/mark.py.

  * one app icon, drawn once and derived to every size: Android launcher and
    adaptive layers, the iOS AppIcon set, the Play 512 icon
  * iPhone 1320x2868 and 1179x2556, ten frames a language
  * iPad 2064x2752, ten frames a language, around a real tablet render
  * Play phone 1080x1920, eight frames a language
  * Play feature graphic 1024x500, one headline, both languages
  * App Store header 3840x1646 and search 3840x2560

    STORE_SHEET_PATH=/path/to/roidnet-workflows/store-sheet \
        python3 store/make_art.py            # regenerate every image
    python3 store/make_art.py --verify       # check counts, icons and sizes only
"""
from __future__ import annotations

import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.environ.get(
    'STORE_SHEET_PATH',
    os.path.join(ROOT, '..', 'roidnet-workflows', 'store-sheet')))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from sheet import measured  # noqa: E402
from sheet import render  # noqa: E402
from sheet_config import CONFIG  # noqa: E402


def content_counts():
    """The numbers the app really holds, read from its own bundle."""
    acts = json.load(open(os.path.join(ROOT, 'assets', 'activities.json')))
    ms = json.load(open(os.path.join(ROOT, 'assets', 'milestones.json')))
    return {'n': len(acts['activities']),
            'm': sum(len(g['items']) for g in ms['groups']),
            'r': len(ms['redFlags']),
            'ageBands': len({a['band'] for a in acts['activities']})}


CONFIG['app_counts'] = content_counts

if __name__ == '__main__':
    if '--verify' in sys.argv:
        sys.exit(0 if measured.verify(ROOT, CONFIG, content_counts()) else 1)
    render.run(ROOT, CONFIG)
