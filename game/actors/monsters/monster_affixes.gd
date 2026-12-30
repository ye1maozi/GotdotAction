class_name MonsterAffixes


const NAMES := {
	&"swift": "迅捷", &"berserk": "狂暴", &"tough": "坚韧", &"fire": "火焰强化", &"lightning": "闪电强化",
	&"cold": "冰冷光环", &"leech": "吸血", &"teleport": "传送", &"multishot": "多重射击",
}
const CHAMPION_LIFE := 3.0
const CHAMPION_DAMAGE := 1.4
const RANGED_AI := ["ranged.gd", "caster.gd", "reviver.gd"]
const NO_TELEPORT_AI := ["charger.gd", "skirmisher.gd"]


const COLORS := {
	&"fire": Color(1.0, 0.4, 0.15), &"lightning": Color(0.5, 0.75, 1.0), &"cold": Color(0.6, 0.9, 1.0),
	&"leech": Color(0.7, 0.3, 0.9),
}


static func roll(m: Monster, tier: String, level_tier: int, rng: RandomNumberGenerator, extra := 0) -> void:
	if tier == "champion":
		m.max_life *= CHAMPION_LIFE
		m.life = m.max_life
		m.damage_mult *= CHAMPION_DAMAGE
		m.bob.scale = Vector2(1.1, 1.1)
		m.anim.tint = m.anim.tint * Color(0.8, 0.88, 1.15)
	var n: int = Tiers.affix_count(level_tier, tier) + extra
	var pool: Array = NAMES.keys()
	var ai := String(m.def.get("ai", "")).get_file()
	if not ai in RANGED_AI:
		pool.erase(&"multishot")
	if ai in NO_TELEPORT_AI:
		pool.erase(&"teleport")
	for a in m.affixes:
		pool.erase(a)
	for i in n:
		if pool.is_empty():
			break
		var a: StringName = pool[rng.randi_range(0, pool.size() - 1)]
		pool.erase(a)
		m.affixes.append(a)
	apply(m)
	m.ensure_ring()


static func apply(m: Monster) -> void:
	for a in m.affixes:
		match a:
			&"swift":
				m.move_speed *= 1.5
				m.attack_speed *= 1.4
			&"berserk":
				m.damage_mult *= 1.5
				m.anim.tint = m.anim.tint * Color(1.0, 0.6, 0.55)
			&"tough":
				m.max_life *= 2.0
				m.life = m.max_life
				m.knockback_resist = 1.0
				if m.body_height < 50.0:
					m.bob.scale *= 1.15


static func describe(m: Monster) -> String:
	var parts: Array = []
	for a in m.affixes:
		parts.append(NAMES.get(a, String(a)))
	return " · ".join(parts)
