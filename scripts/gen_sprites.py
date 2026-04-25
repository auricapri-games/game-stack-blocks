"""Generate sprites for Stack Blocks (pastel_kawaii palette).

Output: assets/sprites/*.png
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)


# Palette (lib/ds/app_colors.dart — pastel_kawaii)
PRIMARY = (255, 183, 197)        # #FFB7C5 pink
SECONDARY = (168, 218, 220)      # #A8DADC mint
BACKGROUND = (255, 245, 247)     # #FFF5F7
BACKGROUND_ALT = (255, 224, 233) # #FFE0E9
TEXT = (92, 55, 76)              # #5C374C
ACCENT = (244, 162, 97)          # #F4A261 peach


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def with_alpha(rgb, a=255):
    return rgb + (a,)


def draw_rounded_block(top_color, bot_color, w=200, h=60, radius=14, shadow=True):
    """Rounded rect with vertical gradient, soft shadow, glossy highlight."""
    pad = 16 if shadow else 4
    iw, ih = w + pad * 2, h + pad * 2
    img = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))

    if shadow:
        sh = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh)
        sd.rounded_rectangle(
            [pad + 2, pad + 8, pad + w - 2, pad + h + 2],
            radius=radius,
            fill=(0, 0, 0, 90),
        )
        sh = sh.filter(ImageFilter.GaussianBlur(8))
        img = Image.alpha_composite(img, sh)

    # gradient body
    body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(body)
    for y in range(h):
        t = y / max(1, h - 1)
        bd.line([(0, y), (w, y)], fill=with_alpha(lerp(top_color, bot_color, t)))

    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, w, h], radius=radius, fill=255)
    body.putalpha(mask)

    # subtle top highlight (reduced alpha)
    gloss = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    gd = ImageDraw.Draw(gloss)
    gh = int(h * 0.50)
    for y in range(gh):
        t = y / max(1, gh - 1)
        alpha = int((1 - t) * 55)
        gd.line([(0, y), (w, y)], fill=(255, 255, 255, alpha))
    gmask = Image.new("L", (w, h), 0)
    gmd = ImageDraw.Draw(gmask)
    gmd.rounded_rectangle([0, 0, w, gh + 2], radius=radius, fill=255)
    # combine round-corner mask with the gradient alpha already in gloss
    existing = gloss.split()[3]
    combined = Image.eval(gmask, lambda v: v).point(lambda v: 1 if v > 0 else 0)
    final_alpha = Image.new("L", (w, h), 0)
    fa_pixels = final_alpha.load()
    e_pixels = existing.load()
    m_pixels = gmask.load()
    for yy in range(h):
        for xx in range(w):
            if m_pixels[xx, yy] > 0:
                fa_pixels[xx, yy] = e_pixels[xx, yy]
    gloss.putalpha(final_alpha)
    body = Image.alpha_composite(body, gloss)

    bord = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bdr = ImageDraw.Draw(bord)
    border_color = lerp(top_color, (60, 30, 50), 0.45)
    bdr.rounded_rectangle(
        [0, 0, w - 1, h - 1],
        radius=radius,
        outline=with_alpha(border_color, 180),
        width=2,
    )
    body = Image.alpha_composite(body, bord)

    img.paste(body, (pad, pad), body)
    return img


def gen_block(name, color_base, dark_blend=(60, 30, 50)):
    img = draw_rounded_block(
        top_color=lerp(color_base, (255, 255, 255), 0.25),
        bot_color=lerp(color_base, dark_blend, 0.25),
    )
    img.save(OUT / name)
    print(f"Wrote {OUT/name}")


def gen_mascot():
    size = 320
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    # ground shadow
    sh = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.ellipse([60, size - 60, size - 60, size - 20], fill=(0, 0, 0, 110))
    sh = sh.filter(ImageFilter.GaussianBlur(10))
    img = Image.alpha_composite(img, sh)

    body = draw_rounded_block(
        top_color=lerp(PRIMARY, (255, 255, 255), 0.30),
        bot_color=lerp(PRIMARY, (200, 100, 130), 0.30),
        w=220,
        h=220,
        radius=46,
        shadow=False,
    )
    bx, by = (size - body.width) // 2, (size - body.height) // 2 - 20
    img.paste(body, (bx, by), body)

    # cheeks (soft blur)
    cheek = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cd = ImageDraw.Draw(cheek)
    cy = by + 130
    cd.ellipse([bx + 36, cy, bx + 80, cy + 30], fill=(255, 150, 170, 200))
    cd.ellipse([bx + 168, cy, bx + 212, cy + 30], fill=(255, 150, 170, 200))
    cheek = cheek.filter(ImageFilter.GaussianBlur(3))
    img = Image.alpha_composite(img, cheek)

    eye = ImageDraw.Draw(img)
    ey = by + 90
    eye.ellipse([bx + 60, ey, bx + 96, ey + 40], fill=(60, 30, 50, 255))
    eye.ellipse([bx + 152, ey, bx + 188, ey + 40], fill=(60, 30, 50, 255))
    eye.ellipse([bx + 78, ey + 6, bx + 90, ey + 18], fill=(255, 255, 255, 255))
    eye.ellipse([bx + 170, ey + 6, bx + 182, ey + 18], fill=(255, 255, 255, 255))
    eye.arc(
        [bx + 90, by + 140, bx + 158, by + 180],
        start=10,
        end=170,
        fill=(60, 30, 50, 255),
        width=6,
    )

    img.save(OUT / "mascot.png")
    print(f"Wrote {OUT/'mascot.png'}")


def gen_star():
    size = 140
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size / 2, size / 2
    outer, inner = 60, 28
    pts = []
    for i in range(10):
        r = outer if i % 2 == 0 else inner
        theta = -math.pi / 2 + i * math.pi / 5
        pts.append((cx + r * math.cos(theta), cy + r * math.sin(theta)))

    sh = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.polygon([(p[0] + 2, p[1] + 5) for p in pts], fill=(0, 0, 0, 110))
    sh = sh.filter(ImageFilter.GaussianBlur(5))
    img = Image.alpha_composite(img, sh)

    d = ImageDraw.Draw(img)
    d.polygon(pts, fill=(255, 215, 110, 255), outline=(180, 130, 40, 255))
    inner_pts = [(cx + (p[0] - cx) * 0.55, cy + (p[1] - cy) * 0.55) for p in pts[:5]]
    d.polygon(inner_pts, fill=(255, 245, 200, 220))
    img.save(OUT / "star.png")
    print(f"Wrote {OUT/'star.png'}")


if __name__ == "__main__":
    gen_block("block.png", PRIMARY)
    gen_block("block_mint.png", SECONDARY, dark_blend=(40, 110, 110))
    gen_block("block_peach.png", ACCENT, dark_blend=(160, 80, 30))
    gen_block("block_lilac.png", (200, 180, 230), dark_blend=(90, 60, 130))
    gen_mascot()
    gen_star()
    print("done")
