"""Bake visually distinct Kenney-derived assets into the project's texture contracts."""
from __future__ import annotations

import argparse
import hashlib
import json
import math
import random
import re
import shutil
from collections import Counter
from functools import lru_cache
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageOps

NEAREST = Image.Resampling.NEAREST
CLEAR = (0, 0, 0, 0)
INK = "#182337"
TEAL = "#68c1b3"
LIGHT = "#f3d59e"


def random_for(key: str) -> random.Random:
    return random.Random(int.from_bytes(hashlib.sha256(key.encode()).digest()[:8], "little"))


def canvas(size: tuple[int, int]) -> Image.Image:
    return Image.new("RGBA", size, CLEAR)


def paste(target: Image.Image, art: Image.Image, xy: tuple[int, int]) -> None:
    target.alpha_composite(art, xy)


def content(art: Image.Image) -> Image.Image:
    box = art.getbbox()
    return art.crop(box) if box else art


def fit(art: Image.Image, size: tuple[int, int], bottom: bool = False,
        bounds: tuple[int, int] | None = None) -> Image.Image:
    w, h = size
    avail = size if bounds is None else bounds
    art = ImageOps.contain(content(art), avail, NEAREST)
    out = canvas(size)
    paste(out, art, ((w - art.width) // 2, h - art.height if bottom else (h - art.height) // 2))
    return out


def colorize(art: Image.Image, lo: str, hi: str) -> Image.Image:
    rgba = art.convert("RGBA")
    out = ImageOps.colorize(ImageOps.grayscale(rgba), lo, hi).convert("RGBA")
    out.putalpha(rgba.getchannel("A"))
    return out


def magic_orb(name: str) -> Image.Image:
    art = canvas((16, 16))
    d = ImageDraw.Draw(art)
    glow = {"2": "#bb9bef", "3": "#f5bb76"}.get(name.rsplit("_", 1)[-1], "#85e5f1")
    d.ellipse((2, 1, 13, 12), fill="#3b5387", outline=INK)
    d.arc((3, 2, 12, 11), 195, 335, fill=glow, width=2)
    d.line((7, 4, 7, 9), fill=glow)
    d.line((5, 6, 9, 6), fill="#f1f8f1")
    d.line((5, 13, 10, 13), fill="#c8a475")
    d.line((3, 14, 12, 14), fill="#89654e")
    return art


class Packs:
    def __init__(self, root: Path):
        self.root = root

    @lru_cache(maxsize=None)
    def png(self, pack: str, rel: str) -> Image.Image:
        with Image.open(self.root / pack / rel) as im:
            return im.convert("RGBA")

    @lru_cache(maxsize=None)
    def tile(self, pack: str, index: int) -> Image.Image:
        return self.png("tiny-" + pack, f"Tiles/tile_{index:04}.png")

    @lru_cache(maxsize=None)
    def sheet(self, pack: str, x: int, y: int) -> Image.Image:
        paths = {
            "rpg": ("roguelike-rpg-pack", "Spritesheet/roguelikeSheet_transparent.png"),
            "character": ("roguelike-characters", "Spritesheet/roguelikeChar_transparent.png"),
            "indoors": ("roguelike-indoors", "Tilesheets/roguelikeIndoor_transparent.png"),
        }
        source = self.png(*paths[pack])
        return source.crop((x * 17, y * 17, x * 17 + 16, y * 17 + 16))

    def symbol(self, name: str) -> Image.Image:
        return self.png("game-icons", f"PNG/White/1x/{name}.png")


# Four pairs for ground, secondary ground, walls and recesses.
PALETTES = {
    "meadow": (("#263d39", "#6a8961"), ("#4e4439", "#aa8766"), ("#162c31", "#66886a"), ("#203c40", "#4c7b83")),
    "waste": (("#3a3a37", "#847653"), ("#503932", "#b17c51"), ("#222b2f", "#72635d"), ("#302631", "#645b78")),
    "crypt": (("#263447", "#637890"), ("#3c4055", "#82778b"), ("#111c2d", "#637c90"), ("#202c46", "#485b7f")),
    "canal": (("#263d44", "#6d8785"), ("#455358", "#939684"), ("#18344b", "#5299a5"), ("#173c51", "#60aeb4")),
    "flatwater": (("#263d44", "#6d8785"), ("#495458", "#a0926a"), ("#15364e", "#4d96a7"), ("#173c51", "#60aeb4")),
    "snow": (("#405b76", "#accbd6"), ("#596b7a", "#c2cfd5"), ("#29435c", "#89b6c5"), ("#15415d", "#6db3d6")),
    "ember": (("#472d33", "#947360"), ("#54333e", "#ac7968"), ("#36182b", "#dd733e"), ("#541f31", "#f79046")),
    "void": (("#28283f", "#635e87"), ("#41354e", "#907498"), ("#161833", "#6b5c91"), ("#242048", "#7468ba")),
    "plague": (("#263a35", "#68845a"), ("#354748", "#a2a171"), ("#102924", "#4f7858"), ("#1f3e38", "#79ab68")),
}


def biome(name: str) -> str:
    if name in {"ice_lake", "hearth", "snowline", "icefall", "frozenriver", "frozenlake", "snow_line",
                "snowhollow", "wolfroad", "icecave", "windgap", "kilnslope", "shelter", "nighttavern"}:
        return "snow"
    if any(x in name for x in ("abyss", "void", "sacrifice", "echo")):
        return "void"
    if any(x in name for x in ("foundry", "scorched", "furnace", "fire")):
        return "ember"
    if "plague" in name or "marsh" in name:
        return "plague"
    if name in {"saltpans", "mud_flats", "seabed", "reef", "lowcanal", "causeway", "basin"}:
        return "flatwater"
    if any(x in name for x in ("water", "canal", "harbor", "duanqiao", "roofs", "fish", "bell", "wreck", "sunken")):
        return "canal"
    if any(x in name for x in ("crypt", "catac", "grave", "palace", "cloister", "mine", "monastery", "manor", "bone")):
        return "crypt"
    return "meadow" if name in {"town", "wangmen", "xuantie", "shared", "greystone"} else "waste"


class MapArt:
    def __init__(self, packs: Packs):
        self.packs = packs

    def tile_sources(self, name: str) -> tuple[list[Image.Image], list[Image.Image], Image.Image, Image.Image]:
        pack = self.packs
        k = biome(name)
        a, b, wall, low = PALETTES[k]
        if k in {"meadow", "waste", "plague"}:
            base = [pack.tile("town", i) for i in (0, 1, 0, 1, 0, 1)]
            secondary = [pack.tile("dungeon", i) for i in (48, 49, 50, 51, 49, 50)]
        elif k in {"canal", "flatwater"}:
            base = [pack.sheet("rpg", x, y) for x, y in ((6, 18), (6, 19), (7, 18), (7, 19), (8, 19), (7, 18))]
            secondary = [pack.tile("dungeon", i) for i in (48, 49, 51, 48, 49, 50)]
        else:
            base = [pack.tile("dungeon", i) for i in (0, 1, 12, 13, 24, 0)]
            secondary = [pack.tile("dungeon", i) for i in (48, 49, 50, 51, 49, 50)]
        water = k in {"canal", "flatwater", "snow"}
        cap = pack.tile("battle", 56) if water else pack.tile("dungeon", 39)
        recess = pack.tile("battle", 56) if water else pack.tile("dungeon", 24)
        return ([self.base_tile(t, a) for t in base], [self.base_tile(t, b) for t in secondary],
                self.base_tile(cap, wall), self.base_tile(recess, low))

    @staticmethod
    def base_tile(art: Image.Image, colors: tuple[str, str]) -> Image.Image:
        bg = Image.new("RGBA", (16, 16), colors[0])
        paste(bg, colorize(art, *colors), (0, 0))
        return bg

    @staticmethod
    def corners(mask: int, variant: int) -> Image.Image:
        # Screen order is top left, top right, bottom left, bottom right.
        weights = [(mask >> bit) & 1 for bit in range(4)]
        out = Image.new("L", (16, 16), 0)
        pix = out.load()
        for y in range(16):
            v = y / 15
            for x in range(16):
                u = x / 15
                level = ((1 - v) * ((1 - u) * weights[0] + u * weights[1]) +
                         v * ((1 - u) * weights[2] + u * weights[3]))
                bias = .025 * math.sin((x + 2 * variant) * 1.2) * math.sin(y * .8)
                pix[x, y] = 255 if level + bias >= .5 else 0
        return out

    @lru_cache(maxsize=None)
    def atlas(self, name: str) -> Image.Image:
        a, b, wall, low = self.tile_sources(name)
        out = canvas((256, 512))
        def stamp(col: int, row: int, value: Image.Image):
            paste(out, value.resize((32, 32), NEAREST), (col * 32, row * 32))

        for col in range(8):
            stamp(col, 0, a[col % len(a)])
            stamp(col, 1, b[col % len(b)])
        for index in range(32):
            mask = self.corners(index % 16, index // 16)
            cross = Image.composite(b[(index // 16) % len(b)], a[index % len(a)], mask)
            stamp(index % 8, 2 + index // 8, cross)
            edge = wall.copy()
            edge.putalpha(mask)
            stamp(index % 8, 6 + index // 8, edge)
        theme = PALETTES[biome(name)]
        for col in range(8):
            stamp(col, 10, ImageEnhance.Brightness(wall).enhance(.94 + .025 * col))
            for row in (11, 12):
                face = self.base_tile(self.packs.tile("dungeon", 36 + min(col % 5, 4)), theme[2])
                face = ImageEnhance.Brightness(face).enhance(.79 if row == 11 else .62)
                d = ImageDraw.Draw(face)
                if col in (0, 6):
                    d.line((0, 0, 0, 15), fill=theme[2][0])
                if col in (5, 6):
                    d.line((15, 0, 15, 15), fill=theme[2][0])
                stamp(col, row, face)
            shadow = canvas((16, 16))
            d = ImageDraw.Draw(shadow)
            for y in range(7):
                d.line((1 if col in (0, 4) else 0, y, 14 if col in (3, 4) else 15, y),
                       fill=(10, 18, 26, 80 - 10 * y))
            stamp(col, 13, shadow)
        for mask in range(16):
            recess = low.copy()
            d = ImageDraw.Draw(recess)
            tint = theme[3][0]
            for bit, line in enumerate(((0, 0, 15, 0), (15, 0, 15, 15), (0, 15, 15, 15), (0, 0, 0, 15))):
                if not (mask & (1 << bit)):
                    d.line(line, fill=tint)
            stamp(mask % 8, 14 + mask // 8, recess)
        return out

    def preview(self, name: str, size: tuple[int, int]) -> Image.Image:
        out = Image.new("RGBA", size, "#182334")
        atlas = self.atlas(name)
        for i in range(128):
            row, col = divmod(i, 8)
            tile = atlas.crop((col * 32, row * 32, col * 32 + 32, row * 32 + 32))
            paste(out, tile, (20 + (i % 24) * 36, 20 + (i // 24) * 42))
        return out

    def arena(self, path: Path, size: tuple[int, int], original: Path) -> Image.Image:
        name = path.parent.name
        data = json.loads((original / path.parent / "map.json").read_text(encoding="utf-8"))
        w, h = size
        theme = PALETTES[biome(name)]
        a, b, wall, low = self.tile_sources(name)
        rng = random_for(name)
        src = low if path.name == "lava.png" else a[0]
        tile = src.resize((32, 32), NEAREST)
        field = canvas(size)
        if path.name == data.get("wall"):
            stone = wall.resize((32, 32), NEAREST)
            for y in range(0, h, 32):
                for x in range(0, w, 32):
                    paste(field, stone, (x, y))
            # Read the existing play boundary as data so the new shore art aligns with collision.
            mask = Image.new("L", size, 255)
            d = ImageDraw.Draw(mask)
            for i, loop in enumerate(data["shore"]):
                pts = list(zip(loop[::2], loop[1::2]))
                d.polygon(pts, fill=0 if i == 0 else 255)
            field.putalpha(mask)
            if data["shore"]:
                loop = data["shore"][0]
                pts = list(zip(loop[::2], loop[1::2]))
                draw = ImageDraw.Draw(field)
                draw.line(pts + [pts[0]], fill=theme[2][1], width=3)
            return field
        variants = [i.resize((32, 32), NEAREST) for i in a + b[:2]]
        for y in range(0, h, 32):
            for x in range(0, w, 32):
                paste(field, tile if path.name == "lava.png" else variants[rng.randrange(len(variants))], (x, y))
        return field

    def shade(self, size: tuple[int, int], name: str) -> Image.Image:
        rng = random_for(name + " shade")
        small = canvas((32, 32))
        # The renderer uses multiplicative blending. Neutral light texels
        # preserve the ground art and darker texels add gentle shade.
        values = (241, 247, 250, 253, 255, 255)
        light = [rng.choice(values) for _ in range(32 * 32)]
        small.putdata([(v, v, v, 255) for v in light])
        return small.resize(size, NEAREST)


class Objects:
    def __init__(self, packs: Packs):
        self.packs = packs

    def sprite(self, stem: str) -> Image.Image:
        pack = self.packs
        used = any(x in stem for x in ("used", "open", "freed", "broken"))
        mappings = [
            (r"tree|timber", "town", 4, 4),
            (r"reed|weed|grass|tuft|fern|vine", "town", 17, 17),
            (r"flowers|shell|coral", "town", 2, 2),
            (r"chest|stash|cache|loot|coffin|archive", "dungeon", 101, 102),
            (r"skull|corpse|dead|ribcage|remains|bone", "dungeon", 123, 123),
            (r"crate|cage|basket|cargo|grate|shelf", "dungeon", 73, 85),
            (r"pot|amphora|silt_jar|barrel|cauldron|vat", "town", 106, 106),
            (r"key", "town", 117, 117),
            (r"lantern|wall_torch|torch|brazier|candle|lamp", "town", 93, 93),
            (r"campfire|embers|furnace", "town", 9, 9),
            (r"sign|notice|marker", "town", 83, 83),
            (r"fountain|well|portal|soul|spring", "town", 103, 103),
            (r"damper|sluice|gate_wheel|wheel|winch|gear", "town", 96, 96),
            (r"gate|door|tunnel|burrow|hole", "town", 74, 78),
            (r"stair|ladder|step", "dungeon", 17, 17),
            (r"stele|tomb|monument|statue|pillar|column|totem", "dungeon", 19, 20),
            (r"flag|banner", "battle", 16, 17),
            (r"spike|thorns|spear", "dungeon", 125, 125),
            (r"anvil|rock|rubble|obsidian|ore|boulder|pebbles|salt", "town", 104, 104),
            (r"bell", "dungeon", 127, 127),
            (r"bench|desk|stand|table|lectern", "dungeon", 112, 112),
            (r"ice|frost|snow|glacier", "battle", 148, 148),
            (r"sword|arrow|axe|shield|helmet", "dungeon", 105, 105),
            (r"coins|gold|jewel|gem", "town", 93, 93),
            (r"water|puddle|bubble|fish|silt", "battle", 55, 55),
            (r"meat|food|fish_basket|bread", "town", 107, 107),
            (r"switch|plate|trap|rune|seal", "dungeon", 62, 60),
            (r"rescue|person|bound|villager|portrait", "dungeon", 98, 99),
        ]
        for expr, src, value, changed in mappings:
            if re.search(expr, stem):
                return pack.tile(src, changed if used else value)
        return pack.tile("dungeon", 85)

    def building(self, size: tuple[int, int], name: str) -> Image.Image:
        w, h = max(8, size[0] // 2), max(8, size[1] // 2)
        rng = random_for(name)
        out = canvas((w, h))
        d = ImageDraw.Draw(out)
        roof_colors = ("#86544d", "#407884", "#4c576f", "#a76c47")
        roof = roof_colors[rng.randrange(len(roof_colors))]
        base = h - 2
        ledge = max(4, h * 3 // 5)
        left = max(1, w // 10)
        right = w - 1 - left
        d.rectangle((left, ledge, right, base), fill="#8c7865", outline=INK, width=1)
        for x in range(left + 2, right, max(5, w // 9)):
            d.line((x, ledge, x, base), fill="#605c54")
        d.polygon([(0, ledge + 1), (w // 2, 1), (w - 1, ledge + 1)], fill=INK)
        d.polygon([(2, ledge - 1), (w // 2, 3), (w - 3, ledge - 1)], fill=roof)
        for y in range(7, ledge - 1, 3):
            edge = (w // 2) - round(y * (w / 2 - 2) / max(ledge, 1))
            d.line((edge, y, w - 1 - edge, y), fill="#374659")
        d.line((0, ledge, w - 1, ledge), fill="#d4ac78", width=1)
        door_w = max(2, w // 7)
        d.rectangle((w // 2 - door_w, base - max(3, (h - ledge) * 3 // 4), w // 2 + door_w, base), fill=INK)
        if w > 18:
            for x in (w // 4, w * 3 // 4):
                d.rectangle((x - 2, ledge + 3, x + 2, ledge + 7), fill=INK)
                d.rectangle((x - 1, ledge + 4, x + 1, ledge + 6), fill=LIGHT)
        if re.search(r"shop|alchemy|tavern|forge|tent", name):
            sign = fit(self.packs.tile("town", 83), (max(6, w // 5), max(6, w // 5)))
            paste(out, sign, (w - sign.width - 1, max(0, ledge - sign.height // 2)))
        return out.resize(size, NEAREST)

    @staticmethod
    def boat(size: tuple[int, int], st: str) -> Image.Image:
        w, h = max(8, size[0] // 2), max(5, size[1] // 2)
        out = canvas((w, h))
        d = ImageDraw.Draw(out)
        d.polygon([(0, h // 2), (w // 5, 1), (w * 4 // 5, 1), (w - 1, h // 2),
                   (w * 4 // 5, h - 1), (w // 5, h - 1)], fill=INK)
        d.polygon([(2, h // 2), (w // 5 + 1, 2), (w * 4 // 5 - 1, 2), (w - 3, h // 2),
                   (w * 4 // 5 - 1, h - 2), (w // 5 + 1, h - 2)], fill="#986f55")
        for j in range(4, h - 3, 2):
            d.line((w // 5, j, w * 4 // 5, j), fill="#5a4850")
        for i in range(1, 4):
            x = w // 5 + i * w // 6
            d.line((x, 2, x, h - 3), fill=LIGHT)
        if "wreck" in st:
            d.rectangle((w // 2, 1, w * 2 // 3, h - 2), fill=CLEAR)
        return out.resize(size, NEAREST)

    @staticmethod
    def waypoint(size: tuple[int, int]) -> Image.Image:
        art = canvas((32, 32))
        d = ImageDraw.Draw(art)
        d.ellipse((1, 6, 30, 28), fill="#1b2f43", outline=INK)
        d.ellipse((2, 6, 29, 26), fill="#4a5568", outline="#92acaf")
        d.ellipse((4, 8, 27, 24), fill="#234156", outline="#74e8d7", width=2)
        d.line(((10, 16), (16, 10), (22, 16), (16, 22), (10, 16)), fill="#92efe1")
        d.line((13, 16, 19, 16), fill="#d6fff2")
        d.line((16, 13, 16, 19), fill="#d6fff2")
        for x, y in ((3, 16), (16, 7), (28, 16), (16, 25)):
            d.rectangle((x - 1, y - 1, x, y), fill="#f4d5a1")
        return art.resize(size, NEAREST)

    def map_object(self, size: tuple[int, int], path: Path) -> Image.Image:
        stem = path.stem.lower()
        if stem == "prop_waypoint":
            return self.waypoint(size)
        rng = random_for(stem)
        if re.search(r"boat|ferry|raft|wreck_rib|barge", stem):
            return self.boat(size, stem)
        if re.search(r"house|cottage|warehouse|tavern|building|cabin|roof|shop|alchemy|homestead|hut|tent|mansion|chapel", stem) and min(size) >= 38:
            return self.building(size, stem)
        if re.search(r"pebble|scorch|crack|ash|blood|puddle|scum", stem) and not stem.startswith("prop_"):
            return self.decal(size, stem)
        src = self.sprite(stem)
        k = biome(path.parent.name)
        if path.parts[0] == "quest":
            k = "snow" if re.search(r"ice|frost|shelter", stem) else "crypt"
        if re.search(r"portal|sigil|rune|sealed", stem):
            src = colorize(src, "#243857", "#7cf4de")
        elif k == "snow" and re.search(r"ice|rock|tree|boulder", stem):
            src = colorize(src, "#253d57", "#cadfe4")
        elif k == "ember" or "used" in stem:
            src = ImageEnhance.Color(ImageEnhance.Brightness(src).enhance(.77)).enhance(.68)
        elif rng.randrange(3) == 0:
            src = ImageEnhance.Brightness(src).enhance(1.10)
        w, h = size
        if re.search(r"tree|totem|column|stele|pillar|obelisk", stem) and h >= 1.25 * w:
            small = canvas((max(8, w // 2), max(8, h // 2)))
            d = ImageDraw.Draw(small)
            x = small.width // 2
            d.line((x, small.height - 1, x, max(1, small.height // 8)), fill="#715847", width=max(2, w // 12))
            d.line((x, small.height * 3 // 4, small.width * 3 // 4, small.height // 3), fill="#876757", width=2)
            topper = fit(src, (small.width, max(7, small.height * 2 // 3)), bottom=True)
            paste(small, topper, (0, 0))
            return small.resize(size, NEAREST)
        bottom = not stem.startswith("deco_")
        return fit(src, size, bottom, (max(1, int(w * .98)), max(1, int(h * .97))))

    def decal(self, size: tuple[int, int], label: str) -> Image.Image:
        w, h = max(4, size[0] // 2), max(4, size[1] // 2)
        rng = random_for(label)
        out = canvas((w, h))
        d = ImageDraw.Draw(out)
        if re.search(r"crack|vein", label):
            points = [(int(w * p / 6), h // 2 + rng.randrange(-max(1, h // 4), max(2, h // 4 + 1))) for p in range(7)]
            d.line(points, fill=(27, 35, 44, 145), width=1)
            for x, y in points[1:-1:2]:
                d.line((x, y, x + 3, y - 3), fill=(114, 143, 146, 125), width=1)
        elif re.search(r"blood|puddle|scorch|scum", label):
            ink = (124, 49, 58, 165) if "blood" in label else (49, 77, 99, 140)
            if "scorch" in label:
                ink = (24, 26, 37, 155)
            d.ellipse((2, h // 3, max(2, w - 3), max(h // 3, h * 3 // 4)), fill=ink)
            for _ in range(8):
                x, y = rng.randrange(w), rng.randrange(h)
                if abs(y - h / 2) < h / 3:
                    d.point((x, y), fill=ink)
        else:
            for _ in range(max(3, w * h // 16)):
                x, y = rng.randrange(w), rng.randrange(h)
                d.point((x, y), fill=rng.choice(((142, 139, 119, 110), (92, 96, 91, 150), (185, 167, 120, 120))))
        return out.resize(size, NEAREST)



CLASS_COLORS = {
    "berserker": ("#442d45", "#e99860"),
    "mage": ("#243951", "#79d8df"),
    "necro": ("#302751", "#d1a8ff"),
}


class Characters:
    def __init__(self, packs: Packs):
        self.packs = packs

    def hero(self, costume: str) -> Image.Image:
        style = costume if costume in CLASS_COLORS else "mage"
        body, outfit, head = {
            "berserker": ((0, 5), (8, 6), (19, 3)),
            "mage": ((0, 6), (12, 4), (21, 5)),
            "necro": ((0, 0), (15, 6), (22, 2)),
        }[style]
        art = self.packs.sheet("character", *body).copy()
        paste(art, colorize(self.packs.sheet("character", *outfit), *CLASS_COLORS[style]), (0, 0))
        hat = self.packs.sheet("character", *head)
        if hat.getbbox():
            paste(art, hat, (0, 0))
        return art

    def foe(self, stem: str, large: bool = False) -> Image.Image:
        rng = random_for(re.split(r"_(?:idle|walk|windup|strike|hurt|heavy|dead|cast|recover|charge)\b", stem)[0])
        if re.search(r"ice|frost|snow|winter", stem):
            base, colors = rng.choice((96, 97, 100)), ("#1e3a56", "#a6eafa")
        elif re.search(r"blood|queen|fire|ember|anvil|pustule|tusk", stem):
            base, colors = rng.choice((110, 120, 123)), ("#402942", "#fa9b65")
        elif re.search(r"bone|skull|skeleton|zombie|corpse|nun|king|grave", stem):
            base, colors = rng.choice((96, 97, 121)), ("#344259", "#e4d8b5")
        elif re.search(r"void|shade|warlock|witch|god|warrior|knight|berserk", stem):
            base, colors = rng.choice((87, 96, 97, 112)), ("#3d3054", "#d5a9ee")
        elif re.search(r"sea|flood|fish|harbor|drown|water|tide|toad", stem):
            base, colors = rng.choice((108, 112, 122, 124)), ("#254553", "#a1dbc6")
        elif re.search(r"beast|wolf|hound|bat|worm|lurker|spider|rat", stem):
            base, colors = rng.choice((120, 122, 123, 124)), ("#26364e", "#d69c84")
        elif re.search(r"imp|demon|plague|hell|roar", stem):
            base, colors = rng.choice((110, 123, 124)), ("#4b2b48", "#df896c")
        else:
            base, colors = rng.choice((86, 87, 96, 97, 111, 112)), ("#374357", "#b6bba4")
        source = colorize(self.packs.tile("dungeon", base), *colors)
        if not large:
            return source
        # Add an original armored silhouette around a Kenney sprite.
        art = canvas((40, 40))
        d = ImageDraw.Draw(art)
        d.polygon(((5, 25), (1, 14), (9, 17), (12, 9), (15, 15), (24, 15),
                   (28, 8), (31, 16), (39, 12), (36, 29), (30, 37), (11, 37)), fill=INK)
        d.polygon(((3, 15), (12, 19), (16, 31), (9, 34), (5, 27)), fill=colors[0])
        d.polygon(((36, 15), (28, 19), (24, 31), (31, 34), (35, 27)), fill=colors[0])
        middle = fit(source, (28, 32), bottom=True)
        paste(art, middle, (6, 5))
        d.line((16, 13, 20, 9, 24, 13), fill=LIGHT, width=2)
        d.line((11, 27, 18, 31, 21, 31, 28, 27), fill=colors[1], width=2)
        if re.search(r"water|drown|tide|lake", stem):
            d.arc((1, 26, 38, 39), 5, 165, fill="#88d7c4", width=2)
        elif re.search(r"ember|fire|god|tusk|king", stem):
            d.polygon(((11, 10), (9, 2), (16, 8), (24, 8), (30, 2), (29, 12)), fill=colors[1])
        return art

    def pose(self, src: Image.Image, stem: str, size: tuple[int, int], tall: bool = False) -> Image.Image:
        w, h = size
        art = content(src)
        if re.search(r"dead|corpse|fall|down", stem):
            art = art.rotate(-90, expand=True, resample=NEAREST)
        elif re.search(r"strike|attack|cast|windup|hurt|run|step|walk|dash|swing|slash|block|leap", stem):
            tilt = -11 if re.search(r"windup|hurt|block", stem) else (7 if not re.search(r"_2$|right", stem) else 14)
            art = art.rotate(tilt, expand=True, resample=NEAREST)
        if re.search(r"freeze|frozen|ice_pose", stem):
            art = colorize(art, "#284a68", "#bce9f1")
        if "hurt" in stem:
            art = ImageEnhance.Brightness(art).enhance(1.2)
        pad_w = max(1, round(w * (.96 if tall else .84)))
        pad_h = max(1, round(h * (.96 if tall else .91)))
        return fit(art, size, bottom=True, bounds=(pad_w, pad_h))

    def weapon(self, path: Path, size: tuple[int, int]) -> Image.Image:
        w, h = size
        s = path.stem
        if "orb" in s:
            return fit(magic_orb(s), size)
        if re.search(r"shield|buckler|skull|potion|head|heart|eye", s):
            idx = 24 if "shield" in s else (123 if "skull" in s else 101)
            art = self.packs.tile("dungeon", idx)
            return fit(art, size, False)
        # WeaponRig expects the held end on the left. Draw clean original silhouettes
        # around that local origin rather than using upright item icons as hand sprites.
        out = canvas(size)
        d = ImageDraw.Draw(out)
        mid = h // 2
        tone = {"2": "#8bc8c3", "3": "#ffbe79"}.get(s[-1:] if s[-2:-1] == "_" else "", "#aebdcb")
        steel = "#d7edef"
        shadow = "#53657e"
        d.line((1, mid, w - 2, mid), fill=INK, width=min(4, h))
        d.line((2, mid, max(2, int(w * .81)), mid), fill="#a98268", width=min(2, h))
        if re.search(r"axe|cleaver|hammer|maul|mace|club|flail", s):
            x = max(3, int(w * .72))
            d.polygon(((x - w // 8, max(0, mid - h // 3)), (w - 3, 1), (w - 1, mid),
                       (w - 3, h - 2), (x - w // 8, mid + h // 3)), fill=shadow, outline=INK)
            d.line((w - 3, 2, w - 2, max(2, h - 3)), fill=tone, width=min(2, h))
        elif re.search(r"wand|staff|scepter|bow|cane|banner|torch", s):
            r = max(1, min(h // 2, w // 5))
            d.polygon(((w - 2 - r, mid), (w - 2, max(0, mid - r)), (w - 1, mid),
                       (w - 2, min(h - 1, mid + r))), fill=tone, outline=INK)
        else:
            x = max(2, w // 4)
            span = max(1, h // 4)
            d.line((x, max(0, mid - span - 1), x, min(h - 1, mid + span + 1)), fill="#f4c190", width=min(2, h))
            d.polygon(((x + 1, mid - span), (w - 4, mid - span), (w - 1, mid), (w - 4, mid + span),
                       (x + 1, mid + span)), fill=tone, outline=INK)
            d.line((x + 2, max(0, mid - 1), max(x + 2, w - 4), max(0, mid - 1)), fill=steel)
        return out


class Interface:
    def __init__(self, packs: Packs, heroes: Characters, objects: Objects):
        self.packs = packs
        self.heroes = heroes
        self.objects = objects

    def ui(self, path: Path, size: tuple[int, int]) -> Image.Image:
        s = path.stem
        w, h = size
        if s.startswith("ring_") or s == "knob":
            out = canvas(size)
            d = ImageDraw.Draw(out)
            pressed = "down" in s
            d.ellipse((1, 1, w - 2, h - 2), fill=(18, 33, 51, 204), outline="#172339", width=2)
            d.ellipse((4, 4, w - 5, h - 5), outline=LIGHT if pressed else "#397e86", width=1)
            d.arc((4, 4, w - 5, h - 5), 205, 330, fill="#a0ddca" if pressed else TEAL, width=2)
            for i in range(8):
                a = (i + .5) * math.tau / 8
                x, y = round(w * .5 + (w * .5 - 8) * math.cos(a)), round(h * .5 + (h * .5 - 8) * math.sin(a))
                d.rectangle((x - 1, y - 1, x, y), fill="#beab82")
            return out
        if s == "frame":
            # Status bars and the minimap draw this over their live content.
            out = canvas(size)
            d = ImageDraw.Draw(out)
            d.rectangle((0, 0, w - 1, h - 1), outline="#17263a")
            d.rectangle((1, 1, w - 2, h - 2), outline="#75aaa4")
            for x in (2, w - 3):
                for y in (2, h - 3):
                    d.point((x, y), fill=LIGHT)
            return out
        if s in ("corner", "inset", "panel", "plate"):
            name = "PNG/Default/Border/panel-border-004.png"
            art = self.packs.png("fantasy-ui-borders", name)
            out = Image.new("RGBA", size, "#202c41")
            d = ImageDraw.Draw(out)
            d.rectangle((0, 0, w - 1, h - 1), outline="#101d30")
            if min(size) > 5:
                d.rectangle((2, 2, w - 3, h - 3), outline="#578782")
            ornament = colorize(art.resize(size, NEAREST), "#36445b", "#cbdbb7")
            # Keep a clear, dark center for Chinese UI text.
            ornament.putalpha(ornament.getchannel("A").point(lambda a: int(a * .65)))
            paste(out, ornament, (0, 0))
            return out
        if s.startswith("button"):
            style = "grey_pressed" if s.endswith("pressed") else ("grey_inlay" if s.endswith("hover") else "grey")
            art = self.packs.png("pixel-ui-pack", f"9-Slice/Ancient/{style}.png")
            hi = "#6e7d93" if s.endswith("disabled") else ("#b7d7b3" if s.endswith("hover") else "#7bb5af")
            return colorize(art.resize(size, NEAREST), "#1a2942", hi)
        if s == "rule":
            out = canvas(size)
            ImageDraw.Draw(out).line((0, h // 2, w, h // 2), fill="#548b94")
            return out
        out = canvas(size)
        d = ImageDraw.Draw(out)
        d.rounded_rectangle((1, 0, w - 2, h - 1), radius=2, fill="#4c7e82", outline=INK)
        d.line((w // 2, 3, w // 2, max(3, h - 4)), fill=LIGHT)
        return out

    @staticmethod
    def accessory(kind: str, name: str) -> Image.Image:
        art = canvas((16, 16))
        d = ImageDraw.Draw(art)
        brass, shine = "#ab7950", "#f4d198"
        if kind == "ring":
            d.ellipse((3, 5, 12, 14), outline=INK, width=3)
            d.ellipse((4, 6, 11, 13), outline=brass, width=2)
            d.arc((4, 6, 11, 13), 20, 135, fill=shine)
            d.polygon(((5, 5), (7, 2), (9, 2), (11, 5), (8, 8)), fill="#b8eada", outline="#243a51")
        elif kind == "pendant":
            d.line(((2, 2), (4, 7), (8, 10), (11, 7), (13, 2)), fill=brass, width=2)
            d.point((2, 2), fill=shine)
            d.point((12, 3), fill=shine)
            d.polygon(((8, 7), (12, 11), (8, 15), (4, 11)), fill="#4d7696", outline=INK)
            d.line(((6, 11), (8, 9), (9, 10)), fill="#b6e7ed")
        else:
            liquid = "#72baf4" if "mana" in name else "#eb8479"
            d.polygon(((5, 3), (10, 3), (10, 6), (13, 9), (13, 12), (11, 14),
                       (4, 14), (2, 12), (2, 9), (5, 6)), fill="#40506d", outline=INK)
            d.rounded_rectangle((4, 8, 11, 13), radius=2, fill=liquid)
            d.rectangle((5, 2, 10, 4), fill=brass)
            d.line((5, 9, 5, 11), fill="#f9f4e5")
        return art

    def item_icon(self, stem: str, size: tuple[int, int]) -> Image.Image:
        name = stem.removeprefix("icon_")
        reds = ("#4b2742", "#fe816d")
        greens = ("#26464f", "#80e6a1")
        blues = ("#27385b", "#9be0ff")
        gold = ("#5c3a42", "#ffe0a0")
        violet = ("#3e315d", "#d9adfa")
        used = None
        if re.search(r"rune|sigil|seal|fragment|shard|ess_", name):
            used = self.packs.tile("dungeon", 55 if "gem" in name else 62)
            palettes = (blues, greens, gold, violet, reds)
            used = colorize(used, *palettes[random_for(name).randrange(5)])
        elif "gem" in name:
            used = self.packs.tile("dungeon", 55)
            pigment = next((pair for word, pair in (("ruby", reds), ("emerald", greens), ("sapphire", blues),
                             ("amethyst", violet), ("topaz", gold)) if word in name), gold)
            used = colorize(used, *pigment)
        elif re.search(r"potion|bottle|elixir", name):
            used = self.accessory("potion", name)
        elif "orb" in name:
            used = magic_orb(name)
        elif re.search(r"(?:^|_)ring(?:_|$)", name) or name == "u_queenring":
            used = self.accessory("ring", name)
        elif re.search(r"amulet|pendant|neck|rosary|beads|charm", name):
            used = self.accessory("pendant", name)
        elif re.search(r"gold|coin", name):
            used = self.packs.tile("town", 93)
        elif re.search(r"sword|axe|mace|wand|shield|staff|bow|blade|spear|hammer|maul", name):
            idx = 119 if "axe" in name else (125 if "spear" in name or "staff" in name else (118 if re.search("mace|hammer|maul", name) else 105))
            if "shield" in name:
                idx = 31
            if "bow" in name:
                used = self.packs.tile("town", 119)
            else:
                used = self.packs.tile("dungeon", idx)
            if name.startswith(("u_", "s_")):
                used = colorize(used, *(gold if name.startswith("u_") else greens))
        elif re.search(r"helm|cap|crown|hood", name):
            used = self.packs.sheet("character", 22, 3)
        elif re.search(r"armor|chest|mail|robe|coat|glove|belt|boot|shoe", name):
            y = 6 if re.search(r"glove|belt", name) else (2 if re.search(r"boot|shoe", name) else 4)
            used = self.packs.sheet("character", 11 + random_for(name).randrange(4), y)
        if used is None or not used.getbbox():
            used = self.objects.sprite(name)
        if used.getbbox() and ("u_" in name or "s_" in name):
            used = colorize(used, *(gold if "u_" in name else greens))
        return fit(used, size, False, (max(1, size[0] - 2), max(1, size[1] - 2)))

    def skill(self, stem: str, size: tuple[int, int]) -> Image.Image:
        w, h = size
        out = Image.new("RGBA", size, "#1c2a3f")
        rng = random_for(stem)
        offset = rng.randrange(4)
        if re.search(r"ice|frost|shatter", stem):
            hue, icon = "#8ae3ff", "star"
        elif re.search(r"fire|meteor|combust|warmth|flame", stem):
            hue, icon = "#ff9a64", "star"
        elif re.search(r"lightning|thunder|static|resonance", stem):
            hue, icon = "#f0d872", "warning"
        elif re.search(r"bone|corpse|skeleton|reanimate|minion|sacrifice|harvest|terror|curse|decrepify|amplify|thirst|iron_bone", stem):
            hue, icon = "#c9a8ff", "target"
        elif re.search(r"shield|unbroken", stem):
            hue, icon = "#85d9c5", "locked"
        else:
            hue, icon = "#f5bc88", "upRight"
        d = ImageDraw.Draw(out)
        d.rectangle((0, 0, w - 1, h - 1), outline=INK)
        d.rectangle((2, 2, w - 3, h - 3), outline=hue)
        d.polygon(((2, h - 3), (w // 2, h - 10), (w - 3, h - 3)), fill="#2c4057")
        element = fit(colorize(self.packs.symbol(icon), "#4a5b81", hue), (22, 22), bounds=(18, 18))
        paste(out, element, ((w - 22) // 2, (h - 22) // 2))
        if re.search(r"m_axe|m_mace|m_sword|potion|leap|bone_spear|bone_teeth|chain_axe", stem):
            glyph = self.item_icon("sword" if stem in ("leap", "bone_spear", "bone_teeth") else stem, (20, 20))
            paste(out, glyph, ((w - 20) // 2, (h - 20) // 2))
        for i in range(1 + offset):
            d.rectangle((5 + 3 * i, h - 7, 6 + 3 * i, h - 6), fill=hue)
        return out

    def backdrop(self, size: tuple[int, int]) -> Image.Image:
        w, h = size
        art = Image.new("RGBA", (w // 2, h // 2), "#273d5a")
        d = ImageDraw.Draw(art)
        rng = random_for("lantern terrace")
        for y in range(art.height):
            t = y / art.height
            d.line((0, y, art.width, y), fill=(22 + int(28 * t), 34 + int(25 * t), 59 + int(27 * t)))
        d.ellipse((art.width * .7, 19, art.width * .7 + 34, 53), fill="#e8cc99")
        for _ in range(92):
            x, y = rng.randrange(art.width), rng.randrange(art.height // 2)
            d.point((x, y), fill=rng.choice(("#e0c9a8", "#739caa", "#a5bfb8")))
        for i, seam in enumerate((.47, .55, .62)):
            ridge = [(x, round(art.height * seam + 14 * math.sin(x / (34 + 9 * i) + i) + 6 * math.sin(x / 14)))
                     for x in range(0, art.width + 1, 8)]
            d.polygon(ridge + [(art.width, art.height), (0, art.height)], fill=("#354762", "#344f62", "#253c4d")[i])
        grass = colorize(self.packs.tile("town", 1), "#293847", "#647d66")
        for x in range(0, art.width, 16):
            for y in range(art.height * 3 // 4, art.height, 16):
                paste(art, grass, (x, y))
        tree = colorize(self.packs.tile("town", 4), "#283849", "#4a7169").resize((28, 32), NEAREST)
        for i in range(13):
            x = rng.randrange(art.width - 28)
            y = art.height * 2 // 3 - rng.randrange(5, 22)
            paste(art, tree, (x, y))
        return art.resize(size, NEAREST)



FX_COLORS = {
    "phys": (155, 216, 203), "fire": (255, 151, 78), "hell": (255, 116, 84), "cold": (118, 221, 255),
    "light": (255, 227, 135), "blood": (219, 97, 129), "rage": (244, 171, 109), "gold": (255, 209, 123),
    "magic": (186, 151, 255), "spirit": (149, 230, 207), "toxic": (151, 207, 114), "bone": (226, 220, 200),
    "smoke": (140, 151, 171), "dust": (180, 156, 136), "ember": (255, 182, 87),
    "wood": (188, 155, 122), "iron": (183, 212, 211), "gore": (172, 76, 106),
}


def effect_frame(size: tuple[int, int], s: str, frame: int, count: int) -> Image.Image:
    w, h = size
    rng = random_for(s)
    rgb = FX_COLORS.get(s.split("_")[0], (134, 184, 184))
    t = frame / max(1, count - 1)
    out = canvas(size)
    d = ImageDraw.Draw(out)
    cx, cy = (w - 1) / 2, (h - 1) / 2
    soft = tuple(int(x * .52) for x in rgb)
    hot = tuple(min(255, x + 42) for x in rgb)
    if re.search(r"crack|crater|shadow|scorch|stain", s):
        tone = (26, 34, 51, int(150 - 25 * t))
        if "crack" in s:
            for i in range(5):
                a = rng.random() * math.tau
                points = [(cx, cy), (cx + math.cos(a) * w * .23, cy + math.sin(a) * h * .28),
                          (cx + math.cos(a + .4) * w * .44, cy + math.sin(a + .4) * h * .44)]
                d.line(points, fill=(*rgb, max(30, 210 - frame * 20)))
        else:
            d.ellipse((2, h * .2, w - 3, h * .78), fill=tone, outline=(*rgb, 74))
            if "shadow" not in s:
                for i in range(10):
                    a = rng.random() * math.tau
                    r = .14 + rng.random() * .35
                    d.point((cx + math.cos(a) * w * r, cy + math.sin(a) * h * r * .6), fill=(*rgb, 110))
    elif re.search(r"shield|ring|arc|whirl|slash|sigil|shout|bash_wave|blink", s):
        dx, dy = max(2, (w - 1) * (.30 + .16 * t)), max(2, (h - 1) * (.32 + .13 * t))
        box = (max(0, cx - dx), max(0, cy - dy), min(w - 1, cx + dx), min(h - 1, cy + dy))
        partial = re.search(r"arc|slash|whirl|bash", s) is not None
        start = (100 + frame * 21) if partial else 0
        span = (148 if "slash" in s else 201) if partial else 360
        d.arc(box, start, start + span, fill=(*soft, 195), width=max(1, int(min(w, h) * .12)))
        d.arc(box, start + (9 if partial else 0), start + span - (8 if partial else 0),
              fill=(*rgb, int(250 - 94 * t)), width=max(1, int(min(w, h) * .065)))
        if "shield" in s or "sigil" in s:
            pts = [(cx + math.cos(i * math.tau / 6) * dx * .77, cy + math.sin(i * math.tau / 6) * dy * .77) for i in range(7)]
            d.line(pts, fill=(*hot, 140), width=1)
    elif re.search(r"pillar|spike|turret|guillotine|flame|meteor_rock", s) and "p_meteor" not in s:
        beam = "guillotine" in s or "pillar" in s
        bop = int(math.sin(t * math.tau) * 2) if "flame" in s else 0
        tip = min(h - 2, max(1, round(h * (.07 + (.15 * (1 - t) if beam else .04)))))
        pts = [(max(0, cx - w * .31), h - 2), (cx - w * .29, h * .54), (cx - w * .11, h * .32),
               (min(w - 1, max(0, cx + bop)), tip), (cx + w * .18, h * .49), (cx + w * .28, h - 2)]
        d.polygon(pts, fill=(*soft, 212))
        d.polygon(((cx - w * .18, h - 2), (cx - w * .08, h * .55), (cx + bop, tip + h * .25),
                   (cx + w * .16, h * .63), (cx + w * .19, h - 2)), fill=(*rgb, 226))
        d.line((cx, h - 2, cx + bop, min(h - 2, tip + h * .43)), fill=(*hot, 237), width=max(1, w // 12))
    elif re.search(r"bolt|spear|arrow|tooth|spark|icebit|ember|wisp|_p_|zap", s):
        if w <= 6 or h <= 6:
            d.point((round(cx), round(cy)), fill=(*hot, 255))
            if w >= 4:
                d.line((1, round(cy), w - 2, round(cy)), fill=(*rgb, 218))
        elif "zap" in s:
            pts = [(round(w * i / 5), min(h - 1, max(0, round(cy + rng.uniform(-.35, .35) * h + math.sin(i + frame) * 2))))
                   for i in range(6)]
            d.line(pts, fill=(*rgb, 236), width=2)
            d.line(pts, fill=(*hot, 245), width=1)
        else:
            r = max(2, int(min(w, h) * .38))
            target_x = min(w - 2, max(r, int(w * .7))) if w >= h else round(cx)
            d.polygon(((0, cy), (target_x - r, max(0, cy - r)), (target_x + r, cy),
                       (target_x - r, min(h - 1, cy + r))), fill=(*soft, 210), outline=(*rgb, 230))
            d.ellipse((target_x - r, max(0, cy - r), min(w - 1, target_x + r), min(h - 1, cy + r)),
                      fill=(*rgb, 255), outline=(*hot, 243))
    elif re.search(r"smoke|cloud|fog|dust", s):
        for i in range(8):
            a = rng.random() * math.tau
            r = min(w, h) * (.14 + rng.random() * .13)
            x = cx + math.cos(a) * w * (.11 + .22 * t)
            y = cy + math.sin(a) * h * (.11 + .14 * t)
            d.ellipse((x - r, y - r * .76, x + r, y + r * .76), fill=(*rgb, int(130 - 49 * t)), outline=(*soft, 92))
    else:
        n = 10 if min(w, h) >= 20 else 6
        length = .23 + .19 * t
        for i in range(n):
            a = math.tau * i / n + rng.random() * .24 + t * .22
            x, y = cx + math.cos(a) * w * length, cy + math.sin(a) * h * length
            x0, y0 = cx + math.cos(a) * w * length * .40, cy + math.sin(a) * h * length * .40
            d.line((x0, y0, x, y), fill=(*rgb, int(221 - 90 * t)), width=max(1, int(min(w, h) * .044)))
            d.rectangle((x - 1, y - 1, x + 1, y + 1), fill=(*hot, int(242 - 90 * t)))
        rad = max(1, math.ceil(min(w, h) * .09 * (1 - t / 2)))
        d.polygon(((cx - rad, cy), (cx, cy - rad), (cx + rad, cy), (cx, cy + rad)), fill=(*hot, 250))
    return out


def effect_sheet(size: tuple[int, int], s: str, forced: int = 0, packs: Packs | None = None) -> Image.Image:
    w, h = size
    m = re.search(r"_(\d+)x(\d+)_(\d+)$", s)
    if m:
        fw, fh, n = (int(x) for x in m.groups())
        if (fw * n, fh) != size:
            raise ValueError(f"Unexpected frame sheet layout {s}: {size}")
    else:
        n = forced or 1
        fw, fh = w // n, h
    out = canvas(size)
    layered = (packs is not None and min(fw, fh) >= 12 and re.search(r"flare|burst|smoke|cloud", s))
    for i in range(n):
        frame = effect_frame((fw, fh), s, i, n)
        if layered:
            kind = "smoke_01" if "smoke" in s or "cloud" in s else "flare_01"
            tint = FX_COLORS.get(s.split("_")[0], (142, 194, 191))
            glow = colorize(packs.png("particle-pack", "PNG (Transparent)/" + kind + ".png"), "#182638", tint)
            ratio = .56 + .38 * i / max(n - 1, 1)
            glow = fit(glow, (fw, fh), bounds=(round(fw * ratio), round(fh * ratio)))
            glow.putalpha(glow.getchannel("A").point(lambda a: int(a * .6)))
            paste(glow, frame, (0, 0))
            frame = glow
        paste(out, frame, (fw * i, 0))
    return out


def logic_atlas(size: tuple[int, int]) -> Image.Image:
    out = canvas(size)
    d = ImageDraw.Draw(out)
    colors = ("#4e7f76", "#b99463", "#546586", "#487992", "#211f3b")
    for i, color in enumerate(colors):
        x = i * 32
        d.rectangle((x, 0, x + 31, 31), fill=color, outline=INK, width=2)
        d.line((x + 7, 24, x + 15, 7, x + 24, 24), fill=LIGHT, width=2)
        d.line((x + 9, 18, x + 21, 18), fill=LIGHT, width=1)
    return out


def original_brand_icon() -> str:
    return '''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">
  <rect width="128" height="128" rx="24" fill="#202e45"/>
  <path fill="#4d8d89" d="M7 94 35 51l20 25 23-43 43 61v16H7z"/>
  <path fill="#79b7a6" d="M34 53 43 65l-9 5-8-5zm44-20 13 19-13 5-11-4z"/>
  <path fill="#f2ca8d" d="M63 18h4v12h12v4H67v12h-4V34H51v-4h12z"/>
  <path fill="#152338" d="M0 105h128v23H0z"/>
  <path fill="#c0d7b3" d="M8 109h112v2H8z"/>
</svg>
'''


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def build(original: Path, pack_dir: Path, target: Path) -> None:
    target.mkdir(parents=True, exist_ok=True)
    packs = Packs(pack_dir)
    maps = MapArt(packs)
    actors = Characters(packs)
    objects = Objects(packs)
    ui = Interface(packs, actors, objects)
    report = []
    source_assets = []
    for f in sorted(original.rglob("*")):
        if not f.is_file():
            continue
        rel = f.relative_to(original)
        dst = target / rel
        if f.suffix.lower() not in (".png", ".json", ".tres", ".import"):
            continue
        if f.suffix.lower() != ".png":
            if f.suffix.lower() == ".import" and not f.name.endswith(".png.import"):
                continue
            dst.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, dst)
            continue
        with Image.open(f) as im:
            size = im.size
        group = rel.parts[0]
        name = f.stem
        biome_name = rel.parent.name
        if group == "icons":
            out = ui.skill(name, size) if rel.parts[1] == "skills" else ui.item_icon(name, size)
        elif group == "ui":
            if rel.parts[1] == "gothic":
                out = ui.ui(rel, size)
            elif rel.parts[1] == "standees":
                out = actors.pose(actors.hero(name), name, size, tall=True)
            elif name == "camp_bg":
                out = ui.backdrop(size)
            else:
                out = effect_sheet(size, "fire_flame", forced=4)
        elif group == "placeholder":
            kind = rel.parts[1]
            if kind == "weapons" or "parts" in rel.parts:
                out = actors.weapon(rel, size)
            elif kind == "characters":
                hero = next((x for x in CLASS_COLORS if name.startswith(x)), None)
                if name.startswith("dummy"):
                    out = fit(packs.tile("dungeon", 100 if "heavy" in name else 87), size, bottom=True)
                elif re.search(r"golem|skeleton|summon|minion|risen", name):
                    out = actors.pose(actors.foe(name), name, size)
                else:
                    if not hero:
                        hero = list(CLASS_COLORS)[random_for(name).randrange(len(CLASS_COLORS))]
                    art = actors.hero(hero)
                    if name.startswith("npc_"):
                        palette = (("#3c3a58", "#ffd297"), ("#23515e", "#a6dbcf"), ("#402f4e", "#dfb6ea"))
                        art = colorize(art, *palette[random_for(name + " cloth").randrange(len(palette))])
                    out = actors.pose(art, name, size)
            else:
                large = min(size) >= 64
                out = actors.pose(actors.foe(name, large), name, size, large)
        elif group == "fx":
            out = effect_sheet(size, name, packs=packs)
        elif group == "quest":
            if name.startswith("portrait"):
                cls = list(CLASS_COLORS)[int(name.rsplit("_", 1)[1]) % 3]
                out = actors.pose(actors.hero(cls), name, size, tall=True)
            else:
                out = objects.map_object(size, rel)
        elif group == "tiles":
            if name == "logic_tiles":
                out = logic_atlas(size)
            elif name.endswith("_tiles"):
                out = maps.atlas(biome_name).crop((0, 0, *size))
            elif name == "preview":
                out = maps.preview(biome_name, size)
            elif name == "shade":
                out = maps.shade(size, biome_name)
            elif name in {"floor", "wall", "rim", "lava"} and (f.parent / "map.json").is_file():
                out = maps.arena(rel, size, original)
            elif name in {"bonfire_flame", "bubble"}:
                out = effect_sheet(size, "fire_flame" if name == "bonfire_flame" else "cold_p_magic",
                                   forced=4)
            else:
                out = objects.map_object(size, rel)
        else:
            raise ValueError(f"Unmapped image group: {rel}")
        if out.size != size:
            raise ValueError(f"Changed texture size at {rel}: {size} -> {out.size}")
        if not out.getbbox():
            raise ValueError(f"No visible pixels in {rel}")
        dst.parent.mkdir(parents=True, exist_ok=True)
        out.save(dst, optimize=True)
        if sha(dst) == sha(f):
            raise ValueError(f"Original image still present: {rel}")
        report.append({"path": rel.as_posix(), "width": size[0], "height": size[1], "bytes": dst.stat().st_size})
        source_assets.append(f.stat().st_size)
    stamp = {"total_images": len(report), "source_bytes": sum(source_assets), "image_bytes": sum(r["bytes"] for r in report),
             "by_category": dict(Counter(Path(r["path"]).parts[0] for r in report)), "files": report}
    (target.parent / "theme-image-report.json").write_text(json.dumps(stamp, ensure_ascii=False, indent=2), encoding="utf8")
    (target.parent / "icon.svg").write_text(original_brand_icon(), encoding="utf8")
    print(json.dumps({k: v for k, v in stamp.items() if k != "files"}))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("original", type=Path)
    parser.add_argument("packs", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    build(args.original, args.packs, args.destination)

