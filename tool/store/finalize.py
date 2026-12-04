"""Flattens the rendered store art into Google Play's formats.

Usage (from quran_app/, after the store_assets_test render):
    python tool/store/finalize.py

Writes store/play/: 24-bit PNGs with no alpha channel, as Play requires.
- phone-1.png ... phone-8.png: 1080 x 1920 screenshots.
- feature-graphic.png: 1024 x 500 (rendered at 2x, then downscaled).
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'store'
OUT = SOURCE / 'play'


def flatten(image):
    """Drops the alpha channel onto an opaque background."""
    image = image.convert('RGBA')
    base = Image.new('RGB', image.size, (31, 102, 80))
    base.paste(image, mask=image.split()[3])
    return base


def main():
    OUT.mkdir(exist_ok=True)
    shots = sorted((SOURCE / 'screenshots').glob('*.png'))
    for i, path in enumerate(shots, start=1):
        image = flatten(Image.open(path))
        assert image.size == (1080, 1920), (path, image.size)
        image.save(OUT / f'phone-{i}.png', optimize=True)
    feature = flatten(Image.open(SOURCE / 'feature_graphic_2x.png'))
    feature = feature.resize((1024, 500), Image.LANCZOS)
    feature.save(OUT / 'feature-graphic.png', optimize=True)
    for path in sorted(OUT.glob('*.png')):
        image = Image.open(path)
        print(f'{path.name}: {image.size[0]}x{image.size[1]} {image.mode} '
              f'{path.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main()
