"""Build README screenshot assets from the app screens on the landing page.

The sources are rendered from the Flutter code with sample data. The empty strip
for the status bar is cut off, then each shot is downscaled.

Run: uv run --with pillow python tool/readme_screens.py
"""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "landing" / "public" / "img" / "layar" / "en"
OUT = ROOT / "docs" / "assets" / "screens"

CROP_TOP = 40
TARGET_WIDTH = 460

SHOTS = {
    "home": "home-terang",
    "habits": "habits-terang",
    "pomodoro": "fokus-terang",
    "money": "uang-terang",
    "stats": "statistik-terang",
}


def build() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, screen in SHOTS.items():
        # The file name ends with the app version, for example home-terang-271.webp.
        source = max(SRC.glob(f"{screen}-*.webp"), default=None)
        if source is None:
            raise SystemExit(f"missing source: {SRC / screen}")

        image = Image.open(source).convert("RGB")
        width, height = image.size
        cropped = image.crop((0, CROP_TOP, width, height))

        scale = TARGET_WIDTH / cropped.size[0]
        resized = cropped.resize(
            (TARGET_WIDTH, round(cropped.size[1] * scale)), Image.LANCZOS
        )

        target = OUT / f"{name}.webp"
        resized.save(target, format="WEBP", quality=82, method=6)
        print(
            f"{target.name}: {source.name} {image.size} -> "
            f"{resized.size} {target.stat().st_size // 1024} KB"
        )


if __name__ == "__main__":
    build()
