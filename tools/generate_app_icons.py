from pathlib import Path

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
SCALE = 4
SIZE = 1024
PIXELS = SIZE * SCALE
TERRACOTTA = "#A04726"
CREAM = "#FFF8F0"
PEACH = "#F2C6A8"


def box(values):
    return tuple(round(value * SCALE) for value in values)


def make_icon():
    image = Image.new("RGB", (PIXELS, PIXELS), TERRACOTTA)
    draw = ImageDraw.Draw(image)

    # A simple plate ring with fork and spoon, using the app's terracotta palette.
    draw.ellipse(box((190, 190, 834, 834)), fill=CREAM)
    draw.ellipse(box((242, 242, 782, 782)), fill=TERRACOTTA)

    # Fork prongs and handle.
    for x in (348, 382, 416, 450):
        draw.rounded_rectangle(box((x, 318, x + 17, 492)), radius=8 * SCALE, fill=CREAM)
    draw.rounded_rectangle(box((384, 452, 432, 720)), radius=22 * SCALE, fill=CREAM)
    draw.rounded_rectangle(box((365, 454, 451, 505)), radius=18 * SCALE, fill=CREAM)

    # Spoon bowl and handle.
    draw.ellipse(box((570, 310, 680, 492)), fill=CREAM)
    draw.rounded_rectangle(box((601, 454, 649, 720)), radius=22 * SCALE, fill=CREAM)
    draw.rounded_rectangle(box((602, 452, 648, 505)), radius=18 * SCALE, fill=CREAM)

    # A small warm highlight under the plate adds contrast at launcher sizes.
    draw.rounded_rectangle(box((430, 770, 594, 790)), radius=10 * SCALE, fill=PEACH)
    return image.resize((SIZE, SIZE), Image.Resampling.LANCZOS)


def save_icon(image, path, size):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.Resampling.LANCZOS).save(path, format="PNG", optimize=True)


def main():
    master = make_icon()
    save_icon(master, ROOT / "app/assets/branding/campuseats_app_icon.png", SIZE)

    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android_sizes.items():
        save_icon(master, ROOT / f"app/android/app/src/main/res/{folder}/ic_launcher.png", size)

    ios_sizes = {
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    ios_directory = ROOT / "app/ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for filename, size in ios_sizes.items():
        save_icon(master, ios_directory / filename, size)


if __name__ == "__main__":
    main()
