#!/usr/bin/env python3
from __future__ import annotations

from collections import deque
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


CANVAS = 1024
OHOS_ROOT = Path(__file__).resolve().parents[1]
SOURCE = OHOS_ROOT / "design" / "shuerte_icon_imagegen_source.png"
MEDIA_DIRS = [
    OHOS_ROOT / "AppScope" / "resources" / "base" / "media",
    OHOS_ROOT / "entry" / "src" / "main" / "resources" / "base" / "media",
]


def blend(a: tuple[int, int, int], b: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def crop_square(image: Image.Image) -> Image.Image:
    width, height = image.size
    side = min(width, height)
    left = (width - side) // 2
    top = (height - side) // 2
    return image.crop((left, top, left + side, top + side))


def is_edge_backdrop(pixel: tuple[int, int, int]) -> bool:
    red, green, blue = pixel
    return max(pixel) <= 46 and (red + green + blue) <= 92


def make_edge_backdrop_mask(image: Image.Image) -> Image.Image:
    width, height = image.size
    pixels = image.load()
    mask = Image.new("L", image.size, 0)
    mask_pixels = mask.load()
    queue: deque[tuple[int, int]] = deque()

    def add(x: int, y: int) -> None:
        if mask_pixels[x, y] == 0 and is_edge_backdrop(pixels[x, y]):
            mask_pixels[x, y] = 255
            queue.append((x, y))

    for x in range(width):
        add(x, 0)
        add(x, height - 1)
    for y in range(height):
        add(0, y)
        add(width - 1, y)

    while queue:
        x, y = queue.popleft()
        if x > 0:
            add(x - 1, y)
        if x < width - 1:
            add(x + 1, y)
        if y > 0:
            add(x, y - 1)
        if y < height - 1:
            add(x, y + 1)

    return mask.filter(ImageFilter.GaussianBlur(2.2))


def make_premium_background(size: tuple[int, int]) -> Image.Image:
    width, height = size
    teal = (43, 184, 184)
    sapphire = (11, 78, 170)
    navy = (2, 27, 86)
    gold = (245, 200, 110)
    pearl = (207, 240, 237)
    coral = (232, 111, 104)

    image = Image.new("RGB", size)
    pixels = image.load()
    for y in range(height):
        vy = y / max(1, height - 1)
        for x in range(width):
            vx = x / max(1, width - 1)
            diagonal = min(1.0, max(0.0, vx * 0.55 + vy * 0.45))
            color = blend(teal, sapphire, diagonal)
            lower_depth = max(0.0, (vy - 0.55) / 0.45)
            color = blend(color, navy, lower_depth * 0.72)
            warm_corner = max(0.0, 1.0 - ((vx * 1.45) ** 2 + (vy * 1.35) ** 2) ** 0.5)
            color = blend(color, gold, warm_corner * 0.38)
            pixels[x, y] = color

    glow = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(glow)
    draw.ellipse((-width * 0.22, -height * 0.22, width * 0.52, height * 0.43), fill=gold + (82,))
    draw.ellipse((width * 0.58, height * 0.04, width * 1.18, height * 0.70), fill=pearl + (54,))
    draw.ellipse((-width * 0.20, height * 0.56, width * 0.28, height * 1.08), fill=coral + (44,))
    draw.ellipse((width * 0.64, height * 0.68, width * 1.10, height * 1.12), fill=(35, 221, 211, 54))
    glow = glow.filter(ImageFilter.GaussianBlur(round(width * 0.045)))
    return Image.alpha_composite(image.convert("RGBA"), glow).convert("RGB")


def prepare_layers() -> tuple[Image.Image, Image.Image, Image.Image, Image.Image]:
    source = crop_square(Image.open(SOURCE).convert("RGB"))
    backdrop_mask = make_edge_backdrop_mask(source)
    background_full = make_premium_background(source.size)

    foreground_full = source.convert("RGBA")
    foreground_alpha = backdrop_mask.point(lambda value: max(0, 255 - value))
    foreground_full.putalpha(foreground_alpha)

    background = background_full.resize((CANVAS, CANVAS), Image.Resampling.LANCZOS)
    foreground = foreground_full.resize((CANVAS, CANVAS), Image.Resampling.LANCZOS)
    composite = Image.alpha_composite(background.convert("RGBA"), foreground)
    small_icon = composite.resize((216, 216), Image.Resampling.LANCZOS).convert("RGB")
    splash_logo = foreground_full.resize((512, 512), Image.Resampling.LANCZOS)
    return background.convert("RGB"), foreground, small_icon, splash_logo


def write_outputs() -> None:
    if not SOURCE.exists():
        raise FileNotFoundError(f"Missing ImageGen source: {SOURCE}")

    background, foreground, small_icon, splash_logo = prepare_layers()
    for media_dir in MEDIA_DIRS:
        media_dir.mkdir(parents=True, exist_ok=True)
        background.save(media_dir / "background.png", optimize=True)
        foreground.save(media_dir / "foreground.png", optimize=True)
        splash_logo.save(media_dir / "splash_logo.png", optimize=True)

    small_icon.save(MEDIA_DIRS[0] / "app_icon.png", optimize=True)
    small_icon.save(MEDIA_DIRS[1] / "icon.png", optimize=True)


if __name__ == "__main__":
    write_outputs()
