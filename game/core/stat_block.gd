class_name StatBlock


const Mods = preload("res://framework/progression/modifiers.gd")
const FISTS := {"dmg_min": 1, "dmg_max": 3, "atk_speed": 1.0, "crit": 0.05}
const BASE_CRIT_MULT := 1.5
const RES_CAP := 75.0
const RES_FLOOR := -100.0
const MERC_RES := 20.0
const BLOCK_CAP := 50.0
const CDR_CAP := 50.0
const PERM_LEVEL := 15

var level := 1
var sum := {}
var weapon: Dictionary = {}
var weapon_art := "sword"
var two_hand := false
var has_shield := false
var shield_art := ""
var weapon_tier := 1
var shield_tier := 1
var dmg_min := 1.0
var dmg_max := 3.0
var spell_min := 1.0
var spell_max := 3.0
var elem := 0.0
var atk_speed := 1.0
var base_aps := 1.0
var crit := 0.05
var crit_mult := BASE_CRIT_MULT
var armor := 0.0
var life := 150.0
var block := 0.0
var res := {"fire": 0.0, "cold": 0.0, "light": 0.0, "poison": 0.0}
var res_penalty := 0.0
var res_over := {}
var move_speed := 0.0
var magic_find := 0.0
var gold_find := 0.0
var skill_bonus := {}
var effects := {}
var cost_mult := 1.0
var life_steal := 0.0
var life_regen := 0.0
var resource_max := 0.0
var resource_on_hit := 0.0
var resource_regen := 0.0
var extra_drop := 0.0
var cdr := 0.0
var skill_area := 0.0
var magic := {}
var cls := ""


const MERC_STATS := ["life_max", "life_pct", "phys_flat", "phys_pct", "fire_dmg", "cold_dmg", "light_dmg", "poison_dmg",
	"atk_speed", "crit_chance", "crit_dmg", "armor_flat", "armor_pct", "block", "res_all", "res_fire", "res_cold", "res_light", "res_poison",
	"life_regen", "life_steal", "spell_flat"]
const FULL := 2
const MERC_EFFECTS := ["elem_ward", "echo_strike"]


static func merc_uses(bonus: Dictionary) -> bool:
	if bonus.get("effect") != null and String(bonus.effect) != "":
		return String(bonus.effect) in MERC_EFFECTS
	return (bonus.get("mods", []) as Array).any( func(m): return String(m.stat) in MERC_STATS)


const MAGIC_KEYS := ["spell_dmg", "proj_dmg", "extra_proj", "proj_pierce", "area_dmg", "duration", "dot_dmg", "cast_speed",
	"burn_dmg", "freeze_chance", "shock_jumps", "regen_pct", "minion_life", "minion_dmg", "minion_speed", "curse_area", "curse_time", "shout_time",
	"minion_leech", "minion_count", "spell_flat"]


static func compute(equipped: Dictionary, level: int, merc := false, session: CharacterSession = null) -> StatBlock:
	return compute_for(session if session != null else CharacterSession.new({}, {}), equipped, level, merc)


static func compute_for(session: CharacterSession, equipped: Dictionary, level: int, merc := false) -> StatBlock:
	var sb := StatBlock.new()
	sb.level = level
	sb.cls = "merc" if merc else session.class_id()
	var base_armor := _collect_equipment(sb, equipped, level)
	_collect_progression(sb, level, merc, session)
	_resolve_stats(sb, base_armor, level, merc, session)
	return sb


