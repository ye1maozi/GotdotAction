class_name Tiers


const LIST := [
	{"name": "剧情", "level": 0, "res": 0.0, "affix": {"champion": 0, "elite": 1}, "boss_life": 1.6, "boss_dmg": 1.2},
	{"name": "噩梦 Ⅰ", "level": 35, "res": -40.0, "affix": {"champion": 1, "elite": 2}, "boss_life": 1.6, "boss_dmg": 1.2},
	{"name": "噩梦 Ⅱ", "level": 40, "res": -50.0, "affix": {"champion": 1, "elite": 2}, "boss_life": 1.6, "boss_dmg": 1.2},
	{"name": "噩梦 Ⅲ", "level": 45, "res": -60.0, "affix": {"champion": 1, "elite": 2}, "boss_life": 1.6, "boss_dmg": 1.2},
]
const GROUPS := ["剧情", "噩梦", "深渊"]
const SUBS := ["Ⅰ", "Ⅱ", "Ⅲ"]


const ABYSS := 4
const ABYSS_MAX := 999
const ABYSS_RES := -60.0
const ABYSS_OPEN_LEVEL := 45

const LATE_ACTS_LEVEL := 45

const ABYSS_LOOT_CAP := 12
const KEY_MIN_TIER := 1

const ABYSS_MILESTONES := [3, 6, 9, 12, 15, 18]
const MILESTONE_KEY := 1000
const ECHO_BOSS := {"life": 2.5, "dmg": 1.4}

const CLEAR_SKILL := 1
const CLEAR_RES := 5.0

const BONUS_COUNT := 3
const BONUS_EXP := 1.5
const BONUS_MF := 50.0
const BONUS_GOLD := 50.0

static func count() -> int:
	return LIST.size()


static func is_abyss(t: int) -> bool:
	return t >= ABYSS


static func layer(t: int) -> int:
	return t - ABYSS if t >= ABYSS else -1


static func tier_name(t: int) -> String:
	if t >= ABYSS:
		return "深渊 第 %d 层" % (t - ABYSS)
	return String(LIST[clampi(t, 0, LIST.size() - 1)].name)


static func eff(t: int, region: StringName) -> int:
	if region == &"" or RegionDefs.is_echo(region):
		return t
	var act := RegionDefs.act_of(region)
	if act <= 2 and t > 3:
		return 3
	if act >= 4 and t < 3:
		return 3
	return t


static func now(session: CharacterSession) -> int:
	return eff(session.tier(), session.region)


static func level(t: int) -> int:
	if t >= ABYSS:
		return AbyssConfig.level(t - ABYSS)
	return int(LIST[clampi(t, 0, LIST.size() - 1)].level)


static func mob_mults_of(t: int, region: StringName) -> Vector2:
	if region == &"" or RegionDefs.is_echo(region) or RegionDefs.is_town(region):
		return Vector2.ONE
	var e := eff(t, region)
	return Vector2(AbyssConfig.life_mult(e - ABYSS), AbyssConfig.dmg_mult(e - ABYSS)) if e >= ABYSS else Vector2.ONE


static func set_mob_mults(ctx: Combat, t: int, region: StringName) -> void:
	ctx.mob_mult = mob_mults_of(t, region)


static func boss_mult(t: int, echo := false) -> Dictionary:
	if echo:
		return ECHO_BOSS
	var e: Dictionary = LIST[clampi(t, 0, LIST.size() - 1)]
	return {"life": float(e.get("boss_life", 1.0)), "dmg": float(e.get("boss_dmg", 1.0))}


static func res_penalty(t: int) -> float:
	if t >= ABYSS:
		return ABYSS_RES
	return float(LIST[clampi(t, 0, LIST.size() - 1)].get("res", 0.0))


static func affix_count(t: int, kind: String) -> int:
	if t >= ABYSS:
		var l := t - ABYSS
		if kind == "elite":
			return 2 if l < 6 else 3
		return 2 if l >= 12 else 1
	return int(LIST[clampi(t, 0, LIST.size() - 1)].affix.get(kind, 0))


static func loot_step(t: int) -> int:
	if t >= ABYSS:
		return 3 + mini(t - ABYSS, ABYSS_LOOT_CAP)
	return t


static func group_of(t: int) -> int:
	if t <= 0:
		return 0
	return 1 if t < ABYSS else 2


static func sub_of(t: int) -> int:
	if t <= 0:
		return 0
	return t - 1 if t < ABYSS else t - ABYSS


static func index(group: int, sub: int) -> int:
	if group <= 0:
		return 0
	if group == 1:
		return clampi(sub, 0, 2) + 1
	return ABYSS + clampi(sub, 0, ABYSS_MAX)


static func bonus_pool(session: CharacterSession) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in RegionDefs.ORDER:
		if RegionDefs.is_town(id) or RegionDefs.is_side(id) or not RegionDefs.has_waypoint(id):
			continue
		if RegionDefs.get_def(id).get("level", []).is_empty() or not session.waypoint_active(id):
			continue
		out.append(id)
	return out


static func bonus_names(session: CharacterSession) -> String:
	var names: Array[String] = []
	for r in session.hero.get("bonus_maps", []):
		names.append(String(RegionDefs.get_def(StringName(r)).get("title", r)))
	return "、".join(names)


static func roll_bonus(session: CharacterSession, rng: RandomNumberGenerator) -> Array:
	var pool := bonus_pool(session)
	MapGenerator._shuffle(pool, rng)
	var out: Array = []
	var acts := {}
	for id in pool:
		if out.size() >= BONUS_COUNT:
			break
		var a := RegionDefs.act_of(id)
		if not acts.has(a):
			acts[a] = true
			out.append(String(id))
	for id in pool:
		if out.size() >= BONUS_COUNT:
			break
		if not String(id) in out:
			out.append(String(id))
	return out
