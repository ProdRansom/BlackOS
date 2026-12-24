#!/usr/bin/env python3
"""Generate all BlackOS artwork from the black hole render and the RC Rocket font.

usage: make_art.py <render.png> <font.otf> <includes.chroot dir>
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

render, font_path, root = sys.argv[1], sys.argv[2], sys.argv[3]
here = os.path.dirname(os.path.abspath(__file__))


def out(rel):
    p = os.path.join(root, rel.lstrip("/"))
    os.makedirs(os.path.dirname(p), exist_ok=True)
    return p


bg = Image.open(render).convert("RGB")
W, H = bg.size
cx, cy = W // 2, H // 2
r = int(340 * W / 3840)  # disc + glowing rim, scaled to the render size

# round logo cut from the center of the render
logo = bg.crop((cx - r, cy - r, cx + r, cy + r)).convert("RGBA")
mask = Image.new("L", logo.size, 0)
ImageDraw.Draw(mask).ellipse((0, 0, 2 * r - 1, 2 * r - 1), fill=255)
logo.putalpha(mask)

bg.save(out("/usr/share/blackos/wallpaper.png"))
logo.resize((512, 512), Image.LANCZOS).save(out("/usr/share/blackos/logo.png"))
for s in (512, 256, 128, 64, 48, 32, 24, 16):
    logo.resize((s, s), Image.LANCZOS).save(out("/usr/share/icons/hicolor/%dx%d/apps/blackos.png" % (s, s)))
logo.resize((256, 256), Image.LANCZOS).save(out("/usr/share/pixmaps/blackos.png"))

# boot splash (Plymouth): logo pulsing on black
T = "/usr/share/plymouth/themes/blackos/"
logo.resize((280, 280), Image.LANCZOS).save(out(T + "logo.png"))
open(out(T + "blackos.plymouth"), "w").write(
    "[Plymouth Theme]\nName=BlackOS\nDescription=BlackOS boot splash\nModuleName=script\n\n"
    "[script]\nImageDir=" + T + "\nScriptFile=" + T + "blackos.script\n")
open(out(T + "blackos.script"), "w").write(open(os.path.join(here, "blackos.script")).read())


def font(px):
    try:
        return ImageFont.truetype(font_path, px)
    except Exception:
        return ImageFont.load_default()


def slide(w, h, title, sub):
    s = max(w / W, h / H)
    im = bg.resize((int(W * s) + 1, int(H * s) + 1), Image.LANCZOS)
    left, top = (im.width - w) // 2, (im.height - h) // 2
    im = im.crop((left, top, left + w, top + h)).convert("RGBA")
    im = Image.alpha_composite(im, Image.new("RGBA", im.size, (0, 0, 0, 110)))
    d = ImageDraw.Draw(im)
    d.text((w / 2, h * 0.16), title, font=font(int(h * 0.11)), fill="white", anchor="mm")
    if sub:
        d.text((w / 2, h * 0.86), sub, font=font(int(h * 0.05)), fill=(225, 205, 255), anchor="mm")
    return im.convert("RGB")


# installer (Calamares) branding
B = "/etc/calamares/branding/blackos/"
logo.resize((128, 128), Image.LANCZOS).save(out(B + "logo.png"))
logo.resize((64, 64), Image.LANCZOS).save(out(B + "icon.png"))
slide(800, 450, "BlackOS", "").save(out(B + "welcome.png"))
slides = [
    ("Welcome to BlackOS", "Your desktop is a black hole."),
    ("Click the black hole", "It opens your menu: apps, search, Wi-Fi, volume and power."),
    ("Everything orbits", "Apps, files and open windows circle the black hole."),
    ("Drag it in", "Drop any file or app on the black hole to add it to the orbit."),
    ("Right-click an orbit", "Open, minimize, remove or uninstall."),
    ("Almost there", "BlackOS is installing."),
    ("Created by Caiden", "Thanks for trying BlackOS."),
]
for i, (t, s) in enumerate(slides, 1):
    slide(800, 450, t, s).save(out(B + "slide%d.png" % i))
for name in ("branding.desc", "show.qml"):
    open(out(B + name), "w").write(open(os.path.join(here, name)).read())
print("artwork: ok (%d slides)" % len(slides))
