"""Generate sprites for Stack Blocks (pastel_kawaii theme)."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

# Pastel Kawaii palette
PRIMARY = (255, 183, 197, 255)
SECONDARY = (168, 218, 220, 255)
ACCENT = (244, 162, 97, 255)
TEXT = (92, 55, 76, 255)
BG_ALT = (255, 224, 233, 255)


def rounded_block(filename, w, h, top_color, bottom_color, radius=14):
    pad = 16
    canvas = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))

    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [pad + 2, pad + 8, pad + w - 2, pad + h + 6],
        radius=radius,
        fill=(60, 30, 50, 110),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(7))
    canvas.alpha_composite(shadow)

    block = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    bd = ImageDraw.Draw(block)
    for y in range(h):
        t = y / max(h - 1, 1)
        r = int(top_color[0] * (1 - t) + bottom_color[0] * t)
        g = int(top_color[1] * (1 - t) + bottom_color[1] * t)
        b = int(top_color[2] * (1 - t) + bottom_color[2] * t)
        bd.line([(0, y), (w, y)], fill=(r, g, b, 255))

    mask = Image.new("L", (w, h), 0)
    md = ImageDraw.Draw(mask)
    md.rounded_rectangle([0, 0, w, h], radius=radius, fill=255)

    block.putalpha(mask)

    highlight = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    hd = ImageDraw.Draw(highlight)
    hd.rounded_rectangle(
        [6, 4, w - 6, h // 2 - 2],
        radius=radius - 6,
        fill=(255, 255, 255, 70),
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(3))
    block.alpha_composite(highlight)

    od = ImageDraw.Draw(block)
    od.rounded_rectangle([0, 0, w - 1, h - 1], radius=radius, outline=(255, 255, 255, 130), width=2)

    canvas.paste(block, (pad, pad), block)
    canvas.save(OUT / filename)
    print(f"wrote {OUT / filename} ({canvas.size})")


def mascot_block(filename):
    # A cute kawaii block stack mascot for Home/Splash hero
    size = 280
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))

    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.ellipse([60, 230, 220, 270], fill=(60, 30, 50, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(8))
    canvas.alpha_composite(shadow)

    # Stack of 3 kawaii blocks
    block_specs = [
        (40, 170, 240, 220, PRIMARY, BG_ALT),
        (55, 120, 225, 170, SECONDARY, (200, 235, 240, 255)),
        (70, 70, 210, 120, ACCENT, (255, 200, 150, 255)),
    ]
    for (x0, y0, x1, y1, top, bot) in block_specs:
        w, h = x1 - x0, y1 - y0
        block = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        bd = ImageDraw.Draw(block)
        for y in range(h):
            t = y / max(h - 1, 1)
            r = int(top[0] * (1 - t) + bot[0] * t)
            g = int(top[1] * (1 - t) + bot[1] * t)
            b = int(top[2] * (1 - t) + bot[2] * t)
            bd.line([(0, y), (w, y)], fill=(r, g, b, 255))
        mask = Image.new("L", (w, h), 0)
        md = ImageDraw.Draw(mask)
        md.rounded_rectangle([0, 0, w, h], radius=14, fill=255)
        block.putalpha(mask)
        ImageDraw.Draw(block).rounded_rectangle(
            [0, 0, w - 1, h - 1], radius=14, outline=(255, 255, 255, 150), width=2
        )
        canvas.alpha_composite(block, (x0, y0))

    # Kawaii face on top block
    fd = ImageDraw.Draw(canvas)
    fd.ellipse([110, 88, 124, 102], fill=TEXT)
    fd.ellipse([156, 88, 170, 102], fill=TEXT)
    fd.ellipse([114, 92, 119, 97], fill=(255, 255, 255, 255))
    fd.ellipse([160, 92, 165, 97], fill=(255, 255, 255, 255))
    fd.ellipse([100, 100, 116, 110], fill=(255, 130, 150, 180))
    fd.ellipse([164, 100, 180, 110], fill=(255, 130, 150, 180))
    fd.arc([130, 100, 150, 112], start=0, end=180, fill=TEXT, width=3)

    canvas.save(OUT / filename)
    print(f"wrote {OUT / filename} ({canvas.size})")


def background_pattern(filename):
    w, h = 800, 1200
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    # Soft scattered dots
    import random
    random.seed(42)
    for _ in range(60):
        x = random.randint(0, w)
        y = random.randint(0, h)
        r = random.randint(8, 22)
        col = random.choice([
            (255, 200, 215, 60),
            (200, 235, 240, 60),
            (255, 220, 180, 60),
        ])
        d.ellipse([x - r, y - r, x + r, y + r], fill=col)
    canvas = canvas.filter(ImageFilter.GaussianBlur(2))
    canvas.save(OUT / filename)
    print(f"wrote {OUT / filename} ({canvas.size})")


if __name__ == "__main__":
    rounded_block("block.png", 200, 60, PRIMARY, BG_ALT)
    rounded_block("block_secondary.png", 200, 60, SECONDARY, (200, 235, 240, 255))
    rounded_block("block_accent.png", 200, 60, ACCENT, (255, 220, 180, 255))
    mascot_block("mascot.png")
    background_pattern("bg_pattern.png")
