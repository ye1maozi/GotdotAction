"""Check asset coverage, texture sizes and the preserved gameplay metadata."""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

AUDIO = {".mp3", ".wav", ".ogg"}


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def files(base: Path, suffixes: set[str]) -> list[Path]:
    return sorted(p.relative_to(base) for p in base.rglob("*") if p.is_file() and p.suffix in suffixes)


def verify(original: Path, current: Path) -> dict:
    old_images = files(original, {".png"})
    new_images = files(current, {".png"})
    if old_images != new_images:
        raise ValueError(f"Missing or unexpected textures: {set(old_images) ^ set(new_images)}")
    for image in old_images:
        before, after = original / image, current / image
        with Image.open(before) as a, Image.open(after) as b:
            if a.size != b.size:
                raise ValueError(f"Changed texture dimensions: {image}: {a.size} -> {b.size}")
            if not b.convert("RGBA").getbbox():
                raise ValueError(f"Empty replacement texture: {image}")
            if image.parts[0] == "tiles" and image.name == "shade.png" and min(lo for lo, _ in b.convert("RGB").getextrema()) < 160:
                raise ValueError(f"Multiplicative shade would obscure the floor: {image}")
            if image.as_posix() == "ui/gothic/frame.png" and b.convert("RGBA").getpixel(
                (b.width // 2, b.height // 2)
            )[3] != 0:
                raise ValueError(f"Frame center would obscure HUD content: {image}")
            if image.name == "logic_tiles.png":
                if b.size != (160, 32):
                    raise ValueError(f"Bad logic atlas dimensions: {image}: {b.size}")
            elif image.name.endswith("_tiles.png") and (b.width != 256 or b.height not in (384, 512)):
                raise ValueError(f"Bad tile atlas dimensions: {image}: {b.size}")
        if digest(before) == digest(after):
            raise ValueError(f"Original texture still present: {image}")
    layout_files = files(original, {".json", ".tres"})
    for name in layout_files:
        if digest(original / name) != digest(current / name):
            raise ValueError(f"Gameplay metadata changed: {name}")

    old_media = files(original, AUDIO)
    original_sounds = {p.stem for p in old_media if p.parts[0] == "sfx"}
    original_tracks = {p.stem for p in old_media if p.parts[0] == "music"}
    old_hash = {digest(original / p) for p in old_media}
    replacement_media = files(current, AUDIO)
    for path in replacement_media:
        data = (current / path).read_bytes()
        if not data.startswith(b"OggS") or hashlib.sha256(data).hexdigest() in old_hash:
            raise ValueError(f"Non-Ogg or original audio in active assets: {path}")
    effects = [p for p in replacement_media if p.parts[0] == "sfx"]
    if {p.stem for p in effects} != original_sounds or len(effects) != len(original_sounds):
        raise ValueError("Sound variants may have gone missing.")
    music = json.loads((current / "music/tracks.json").read_text(encoding="utf8"))
    if set(music) != original_tracks:
        raise ValueError(f"Music cue coverage mismatch: {original_tracks ^ set(music)}")
    source_tracks = {p.stem for p in replacement_media if p.parts[0] == "music"}
    if set(music.values()) != source_tracks:
        raise ValueError(f"Music source mismatch: {source_tracks ^ set(music.values())}")

    return {
        "images": len(new_images), "tilesets": sum(p.name.endswith("_tiles.png") for p in new_images),
        "logical_files": len(layout_files), "sfx_files": len(effects), "music_events": len(music),
        "unique_cues": len(source_tracks),
        "previous_media_bytes": sum((original / p).stat().st_size for p in old_images + old_media),
        "new_media_bytes": sum((current / p).stat().st_size for p in new_images + replacement_media),
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("original", type=Path)
    parser.add_argument("replacement", type=Path)
    args = parser.parse_args()
    print("THEME_PASS", json.dumps(verify(args.original, args.replacement), sort_keys=True))

