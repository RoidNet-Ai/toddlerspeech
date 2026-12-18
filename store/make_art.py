#!/usr/bin/env python3
"""Store art for Toddler Speech (com.roidnet.toddlerspeech).

Self-contained PIL generator: app icon (Android launcher + adaptive
foreground/background, iOS AppIcon set, Play 512), iPad screenshots
(2064x2752, real iPad layout), Play feature graphics (1024x500),
Apple headers (3840x1646) and Play EN phone screenshots 01/07
(1080x1920). Copy and captures come from store/sheet_config.py and
test/goldens/; counts from store/counts.json.

Identity: cream / terracotta #C8502D / sage. Icon = terracotta speech
bubble with a cream teddy face, no text. Latin digits only.

    python3 store/make_art.py            # regenerate everything above
    python3 store/make_art.py --verify   # only check counts and sizes
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from sheet_config import CONFIG  # noqa: E402

# ---------------------------------------------------------------- palette
CREAM = (255, 247, 238)
CREAM_DEEP = (251, 235, 221)
TERRA = (200, 80, 45)          # #C8502D
TERRA_DARK = (143, 52, 24)
INK = (34, 49, 46)             # deep green-grey text
SUB_INK = (90, 82, 74)
SAGE = (140, 175, 152)
SAGE_DEEP = (30, 70, 54)
SAGE_PALE = (220, 234, 225)
PEACH = (255, 181, 155)
BUTTER = (253, 235, 192)
FRAME = (44, 38, 34)

FONTS = {
    ('en', 'xbold'): '/usr/share/fonts/truetype/noto/NotoSans-ExtraBold.ttf',
    ('en', 'bold'): '/usr/share/fonts/truetype/noto/NotoSans-Bold.ttf',
    ('en', 'semi'): '/usr/share/fonts/truetype/noto/NotoSans-SemiBold.ttf',
    ('ar', 'xbold'): '/usr/share/fonts/truetype/noto/NotoSansArabic-ExtraBold.ttf',
    ('ar', 'bold'): '/usr/share/fonts/truetype/noto/NotoSansArabic-Bold.ttf',
    ('ar', 'semi'): '/usr/share/fonts/truetype/noto/NotoSansArabic-SemiBold.ttf',
}


def font(lang: str, weight: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONTS[(lang, weight)], size)


def counts() -> tuple[int, int]:
    with open(os.path.join(ROOT, 'store', 'counts.json')) as fh:
        c = json.load(fh)
    return c['n'], c['m']


def fill_counts(text: str) -> str:
    n, m = counts()
    return text.replace('{n}', str(n)).replace('{m}', str(m))


# ---------------------------------------------------------------- helpers
def gradient(size, top, bottom):
    """Vertical gradient image."""
    w, h = size
    strip = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        strip.putpixel((0, y), tuple(round(top[i] + (bottom[i] - top[i]) * t)
                                      for i in range(3)))
    return strip.resize((w, h))


def canvas(size):
    """Cream store background with soft sage/peach blobs in the corners."""
    w, h = size
    img = gradient(size, (255, 250, 243), CREAM_DEEP).convert('RGBA')
    blobs = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(blobs)
    r = int(w * 0.34)
    d.ellipse([-r, -r, r, r], fill=SAGE_PALE + (170,))
    d.ellipse([w - r // 2, h - r // 2, w + r // 2, h + r // 2],
              fill=BUTTER + (150,))
    d.ellipse([w - r // 3, -r // 2, w + r // 2, r // 3], fill=PEACH + (70,))
    blobs = blobs.filter(ImageFilter.GaussianBlur(radius=max(w // 60, 8)))
    img.alpha_composite(blobs)
    return img


def text_img(text, fnt, fill, lang):
    """Render one line of text to a tightly cropped RGBA image."""
    probe = ImageDraw.Draw(Image.new('RGBA', (8, 8)))
    kw = {'direction': 'rtl', 'language': 'ar'} if lang == 'ar' else {}
    box = probe.textbbox((0, 0), text, font=fnt, **kw)
    img = Image.new('RGBA', (box[2] - box[0] + 4, box[3] - box[1] + 4),
                    (0, 0, 0, 0))
    ImageDraw.Draw(img).text((2 - box[0], 2 - box[1]), text, font=fnt,
                             fill=fill + (255,), **kw)
    return img


def text_w(text, fnt, lang):
    probe = ImageDraw.Draw(Image.new('RGBA', (8, 8)))
    kw = {'direction': 'rtl', 'language': 'ar'} if lang == 'ar' else {}
    return probe.textlength(text, font=fnt, **kw)


def paste_center(img, layer, cx, y):
    img.alpha_composite(layer, (round(cx - layer.width / 2), round(y)))
    return layer.height


def draw_pill(img, cx, y, text, lang, size):
    fnt = font(lang, 'bold', size)
    layer = text_img(text, fnt, (255, 255, 255), lang)
    pad_x, pad_y = int(size * 0.85), int(size * 0.42)
    w, h = layer.width + pad_x * 2, layer.height + pad_y * 2
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([cx - w / 2, y, cx + w / 2, y + h],
                        radius=h / 2, fill=TERRA + (255,))
    img.alpha_composite(layer, (round(cx - layer.width / 2),
                                round(y + pad_y)))
    return h


def draw_title(img, cx, y, lines, lang, max_w, start_size):
    """Centred title lines; each line is [(text, accent_bool), ...]."""
    size = start_size
    while size > 24:
        fnt = font(lang, 'xbold', size)
        widths = [sum(text_w(fill_counts(t), fnt, lang) for t, _ in line)
                  for line in lines]
        if max(widths) <= max_w:
            break
        size -= 4
    fnt = font(lang, 'xbold', size)
    line_h = int(size * (1.42 if lang == 'ar' else 1.22))
    for line in lines:
        parts = [(text_img(fill_counts(t), fnt,
                           TERRA if accent else INK, lang))
                 for t, accent in line]
        total = sum(p.width for p in parts)
        if lang == 'ar':            # first segment sits rightmost
            x = cx + total / 2
            for p in parts:
                x -= p.width
                img.alpha_composite(p, (round(x), round(y)))
        else:
            x = cx - total / 2
            for p in parts:
                img.alpha_composite(p, (round(x), round(y)))
                x += p.width
        y += line_h
    return y


def draw_sub(img, cx, y, text, lang, max_w, size):
    fnt = font(lang, 'semi', size)
    words, lines, cur = fill_counts(text).split(), [], ''
    for word in words:
        trial = f'{cur} {word}'.strip()
        if text_w(trial, fnt, lang) <= max_w or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = word
    if cur:
        lines.append(cur)
    line_h = int(size * (1.55 if lang == 'ar' else 1.35))
    for line in lines:
        paste_center(img, text_img(line, fnt, SUB_INK, lang), cx, y)
        y += line_h
    return y


def phone_frame(img, capture, cx, top, width):
    """Real capture inside a dark phone frame; may bleed off the bottom."""
    cap = Image.open(os.path.join(
        ROOT, 'test', 'goldens', f'{capture}.png')).convert('RGB')
    border = max(int(width * 0.016), 6)
    inner_w = width - border * 2
    inner_h = round(inner_w * cap.height / cap.width)
    screen = cap.resize((inner_w, inner_h), Image.LANCZOS)
    radius = int(width * 0.085)
    mask = Image.new('L', (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, inner_w, inner_h], radius=radius - border, fill=255)
    x = round(cx - width / 2)
    shadow = Image.new('RGBA', img.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [x + 10, top + 22, x + width + 10, top + inner_h + border * 2 + 22],
        radius=radius, fill=(60, 40, 25, 90))
    img.alpha_composite(shadow.filter(
        ImageFilter.GaussianBlur(radius=max(width // 55, 8))))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([x, top, x + width, top + inner_h + border * 2],
                        radius=radius, fill=FRAME + (255,))
    img.paste(screen, (x + border, top + border), mask)
    # notch pill
    nw, nh = int(width * 0.30), max(int(width * 0.028), 10)
    d.rounded_rectangle([cx - nw / 2, top + border + nh // 2,
                         cx + nw / 2, top + border + nh * 3 // 2],
                        radius=nh // 2, fill=FRAME + (255,))


# ---------------------------------------------------------------- icon
def _mark(d, ox, oy, unit):
    """Speech bubble + teddy face, drawn in unit space [0,1]x[0,1]."""
    def X(v):
        return ox + v * unit

    def Y(v):
        return oy + v * unit

    def ellipse(cx, cy, rx, ry, fill):
        d.ellipse([X(cx - rx), Y(cy - ry), X(cx + rx), Y(cy + ry)], fill=fill)

    # bubble tail (under the bubble body)
    d.polygon([(X(0.30), Y(0.66)), (X(0.30), Y(0.90)), (X(0.55), Y(0.66))],
              fill=TERRA + (255,))
    ellipse(0.30, 0.885, 0.035, 0.035, TERRA + (255,))
    # bubble body
    d.rounded_rectangle([X(0.13), Y(0.14), X(0.87), Y(0.73)],
                        radius=0.17 * unit, fill=TERRA + (255,))
    # teddy ears + sage inners
    for ex in (0.335, 0.665):
        ellipse(ex, 0.285, 0.105, 0.105, CREAM + (255,))
        ellipse(ex, 0.285, 0.052, 0.052, SAGE + (255,))
    # head
    ellipse(0.50, 0.445, 0.215, 0.195, CREAM + (255,))
    # cheeks
    for cx_ in (0.355, 0.645):
        ellipse(cx_, 0.515, 0.042, 0.032, PEACH + (255,))
    # muzzle
    ellipse(0.50, 0.525, 0.105, 0.078, BUTTER + (255,))
    # eyes
    for ex in (0.425, 0.575):
        ellipse(ex, 0.425, 0.027, 0.034, FRAME + (255,))
    # nose + mouth
    ellipse(0.50, 0.50, 0.038, 0.027, TERRA_DARK + (255,))
    d.line([(X(0.50), Y(0.525)), (X(0.50), Y(0.555))],
           fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.455), Y(0.515), X(0.50), Y(0.585)], start=15, end=165,
          fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.50), Y(0.515), X(0.545), Y(0.585)], start=15, end=165,
          fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))


def icon_master(size=1024):
    ss = 4
    img = gradient((size * ss, size * ss), (255, 250, 243),
                   (253, 235, 192)).convert('RGBA')
    blobs = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(blobs)
    u = size * ss
    d.ellipse([u * 0.62, -u * 0.28, u * 1.25, u * 0.35],
              fill=SAGE_PALE + (200,))
    d.ellipse([-u * 0.30, u * 0.72, u * 0.30, u * 1.30],
              fill=PEACH + (90,))
    img.alpha_composite(blobs.filter(ImageFilter.GaussianBlur(u // 40)))
    _mark(ImageDraw.Draw(img), 0, 0, u)
    return img.resize((size, size), Image.LANCZOS).convert('RGB')


def icon_foreground(size):
    """Adaptive-icon foreground: mark inside the safe zone, transparent."""
    ss = 4
    img = Image.new('RGBA', (size * ss, size * ss), (0, 0, 0, 0))
    unit = size * ss * 0.76
    off = (size * ss - unit) / 2
    _mark(ImageDraw.Draw(img), off, off, unit)
    return img.resize((size, size), Image.LANCZOS)


def icon_background(size):
    img = gradient((size, size), (255, 250, 243), (253, 235, 192))
    return img.convert('RGB')


def save(img, *parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path)
    print(' ', os.path.relpath(path, ROOT), img.size)
    return path


def make_icons():
    master = icon_master(1024)
    # iOS AppIcon set (every file already declared in Contents.json)
    ios_dir = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets',
                           'AppIcon.appiconset')
    for name in sorted(os.listdir(ios_dir)):
        if name.endswith('.png'):
            # filename encodes points; derive pixels from the old file
            with Image.open(os.path.join(ios_dir, name)) as old:
                px = old.width
            save(master.resize((px, px), Image.LANCZOS),
                 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset',
                 name)
    # Android launcher + adaptive layers
    densities = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96,
                 'xxhdpi': 144, 'xxxhdpi': 192}
    for dens, px in densities.items():
        save(master.resize((px, px), Image.LANCZOS),
             'android', 'app', 'src', 'main', 'res', f'mipmap-{dens}',
             'ic_launcher.png')
        fg_px = round(px * 108 / 48)      # 108dp adaptive canvas
        save(icon_foreground(fg_px),
             'android', 'app', 'src', 'main', 'res', f'mipmap-{dens}',
             'ic_launcher_foreground.png')
        save(icon_background(fg_px),
             'android', 'app', 'src', 'main', 'res', f'mipmap-{dens}',
             'ic_launcher_background.png')
    # Play store icon, both locales
    for loc in ('en-US', 'ar'):
        save(master.resize((512, 512), Image.LANCZOS),
             'fastlane', 'metadata', 'android', loc, 'images', 'icon.png')


# ---------------------------------------------------------------- screens
def sheet(lang, frame, size, pill_size, title_size, sub_size,
          frame_w, top_pad):
    """Pill + centred title + sub above a real capture in a phone frame."""
    img = canvas(size)
    cx = size[0] / 2
    y = top_pad
    y += draw_pill(img, cx, y, fill_counts(frame['pill']), lang,
                   pill_size) + int(pill_size * 0.9)
    y = draw_title(img, cx, y, frame['lines'], lang,
                   max_w=size[0] * 0.88, start_size=title_size)
    y += int(sub_size * 0.55)
    y = draw_sub(img, cx, y, frame['sub'], lang,
                 max_w=size[0] * 0.84, size=sub_size)
    phone_frame(img, frame['capture'], cx, y + int(sub_size * 1.1), frame_w)
    return img.convert('RGB')


def make_ipad():
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        for i, frame in enumerate(CONFIG['frames'][lang], start=1):
            img = sheet(lang, frame, (2064, 2752), pill_size=54,
                        title_size=150, sub_size=58, frame_w=1180,
                        top_pad=170)
            save(img, 'fastlane', 'screenshots', loc, 'ipad13',
                 f'{i:02d}.png')


def make_play_en_fixed():
    # 01 and 07: two-line titles used to push the sub behind the frame.
    for i in (1, 7):
        frame = CONFIG['frames']['en'][i - 1]
        img = sheet('en', frame, (1080, 1920), pill_size=34,
                    title_size=84, sub_size=37, frame_w=660, top_pad=86)
        save(img, 'fastlane', 'metadata', 'android', 'en-US', 'images',
             'phoneScreenshots', f'{i:02d}.png')


# ---------------------------------------------------------------- banners
def _banner_text(img, lang, x_edge, align, title_lines, value, chips=None,
                 value_size=30, chip_size=30):
    """Title + value line (+ chips) anchored to one side of a banner."""
    w = img.width
    scale = w / 1024
    y = int(img.height * 0.16)
    for text, size, colour in title_lines:
        layer = text_img(text, font(lang, 'xbold', int(size * scale)),
                         colour, lang)
        x = x_edge if align == 'left' else x_edge - layer.width
        img.alpha_composite(layer, (round(x), y))
        y += int(size * scale * (1.35 if lang == 'ar' else 1.18))
    y += int(14 * scale)
    layer = text_img(value, font(lang, 'semi', int(value_size * scale)),
                     TERRA_DARK, lang)
    x = x_edge if align == 'left' else x_edge - layer.width
    img.alpha_composite(layer, (round(x), y))
    y += layer.height + int(30 * scale)
    if chips:
        fnt = font(lang, 'bold', int(chip_size * scale))
        ordered = chips if align == 'left' else list(reversed(chips))
        layers = [text_img(fill_counts(c), fnt, CREAM, lang)
                  for c in ordered]
        pad_x, pad_y = int(26 * scale), int(14 * scale)
        widths = [l.width + pad_x * 2 for l in layers]
        gap = int(18 * scale)
        total = sum(widths) + gap * (len(layers) - 1)
        x = x_edge if align == 'left' else x_edge - total
        d = ImageDraw.Draw(img)
        for layer, cw in zip(layers, widths):
            ch = layer.height + pad_y * 2
            d.rounded_rectangle([x, y, x + cw, y + ch], radius=ch / 2,
                                fill=SAGE_DEEP + (255,))
            img.alpha_composite(layer, (round(x + pad_x),
                                        round(y + pad_y)))
            x += cw + gap
    return y


def make_feature():
    n, m = counts()
    specs = {
        'en': ('en-US', [('Toddler Speech:', 64, INK),
                         ('First Words', 64, TERRA)],
               f'{n} activities · {m} milestones · ages 0-4',
               'today_en', 'left'),
        'ar': ('ar', [('كلام طفلي:', 64, INK),
                      ('أول الكلمات', 64, TERRA)],
               f'{n} نشاطًا - {m} مرحلة - حتى 4 سنوات',
               'today_ar', 'right'),
    }
    for lang, (loc, title, value, capture, align) in specs.items():
        img = canvas((1024, 500))
        phone_cx = 850 if align == 'left' else 174
        phone_frame(img, capture, phone_cx, 56, 300)
        _banner_text(img, lang, 56 if align == 'left' else 968, align,
                     title, value)
        save(img.convert('RGB'), 'fastlane', 'metadata', 'android', loc,
             'images', 'featureGraphic.png')


def make_header():
    n, m = counts()
    specs = {
        'en': ('en-US', [('Toddler Speech:', 76, INK),
                         ('First Words', 76, TERRA)],
               'Words, on schedule — play activities for ages 0-4',
               [f'{n} activities', f'{m} milestones', 'Both languages'],
               ('activities_en', 'milestones_en'), 'left'),
        'ar': ('ar-SA', [('كلام طفلي:', 76, INK),
                         ('أول الكلمات', 76, TERRA)],
               'الكلمات في وقتها - أنشطة لعب حتى 4 سنوات',
               [f'{n} نشاطًا', f'{m} مرحلة', 'لغتان'],
               ('activities_ar', 'milestones_ar'), 'right'),
    }
    for lang, (loc, title, value, chips, captures, align) in specs.items():
        img = canvas((3840, 1646))
        if align == 'left':
            phone_frame(img, captures[1], 3460, 240, 560)
            phone_frame(img, captures[0], 2940, 130, 620)
            _banner_text(img, lang, 210, align, title, value, chips,
                         value_size=25, chip_size=22)
        else:
            phone_frame(img, captures[1], 420, 240, 580)
            phone_frame(img, captures[0], 960, 130, 640)
            _banner_text(img, lang, 3630, align, title, value, chips,
                         value_size=25, chip_size=22)
        save(img.convert('RGB'), 'fastlane', 'screenshots', loc, 'designed',
             'header-3840x1646.png')


# ---------------------------------------------------------------- verify
EXPECTED = [
    ('fastlane/metadata/android/{loc}/images/icon.png', (512, 512), 1),
    ('fastlane/metadata/android/{loc}/images/featureGraphic.png',
     (1024, 500), 1),
    ('fastlane/metadata/android/{loc}/images/phoneScreenshots',
     (1080, 1920), 8),
]


def verify():
    ok = True

    def check(path, size):
        nonlocal ok
        full = os.path.join(ROOT, path)
        if not os.path.exists(full):
            print('MISSING', path)
            ok = False
            return
        with Image.open(full) as im:
            if im.size != size:
                print('SIZE', path, im.size, '!=', size)
                ok = False

    for loc in ('en-US', 'ar'):
        check(f'fastlane/metadata/android/{loc}/images/icon.png', (512, 512))
        check(f'fastlane/metadata/android/{loc}/images/featureGraphic.png',
              (1024, 500))
        shots = sorted(os.listdir(os.path.join(
            ROOT, 'fastlane/metadata/android', loc, 'images',
            'phoneScreenshots')))
        print(f'Play {loc}: {len(shots)} phone screenshots')
        ok &= len(shots) == 8
        for s in shots:
            check(f'fastlane/metadata/android/{loc}/images/'
                  f'phoneScreenshots/{s}', (1080, 1920))
    for loc in ('en-US', 'ar-SA'):
        for folder, size in (('designed', (1320, 2868)),
                             ('designed-1179x2556', (1179, 2556)),
                             ('ipad13', (2064, 2752))):
            files = [f for f in sorted(os.listdir(os.path.join(
                ROOT, 'fastlane/screenshots', loc, folder)))
                if f[0].isdigit()]
            print(f'Apple {loc} {folder}: {len(files)}')
            ok &= len(files) == 10
            for f in files:
                check(f'fastlane/screenshots/{loc}/{folder}/{f}', size)
        check(f'fastlane/screenshots/{loc}/designed/header-3840x1646.png',
              (3840, 1646))
        check(f'fastlane/screenshots/{loc}/designed/search-3840x2560.png',
              (3840, 2560))
    print('VERIFY', 'OK' if ok else 'FAILED')
    return ok


if __name__ == '__main__':
    if '--verify' in sys.argv:
        sys.exit(0 if verify() else 1)
    print('icons:')
    make_icons()
    print('ipad:')
    make_ipad()
    print('play en 01/07:')
    make_play_en_fixed()
    print('feature:')
    make_feature()
    print('header:')
    make_header()
    verify()