static func _collect_equipment(sb: StatBlock, equipped: Dictionary, level: int) -> float:
	var base_armor := 0.0
	var sets := {}
	var set_up := {}
	for slot in equipped:
		var it: Dictionary = equipped[slot]
		for m in it.get("mods", []):
			if m.stat == "armor_pct":
				continue
			Mods.add(sb.sum, m.stat, float(m.value))
		var uid := String(it.get("unique_id", ""))
		if uid != "" and Items.unique(uid).get("effect") != null:
			Mods.strongest(sb.effects, String(Items.unique(uid).effect), FULL)
		var rw := Items.runeword_of(it)
		if rw.get("effect") != null and not rw.is_empty():
			Mods.strongest(sb.effects, String(rw.effect), FULL)
		if String(it.get("set_piece", "")) != "":
			var sid := String(Items.set_piece(String(it.set_piece)).get("set_id", ""))
			sets[sid] = int(sets.get(sid, 0)) + 1
			var bl := Items.special_boost(it)
			set_up[sid] = mini(int(set_up.get(sid, bl)), bl)
		base_armor += Items.item_armor(it)
		var b := Items.base(String(it.get("base_id", "")))
		if b.has("spell"):
			Mods.add(sb.sum, "spell_dmg", float(b.spell))
		if slot == "weapon":
			sb.weapon = b.duplicate()
			var wd := Items.weapon_damage(b, int(it.get("ilvl", 1)))
			if wd != Vector2.ZERO:
				sb.weapon.dmg_min = wd.x
				sb.weapon.dmg_max = wd.y
			var sd := Items.spell_damage(b, int(it.get("ilvl", 1)))
			sb.weapon.spell_min = sd.x
			sb.weapon.spell_max = sd.y
			sb.weapon_art = String(b.get("weapon_art", "sword"))
			sb.two_hand = it.get("two_hand", false)
			sb.weapon_tier = _tier(String(it.get("base_id", "")))
		if slot == "offhand":
			sb.has_shield = true
			var oid := String(it.get("base_id", ""))
			sb.shield_art = "tower_shield" if oid.begins_with("tower") else ("orb" if oid.begins_with("orb") else ("skull" if oid.begins_with("skull") else "shield"))
			sb.block += float(b.get("block", 0.0)) * 100.0
			sb.shield_tier = _tier(String(it.get("base_id", "")))

	_apply_sets(sb, level, sets, set_up)
	return base_armor


static func _apply_sets(sb: StatBlock, level: int, sets: Dictionary, set_up: Dictionary) -> void:
	for st in Items.table("sets"):
		var n := int(sets.get(String(st.id), 0))
		for bonus in preload("res://framework/progression/set_bonuses.gd").unlocked(st, n):
			var set_lv := int(Items.set_piece(String(st.pieces[0].id)).get("req_level", 1)) if not st.pieces.is_empty() else 1
			var up := int(set_up.get(String(st.id), 0))
			for m in bonus.get("mods", []):
				var v := Items.special_scaled(String(m.stat), float(m.value), set_lv, up)
				if not m.has("unit"):
					v = roundf(v)
				Mods.add(sb.sum, m.stat, Items.fixed_value(m, v, level) if m.has("unit")
					else Items.scaled(String(m.stat), v, set_lv, level))
			if bonus.get("effect") != null:
				var lv_e := int(bonus.get("effect_level", FULL))
				Mods.strongest(sb.effects, String(bonus.effect), lv_e)


static func _collect_progression(sb: StatBlock, level: int, merc: bool, session: CharacterSession) -> void:
	if merc:
		return
	var perm := preload("res://game/quests/quest_rewards.gd").perm_mods(session)
	for k in perm:
		Mods.add(sb.sum, k, Items.scaled(String(k), float(perm[k]), PERM_LEVEL, level))
	Mods.merge(sb.sum, preload("res://game/core/endgame_rewards.gd").power_mods(session.hero))
	var s := sb.sum
	for id in SkillDefs.all_ids(false, sb.cls):
		sb.skill_bonus[id] = int(s.get("skill_" + id, 0.0) + s.get("all_skills", 0.0))

	var kind := SkillDefs.weapon_kind(sb.weapon_art) if not sb.weapon.is_empty() else ""
	var pm := SkillDefs.passive_mods(func(id): return session.skill_rank(id, sb.skill_bonus), kind, sb.cls)
	Mods.merge(s, pm)


