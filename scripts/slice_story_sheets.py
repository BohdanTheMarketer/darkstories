#!/usr/bin/env python3
"""Cut generated story sheets into per-story image sets.

Each sheet is a grid of story pictures: 4 columns x 5 rows = 20, each cell centre-cropped to 1.75:1.
The sheet's aspect ratio is read from the file: a 3:2 sheet trims about 7% of each cell's width, a 16:9
sheet about 21%; the script prints the trim and warns above 10%. Stories are taken in the order of
content/stories/*.json (file order, then order inside each file), 20 per sheet, so sheet 1 covers stories
1-20, sheet 2 covers 21-40 and so on. Each cell becomes Danetka/Assets.xcassets/Story-<category>-<NN>.imageset,
which StoryArt picks up automatically.

    python3 scripts/slice_story_sheets.py --cols 4 --rows 5 sheet1.png sheet2.png ...
    python3 scripts/slice_story_sheets.py --cols 4 --rows 5 --start 41 sheet3.png   # only sheet 3

--inset trims a few pixels from each cell edge to drop gutters between pictures. --dry-run lists the mapping.

UI sheets: pass --names with one asset name per cell (row by row) and --aspect 0 to keep cells as they are:
    python3 scripts/slice_story_sheets.py --cols 5 --rows 5 --aspect 0 --png --names icons.txt icons.png
"""
import argparse
import json
import pathlib

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
STORIES = ROOT / "content" / "stories"
ASSETS = ROOT / "Danetka" / "Assets.xcassets"
SLUGS = {
    "classic": "classic", "dark": "dark", "funny": "funny", "logic": "logic", "mystery": "mystery",
    "science": "science", "crime": "crime", "everyday": "everyday", "premium": "premium",
}


def story_order():
    order = []
    for path in sorted(STORIES.glob("*.json")):
        slug = SLUGS[path.stem.split("_", 1)[1]]
        for story in json.loads(path.read_text()):
            order.append((slug, story["index"], story["title"]))
    return order


def crop_to_aspect(image, aspect):
    """Centre-crop to width:height = aspect (a 3:2 sheet in a 4x5 grid gives 1.875:1 cells)."""
    w, h = image.size
    if w / h > aspect:
        new_w = round(h * aspect)
        left = (w - new_w) // 2
        return image.crop((left, 0, left + new_w, h))
    new_h = round(w / aspect)
    top = (h - new_h) // 2
    return image.crop((0, top, w, top + new_h))


def key_background(image, rgb, near=18, far=60):
    """Make pixels close to a flat background colour transparent, with a soft ramp so glows fade out."""
    rgba = image.convert("RGBA")
    px = rgba.load()
    for y in range(rgba.height):
        for x in range(rgba.width):
            r, g, b, a = px[x, y]
            d = ((r - rgb[0]) ** 2 + (g - rgb[1]) ** 2 + (b - rgb[2]) ** 2) ** 0.5
            if d <= near:
                px[x, y] = (r, g, b, 0)
            elif d < far:
                px[x, y] = (r, g, b, round(a * (d - near) / (far - near)))
    return rgba


def write_imageset(name, image, png=False):
    folder = ASSETS / f"{name}.imageset"
    folder.mkdir(exist_ok=True)
    for old in folder.glob(f"{name}.*"):
        old.unlink()
    if png:
        filename = f"{name}.png"
        image.save(folder / filename, optimize=True)
    else:
        filename = f"{name}.jpg"
        image.convert("RGB").save(folder / filename, quality=88, optimize=True)
    contents = {"images": [{"filename": filename, "idiom": "universal"}], "info": {"author": "xcode", "version": 1}}
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheets", nargs="+")
    ap.add_argument("--cols", type=int, required=True)
    ap.add_argument("--rows", type=int, required=True)
    ap.add_argument("--start", type=int, default=1, help="1-based story number of the first cell of the first sheet")
    ap.add_argument("--inset", type=int, default=0, help="pixels trimmed from each cell edge")
    ap.add_argument("--aspect", type=float, default=1.75,
                    help="width:height each cell is centre-cropped to (1.75 fits the 206 pt story card); 0 keeps the cell as is")
    ap.add_argument("--max-width", type=int, default=1200, help="cells wider than this are scaled down")
    ap.add_argument("--names", help="text file with one asset name per line, used instead of the story order "
                                    "(for UI sheets: category covers, icons, illustrations, backgrounds)")
    ap.add_argument("--png", action="store_true", help="save cells as PNG (keeps transparency, e.g. for icons)")
    ap.add_argument("--crop", help="L,T,R,B pixels to cut off the sheet's outer border before splitting")
    ap.add_argument("--key-bg", help="R,G,B of a flat background to make transparent (soft edge; implies --png)")
    ap.add_argument("--dry-run", action="store_true")
    args = ap.parse_args()

    if args.names:
        names = [ln.strip() for ln in pathlib.Path(args.names).read_text().splitlines() if ln.strip()]
        order = [(None, n, n) for n in names]
    else:
        order = story_order()
    pos = args.start - 1
    for sheet_path in args.sheets:
        sheet = Image.open(sheet_path)
        if args.crop:
            l, t, r_, b = (int(v) for v in args.crop.split(","))
            sheet = sheet.crop((l, t, sheet.width - r_, sheet.height - b))
        cw, ch = sheet.width / args.cols, sheet.height / args.rows
        cell_aspect = cw / ch
        print(f"{pathlib.Path(sheet_path).name}: {sheet.width}x{sheet.height} "
              f"(sheet {sheet.width / sheet.height:.3f}:1, cell {cell_aspect:.3f}:1)")
        if args.aspect:
            if cell_aspect > args.aspect:
                cut = 1 - args.aspect / cell_aspect
                side = "width"
            else:
                cut = 1 - cell_aspect / args.aspect
                side = "height"
            print(f"  centre crop to {args.aspect}:1 trims {cut:.0%} of each cell's {side} ({cut / 2:.0%} per edge)")
            if cut > 0.10:
                print("  WARNING: that is more than 10%; subjects near the cell edges may be cut off")
        for r in range(args.rows):
            for c in range(args.cols):
                if pos >= len(order):
                    return
                slug, index, title = order[pos]
                name = index if slug is None else f"Story-{slug}-{index:02d}"
                print(f"{pos + 1:3d}  {pathlib.Path(sheet_path).name} r{r + 1}c{c + 1} -> {name}  ({title})")
                if not args.dry_run:
                    box = (round(c * cw) + args.inset, round(r * ch) + args.inset,
                           round((c + 1) * cw) - args.inset, round((r + 1) * ch) - args.inset)
                    cell = sheet.crop(box)
                    if args.aspect:
                        cell = crop_to_aspect(cell, args.aspect)
                    if cell.width > args.max_width:
                        cell = cell.resize((args.max_width, round(cell.height * args.max_width / cell.width)), Image.LANCZOS)
                    if args.key_bg:
                        cell = key_background(cell, tuple(int(v) for v in args.key_bg.split(",")))
                    write_imageset(name, cell, png=args.png or bool(args.key_bg))
                pos += 1


if __name__ == "__main__":
    main()
