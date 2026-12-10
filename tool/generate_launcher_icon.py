from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math

SIZE = 1024
im = Image.new("RGB", (SIZE, SIZE), (5, 15, 39))
px = im.load()
for y in range(SIZE):
    for x in range(SIZE):
        d = math.sqrt((x-500)**2 + (y-420)**2) / 900
        glow = max(0, 1-d)
        px[x, y] = (int(5+5*glow), int(15+15*glow), int(39+35*glow))

draw = ImageDraw.Draw(im)
# Rounded gold frame
draw.rounded_rectangle((34, 34, 990, 990), radius=190, outline=(255, 193, 48), width=34)
draw.rounded_rectangle((58, 58, 966, 966), radius=165, outline=(255, 226, 135), width=8)

# Gold coin stack
for i in range(4):
    yy = 670 - i*52
    draw.ellipse((112, yy, 360, yy+92), fill=(255, 198, 48), outline=(255, 238, 170), width=10)
    draw.rectangle((112, yy+40, 360, yy+82), fill=(205, 126, 12))
    draw.arc((112, yy, 360, yy+92), 0, 180, fill=(255, 238, 170), width=9)
draw.ellipse((112, 514, 360, 606), fill=(255, 211, 70), outline=(255, 245, 190), width=10)
draw.polygon([(236,535),(252,568),(290,572),(261,595),(270,628),(236,610),(202,628),(211,595),(182,572),(220,568)], fill=(255,255,220), outline=(166,101,10))

# Main stylized F
draw.rounded_rectangle((385, 270, 805, 760), radius=75, fill=(245, 247, 255), outline=(255, 190, 35), width=24)
draw.rectangle((480, 365, 835, 485), fill=(5, 15, 39))
draw.rectangle((480, 555, 740, 660), fill=(5, 15, 39))
draw.polygon([(395,280),(810,280),(810,390),(510,390),(510,490),(745,490),(745,600),(510,600),(510,750),(385,750)], fill=(255, 197, 48), outline=(255, 240, 180))

# Crown
draw.polygon([(470,245),(440,145),(535,195),(600,92),(665,195),(760,145),(725,245)], fill=(255,205,55), outline=(255,245,185))
draw.rounded_rectangle((465,230,730,272), radius=18, fill=(255,224,120), outline=(175,105,10), width=8)
for x,y in [(440,145),(600,92),(760,145)]:
    draw.ellipse((x-20,y-20,x+20,y+20), fill=(255,247,195), outline=(180,110,10), width=6)

# FRAD wordmark
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 132)
except OSError:
    font = ImageFont.load_default()
text = "FRAD"
bbox = draw.textbbox((0,0), text, font=font, stroke_width=3)
tw = bbox[2]-bbox[0]
draw.text(((SIZE-tw)//2, 790), text, font=font, fill=(255,255,255), stroke_width=7, stroke_fill=(180,112,12))

# subtle highlight
im = im.filter(ImageFilter.UnsharpMask(radius=2, percent=120, threshold=3))
out = Path("android/app/src/main/res")
for density, size in {"mdpi":48, "hdpi":72, "xhdpi":96, "xxhdpi":144, "xxxhdpi":192}.items():
    folder = out / f"mipmap-{density}"
    folder.mkdir(parents=True, exist_ok=True)
    im.resize((size,size), Image.Resampling.LANCZOS).save(folder / "ic_launcher.png", optimize=True)
