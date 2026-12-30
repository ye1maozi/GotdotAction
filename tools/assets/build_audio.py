"""Map official CC0 samples and original score masters to existing game audio events."""
from __future__ import annotations

import argparse
import array
import concurrent.futures
import hashlib
import json
import math
import re
import subprocess
import tempfile
import wave
from pathlib import Path

EXTENSIONS = {".ogg", ".mp3", ".wav"}
PACKS = ("rpg-audio", "interface-sounds", "impact-sounds")

ROLLS = (
    (r"ui_click|spike_click|item_equip", "click", .25),
    (r"ui_error", "error", .42),
    (r"ui_close", "close", .37),
    (r"ui_open", "open", .37),
    (r"gold_pickup|coins", "handlecoins|pluck", .75),
    (r"item_drop_legend|quest_done|level_up|shrine|gamble_reveal|quest_new|alchemy",
     "confirmation|bong|impactbell_heavy", 1.15),
    (r"pickup|item_drop|soul_harvest", "select|drop|handleleather|pluck", .55),
    (r"bow_draw|arrow_shoot|hook_throw|whip|swing|slash|cleave|whirl|knife|chop",
     "knifeslice|drawknife|chop|cloth", .48),
    (r"bell|horn|warcry|howl|shout|roar|voice|chant|death|scream|shriek",
     "impactbell_heavy|impactmetal_heavy|impactsoft_heavy", 1.80),
    (r"thunder|lightning|spark|static_field|mana_shield|magic|spirit|void|curse|whisper",
     "glass|glitch|impactglass_light|pluck", 1.15),
    (r"ice|frost|freeze|shatter|ward_crack|crit", "impactglass_medium|impactglass_heavy|glass", 1.00),
    (r"fire|flame|furnace|ember|meteor|blast|combust|quake", "impactmining|impactmetal_medium|impactwood_heavy", 1.60),
    (r"water|flood|splash|potion|pustule|bubble|plague|spew|swell", "impactsoft_medium|impactsoft_heavy|drop", 1.20),
    (r"open|trap|chain|block|anvil|cage|damper|sluice|coffin|shield", "metallatch|metalclick|impactmetal_light|impactplate_light", .90),
    (r"thud|slam|stun|heavy|land|punch|charge|jump|rummage", "impactpunch_heavy|impactwood_heavy|impactplank_medium", .85),
    (r"skeleton|bone|zombie|skull|burrow|rock|spike|reanimate|raise|scavenge", "impactwood_medium|impactmining|creak", .97),
    (r"attack|hit|bite|injury|hurt", "impactgeneric_light|impactpunch_medium|impactsoft_medium", .53),
    (r"teleport|travel|portal|revive|unbroken|n(un)?_blink", "select|switch|bong|impactbell_heavy", .93),
)
MUSIC_BY_EVENT = {
    "hearth": "town wangmen xuantie",
    "expedition": "wilds waterway duanqiao sunken_city",
    "depths": "abyss catacombs graveyard mine monastery palace",
    "clash": "boss scorched foundry act7_fire_demon act7_water_lord act7_berserker",
    "summit": "final_boss act7_warlock act7_ice_demon act7_plague_mage act7_fallen_king",
    "homeward": "title ending",
}


def run_ffmpeg(*args: str) -> None:
    result = subprocess.run(("ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-nostdin", *args),
                            capture_output=True, text=True, encoding="utf8")
    if result.returncode:
        raise RuntimeError(result.stderr.strip())


def selectors(packs: Path) -> list[tuple[str, Path, str]]:
    clips = []
    for pack in PACKS:
        for clip in sorted((packs / pack).rglob("*.ogg")):
            if clip.stem.lower().startswith("preview"):
                continue
            clips.append((pack, clip, re.sub(r"_?\d+$", "", clip.stem.lower())))
    if len(clips) < 200:
        raise RuntimeError("Expected the three official Kenney sound effect packs.")
    return clips


