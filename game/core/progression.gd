class_name Progression


const Damage = preload("res://framework/combat/damage_rules.gd")
const CurveRule = preload("res://framework/progression/level_curve.gd")
const MAX_LEVEL := 70

const TYPE_MULT := {"normal": 1.0, "champion": 3.0, "elite": 5.0, "boss": 20.0, "act_boss": 30.0}


const KILLS_PER_LEVEL := [[1, 12], [5, 25], [9, 50], [12, 150], [15, 240], [18, 270], [22, 280], [26, 300], [30, 340],
	[40, 400], [50, 650], [60, 950], [69, 1300]]
const GOLD_PILE := 5.5
const LEVEL_GAP := 5


const GAP_FREE := 10
const GAP_STEP := 1.06
const HIGH_LIFE_GROWTH := 1.04
const HIGH_DMG_GROWTH := 1.03
const GAP_PENALTY := 0.2


const REF_HIT_1 := 8.0
const REF_HIT_GROWTH := 1.05
const REF_LIFE_1 := 150.0
const REF_LIFE_PER_LEVEL := 15.0
const HITS_PER_MONSTER := 1.2


static func ref_hit(level: int) -> float:
	return REF_HIT_1 * pow(REF_HIT_GROWTH, maxi(level, 1) - 1)


static func ref_life(level: int) -> float:
	return REF_LIFE_1 + REF_LIFE_PER_LEVEL * (maxi(level, 1) - 1)


static func monster_life(level: int) -> float:
	if level <= MAX_LEVEL:
		return HITS_PER_MONSTER * ref_hit(level)
	return HITS_PER_MONSTER * ref_hit(MAX_LEVEL) * pow(HIGH_LIFE_GROWTH, level - MAX_LEVEL)


static func monster_hit(ratio: float, attacker_level: int, victim_level: int) -> float:
	var amount := ratio * ref_life(attacker_level)
	if attacker_level > MAX_LEVEL:
		amount *= pow(HIGH_DMG_GROWTH, attacker_level - MAX_LEVEL)
	return amount * gap_mult(attacker_level, victim_level)


static func level_gap(attacker_level: int, victim_level: int) -> int:
	return mini(attacker_level, MAX_LEVEL) - victim_level


static func gap_mult(attacker_level: int, victim_level: int) -> float:
	var g := level_gap(attacker_level, victim_level) - GAP_FREE
	return pow(GAP_STEP, g) if g > 0 else 1.0


static func player_base_life(level: int) -> float:
	return 100.0 + 10.0 * (maxi(level, 1) - 1)


const NAKED_RATIO := [[1, 0.704], [15, 0.629], [30, 0.568], [35, 0.489], [45, 0.45], [50, 0.388], [62, 0.335]]
const WHITE_RATE := 1.3
const REF_ARMOR_PER_LEVEL := 12.5

const SPELL_PER_WHITE := 1.3 * 1.025 / (0.7 / 0.42 * 1.1)


static func naked_ratio(level: int) -> float:
	var r := float(NAKED_RATIO[0][1])
	for p in NAKED_RATIO:
		if level >= int(p[0]):
			r = float(p[1])
	return r


static func white_avg(level: int) -> float:
	return naked_ratio(level) * ref_hit(level)


static func ref_armor(level: int) -> float:
	return REF_ARMOR_PER_LEVEL * maxi(level, 1)


static func unit(kind: String, level: int) -> float:
	match kind:
		"hit":
			return ref_hit(level) / 100.0
		"life":
			return player_base_life(level) / 100.0
		"armor":
			return ref_armor(level) / 100.0
	return 1.0


static func exp_kill(level: int) -> float:
	return 5.0 + 1.5 * (maxi(level, 1) - 1)


static func kills_per_level(level: int) -> float:
	return CurveRule.interpolate(KILLS_PER_LEVEL, level)


static func exp_to_next(level: int) -> int:
	return roundi(kills_per_level(level) * exp_kill(level))


static func gold_unit(level: int) -> float:
	return GOLD_PILE * pow(REF_HIT_GROWTH, maxi(level, 1) - 1)


static func price(units: float, level: int) -> int:
	return maxi(1, roundi(units * gold_unit(level)))


static func monster_exp(monster_level: int, player_level: int, type := "normal") -> int:
	var e := exp_kill(monster_level) * float(TYPE_MULT.get(type, 1.0))
	if player_level - monster_level >= LEVEL_GAP:
		e *= GAP_PENALTY
	return maxi(1, roundi(e))


static func spell_base(level: int) -> float:
	return white_avg(level) * SPELL_PER_WHITE


static func add_exp(c: Dictionary, amount: int) -> int:
	var ups := CurveRule.grant(c, amount, MAX_LEVEL, exp_to_next)
	if ups == 0:
		return 0
	c.skill_points = int(c.get("skill_points", 0)) + ups
	return ups


static func exp_ratio(c: Dictionary) -> float:
	var lv := int(c.get("level", 1))
	if lv >= MAX_LEVEL:
		return 1.0
	return float(c.get("exp", 0)) / float(exp_to_next(lv))


static func armor_reduction(armor: float, attacker_level: int) -> float:
	return Damage.armor_reduction(armor, 50.0 * maxi(attacker_level, 1), 0.75)