static func _resolve_stats(sb: StatBlock, base_armor: float, level: int, merc: bool, session: CharacterSession) -> void:
	var s := sb.sum
	var w: Dictionary = sb.weapon if not sb.weapon.is_empty() else FISTS
	var flat := float(s.get("phys_flat", 0.0))
	var pct := float(s.get("phys_pct", 0.0))
	sb.dmg_min = Mods.scaled(float(w.dmg_min), flat, pct)
	sb.dmg_max = Mods.scaled(float(w.dmg_max), flat, pct)
	var wsp := Vector2(float(w.get("spell_min", Items.FIST_SPELL.x)), float(w.get("spell_max", Items.FIST_SPELL.y)))
	sb.spell_min = maxf(wsp.x + float(s.get("spell_flat", 0.0)), 1.0)
	sb.spell_max = maxf(wsp.y + float(s.get("spell_flat", 0.0)), 1.0)
	sb.elem = float(s.get("fire_dmg", 0.0)) + float(s.get("cold_dmg", 0.0)) + float(s.get("light_dmg", 0.0)) + float(s.get("poison_dmg", 0.0)) / 3.0
	sb.base_aps = float(w.atk_speed)
	sb.atk_speed = 1.0 + float(s.get("atk_speed", 0.0)) / 100.0
	sb.crit = float(w.crit) + float(s.get("crit_chance", 0.0)) / 100.0
	sb.crit_mult = BASE_CRIT_MULT + float(s.get("crit_dmg", 0.0)) / 100.0
	sb.armor = Mods.scaled(base_armor, float(s.get("armor_flat", 0.0)), float(s.get("armor_pct", 0.0)))
	sb.life = Mods.scaled(Progression.player_base_life(level), float(s.get("life_max", 0.0)), float(s.get("life_pct", 0.0)))
	sb.block = minf(sb.block + float(s.get("block", 0.0)), BLOCK_CAP)
	var all := float(s.get("res_all", 0.0)) + (MERC_RES if merc else 0.0)
	sb.res_penalty = 0.0 if merc else Tiers.res_penalty(Tiers.eff(int(session.hero.get("tier", 0)), session.region))
	for k in sb.res:
		var raw := float(s.get("res_" + k, 0.0)) + all + sb.res_penalty
		sb.res[k] = clampf(raw, RES_FLOOR, RES_CAP)
		sb.res_over[k] = maxf(raw - RES_CAP, 0.0)
	sb.move_speed = float(s.get("move_speed", 0.0))
	sb.magic_find = float(s.get("magic_find", 0.0))
	sb.gold_find = float(s.get("gold_find", 0.0))
	sb.cost_mult = maxf(1.0 - float(s.get("cost_reduction", 0.0)) / 100.0, 0.2)
	sb.life_steal = float(s.get("life_steal", 0.0))
	sb.life_regen = float(s.get("life_regen", 0.0))
	sb.resource_max = float(s.get("resource_max", 0.0))
	sb.resource_on_hit = float(s.get("resource_on_hit", 0.0))
	sb.resource_regen = float(s.get("resource_regen", 0.0))
	sb.extra_drop = float(s.get("extra_drop", 0.0))
	sb.cdr = minf(float(s.get("cooldown", 0.0)), CDR_CAP)
	sb.skill_area = float(s.get("skill_area", 0.0))
	for k in MAGIC_KEYS:
		if float(s.get(k, 0.0)) != 0.0:
			sb.magic[k] = float(s[k])


static func _tier(base_id: String) -> int:
	var t := base_id.get_slice("_", base_id.get_slice_count("_") - 1)
	return clampi(int(t), 1, 3) if t.is_valid_int() else 1


func has(effect: String) -> bool:
	return effects.has(effect)


func effect_level(effect: String) -> int:
	return int(effects.get(effect, 0))


func dps() -> float:
	var avg := (dmg_min + dmg_max) * 0.5 + elem
	return avg * base_aps * atk_speed * (1.0 + crit * (crit_mult - 1.0))


# Stable stat IDs for comparisons. Formatting and display precision belong to the view.
func display() -> Dictionary:
	var out := {
		"dps": dps(), "armor": armor, "life": life, "block": block,
		"res_fire": res.fire, "res_cold": res.cold, "res_light": res.light, "res_poison": res.poison,
		"atk_speed": (atk_speed - 1.0) * 100.0, "crit_chance": crit * 100.0, "move_speed": move_speed, "magic_find": magic_find,
	}
	if cls == "mage" or cls == "necro":
		out["spell_avg"] = (spell_min + spell_max) * 0.5
		out["spell_dmg"] = float(magic.get("spell_dmg", 0.0))
		out["cast_speed"] = float(magic.get("cast_speed", 0.0))
		out["regen_pct"] = float(magic.get("regen_pct", 0.0))

	out["cost_pct"] = - (1.0 - cost_mult) * 100.0
	out["all_skills"] = float(sum.get("all_skills", 0.0))
	if cls == "necro":
		out["minion_dmg"] = float(magic.get("minion_dmg", 0.0))
		out["minion_life"] = float(magic.get("minion_life", 0.0))
		out["minion_count"] = float(magic.get("minion_count", 0.0))
	return out


static func diff(new_sb: StatBlock, old_sb: StatBlock) -> Dictionary:
	var a := new_sb.display()
	var b := old_sb.display()
	var out := {}
	for k in a:
		var d := float(a[k]) - float(b[k])
		if d != 0.0:
			out[k] = d
	return out
