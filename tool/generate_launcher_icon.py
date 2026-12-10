from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math

S = 1024
im = Image.new("RGB", (S, S))
p = im.load()
for y in range(S):
    for x in range(S):
        glow = max(0, 1 - math.hypot(x - 520, y - 420) / 920)
        p[x, y] = (4 + int(7 * glow), 12 + int(19 * glow), 34 + int(42 * glow))

d = ImageDraw.Draw(im)
# Deep navy rounded tile with layered gold rim
d.rounded_rectangle((28, 28, 996, 996), radius=190, fill=(5, 17, 43), outline=(255, 183, 25), width=34)
d.rounded_rectangle((54, 54, 970, 970), radius=166, outline=(255, 226, 116), width=7)
# Diagonal blue gloss panels
d.polygon([(80, 100), (440, 60), (160, 430), (65, 510)], fill=(8, 34, 77))
d.polygon([(790, 65), (930, 110), (620, 420), (535, 385)], fill=(8, 37, 83))

# Gold sweeping accent behind the monogram
d.arc((150, 170, 900, 740), 195, 338, fill=(255, 195, 30), width=27)
d.arc((175, 190, 870, 715), 195, 338, fill=(255, 231, 116), width=7)

# Coin stack on left
for i in range(4):
    y = 600 - i * 48
    d.rectangle((90, y + 25, 310, y + 75), fill=(183, 103, 5))
    d.ellipse((90, y, 310, y + 58), fill=(255, 190, 25), outline=(255, 235, 143), width=8)
    d.arc((94, y + 5, 306, y + 55), 0, 180, fill=(255, 250, 202), width=5)
d.ellipse((105, 418, 295, 492), fill=(255, 211, 62), outline=(255, 244, 176), width=8)
d.polygon([(200, 430), (214, 455), (242, 458), (221, 476), (228, 502), (200, 487), (174, 502), (180, 476), (158, 458), (187, 455)], fill=(255, 246, 188), outline=(178, 105, 9))

# Gift box
d.rounded_rectangle((195, 575, 415, 765), radius=18, fill=(245, 247, 255), outline=(220, 220, 228), width=8)
d.rectangle((285, 575, 328, 765), fill=(255, 190, 30))
d.rectangle((195, 635, 415, 675), fill=(255, 190, 30))
d.rounded_rectangle((180, 550, 430, 620), radius=15, fill=(255, 252, 235), outline=(255, 191, 38), width=8)
d.arc((240, 495, 325, 610), 180, 350, fill=(255, 190, 28), width=20)
d.arc((290, 495, 385, 610), 190, 355, fill=(255, 190, 28), width=20)

# Main angular F monogram with gold edge
d.polygon([(410, 255), (865, 255), (815, 375), (535, 375), (510, 475), (760, 475), (715, 590), (475, 590), (430, 760), (330, 760), (410, 425)], fill=(255, 190, 25), outline=(255, 236, 143))
d.polygon([(430, 250), (845, 250), (800, 345), (515, 345), (480, 475), (720, 475), (690, 555), (450, 555), (405, 720), (350, 720), (420, 420)], fill=(249, 250, 255), outline=(255, 255, 255))

# Crown above F
d.polygon([(440, 230), (405, 125), (505, 184), (565, 72), (630, 184), (735, 125), (700, 230)], fill=(255, 190, 25), outline=(255, 238, 150))
d.rounded_rectangle((435, 215, 710, 260), radius=18, fill=(255, 221, 94), outline=(170, 94, 4), width=8)
for x, y in [(405, 125), (565, 72), (735, 125)]:
    d.ellipse((x-19, y-19, x+19, y+19), fill=(255, 250, 208), outline=(179, 105, 6), width=6)

# Phone on right with signal bars and handset glyph
d.rounded_rectangle((760, 405, 930, 765), radius=42, fill=(8, 24, 54), outline=(238, 245, 255), width=13)
d.rounded_rectangle((780, 430, 910, 735), radius=24, fill=(13, 45, 94))
for i, h in enumerate((62, 95, 130, 170)):
    x = 800 + i * 27
    d.rounded_rectangle((x, 610-h, x+17, 610), radius=6, fill=(255, 255, 255))
d.arc((812, 620, 890, 710), 205, 330, fill=(255, 255, 255), width=17)

# FRAD wordmark
font_path = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
font = ImageFont.truetype(font_path, 116)
label = "FRAD"
box = d.textbbox((0, 0), label, font=font, stroke_width=3)
d.text(((S-(box[2]-box[0]))//2, 785), label, font=font, fill=(255,255,255), stroke_width=8, stroke_fill=(176,105,7))

# Gold underline flourish
d.arc((280, 875, 760, 1005), 200, 340, fill=(255, 194, 35), width=13)
im = im.filter(ImageFilter.UnsharpMask(radius=2, percent=135, threshold=3))

out = Path("android/app/src/main/res")
for density, size in {"mdpi":48, "hdpi":72, "xhdpi":96, "xxhdpi":144, "xxxhdpi":192}.items():
    folder = out / f"mipmap-{density}"
    folder.mkdir(parents=True, exist_ok=True)
    im.resize((size, size), Image.Resampling.LANCZOS).save(folder / "ic_launcher.png", optimize=True)
