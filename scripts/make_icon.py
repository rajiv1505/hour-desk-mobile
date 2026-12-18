"""Draws the app icon (green tile, white chat bubble) and writes every Android / iOS size. Run: python3 scripts/make_icon.py"""
import json, os
from PIL import Image, ImageDraw

GREEN = (11, 122, 83, 255)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def icon(size, rounded=True):
    s = 1024
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if rounded:
        d.rounded_rectangle([0, 0, s - 1, s - 1], radius=230, fill=GREEN)
    else:
        d.rectangle([0, 0, s, s], fill=GREEN)
    d.ellipse([232, 240, 792, 700], fill="white")
    d.polygon([(300, 590), (262, 800), (470, 680)], fill="white")
    for cx in (382, 512, 642):
        d.ellipse([cx - 42, 428, cx + 42, 512], fill=GREEN)
    return img.resize((size, size), Image.LANCZOS)


icon(1024).save(os.path.join(ROOT, "assets/icon/app_icon.png"))
for folder, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    icon(px).save(os.path.join(ROOT, f"android/app/src/main/res/mipmap-{folder}/ic_launcher.png"))

ios = os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset")
if os.path.isdir(ios):
    for item in json.load(open(os.path.join(ios, "Contents.json")))["images"]:
        name = item.get("filename")
        if not name:
            continue
        points = float(item["size"].split("x")[0])
        scale = int(item["scale"].rstrip("x"))
        icon(int(points * scale), rounded=False).convert("RGB").save(os.path.join(ios, name))
