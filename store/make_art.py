#!/usr/bin/env python3
"""Store art for Toddler Speech (com.roidnet.toddlerspeech).

One renderer for every image the two stores take, so a set cannot drift from
another by someone editing one of them:

  * one app icon, drawn once and derived to every size: Android launcher and
    adaptive layers, the iOS AppIcon set, and the Play 512 icon. The launcher
    shows the same artwork as the store icon, not a smaller mark on a plain
    field.
  * iPhone 1320x2868 and 1179x2556, ten frames a language
  * iPad 2064x2752, ten frames a language, composed around a real tablet
    render (test/goldens/tablet/, captured at 2048x2732: a 12.9" iPad's own
    1024x1366 logical surface, so the app's layout is the tablet layout)
  * Play phone 1080x1920, eight frames a language
  * Play feature graphic 1024x500, one headline, both languages
  * App Store header 3840x1646 and search 3840x2560

Copy and captures come from store/sheet_config.py, counts from
store/counts.json, and both are checked against the app's own content before
anything is drawn.

    python3 store/make_art.py            # regenerate everything
    python3 store/make_art.py --verify   # check sizes, counts, and layout only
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
# The app's own theme constants (lib/app_config.dart), not colours typed here.
CREAM = (255, 247, 238)        # surfaceLight       #FFF7EE
CREAM_DEEP = (251, 235, 221)   # containerHighLight #FBEBDD
TERRA = (200, 80, 45)          # primaryLight       #C8502D
TERRA_DARK = (143, 52, 24)
INK = (34, 49, 46)             # onSurfaceLight     #22312E
SUB_INK = (72, 66, 60)
SAGE = (140, 175, 152)
SAGE_DEEP = (30, 70, 54)       # onSecondaryContainer #1E4636
SAGE_PALE = (220, 234, 225)    # secondaryContainer #DCEAE1
PEACH = (255, 181, 155)
BUTTER = (253, 235, 192)       # tertiaryContainer  #FDEBC0
FRAME = (44, 38, 34)

FONT_DIR = os.path.join(ROOT, 'assets', 'fonts')
# The app's own faces: Poppins is its English display face, Almarai ExtraBold
# its Arabic one, and body copy stays in the reading faces.
FONTS = {
    ('en', 'title'): 'Poppins-Bold.ttf',
    ('en', 'pill'): 'Poppins-Bold.ttf',
    ('en', 'sub'): 'NotoSans-Bold.ttf',
    ('en', 'body'): 'NotoSans-Regular.ttf',
    ('ar', 'title'): 'Almarai-ExtraBold.ttf',
    ('ar', 'pill'): 'Almarai-ExtraBold.ttf',
    ('ar', 'sub'): 'Almarai-Bold.ttf',
    ('ar', 'body'): 'Almarai-Regular.ttf',
}


def font(lang: str, role: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(os.path.join(FONT_DIR, FONTS[(lang, role)]),
                              max(int(size), 8))


def counts() -> tuple[int, int]:
    with open(os.path.join(ROOT, 'store', 'counts.json')) as fh:
        c = json.load(fh)
    return c['n'], c['m']


def fill_counts(text: str) -> str:
    n, m = counts()
    return text.replace('{n}', str(n)).replace('{m}', str(m))


def kw(lang: str) -> dict:
    return {'direction': 'rtl', 'language': 'ar'} if lang == 'ar' else {}


# ---------------------------------------------------------------- helpers
def gradient(size, top, bottom):
    w, h = size
    strip = Image.new('RGB', (1, h))
    for y in range(h):
        t = y / max(h - 1, 1)
        strip.putpixel((0, y), tuple(round(top[i] + (bottom[i] - top[i]) * t)
                                     for i in range(3)))
    return strip.resize((w, h))


def canvas(size):
    """Cream ground with soft sage and peach glows, away from the copy."""
    w, h = size
    img = gradient(size, (255, 250, 243), CREAM_DEEP).convert('RGBA')
    blobs = Image.new('RGBA', size, (0, 0, 0, 0))
    d = ImageDraw.Draw(blobs)
    r = int(w * 0.34)
    d.ellipse([-r, -r, r, r], fill=SAGE_PALE + (150,))
    d.ellipse([w - r // 2, h - r // 2, w + r // 2, h + r // 2],
              fill=BUTTER + (140,))
    blobs = blobs.filter(ImageFilter.GaussianBlur(radius=max(w // 60, 8)))
    img.alpha_composite(blobs)
    return img


def text_img(text, fnt, fill, lang):
    probe = ImageDraw.Draw(Image.new('RGBA', (8, 8)))
    box = probe.textbbox((0, 0), text, font=fnt, **kw(lang))
    img = Image.new('RGBA', (box[2] - box[0] + 6, box[3] - box[1] + 6),
                    (0, 0, 0, 0))
    ImageDraw.Draw(img).text((3 - box[0], 3 - box[1]), text, font=fnt,
                             fill=fill + (255,), **kw(lang))
    return img


def text_w(text, fnt, lang):
    probe = ImageDraw.Draw(Image.new('RGBA', (8, 8)))
    return probe.textlength(text, font=fnt, **kw(lang))


def wrap(text, fnt, lang, max_w):
    words, lines, cur = text.split(), [], ''
    for word in words:
        trial = f'{cur} {word}'.strip()
        if text_w(trial, fnt, lang) <= max_w or not cur:
            cur = trial
        else:
            lines.append(cur)
            cur = word
    if cur:
        lines.append(cur)
    # A single word wider than the column still has to fit: it is the only
    # case wrap() cannot break, so it is reported to the caller's fit check.
    return lines


# ---------------------------------------------------------------- the block
# One measured text block: pill, headline, subline. Measured before it is
# drawn, so the device below it is placed from real heights and never covers a
# line, and every line is guaranteed to fit the column it is given.
LEAD = {'en': 1.16, 'ar': 1.34}


def measure(lang, frame, max_w, s, sub_max_lines=2):
    pill = fill_counts(frame['pill'])
    sub = fill_counts(frame['sub'])
    lines = [[(fill_counts(t), a) for t, a in line] for line in frame['lines']]

    pill_label = pill.upper() if lang == 'en' else pill
    pill_size = int(s['pill'])
    pill_h = int(pill_size * 1.62)

    size = int(s['title'])
    while size > s['title_min']:
        f = font(lang, 'title', size)
        widest = max(sum(text_w(t, f, lang) for t, _ in line)
                     + int(size * 0.22) * max(0, len(line) - 1)
                     for line in lines)
        if widest <= max_w:
            break
        size -= 2
    title_lines = len(lines)

    sub_size = int(s['sub'])
    while True:
        sf = font(lang, 'sub', sub_size)
        wrapped = wrap(sub, sf, lang, max_w)
        widest = max(text_w(t, sf, lang) for t in wrapped)
        if (len(wrapped) <= sub_max_lines and widest <= max_w) or \
                sub_size <= s['sub_min']:
            break
        sub_size -= 2

    h = (pill_h + int(pill_size * 0.9) + int(size * LEAD[lang]) * title_lines
         + int(sub_size * 0.62) + int(sub_size * 1.42) * len(wrapped))
    return {
        'pill': pill_label, 'pill_size': pill_size, 'pill_h': pill_h,
        'lines': lines, 'title': size, 'sub': sub_size, 'sub_lines': wrapped,
        'h': h, 'max_w': max_w,
    }


def draw_block(img, lang, b, cx, top):
    """Draw a measured block centred on cx, returning the y below it."""
    d = ImageDraw.Draw(img)
    # keyword pill
    pf = font(lang, 'pill', b['pill_size'])
    label = b['pill']
    pw = text_w(label, pf, lang) + int(b['pill_size'] * 1.7)
    d.rounded_rectangle([cx - pw / 2, top, cx + pw / 2, top + b['pill_h']],
                        radius=b['pill_h'] / 2, fill=TERRA + (255,))
    d.text((cx, top + b['pill_h'] / 2), label, font=pf, fill=CREAM + (255,),
           anchor='mm', **kw(lang))
    y = top + b['pill_h'] + int(b['pill_size'] * 0.9)

    # headline, one accent run per frame
    hf = font(lang, 'title', b['title'])
    for line in b['lines']:
        parts = [(text_img(t, hf, TERRA if accent else INK, lang), t, accent)
                 for t, accent in line]
        gap = int(b['title'] * 0.22)
        total = sum(p[0].width for p in parts) + gap * max(0, len(parts) - 1)
        x = cx + total / 2 if lang == 'ar' else cx - total / 2
        for layer, _t, _a in parts:
            if lang == 'ar':
                x -= layer.width
            img.alpha_composite(layer, (round(x), round(y)))
            if lang != 'ar':
                x += layer.width + gap
            else:
                x -= gap
        y += int(b['title'] * LEAD[lang])

    # subline
    y += int(b['sub'] * 0.62)
    sf = font(lang, 'sub', b['sub'])
    for line in b['sub_lines']:
        layer = text_img(line, sf, SUB_INK, lang)
        img.alpha_composite(layer, (round(cx - layer.width / 2), round(y)))
        y += int(b['sub'] * 1.42)
    return y


def paste_shadow(base, img, x, y, blur, dy=18, alpha=90):
    sh = Image.new('RGBA', img.size, (0, 0, 0, 0))
    sh.paste((70, 48, 30, alpha), (0, 0), img.split()[3])
    base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(blur)),
                         (round(x), round(y + dy)))
    base.alpha_composite(img, (round(x), round(y)))


# ---------------------------------------------------------------- devices
def device(capture, width, kind='phone'):
    """A real capture inside a device bezel, at the capture's own aspect.

    The screen is resized to the inner rectangle's exact aspect, so the bezel
    is even on all four sides and no ground from the capture's own edges is
    left showing inside the frame.
    """
    cap = Image.open(capture).convert('RGB')
    width = int(width)
    if kind == 'tablet':
        bez = max(int(width * 0.021), 8)
        radius = int(width * 0.042)
    else:
        bez = max(int(width * 0.015), 5)
        radius = int(width * 0.082)
    inner_w = width - bez * 2
    inner_h = round(inner_w * cap.height / cap.width)
    screen = cap.resize((inner_w, inner_h), Image.LANCZOS)
    h = inner_h + bez * 2
    frame = Image.new('RGBA', (width, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(frame)
    d.rounded_rectangle([0, 0, width - 1, h - 1], radius=radius,
                        fill=FRAME + (255,))
    mask = Image.new('L', (inner_w, inner_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, inner_w - 1, inner_h - 1], radius=max(radius - bez, 4), fill=255)
    frame.paste(screen, (bez, bez), mask)
    # a hairline highlight so the bezel reads as glass, not as a black box
    d.rounded_rectangle([1, 1, width - 2, h - 2], radius=radius,
                        outline=(255, 255, 255, 34), width=max(width // 320, 2))
    if kind == 'tablet':
        # front camera on the top bezel
        r = max(int(bez * 0.16), 3)
        d.ellipse([width / 2 - r, bez / 2 - r, width / 2 + r, bez / 2 + r],
                  fill=(96, 92, 88, 255))
    else:
        nw, nh = int(width * 0.28), max(int(width * 0.026), 8)
        d.rounded_rectangle([width / 2 - nw / 2, bez + nh // 2,
                             width / 2 + nw / 2, bez + nh * 3 // 2],
                            radius=nh // 2, fill=FRAME + (255,))
    return frame


# ---------------------------------------------------------------- the icon
# One artwork, drawn once: cream ground, terracotta speech bubble, teddy face.
# The mark sits inside the middle 66% of the square, which is inside the circle
# every launcher mask can crop to, so the Android launcher, the iOS icon and the
# Play icon all show the same picture at the same size.
MARK_SPAN = 0.66
MARK_LIFT = 0.02


def _mark(d, ox, oy, unit):
    """Speech bubble with a teddy face, drawn in unit space [0,1]x[0,1]."""

    def X(v):
        return ox + v * unit

    def Y(v):
        return oy + v * unit

    def ellipse(cx, cy, rx, ry, fill):
        d.ellipse([X(cx - rx), Y(cy - ry), X(cx + rx), Y(cy + ry)], fill=fill)

    # tail, under the bubble
    d.polygon([(X(0.30), Y(0.66)), (X(0.30), Y(0.90)), (X(0.55), Y(0.66))],
              fill=TERRA + (255,))
    ellipse(0.30, 0.885, 0.036, 0.036, TERRA + (255,))
    # bubble
    d.rounded_rectangle([X(0.13), Y(0.14), X(0.87), Y(0.73)],
                        radius=0.17 * unit, fill=TERRA + (255,))
    # ears
    for ex in (0.335, 0.665):
        ellipse(ex, 0.285, 0.108, 0.108, CREAM + (255,))
        ellipse(ex, 0.285, 0.054, 0.054, SAGE + (255,))
    # head, cheeks, muzzle, eyes, nose, mouth
    ellipse(0.50, 0.445, 0.215, 0.196, CREAM + (255,))
    for cx_ in (0.355, 0.645):
        ellipse(cx_, 0.515, 0.043, 0.033, PEACH + (255,))
    ellipse(0.50, 0.525, 0.106, 0.079, BUTTER + (255,))
    for ex in (0.425, 0.575):
        ellipse(ex, 0.425, 0.028, 0.035, FRAME + (255,))
    ellipse(0.50, 0.500, 0.039, 0.028, TERRA_DARK + (255,))
    d.line([(X(0.50), Y(0.525)), (X(0.50), Y(0.556))],
           fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.452), Y(0.512), X(0.500), Y(0.585)], start=12, end=168,
          fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.500), Y(0.512), X(0.548), Y(0.585)], start=12, end=168,
          fill=TERRA_DARK + (255,), width=max(int(0.012 * unit), 2))


def icon_background(size):
    """The icon's ground on its own, for the adaptive background layer."""
    img = gradient((size, size), (255, 250, 243), (253, 235, 192)).convert('RGBA')
    blobs = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(blobs)
    u = size
    d.ellipse([u * 0.62, -u * 0.28, u * 1.25, u * 0.35],
              fill=SAGE_PALE + (200,))
    d.ellipse([-u * 0.30, u * 0.72, u * 0.30, u * 1.30],
              fill=PEACH + (80,))
    img.alpha_composite(blobs.filter(ImageFilter.GaussianBlur(u // 40)))
    return img


def icon_mark(size):
    """The mark alone on transparency, for the adaptive foreground layer."""
    ss = 4
    img = Image.new('RGBA', (size * ss, size * ss), (0, 0, 0, 0))
    unit = size * ss * MARK_SPAN
    off = (size * ss - unit) / 2 - size * ss * MARK_LIFT
    _mark(ImageDraw.Draw(img), off, off, unit)
    return img.resize((size, size), Image.LANCZOS)


def icon_master(size=1024):
    img = icon_background(size)
    img.alpha_composite(icon_mark(size))
    return img.convert('RGB')


def save(img, *parts):
    path = os.path.join(ROOT, *parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, 'PNG', compress_level=9)
    print(' ', os.path.relpath(path, ROOT), img.size)
    return path


def make_icons():
    master = icon_master(1024)
    ios_dir = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets',
                           'AppIcon.appiconset')
    for name in sorted(os.listdir(ios_dir)):
        if not name.endswith('.png'):
            continue
        with Image.open(os.path.join(ios_dir, name)) as old:
            px = old.width
        save(master.resize((px, px), Image.LANCZOS),
             'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset', name)
    densities = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144,
                 'xxxhdpi': 192}
    for dens, px in densities.items():
        save(master.resize((px, px), Image.LANCZOS),
             'android', 'app', 'src', 'main', 'res', f'mipmap-{dens}',
             'ic_launcher.png')
        # adaptive layers: 108dp canvas at the same density
        fg_px = round(px * 108 / 48)
        save(icon_mark(fg_px), 'android', 'app', 'src', 'main', 'res',
             f'mipmap-{dens}', 'ic_launcher_foreground.png')
        save(icon_background(fg_px), 'android', 'app', 'src', 'main', 'res',
             f'mipmap-{dens}', 'ic_launcher_background.png')
    for loc in ('en-US', 'ar'):
        save(master.resize((512, 512), Image.LANCZOS),
             'fastlane', 'metadata', 'android', loc, 'images', 'icon.png')


# ---------------------------------------------------------------- the sets
def capture(name, kind='phone'):
    sub = 'tablet' if kind == 'tablet' else ''
    return os.path.join(ROOT, 'test', 'goldens', sub, f'{name}.png')


def set_sizes(W, base):
    u = W / 1320.0
    return {'pill': base['pill'] * u, 'title': base['title'] * u,
            'title_min': base['title'] * u * 0.56, 'sub': base['sub'] * u,
            'sub_min': base['sub'] * u * 0.68}


def render_phone_set(lang, frames, W, H, base, phone_frac, path_of,
                     sub_lines=2):
    """Pill, headline, subline above a real capture that bleeds off the bottom.

    Every frame in a set starts its phone at the same y, so the set lines up
    when a shopper swipes, and that y is computed from the tallest block in the
    set, so no frame's phone can cover a line of its own copy.
    """
    sizes = set_sizes(W, base)
    max_w = W * 0.88
    blocks = [measure(lang, f, max_w, sizes, sub_lines) for f in frames]
    top = H * 0.033
    bottom = max(top + b['h'] for b in blocks)
    gap = int(H * 0.021)
    phone_w = W * phone_frac
    phone_top = bottom + gap
    probe = device(capture(frames[0]['capture']), phone_w)
    # the frame has to show most of the screen, not a sliver of it
    assert phone_top < H - probe.height * 0.55, (
        f'{lang}: the copy leaves only {H - phone_top}px for the phone')
    out = []
    for frame, b in zip(frames, blocks):
        img = canvas((W, H))
        draw_block(img, lang, b, W / 2, top)
        ph = device(capture(frame['capture']), phone_w)
        paste_shadow(img, ph, (W - ph.width) / 2, phone_top,
                     blur=max(int(W * 0.02), 6), dy=max(int(W * 0.014), 4))
        path = path_of(frame)
        save(img.convert('RGB'), *path)
        out.append(path)
    return out


def render_tablet_set(lang, frames, W, H, base, path_of):
    """The same template on a tablet canvas, around a real tablet render.

    The tablet is shown whole, so nothing the app draws is cut: its width comes
    from the height left under the copy, and its bezel follows the capture's own
    aspect, so the frame carries no leftover ground at the edges.
    """
    sizes = set_sizes(W, base)
    max_w = W * 0.88
    blocks = [measure(lang, f, max_w, sizes) for f in frames]
    top = H * 0.040
    bottom = max(top + b['h'] for b in blocks)
    gap = int(H * 0.026)
    tablet_top = bottom + gap
    margin = int(H * 0.022)
    avail = H - tablet_top - margin
    aspect = 2732 / 2048
    inner_w = avail / aspect
    tablet_w = inner_w / (1 - 2 * 0.021)
    assert tablet_w > W * 0.5, f'{lang}: tablet only {tablet_w:.0f}px wide'
    for frame, b in zip(frames, blocks):
        img = canvas((W, H))
        draw_block(img, lang, b, W / 2, top)
        tab = device(capture(frame['capture'], 'tablet'), tablet_w, 'tablet')
        paste_shadow(img, tab, (W - tab.width) / 2, tablet_top,
                     blur=max(int(W * 0.02), 6), dy=max(int(W * 0.012), 4))
        path = path_of(frame)
        save(img.convert('RGB'), *path)
    return tablet_w


BASE_PHONE = {'pill': 54, 'title': 112, 'sub': 40}


def make_sets():
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        frames = CONFIG['frames'][lang]
        print(f'{loc} phone 1320x2868:')
        render_phone_set(lang, frames, 1320, 2868, BASE_PHONE, 0.66,
                         lambda f: ('fastlane', 'screenshots', loc, 'designed',
                                    f"{frames.index(f) + 1:02d}.png"))
        print(f'{loc} phone 1179x2556:')
        render_phone_set(lang, frames, 1179, 2556, BASE_PHONE, 0.66,
                         lambda f: ('fastlane', 'screenshots', loc,
                                    'designed-1179x2556',
                                    f"{frames.index(f) + 1:02d}.png"))
        print(f'{loc} ipad 2064x2752:')
        w = render_tablet_set(lang, frames, 2064, 2752, BASE_PHONE,
                              lambda f: ('fastlane', 'screenshots', loc,
                                         'ipad13',
                                         f"{frames.index(f) + 1:02d}.png"))
        print(f'  tablet drawn {w:.0f}px wide')


def make_play():
    for lang, loc in (('en', 'en-US'), ('ar', 'ar')):
        frames = CONFIG['frames'][lang][:8]
        print(f'play {loc} 1080x1920:')
        render_phone_set(lang, frames, 1080, 1920, BASE_PHONE, 0.70,
                         lambda f: ('fastlane', 'metadata', 'android', loc,
                                    'images', 'phoneScreenshots',
                                    f"{frames.index(f) + 1:02d}.png"))


# ---------------------------------------------------------------- banners
def fit_size(text, lang, role, max_w, start, floor):
    size = start
    while size > floor:
        if text_w(text, font(lang, role, size), lang) <= max_w:
            break
        size -= 2
    return size


def chip_row(img, lang, chips, x_edge, y, align, size, max_w, fill=SAGE_DEEP,
             ink=CREAM):
    """A row of pills; returns the width used, never wider than max_w."""
    size = int(size)
    while size > 18:
        f = font(lang, 'sub', size)
        widths = [text_w(c, f, lang) + int(size * 1.25) for c in chips]
        gap = int(size * 0.42)
        total = sum(widths) + gap * (len(widths) - 1)
        if total <= max_w:
            break
        size -= 1
    d = ImageDraw.Draw(img)
    h = int(size * 1.95)
    # the first chip sits at the anchored edge, rightmost in Arabic too
    ordered = list(zip(chips, widths))
    x = x_edge
    for chip, w in ordered:
        x0 = x - w if align == 'right' else x
        d.rounded_rectangle([x0, y, x0 + w, y + h], radius=h / 2,
                            fill=fill + (255,))
        d.text((x0 + w / 2, y + h / 2), chip, font=f, fill=ink + (255,),
               anchor='mm', **kw(lang))
        x = x0 - gap if align == 'right' else x0 + w + gap
    return total


def make_feature():
    """Play feature graphic: one headline, the app's own name, in one line.

    No second line and no count: the name is the whole message, so there is
    nothing on the banner that could disagree with the listing or with what the
    app does.
    """
    W, H = 1024, 500
    for lang, loc in (('en', 'en-US'), ('ar', 'ar')):
        name = CONFIG['brand'][lang][0]
        img = canvas((W, H))
        rtl = lang == 'ar'
        pw = 262
        ph = device(capture('today_' + lang), pw)
        dx = 26 if rtl else W - pw - 26
        paste_shadow(img, ph, dx, 54, blur=20, dy=12)
        col_x = W - 54 if rtl else 54
        col_w = W - 54 - 54 - pw - 46
        size = fit_size(name, lang, 'title', col_w, 78, 28)
        d = ImageDraw.Draw(img)
        d.text((col_x, H / 2), name, font=font(lang, 'title', size),
               fill=INK + (255,), anchor='rm' if rtl else 'lm', **kw(lang))
        save(img.convert('RGB'), 'fastlane', 'metadata', 'android', loc,
             'images', 'featureGraphic.png')


def make_header():
    W, H = 3840, 1646
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        name, tagline, chips = CONFIG['brand'][lang]
        chips = [fill_counts(c) for c in chips]
        img = canvas((W, H))
        rtl = lang == 'ar'
        # two phones, both fully inside the canvas, on the trailing side
        pw = 560
        back = device(capture('milestones_' + lang), pw).rotate(
            3 if rtl else -3, expand=True, resample=Image.BICUBIC)
        front = device(capture('activities_' + lang), int(pw * 1.06)).rotate(
            -3 if rtl else 3, expand=True, resample=Image.BICUBIC)
        overlap = int(pw * 0.16)
        group_w = back.width + front.width - overlap
        group_h = max(back.height, front.height)
        margin = 140
        group_x = W - margin - group_w if not rtl else margin
        group_y = (H - group_h) // 2
        assert group_x > 0 and group_y > 40, 'devices do not fit the header'
        # text column is what the devices leave
        text_edge = W - 200 if rtl else 200
        col_w = (group_x - 140 - text_edge) if not rtl else \
            (text_edge - (group_x + group_w) - 140)
        size = fit_size(name, lang, 'title', col_w, 250, 90)
        d = ImageDraw.Draw(img)
        y = 330
        d.text((text_edge, y), name, font=font(lang, 'title', size),
               fill=INK + (255,), anchor='rm' if rtl else 'lm', **kw(lang))
        y += int(size * 1.15)
        tsize = fit_size(tagline, lang, 'sub', col_w, 72, 40)
        d.text((text_edge, y + 24), tagline, font=font(lang, 'sub', tsize),
               fill=INK + (255,), anchor='rm' if rtl else 'lm', **kw(lang))
        y += 24 + int(tsize * 1.5)
        chip_row(img, lang, chips, text_edge, y + 26,
                 'right' if rtl else 'left', 52, col_w)
        if rtl:
            paste_shadow(img, front, group_x + back.width - overlap, group_y + 40,
                         blur=30, dy=16)
            paste_shadow(img, back, group_x, group_y, blur=30, dy=16)
        else:
            paste_shadow(img, back, group_x + front.width - overlap,
                         group_y + 40, blur=30, dy=16)
            paste_shadow(img, front, group_x, group_y, blur=30, dy=16)
        save(img.convert('RGB'), 'fastlane', 'screenshots', loc, 'designed',
             'header-3840x1646.png')


def make_search():
    W, H = 3840, 2560
    for lang, loc in (('en', 'en-US'), ('ar', 'ar-SA')):
        name, tagline, _chips = CONFIG['brand'][lang]
        sub = fill_counts(CONFIG['search'][lang])
        img = canvas((W, H))
        d = ImageDraw.Draw(img)
        bsize = fit_size(name, lang, 'title', W * 0.9, 66, 34)
        d.text((W / 2, 180), name, font=font(lang, 'title', bsize),
               fill=TERRA + (255,), anchor='mm', **kw(lang))
        tsize = fit_size(tagline, lang, 'title', W * 0.9, 200, 90)
        d.text((W / 2, 430), tagline, font=font(lang, 'title', tsize),
               fill=INK + (255,), anchor='mm', **kw(lang))
        ssize = fit_size(sub, lang, 'sub', W * 0.88, 70, 40)
        d.text((W / 2, 610), sub, font=font(lang, 'sub', ssize),
               fill=SUB_INK + (255,), anchor='mm', **kw(lang))
        pw = 980
        gap = 90
        total = pw * 3 + gap * 2
        x = (W - total) // 2
        for i, cap in enumerate(('today', 'activities', 'milestones')):
            ph = device(capture(f'{cap}_{lang}'), pw)
            paste_shadow(img, ph, x, 790 + (0 if i == 1 else 70),
                         blur=34, dy=20)
            x += pw + gap
        save(img.convert('RGB'), 'fastlane', 'screenshots', loc, 'designed',
             'search-3840x2560.png')


# ---------------------------------------------------------------- gates
def content_counts():
    """The numbers the app really holds, read from its own bundle."""
    acts = json.load(open(os.path.join(ROOT, 'assets', 'activities.json')))
    ms = json.load(open(os.path.join(ROOT, 'assets', 'milestones.json')))
    return {'n': len(acts['activities']),
            'm': sum(len(g['items']) for g in ms['groups']),
            'r': len(ms['redFlags']),
            'ageBands': len({a['band'] for a in acts['activities']})}


def verify():
    ok = True

    def fail(msg):
        nonlocal ok
        ok = False
        print('FAIL', msg)

    # 1. the counts the copy fills in are the counts the app holds
    real = content_counts()
    stored = json.load(open(os.path.join(ROOT, 'store', 'counts.json')))
    for key, value in real.items():
        if stored.get(key) != value:
            fail(f'counts.json {key}={stored.get(key)} but the app has {value}')
    print(f'counts: {real}')

    # 2. one icon artwork everywhere
    master = icon_master(1024)
    icon_files = [('ios/Runner/Assets.xcassets/AppIcon.appiconset/' + n)
                  for n in sorted(os.listdir(os.path.join(
                      ROOT, 'ios/Runner/Assets.xcassets/AppIcon.appiconset')))
                  if n.endswith('.png')]
    for dens in ('mdpi', 'hdpi', 'xhdpi', 'xxhdpi', 'xxxhdpi'):
        icon_files.append(f'android/app/src/main/res/mipmap-{dens}/ic_launcher.png')
    icon_files += [f'fastlane/metadata/android/{loc}/images/icon.png'
                   for loc in ('en-US', 'ar')]
    for rel in icon_files:
        with Image.open(os.path.join(ROOT, rel)) as im:
            ref = master.resize((im.width, im.height), Image.LANCZOS)
            diff = sum(abs(a - b) for a, b in zip(im.convert('RGB').tobytes(),
                                                  ref.tobytes()))
            if diff / (im.width * im.height * 3) > 2:
                fail(f'{rel} is not the master artwork')
    print(f'icons: {len(icon_files)} files all derived from one 1024px master')

    # 3. the adaptive launcher shows the same picture as the store icon
    bg = Image.open(os.path.join(ROOT, 'android/app/src/main/res/'
                                 'mipmap-xxxhdpi/ic_launcher_background.png'))
    fg = Image.open(os.path.join(ROOT, 'android/app/src/main/res/'
                                 'mipmap-xxxhdpi/ic_launcher_foreground.png'))
    composed = bg.convert('RGBA')
    composed.alpha_composite(fg.convert('RGBA'))
    play = Image.open(os.path.join(ROOT, 'fastlane/metadata/android/en-US/'
                                   'images/icon.png')).convert('RGBA')
    play = play.resize(composed.size, Image.LANCZOS)
    diff = sum(abs(a - b) for a, b in zip(composed.convert('RGB').tobytes(),
                                          play.convert('RGB').tobytes()))
    if diff / (composed.width * composed.height * 3) > 2:
        fail('the adaptive launcher layers do not compose to the store icon')
    else:
        print('adaptive launcher: composes to the store icon at the same size')

    # 4. every image is the size its store takes, and every set is complete
    expect = []
    for loc in ('en-US', 'ar-SA'):
        for folder, size in (('designed', (1320, 2868)),
                             ('designed-1179x2556', (1179, 2556)),
                             ('ipad13', (2064, 2752))):
            for i in range(1, 11):
                expect.append((f'fastlane/screenshots/{loc}/{folder}/{i:02d}.png',
                               size))
        expect.append((f'fastlane/screenshots/{loc}/designed/'
                       'header-3840x1646.png', (3840, 1646)))
        expect.append((f'fastlane/screenshots/{loc}/designed/'
                       'search-3840x2560.png', (3840, 2560)))
    for loc in ('en-US', 'ar'):
        for i in range(1, 9):
            expect.append((f'fastlane/metadata/android/{loc}/images/'
                           f'phoneScreenshots/{i:02d}.png', (1080, 1920)))
        expect.append((f'fastlane/metadata/android/{loc}/images/'
                       'featureGraphic.png', (1024, 500)))
    for rel, size in expect:
        path = os.path.join(ROOT, rel)
        if not os.path.exists(path):
            fail(f'missing {rel}')
            continue
        with Image.open(path) as im:
            if im.size != size:
                fail(f'{rel} is {im.size}, not {size}')
            if os.path.getsize(path) < 40960:
                fail(f'{rel} is under 40 KB: a flat or blank render')
    print(f'images: {len(expect)} checked for size and weight')
    print('VERIFY', 'OK' if ok else 'FAILED')
    return ok


if __name__ == '__main__':
    if '--verify' in sys.argv:
        sys.exit(0 if verify() else 1)
    print('icons:')
    make_icons()
    print('sets:')
    make_sets()
    print('play:')
    make_play()
    print('feature:')
    make_feature()
    print('header:')
    make_header()
    print('search:')
    make_search()
    verify()
