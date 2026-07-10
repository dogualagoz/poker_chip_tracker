"""Generates the 1024x1024 app icon: a gold poker chip on dark green felt."""
import math
from PIL import Image, ImageDraw

S = 1024
SS = S * 4  # supersample for smooth edges
img = Image.new("RGB", (SS, SS), (11, 43, 22))  # felt green
d = ImageDraw.Draw(img)

cx = cy = SS / 2
gold = (222, 184, 102)
gold_dark = (176, 138, 60)
felt = (11, 43, 22)
felt_light = (18, 54, 30)
cream = (238, 231, 217)

def circle(draw, r, fill):
    draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=fill)

# Chip body
circle(d, SS * 0.42, gold_dark)
circle(d, SS * 0.40, gold)

# Edge spots (dashes around the rim)
spot_r = SS * 0.40
for i in range(12):
    a = math.radians(i * 30)
    sx, sy = cx + spot_r * math.cos(a), cy + spot_r * math.sin(a)
    w = SS * 0.055
    d.ellipse([sx - w, sy - w, sx + w, sy + w], fill=felt_light)

# Inner ring
circle(d, SS * 0.315, gold_dark)
circle(d, SS * 0.30, gold)
circle(d, SS * 0.275, felt)
circle(d, SS * 0.255, gold)

# Center spade suit mark
def spade(draw, scale, color):
    r = SS * 0.078 * scale
    lx, rx = cx - r * 0.78, cx + r * 0.78
    ty = cy - r * 1.55
    by = cy + r * 0.55  # lobe centers vertical
    # Top triangle point
    draw.polygon([(cx, ty), (cx - r * 1.75, by), (cx + r * 1.75, by)], fill=color)
    # Two rounded lobes (overlapping)
    draw.ellipse([lx - r, by - r, lx + r, by + r], fill=color)
    draw.ellipse([rx - r, by - r, rx + r, by + r], fill=color)
    # Flared stem
    draw.polygon([
        (cx, cy - r * 0.2),
        (cx - r * 0.95, by + r * 1.5),
        (cx + r * 0.95, by + r * 1.5),
    ], fill=color)

spade(d, 1.35, felt)

img = img.resize((S, S), Image.LANCZOS)
img.save("assets/icon/app_icon.png")
print("icon written")
