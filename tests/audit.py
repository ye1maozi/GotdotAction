"""Check the shipping game's dependencies. Use --compare with the offline reference."""
from collections import Counter, defaultdict
from pathlib import Path
import argparse
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--compare", nargs="?", const=ROOT.parent / "PixelDarkGod", type=Path)
args = parser.parse_args()
errors = []


def code(root, folder):
    return {p.relative_to(root).as_posix(): p.read_text(encoding="utf-8-sig")
            for p in sorted((root / folder).rglob("*.gd"))}


def methods(body):
    return set(re.findall(r"^(?:static )?func (\w+)\(", body, re.M))


def inheriting(body):
    parent = re.search(r'^extends "res://([^"]+)"', body, re.M)
    return parent[1] if parent else None


game = code(ROOT, "game")
core = code(ROOT, "framework")
if not game or not core:
    sys.exit("Missing game or framework")
classes = set(re.findall(r"^class_name (\w+)", "\n".join(game.values()), re.M))
config = (ROOT / "project.godot").read_text(encoding="utf-8-sig")
classes.update(re.findall(r'^(\w+)="\*res://game/', config, re.M))
# Keep rules callable without any open screen. Limit write checks to already
# migrated screens, since other menus still have their original orchestration.
rule_files = {
    "game/core/stat_block.gd", "game/core/skill_training.gd",
    "game/items/equipment.gd", "game/items/inventory_actions.gd",
    "game/items/merchant.gd", "game/items/stash_actions.gd",
}
session_rules = (rule_files - {"game/core/stat_block.gd"}) | {
    "game/core/character_session.gd", "game/quests/quest_rewards.gd",
    "game/items/world_drops.gd", "game/actors/player/player_triggers.gd",
    "game/world/map_layout.gd", "game/core/endgame_rewards.gd",
    "game/items/alchemy.gd", "game/quests/quest_completion.gd", "game/world/level_encounter.gd",
}
rule_files.update(session_rules)
screens = {f"game/ui/screens/{name}_screen.gd" for name in ("inventory", "merchant", "stash", "skill", "alchemy")}
view_symbols = {"Control", "Node2D", "GameFeel", "Sfx", "Texture2D", "Color", "FxArt"}
for path, body in game.items():
    if path.startswith(("game/ui/", "game/fx/")):
        view_symbols.update(re.findall(r"^class_name (\w+)", body, re.M))
for path in sorted(rule_files | screens):
    if path not in game:
        errors.append("Missing layer " + path)
        continue
    body = re.sub(r"(?m)^\s*#.*$", "", game[path])
    if path in rule_files:
        if path in session_rules and re.search(r"\b(SaveManager|World|Quests)\b|\b(Items\.state|MercDefs\.current)\(", body):
            errors.append(f"Global state dependency in {path}")
        bad = view_symbols.intersection(re.findall(r"\b\w+\b", body))
        if path == "game/world/level_encounter.gd":
            bad.discard("Node2D")  # Parent for instantiated gameplay actors.
        if bad or re.search(r"res://game/(ui|fx)/", body):
            errors.append(f"Presentation dependency in {path}: {sorted(bad)}")
    else:
        for line_no, line in enumerate(body.splitlines(), 1):
            if re.search(r"\bSaveManager\.(mark_dirty|save_current)\(|\bItems\.(socket|add_material|sort_items|lock_best_copies)\("
                         r"|\.(gold|potions|skill_points|skills|locked|free_reset_used)\s*[+\-]?=(?!=)"
                         r"|\.(backpack|stash|buyback|equipped|materials|merc)\.(erase|append|remove_at|clear|push_front)\(", line):
                errors.append(f"Direct gameplay mutation at {path}:{line_no}")
for path in ("game/actors/monsters/monster.gd", "game/actors/player/player.gd"):
    body = re.search(r"^func status_list\(\).*?(?=^\S|\Z)", game[path], re.M | re.S)
    if not body or re.search(r'"(color|short|icon)"|\bColor\(|\bicon_for\(', body.group()):
        errors.append(f"Invalid status snapshot in {path}")
if re.search(r"\bWorld\.", game["game/quests/quests.gd"]):
    errors.append("Quest objectives depend on World")
for path in screens:
    if re.search(r"\b(SaveManager\.current|Items\.state\()", game[path]):
        errors.append(f"Screen bypasses character session in {path}")
for path, body in game.items():
    if re.search(r"\bCombat\.(hit_src|hit_elem|kill_elem|number_color|pierce_hit|hitter)\b", body):
        errors.append(f"Shared hit state in {path}")
if re.search(r"static var (hit_src|hit_elem|kill_elem|number_color|pierce_hit|hitter)\b", game["game/combat/combat.gd"]):
    errors.append("Shared hit state declaration")
if re.search(r"^static var ", game["game/combat/combat.gd"], re.M):
    errors.append("Combat instance state must be owned by the scene")
