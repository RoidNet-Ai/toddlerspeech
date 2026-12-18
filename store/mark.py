"""This app's mark: a terracotta speech bubble with a cream teddy face.

The kit draws the icon at every size; this file draws the one picture it draws,
in unit space, so a launcher icon, an iOS icon and the Play icon cannot become
three different artworks. The palette is handed in, never typed here.

MARK_SPAN is how much of the square the mark fills. Two thirds keeps it inside
the circle every launcher mask can crop to, which is why the launcher icon and
the store icon show the same picture at the same size.
"""
from __future__ import annotations

MARK_SPAN = 0.66
MARK_LIFT = 0.02


def draw_mark(d, ox, oy, unit, c):
    """The mark in unit space [0,1]x[0,1]: a bubble with a teddy face.

    `c` is the palette the kit resolved from this app, so the mark is drawn in
    the app's own colours and there is no second copy of them here.
    """

    def X(v):
        return ox + v * unit

    def Y(v):
        return oy + v * unit

    def ellipse(cx, cy, rx, ry, fill):
        d.ellipse([X(cx - rx), Y(cy - ry), X(cx + rx), Y(cy + ry)], fill=fill)

    # tail, under the bubble
    d.polygon([(X(0.30), Y(0.66)), (X(0.30), Y(0.90)), (X(0.55), Y(0.66))],
              fill=c['TERRA'] + (255,))
    ellipse(0.30, 0.885, 0.036, 0.036, c['TERRA'] + (255,))
    # bubble
    d.rounded_rectangle([X(0.13), Y(0.14), X(0.87), Y(0.73)],
                        radius=0.17 * unit, fill=c['TERRA'] + (255,))
    # ears
    for ex in (0.335, 0.665):
        ellipse(ex, 0.285, 0.108, 0.108, c['CREAM'] + (255,))
        ellipse(ex, 0.285, 0.054, 0.054, c['SAGE'] + (255,))
    # head, cheeks, muzzle, eyes, nose, mouth
    ellipse(0.50, 0.445, 0.215, 0.196, c['CREAM'] + (255,))
    for cx_ in (0.355, 0.645):
        ellipse(cx_, 0.515, 0.043, 0.033, c['PEACH'] + (255,))
    ellipse(0.50, 0.525, 0.106, 0.079, c['BUTTER'] + (255,))
    for ex in (0.425, 0.575):
        ellipse(ex, 0.425, 0.028, 0.035, c['FRAME'] + (255,))
    ellipse(0.50, 0.500, 0.039, 0.028, c['TERRA_DARK'] + (255,))
    d.line([(X(0.50), Y(0.525)), (X(0.50), Y(0.556))],
           fill=c['TERRA_DARK'] + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.452), Y(0.512), X(0.500), Y(0.585)], start=12, end=168,
          fill=c['TERRA_DARK'] + (255,), width=max(int(0.012 * unit), 2))
    d.arc([X(0.500), Y(0.512), X(0.548), Y(0.585)], start=12, end=168,
          fill=c['TERRA_DARK'] + (255,), width=max(int(0.012 * unit), 2))