def build_effect(original: Path, target: Path, clips: list[tuple[str, Path, str]]) -> dict:
    key = original.stem
    event = re.sub(r"_\d+$", "", key)
    digest = hashlib.sha256(key.encode()).digest()
    pattern, duration = next(((pool, seconds) for expr, pool, seconds in ROLLS if re.search(expr, event)),
                             ("impactgeneric_light|impactsoft_medium|impactwood_medium", .78))
    options = [c for c in clips if re.fullmatch(pattern, c[2])]
    if not options:
        raise ValueError(f"No audio sample pool for {event}: {pattern}")
    pack, source, _ = options[int.from_bytes(digest[:2], "little") % len(options)]
    pitch = .86 + (digest[2] / 255) * .25
    if re.search(r"roar|death|voice|scream|growl|quake", event):
        pitch *= .75
    if re.search(r"imp|bat|bubble|bee", event):
        pitch *= 1.18
    rate = round(44100 * pitch)
    path = target / (key + ".ogg")
    # Center, apply short fades and normalize conservatively for concurrent in-game playback.
    filters = (f"aresample=44100,asetrate={rate},aresample=44100,"
               f"atrim=duration={duration},afade=t=in:d=0.004,"
               "areverse,afade=t=in:d=0.025,areverse,highpass=f=42,"
               "volume=3dB,alimiter=limit=0.58:level=false:latency=1")
    run_ffmpeg("-i", str(source), "-map_metadata", "-1", "-af", filters, "-ac", "1", "-ar", "44100",
               "-c:a", "libvorbis", "-q:a", "3", str(path))
    return {"event": event, "path": path.name, "pack": pack, "source": source.name, "bytes": path.stat().st_size}


def blend_loop(master: Path, output: Path) -> dict:
    with tempfile.TemporaryDirectory(prefix="kit_loop_") as work:
        wav = Path(work) / "decoded.wav"
        edit = Path(work) / "loop.wav"
        run_ffmpeg("-i", str(master), "-ac", "2", "-ar", "44100", "-c:a", "pcm_s16le", str(wav))
        with wave.open(str(wav), "rb") as obj:
            n = obj.getnframes()
            if n < 44100 * 40:
                raise ValueError(f"Original score too short: {master.name}")
            samples = array.array("h", obj.readframes(n))
        fade = int(44100 * 1.33)
        seam = array.array("h")
        for i in range(fade):
            alpha = .5 - .5 * math.cos(math.pi * i / (fade - 1))
            for ch in (0, 1):
                before = samples[(n - fade + i) * 2 + ch]
                after = samples[i * 2 + ch]
                seam.append(round(before * (1 - alpha) + after * alpha))
        result = samples[fade * 2 : (n - fade) * 2]
        result.extend(seam)
        peak = max(abs(x) for x in result)
        mean_square = sum(x * x for x in result) / len(result)
        if peak == 0 or mean_square < 1:
            raise ValueError(f"Silent score: {master.name}")
        gain = min(1.15, 25000.0 / peak)
        for i, sample in enumerate(result):
            result[i] = round(sample * gain)
        with wave.open(str(edit), "wb") as obj:
            obj.setnchannels(2)
            obj.setsampwidth(2)
            obj.setframerate(44100)
            obj.writeframes(result.tobytes())
        run_ffmpeg("-i", str(edit), "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", "3", str(output))
        return {"file": output.name, "seconds": round(len(result) / 88200, 2),
                "peak_dbfs": round(20 * math.log10(peak * gain / 32768), 2),
                "rms_dbfs": round(20 * math.log10(math.sqrt(mean_square) * gain / 32768), 2),
                "bytes": output.stat().st_size}


def build(args: argparse.Namespace) -> None:
    sources = selectors(args.kenney)
    sound_out = args.destination / "sfx"
    music_out = args.destination / "music"
    sound_out.mkdir(parents=True, exist_ok=True)
    music_out.mkdir(parents=True, exist_ok=True)
    originals = [p for p in sorted((args.original / "sfx").iterdir()) if p.suffix in EXTENSIONS]
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        sound = list(pool.map(lambda clip: build_effect(clip, sound_out, sources), originals))
    score_files = json.loads(args.score_manifest.read_text(encoding="utf8"))
    tracks = {}
    music = []
    for key, events in MUSIC_BY_EVENT.items():
        master = args.masters / score_files[key]
        output = music_out / (key + ".ogg")
        details = blend_loop(master, output)
        music.append(details)
        tracks.update({event: key for event in events.split()})
    old_events = {p.stem for p in (args.original / "music").iterdir() if p.suffix in EXTENSIONS}
    if old_events != set(tracks):
        raise ValueError(f"Track coverage mismatch: {old_events ^ set(tracks)}")
    (music_out / "tracks.json").write_text(json.dumps(tracks, indent=2, sort_keys=True) + "\n", encoding="utf8")
    report = {"sounds": sound, "tracks": tracks, "music": music}
    (args.destination.parent / "theme-audio-report.json").write_text(json.dumps(report, indent=2), encoding="utf8")
    print(json.dumps({"effects": len(sound), "effect_bytes": sum(x["bytes"] for x in sound),
                      "score_events": len(tracks), "score_cues": len(music), "score_bytes": sum(x["bytes"] for x in music)}))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("original", type=Path)
    parser.add_argument("kenney", type=Path)
    parser.add_argument("masters", type=Path)
    parser.add_argument("score_manifest", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    build(args)