for path, body in game.items():
    if path != "game/main/main.gd" and re.search(r"\b(SaveManager|Sfx|GameFeel|Gg|Tuning)\b|\bMusic\.play\(", body):
        errors.append(f"Autoload access outside composition root in {path}")
    if re.search(r"\bSettingsScreen\.(?!new\(|PAGES\b)", body):
        errors.append(f"Global settings access in {path}")
    if path != "game/combat/combat.gd" and re.search(r"\.(get_nodes_in_group|get_first_node_in_group)\(", body):
        errors.append(f"Unscoped scene group access in {path}")
    if path.startswith("game/world/") and re.search(r"^static var current\b", body, re.M):
        errors.append(f"Global map object in {path}")
    if re.search(r"\bCombat\.(hit_as|hurt_friend|awake|corpse_life|player|allies|map|bounds|town|corpses|remains|fx_air|fx_ground|shooters|on_search|on_summon)\b", body):
        errors.append(f"Global encounter reference in {path}")
print(f"Layer checks {len(rule_files)} rule files, {len(screens)} screens, 2 status providers")

users = defaultdict(set)
references = Counter()
for path, body in {**game, **core}.items():
    stripped = re.sub(r"(?m)^\s*#.*$", "", body)
    references.update(re.findall(r"\b\w+\b", stripped))
    for ref in re.findall(r'(?:preload\(|load\(|extends\s+)"res://(framework/[^"]+\.gd)"', stripped):
        if ref not in core:
            errors.append(f"Broken dependency {path} -> {ref}")
        users[ref].add(path)
    if path in core:
        forbidden = classes.intersection(re.findall(r"\b\w+\b", stripped))
        if forbidden or re.search(r"res://(?!framework/)", stripped):
            errors.append(f"Game dependency in {path}: {sorted(forbidden)}")
reachable = set(game)
while True:
    extra = {name for name, callers in users.items() if callers & reachable} - reachable
    if not extra:
        break
    reachable.update(extra)
for name, body in core.items():
    if name not in reachable:
        errors.append("Unreferenced module " + name)
    for method in methods(body):
        if method not in {"_init", "_ready"} and references[method] == 1:
            errors.append(f"No other reference for {name}:{method}")
    print(name, "<-", ", ".join(sorted(users[name])))
print(f"Modules {len(core)} | game scripts {len(game)} | framework declarations {sum(len(methods(s)) for s in core.values())}")


def compare(source):
    baseline = code(source, "game")
    if not baseline:
        sys.exit("No reference game scripts found")
    setting = (source / "project.godot").read_text(encoding="utf-8-sig")
    def normalized(s):
        return re.sub(r"^config/(name|custom_user_dir_name)=.*$", "", s, flags=re.M)
    # Tuning and rewarded offers are created per settings owner and per session.
    for name, file in (("Tuning", "tuning"), ("Gg", "gg")):
        setting = setting.replace(f'{name}="*res://game/core/{file}.gd"\n', "")
    if normalized(config) != normalized(setting) or re.search(r'^config/custom_user_dir_name="PixelDarkGod-Desktop"', config, re.M):
        errors.append("Unexpected project settings or shared save folder")
    # These World methods now run in each Level's encounter component.
    encounter_moves = {
        "_tick_sleep": "tick_sleep", "_tick_waves": "tick_waves",
        "_on_mob_died": "on_mob_died", "_fire_all_waves": "fire_all_waves",
        "_final_waves_left": "final_waves_left",
        "_tick_pending": "_tick_pending", "_spawn_pending": "_spawn_pending",
        "_build_pending": "_build_pending", "_spawn_block_pending": "_spawn_block_pending",
        "_on_region_mob_died": "_on_region_mob_died",
        "_fire_wave": "_fire_wave", "_spawn_wave": "_spawn_wave",
    }
    encounter_methods = methods(game["game/world/level_encounter.gd"])
    differences = []
    required = 0
    for path, body in baseline.items():
        original = methods(body)
        required += len(original)
        current = game.get(path, "")
        if current != body:
            differences.append(path)
        public = methods(current)
        parent = inheriting(current)
        if parent in core:
            public.update(methods(core[parent]))
        if path == "game/world/world.gd":
            public.update(old for old, new in encounter_moves.items() if new in encounter_methods)
        if path not in game or original - public:
            errors.append(f"Missing {path} {sorted(original - public)}")
    print(f"Reference {len(baseline)} scripts, {required} top-level methods, {len(differences)} adapted")
    for path in differences:
        print("ADAPTED", path)
    counts = Counter()
    for folder in ("assets", "game", "data"):
        if not (source / folder).is_dir():
            errors.append(f"Missing baseline {folder}")
        for p in (source / folder).rglob("*"):
            if not p.is_file() or p.suffix == ".gd":
                continue
            rel = p.relative_to(source)
            target = ROOT / rel
            counts[p.suffix] += 1
            if not target.is_file() or target.read_bytes() != p.read_bytes():
                errors.append(f"Missing or changed {rel}")
    print("Compared files", dict(counts))


if args.compare:
    compare(args.compare.resolve())
if errors:
    sys.exit("\n".join(errors))
print("AUDIT_PASS")
