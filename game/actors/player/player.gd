class_name Player
extends Actor


const Gate = preload("res://framework/combat/trigger_gate.gd")
const EffectSet = preload("res://framework/combat/effect_set.gd")

const PlayerTriggers = preload("res://game/actors/player/player_triggers.gd")

signal cast_enhanced(element: String)
signal star_started
signal heavy_hit
signal blocked_hit
signal survived_lethal
signal critical_hit(target: Actor, direction: Vector2)
signal killing_hit(direction: Vector2, spell: bool)
signal injury(ratio: float, origin: Vector2, element: StringName, heavy: bool, stagger: bool)
signal armor_break_changed(remaining: float)
signal elite_power_started
signal spirit_started
signal tide_started
signal retaliated
signal soul_harvested(origin: Vector2)
signal ward_started(element: String)
signal skill_started(skill: Skill, aim: Variant)
signal ride_refused(skill_name: String)


const RIDE_BLOCKED := ["leap", "teleport", "chain_axe"]

const BASE_LIFE := 400.0
const BASE_SPEED := 128.0
const CRIT_MULT := 1.5
const POTION_MAX := 20
const POTION_COOLDOWN := 3.0
const ACQUIRE_RANGE := 200.0
const BREAKABLE_AIM := 36.0
const HEAVY_HIT := 0.1
const LOCK_RANGE := 320.0
const STAGGER_RATIO := 0.15
const STAGGER_TIME := 0.3
const REQUEST_BUFFER := 0.25
const ATK_SPEED_CAP := 1.75
const STEAL_CAP := 25.0
const LEECH_TARGETS := 3
const FRENZY_MAX := 5
const FRENZY_TIME := 3.0

const KILL_HEAL := 0.03
const RETALIATE_RANGE := 48.0
const RETALIATE_MULT := 0.5
const BLOCK_RAGE := 10.0
const LOW_LIFE := 0.3
const LOW_LIFE_BONUS := 0.3
const FULL_RAGE_BONUS := 0.25
const STRIKE_MULT := 0.6
const WHIRL_RAGE := 2.0
const WHIRL_RAGE_MAX := 3
const WHIRL_ONHIT := 0.25

const SWORD_ECHO := 0.08
const THORNS_NEAR := 40.0
const AUTO_WARCRY := 0.1

const CHAIN_TICK_WEAK := 1.0
const CHAIN_TARGETS_WEAK := 2
const DANCER_STACKS_WEAK := 1
const WARD_RES_WEAK := 12.0
const ECHO_STRIKE_CD_WEAK := 10.0
const CHAIN_RAPID_EVERY_WEAK := 5
const CHAIN_RAPID_COST_WEAK := 0.75
const EMBER_MANA_WEAK := 0.015
const CHAIN_TICK := 0.5
const CHAIN_TARGETS := 3
const CHAIN_RANGE := 128.0
const CHAIN_MULT := 0.3

const WATCH_SKILLS := ["bone_spear", "bone_spirit", "bone_teeth", "corpse_explosion"]
const SALT_BONUS := 1.15
const SALT_CHILL := 0.3
const SALT_TIME := 2.0
const LATE_BELL_EVERY := 6
const LATE_BELL_R := 3.0 * 32.0
const LATE_BELL_DMG := 0.8
const SPIRE_EVERY := 5
const SPIRE_RANGE := 7.0 * 32.0
const SPIRE_R := 1.2 * 32.0
const SPIRE_DMG := 2.0
const SPIRE_FREEZE := 1.5
const PLAGUE_EVERY := 5
const PLAGUE_SKILLS := ["bone_teeth", "bone_spear", "bone_spirit", "corpse_explosion"]
const PLAGUE_RANGE := 8.0 * 32.0
const PLAGUE_R := 1.5 * 32.0
const PLAGUE_DMG := 2.5
const KING_EVERY := 100.0
const KING_RANGE := 6.0 * 32.0
const KING_COUNT := 16
const KING_SPEED := 8.0 * 32.0
const KING_REACH := 5.0 * 32.0
const KING_DMG := 2.0
var _king_spent := 0.0
const COIN_R := 2.5 * 32.0
const COIN_MAX := 4
const COIN_DMG := 0.5
const COIN_GAP := 400
var _coin_at := -100000
const AXE_EVERY := 6

const SPIRIT_TIME := 4.0
const SPIRIT_SPEED := 0.3
const SPIRIT_GHOST := 0.12
const SPIRIT_COLOR := Color(0.5, 0.95, 1.0)
const TIDE_AT := 0.35
const TIDE_TIME := 2.0
const TIDE_CD := 30.0
const TIDE_PUSH := 2.5
const AXE_DMG := 1.0
var _forms := EffectSet.Deadlines.new()
var _spirit_ghost_at := 0
const SHATTER_RADIUS := 1.8 * 32.0
const SHATTER_MULT := 1.2
const SPREAD_RANGE := 3.0 * 32.0
const SPREAD_TIME := 2.0
const DIG_RANGE := 4.0 * 32.0
const DIG_COMBAT := 5.0
const DIG_TIME := 3.0
const DIG_LIFE := 0.6
const HALF_LIFE := 0.5
const BREAK_STEAL := 8.0

const ABYSS_DMG := 0.2
const ABYSS_TIME := 6.0
const TRI_TIME := 1.0
const TRI_SHOCK := 3.0
const DANCER_STACKS := 2
const WARD_RES := 25.0
const WARD_TIME := 5.0
const CLEAR_SHIELD := 1.5
const RIME_CHILL := 1.5
const HARVEST_MORE := 1.5

const ECHO_STRIKE_CD := 6.0
const ECHO_STRIKE_DELAY := 0.5
const ECHO_STRIKE_MULT := 0.5
const LOCK_STACK := 0.03
const LOCK_MAX := 10
const LOCK_TIME := 5.0
const STAR_EVERY := 10
const STAR_MULT := 3.0
const STAR_TIME := 1.0

const HEAVY_FREEZE_CHANCE := 0.3
const CHILL_SLOW := 0.4
const CHILL_TIME := 4.5
const BURN_PCT := 73.5
const BURN_TIME := 4.0
const CONDUCT_MULT := 0.3
const CONDUCT_RANGE := 4.5 * 32.0
const ALT_TIME := 3.0
const CAST_SPEED_CAP := 1.75
const CAUSE_NEAR := 48.0
const CHAIN_RAPID_EVERY := 3
const CHAIN_RAPID_COST := 0.5
const EMBER_MANA := 0.03
const EMBER_PER_STRIKE := 5
const TAG_STATS := {"投射": "proj_dmg", "范围": "area_dmg", "持续": "dot_dmg", "地面": "dot_dmg", "召唤": "dot_dmg"}
const DURATION_TAGS := ["持续", "地面", "召唤"]
const SOUL_RANGE := 8.0 * 32.0


var input_move := Vector2.ZERO
var input_attack := false
var held: Array = []
var held_aim := {}
var aim_preview := {}

var level := 1
var exp_ratio := 0.0
var stats: StatBlock
var base_max_life := BASE_LIFE
var crit_mult := CRIT_MULT
var speed_mult := 1.0
var armor := 0.0
var block := 0.0
var session: CharacterSession
var cdef: Dictionary = ClassDefs.def(ClassDefs.DEFAULT)
var resource := 0.0
var potions := POTION_MAX
var potion_cd := 0.0
var weapon: Dictionary = {}
var rig: WeaponRig
var basic: Skill
var skills := {}
const Executor = preload("res://framework/combat/skill_executor.gd")
var _executor := Executor.new()
var action: Skill:
	get: return _executor.current as Skill
var last_skill := ""
var locked_target: Actor = null
var caged := false
var riding: Node2D = null
var stagger_left := 0.0
const BEFORE_ECHO := [&"frenzy", &"armor_break", &"taunt"]
const AFTER_ECHO := [&"unbroken", &"mana_shield", &"alt", &"tri", &"abyss", &"star"]
var _buffs := EffectSet.new()
var frenzy_stacks: int:
	get: return _buffs.layers(&"frenzy")
var frenzy_left: float:
	get: return _buffs.remaining(&"frenzy")
var armor_break_left: float:
	get: return _buffs.remaining(&"armor_break")
	set(value): _buffs.replace(&"armor_break", value)
var taunt_left: float:
	get: return _buffs.remaining(&"taunt")
	set(value): _buffs.replace(&"taunt", value)
var taunt_pct := 0.0
var _sword_n := 0
var _echoes: Array = []
var _hurt_elem: StringName = &""
var unbroken_cd := 0.0
var _unbroken_left: float:
	get: return _buffs.remaining(&"unbroken")
	set(value): _buffs.replace(&"unbroken", value)
var mana_shield_left: float:
	get: return _buffs.remaining(&"mana_shield")
	set(value): _buffs.replace(&"mana_shield", value)
var mana_shield_fx: Node2D = null
var mana_shield_flash := 0.0
var _last_elem := ""
var _alt_skill: Skill = null
var _alt_left: float:
	get: return _buffs.remaining(&"alt")
	set(value): _buffs.replace(&"alt", value)
var _conducting := false
var _triggers := PlayerTriggers.new(self)
var _ember_gate := Gate.new()
var _rage_gate := Gate.new()
var _leech_gate := Gate.new()

var _potion_requested := false
var _since_combat := 99.0
var _chain_t := 0.0
var _dig_t := 0.0
var _abyss_left: float:
	get: return _buffs.remaining(&"abyss")
	set(value): _buffs.replace(&"abyss", value)
var _tri_skill: Skill = null
var _tri_left: float:
	get: return _buffs.remaining(&"tri")
	set(value): _buffs.replace(&"tri", value)
var _ward := EffectSet.Deadlines.new()
var _echo_cd := 0.0
var death_cause := ""
var _star_skill: Skill = null
var _star_left: float:
	get: return _buffs.remaining(&"star")
	set(value): _buffs.replace(&"star", value)
var _sandbox := {}
var _sandbox_t := 0.0
var _res_ready := false


func _ready() -> void:
	radius = 7.0
	max_life = BASE_LIFE
	collision_layer = LAYER_PLAYER
	collision_mask = LAYER_WORLD | LAYER_ENEMY
	if session == null:
		session = CharacterSession.new({}, {})
	var cls := session.class_id()
	cdef = ClassDefs.def(cls)
	build_body(load(cdef.texture), float(cdef.art_height), 16.0)
	anim.apply_walk(cdef.get("walk", {}))
	rig = WeaponRig.new()
	rig.setup(self, cdef.hand)
	var pose_hand: Dictionary = cdef.pose_hand
	var pose_body: Dictionary = cdef.pose_body
	for k: StringName in pose_hand:
		var path := String(cdef.poses) % String(k)
		if ResourceLoader.exists(path):
			anim.poses[k] = load(path)
	anim.pose_changed.connect( func(n: StringName): rig.set_pose_offset(pose_hand.get(n, Vector2.ZERO), pose_body.get(n, Vector2.ZERO)))
	set_weapon(WeaponDefs.LIST[0])

	var scripts := SkillDefs.scripts(cls)
	for id: String in scripts:
		skills[id] = load(scripts[id]).new(self, id)
		(skills[id] as Skill).register_effects(_triggers.rules)
	basic = skills[SkillDefs.basic_id(cls)]
	resource = resource_cap() * float(cdef.resource.start)
	add_to_group(&"player")


func skill(id: String) -> Skill:
	return skills.get(id)


func passive(id: String) -> int:
	return skill_rank(id)


func skill_rank(id: String) -> int:
	if session == null:
		return 0
	return session.skill_rank(id, stats.skill_bonus if stats != null else {})


func pval(id: String, key: String) -> float:
	return SkillDefs.value(id, key, passive(id))


func weapon_kind() -> String:
	return SkillDefs.weapon_kind(String(weapon.get("id", "sword")))


func is_held(id: String) -> bool:
	return id in held


func set_pose(name: StringName, hold := 0.0) -> void:
	anim.pose(name, hold)


func set_weapon(def: Dictionary) -> void:
	weapon = def
	rig.set_weapon(def)


func apply_stats(sb: StatBlock) -> void:
	stats = sb
	level = sb.level
	var ratio := life / max_life if max_life > 0.0 else 1.0
	base_max_life = sb.life
	max_life = base_max_life
	life = clampf(max_life * ratio, 1.0, max_life) if not dead else 0.0

	var def: Dictionary = WeaponDefs.LIST[0]
	for d in WeaponDefs.LIST:
		if d.id == sb.weapon_art:
			def = d
	def = def.duplicate()
	if sb.weapon_tier > 1:
		var tiered := String(def.tex).replace(".png", "_%d.png" % sb.weapon_tier)
		if ResourceLoader.exists(tiered):
			def.tex = tiered
	def.dmg = Vector2(sb.dmg_min + sb.elem, sb.dmg_max + sb.elem)
	def.crit = sb.crit
	def.interval = float(def.interval) / sb.atk_speed
	if weapon.get("id") != def.id or weapon.get("dmg") != def.dmg or weapon.get("interval") != def.interval or weapon.get("tex") != def.tex:
		set_weapon(def)
	rig.set_shield(sb.shield_art, sb.shield_tier)
	crit_mult = sb.crit_mult
	speed_mult = 1.0 + sb.move_speed / 100.0
	armor = sb.armor
	block = sb.block
	if not _res_ready:
		_res_ready = true
		resource = resource_cap() * float(cdef.resource.start)
	for s: Skill in skills.values():
		if s is NecroRaise:
			(s as NecroRaise).refresh_minions()


func hurt(ratio: float, attacker_level: int, from: Vector2, pierce := false, elem: StringName = &"", attacker: Actor = null) -> void:
	if dead:
		return
	if ratio >= HEAVY_HIT * combat.mob_mult.y:
		heavy_hit.emit()
	var blocked := not pierce and block > 0.0 and randf() * 100.0 < block
	if blocked:
		blocked_hit.emit()
		_on_block(from)
		return
	var red := Progression.armor_reduction(armor_now(), attacker_level) if elem == &"" else 0.0
	var raw := Progression.monster_hit(ratio, attacker_level, level)
	var amount := Damage.mitigated(raw, red, resist(elem) if elem != &"" else 0.0)
	if action is Bash:
		amount = (action as Bash).absorb(amount, from)
	_hurt_elem = elem
	take_damage(_mana_shield(amount), false, from)
	_hurt_elem = &""
	if elem == &"" and red > 0.0 and not dead:
		_triggers.rules.dispatch(&"physical_guard", attacker, red)
	if dead and death_cause == "":
		death_cause = _cause_of(from, elem)
	if elem != &"" and not dead:
		_triggers.rules.dispatch(&"element_guard", elem)


func armor_now() -> float:
	if armor_break_left > 0.0:
		return 0.0
	return armor * (1.0 + taunt_pct / 100.0) if taunt_left > 0.0 else armor


func taunt_armor(pct: float, seconds: float) -> void:
	taunt_pct = pct
	taunt_left = maxf(taunt_left, seconds)


func _thorns(red: float, attacker: Actor = null) -> void:
	var m := attacker as Monster
	if m == null or not is_instance_valid(m) or m.dead or m.global_position.distance_to(global_position) > THORNS_NEAR + m.radius + radius:
		return
	var dmg_range: Vector2 = weapon["dmg"]
	var dir := (m.global_position - global_position).normalized()
	_effect_damage(m, (dmg_range.x + dmg_range.y) * 0.5 * red * pval("iron_bone", "thorns") / 100.0, "sk:iron_bone")
	FxArt.spark_hit(combat.feedback, m.center(), "phys", dir, 3)


func _cause_of(from: Vector2, elem: StringName) -> String:
	var best: Actor = null
	var best_d := CAUSE_NEAR
	for n in combat.members():
		var a := n as Actor
		if a == null or a.dead:
			continue
		var d := a.global_position.distance_to(from)
		if d < best_d:
			best = a
			best_d = d
	if best is Boss:
		return "被「%s」打倒" % (best as Boss).title()
	if best is Monster:
		var m := best as Monster
		return "被「%s」打倒" % String(m.get_meta(&"unique", m.def.get("name", "怪物")))
	return {&"fire": "被火焰烧死", &"cold": "被冻死", &"light": "被闪电击倒", &"poison": "中毒身亡"}.get(elem, "被打倒了")


func resist(elem: StringName) -> float:
	var r := float(stats.res.get(String(elem), 0.0)) if stats != null else 0.0
	if _ward.active(elem, Time.get_ticks_msec()):
		r = minf(r + (WARD_RES if effect_level("elem_ward") >= StatBlock.FULL else WARD_RES_WEAK), StatBlock.RES_CAP)
	return r


func _mana_shield(amount: float) -> float:
	if mana_shield_left <= 0.0 or amount <= 0.0 or resource <= 0.0 or not skills.has("mana_shield"):
		return amount
	var s: Skill = skills["mana_shield"]
	var part := amount * s.val("absorb") / 100.0
	var per := maxf(s.val("per"), 0.1) * (CLEAR_SHIELD if has_effect("shield_more") else 1.0)
	mana_shield_flash = 0.15
	if resource >= part / per:
		resource -= part / per
		return amount - part
	var got := resource * per
	resource = 0.0
	return amount - got


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead:
		return 0.0
	if _unbroken_left > 0.0:
		return 0.0
	var now := Time.get_ticks_msec()
	if _forms.active(&"tide", now):
		return 0.0
	if has_effect("tide_form") and not _forms.active(&"tide_cd", now) and not invulnerable and not _ignores_damage()\
	and life - amount * damage_taken_mult() < max_life * TIDE_AT:
		var hp := super.take_damage(minf(amount, maxf(life - 1.0, 0.0) / damage_taken_mult()), crit, from)
		_tide_form()
		return hp
	if not invulnerable and not _ignores_damage() and unbroken_cd <= 0.0 and passive("unbroken") > 0\
	and amount * damage_taken_mult() >= life:
		var r := super.take_damage(maxf(life - 1.0, 0.0) / damage_taken_mult(), crit, from)
		_unbroken_left = pval("unbroken", "inv")
		unbroken_cd = pval("unbroken", "cd")
		survived_lethal.emit()
		return r
	return super.take_damage(amount, crit, from)


func request_skill(id: String, aim: Variant = null) -> void:
	_executor.request(id, aim, REQUEST_BUFFER)


func request_potion() -> void:
	_potion_requested = true


func lock_at(world_pos: Vector2) -> void:
	var best: Actor = null
	var best_d := INF
	for e in combat.enemies():
		var w := e.radius + 5.0
		var r := Rect2(e.global_position.x - w, e.global_position.y - e.body_height - 2.0, w * 2.0, e.body_height + 6.0)
		if r.has_point(world_pos):
			var d := world_pos.distance_to(e.center())
			if d < best_d:
				best = e
				best_d = d
	locked_target = best


func current_target(max_range: float) -> Actor:
	if is_instance_valid(locked_target) and not locked_target.dead\
	and global_position.distance_to(locked_target.global_position) <= LOCK_RANGE:
		return locked_target
	locked_target = null
	return combat.auto_target(global_position, max_range)


func aim_dir() -> Vector2:
	var t := current_target(ACQUIRE_RANGE)
	if t != null:
		var d := t.global_position - global_position
		if d.length() > 0.5:
			return d.normalized()
	var b := combat.nearest_breakable(global_position, BREAKABLE_AIM)
	if b != null and global_position.distance_to(b.global_position) > 0.5:
		return (b.global_position - global_position).normalized()
	return facing_dir()


func facing_dir() -> Vector2:
	return Vector2(facing, 0)


func gain_resource(amount: float) -> void:
	resource = minf(resource + amount, resource_cap())


func base_resource() -> float:
	var r: Dictionary = cdef.resource
	return float(r.base) + float(r.per_level) * (level - 1)


func mana_points(pct: float) -> float:
	return pct / 100.0 * base_resource()


func resource_cap() -> float:
	if combat.options.f(&"resource_cap_override") > 0.0:
		return combat.options.f(&"resource_cap_override")
	var r: Dictionary = cdef.resource
	return float(r.base) + float(r.per_level) * (level - 1) + (stats.resource_max if stats != null else 0.0)


func area_mult() -> float:
	return 1.0 + (stats.skill_area if stats != null else 0.0) / 100.0


func cd_mult() -> float:
	return 1.0 - (stats.cdr if stats != null else 0.0) / 100.0


func spend_resource(amount: float) -> void:
	if not combat.options.b(&"infinite_rage"):
		var before := resource
		resource = maxf(resource - amount * (stats.cost_mult if stats != null else 1.0), 0.0)
		if has_effect("king_bones"):
			_king_rage(before - resource)


func _king_rage(spent: float) -> void:
	if spent <= 0.0 or session == null or session.class_id() != "berserker":
		return
	_king_spent += spent
	if _king_spent < KING_EVERY:
		return
	var t := combat.nearest(global_position, KING_RANGE)
	if t == null or t.dead or not combat.awake(t):
		_king_spent = KING_EVERY
		return
	_king_spent -= KING_EVERY
	_king_bones()


func _king_bones() -> void:
	var s := BoneStorm.new()
	s.height = 12.0
	s.life = KING_REACH / KING_SPEED
	s.aim_at(global_position, KING_REACH + 32.0)
	s.on_enemy = _king_hit
	combat.add_air(s, Vector2.ZERO)
	s.wave(global_position, KING_COUNT, KING_SPEED, randf() * TAU)
	s.close()
	FxArt.ring(combat.feedback, global_position, "phys", 1.5 * MapGrid.TILE, 5.0, 0.0, 14.0)
	anim.flash(0.12, BoneStorm.SOUL_HI)
	combat.feedback.play(&"bone_storm", -6.0, 0.1)


func _king_hit(e: Actor, dir: Vector2) -> void:
	if not is_instance_valid(self) or dead or e == null or e.dead:
		return
	var dmg_range: Vector2 = weapon["dmg"]
	_effect_damage(e, (dmg_range.x + dmg_range.y) * 0.5 * KING_DMG, "fx:king_bones")
	e.knockback(dir, 8.0)


func enraged() -> bool:
	return frenzy_stacks > 0


func add_frenzy() -> void:
	_buffs.stack(&"frenzy", 1, frenzy_max(), FRENZY_TIME)


func frenzy_max() -> int:
	var dl := effect_level("frenzy_more")
	return FRENZY_MAX + (DANCER_STACKS if dl >= StatBlock.FULL else (DANCER_STACKS_WEAK if dl > 0 else 0))


func power_mult() -> float:
	return 1.0 + ABYSS_DMG if _abyss_left > 0.0 else 1.0


func attack_speed_factor() -> float:
	var f := combat.options.f(&"attack_speed_mult")
	if frenzy_stacks > 0:
		f *= 1.0 + frenzy_stacks * skills["frenzy"].val("spd") / 100.0
	if _forms.active(&"spirit", Time.get_ticks_msec()):
		f *= 1.0 + SPIRIT_SPEED
	if stats == null:
		f *= 1.0 + float(_sandbox.get("atk_speed", 0.0)) / 100.0
	return minf(f, ATK_SPEED_CAP / maxf(stats.atk_speed if stats != null else 1.0, 0.01))


func total_attack_speed() -> float:
	return minf(attack_speed_factor() * (stats.atk_speed if stats != null else 1.0), ATK_SPEED_CAP)


func move_factor() -> float:
	if frenzy_stacks <= 0:
		return 1.0
	return 1.0 + frenzy_stacks * skills["frenzy"].val("move") / 100.0


func deal_damage(target: Actor, multiplier: float, knock_px: float, knock_dir := Vector2.ZERO, launch := 0.0,
		piercing := false, source_key := "") -> float:
	var dmg_range: Vector2 = weapon["dmg"]
	var crit_chance := float(weapon["crit"])
	var amount := randf_range(dmg_range.x, dmg_range.y) * multiplier
	if stats == null:
		amount *= 1.0 + float(_sandbox.get("phys_pct", 0.0)) / 100.0
		crit_chance += float(_sandbox.get("crit_chance", 0.0)) / 100.0
	var crit := randf() < crit_chance
	if has_effect("low_life_damage") and life < max_life * LOW_LIFE:
		amount *= 1.0 + LOW_LIFE_BONUS
	if has_effect("full_rage_damage") and resource >= resource_cap() - 0.5:
		amount *= 1.0 + FULL_RAGE_BONUS
	amount *= power_mult()
	var salt := target as Monster if has_effect("salt_brine") else null
	if salt != null and salt.chill_left > 0.0:
		amount *= SALT_BONUS
	var missing := clampf(1.0 - life / max_life, 0.0, 1.0)
	var blood := passive("blood_rage")
	if blood > 0:
		amount *= 1.0 + pval("blood_rage", "dmg") / 100.0 * missing
	if crit:
		amount *= crit_mult
	var dir := knock_dir
	if dir == Vector2.ZERO:
		dir = (target.global_position - global_position).normalized()
	var was_alive := not target.dead
	if source_key == "" and action != null:
		source_key = "sk:" + action.id
	var hit := Hit.new(source_key, self, "", "", piercing)
	var dealt := target.receive_hit(hit, amount, crit, global_position)
	if salt != null and not salt.dead:
		salt.chill(SALT_CHILL, SALT_TIME)
	combat.on_friend_hit(self, target, dealt)
	var kind := weapon_kind()
	var mace := action is BasicAttack and kind == "mace" and passive("m_mace") > 0
	target.knockback(dir, (knock_px + (pval("m_mace", "knock") if mace else 0.0)) * combat.options.f(&"knockback_mult") * float(weapon["knock"]))
	target.launch(launch * (1.4 if crit else 1.0))
	_since_combat = 0.0
	if dealt > 0.0:
		_leech(dealt, (pval("blood_rage", "leech") * missing if blood > 0 else 0.0) + (life_steal() if stats != null else 0.0))
	if stats != null and dealt > 0.0:
		if stats.resource_on_hit > 0.0 and _new_strike():
			gain_resource(stats.resource_on_hit * (WHIRL_ONHIT if action is Whirlwind else 1.0))
	if mace and not target.dead:
		KnockSlam.launch(target, self, dir, 0.0, 0.0, pval("m_mace", "stun"), 0)
	if crit:
		if kind == "axe" and passive("m_axe") > 0:
			target.apply_vulnerable(pval("m_axe", "vuln") / 100.0, pval("m_axe", "time"))
		critical_hit.emit(target, dir)
	_effects_on_hit(target, amount, dir, knock_px)
	if was_alive and target.dead:
		killing_hit.emit(dir, false)
		_on_kill(target)
	return dealt


func mstat(key: String) -> float:
	return float(stats.magic.get(key, 0.0)) if stats != null else 0.0


func shout_mult() -> float:
	return 1.0 + mstat("shout_time") / 100.0


func cast_speed() -> float:
	return minf(1.0 + mstat("cast_speed") / 100.0, CAST_SPEED_CAP)


func spam_speed() -> float:
	var atk := ((stats.atk_speed if stats != null else 1.0) - 1.0) * 100.0
	return minf(1.0 + (mstat("cast_speed") + atk) / 100.0, ATK_SPEED_CAP)


func chain_rapid_extra() -> int:
	return _triggers.rules.dispatch(&"rapid")


func cost_mult() -> float:
	return stats.cost_mult if stats != null else 1.0


func spell_base() -> float:
	if stats == null:
		return Progression.spell_base(level)
	return randf_range(stats.spell_min, stats.spell_max)


func spell_avg() -> float:
	if stats == null:
		return Progression.spell_base(level)
	return (stats.spell_min + stats.spell_max) * 0.5


func spell_mult(tags: Array) -> float:
	var pct := mstat("spell_dmg")
	var seen := {}
	for t in tags:
		var k: String = TAG_STATS.get(t, "")
		if k != "" and not seen.has(k):
			seen[k] = true
			pct += mstat(k)
	return (1.0 + pct / 100.0) * float(cdef.get("spell_mult", 1.0))


func duration_mult(tags: Array) -> float:
	for t in tags:
		if t in DURATION_TAGS:
			return 1.0 + mstat("duration") / 100.0
	return 1.0


func note_cast(s: Skill) -> void:
	_triggers.rules.dispatch(&"cast", s)
	if not s is Spell or s.elem == "":
		return
	if s.elem == "fire" and combat.frost != null:
		combat.frost.on_fire_cast()
	if _alt_skill != s:
		_alt_skill = null
	if _tri_skill != s:
		_tri_skill = null
	_triggers.rules.dispatch(&"element", s)
	_last_elem = s.elem


func _demon_spire() -> bool:
	var t := current_target(SPIRE_RANGE)
	if t == null or t.dead or not combat.awake(t):
		t = combat.nearest(global_position, SPIRE_RANGE)
	if t == null or t.dead or not combat.awake(t):
		return false
	var s := IceSpire.new()
	s.brief = true
	s.fall = 0.45
	s.radius = SPIRE_R
	s.position = t.global_position
	s.follow = t
	s.on_land = func(at: Vector2, r: float) -> void:
		if not is_instance_valid(self) or dead:
			return
		for e in combat.in_circle(at, r):
			var m := e as Monster
			spell_hit(e, spell_avg() * SPIRE_DMG, "cold", ["范围"], null, 0.0, false, false, "fx:demon_spire")
			if m != null and not m.dead:
				m.freeze(SPIRE_FREEZE)
	get_parent().add_child(s)
	FxArt.proc(combat.feedback, self, "cold")
	return true


func _plague_skull() -> bool:
	var t := current_target(PLAGUE_RANGE)
	if t == null or t.dead or not combat.awake(t):
		t = combat.nearest(global_position, PLAGUE_RANGE)
	if t == null or t.dead or not combat.awake(t):
		return false
	var o := SoulOrb.new()
	o.hunts = true
	o.target = t
	o.speed = 7.0 * 32.0
	o.turn = 5.0
	o.life = 2.5
	o.seek_r = PLAGUE_RANGE
	o.dir = (t.global_position - global_position).normalized()
	o.lift = 14.0
	o.on_hit_target = func(_e) -> void:
		if not is_instance_valid(self) or dead or not is_instance_valid(o):
			return
		for e in combat.in_circle(o.global_position, PLAGUE_R):
			spell_hit(e, spell_avg() * PLAGUE_DMG, "poison", ["范围"], null, 0.0, false, false, "fx:plague")
	combat.add_air(o, global_position + Vector2(0, 1))
	o.burst_in()
	FxArt.proc(combat.feedback, self, "poison")
	combat.feedback.play(&"soul_orb_launch", -6.0, 0.1)
	return true


func _late_bell() -> void:
	combat.feedback.play(&"bell_toll", -2.0, 0.05)
	var ring := FxRing.new()
	ring.r0 = 8.0
	ring.r1 = LATE_BELL_R
	ring.width0 = 3.0
	ring.frames = 7
	ring.fps = 16.0
	ring.echo = true
	ring.colors = [Color(1.0, 1.0, 0.9), Color(1.0, 0.86, 0.5), Color(0.8, 0.6, 0.3), Color(0.5, 0.35, 0.15)]
	combat.add_ground(ring, global_position)
	FxLib.glow(combat.feedback, global_position, LATE_BELL_R * 0.6, Color(1.0, 0.86, 0.5), true)
	combat.feedback.shake(0.25)
	for e in combat.in_circle(global_position, LATE_BELL_R):
		e.stun(1.0)
		spell_hit(e, spell_avg() * LATE_BELL_DMG, "", ["范围"], null, 0.0, false, false, "fx:late_bell")


func _kamen_coins(from: Actor) -> void:
	var now := Time.get_ticks_msec()
	if now - _coin_at < COIN_GAP:
		return
	_coin_at = now
	var at := from.global_position
	combat.feedback.play(&"coins", -4.0, 0.15)
	FxLib.sparks(combat.feedback, from.center(), Vector2(0, -1), 6, 1.4)
	var n := 0
	for e in combat.in_circle(at, COIN_R):
		if e == from or e.dead:
			continue
		var m := e as Monster
		if m != null:
			m.chill(CHILL_SLOW, chill_time())
		FxLib.sparks(combat.feedback, from.center(), (e.global_position - at).normalized(), 3, 0.3)
		FxLib.ice_shatter(combat.feedback, e.global_position + Vector2(0, -6), false, 4.0)
		spell_hit(e, spell_avg() * COIN_DMG, "cold", ["范围"], null, 0.0, false, false, "fx:kamen_coins")
		n += 1
		if n >= COIN_MAX:
			break


func _throw_axe(target: Actor) -> void:
	var dmg_range: Vector2 = weapon["dmg"]
	var a := GuideAxe.new()
	a.dir = (target.global_position - global_position).normalized()
	if a.dir == Vector2.ZERO:
		a.dir = Vector2(facing, 0)
	a.damage = (dmg_range.x + dmg_range.y) * 0.5 * AXE_DMG * power_mult()
	a.position = global_position + Vector2(0, -2)
	a.src = "fx:guide_axe"
	get_parent().add_child(a)
	combat.feedback.play(&"brute_swing", -6.0, 0.15)


func _tri_mark(m: Monster, elem: String) -> void:
	if elem != "fire":
		ignite(m, 1)
	if elem != "cold":
		m.chill(CHILL_SLOW, chill_time())
	if elem != "light":
		m.shock(TRI_SHOCK)


func _echo_strike(target: Actor, dealt: float) -> void:
	if _echo_cd > 0.0 or dealt <= 0.0 or not has_effect("echo_strike") or target == null or target.dead:
		return
	_echo_cd = ECHO_STRIKE_CD if effect_level("echo_strike") >= StatBlock.FULL else ECHO_STRIKE_CD_WEAK
	var victim := target.get_instance_id()
	var amount := dealt * ECHO_STRIKE_MULT
	FxArt.spark_hit(combat.feedback, target.center(), "cold", Vector2.UP, 3)
	get_tree().create_timer(ECHO_STRIKE_DELAY, false).timeout.connect( func():
		var t := instance_from_id(victim) as Actor
		if is_instance_valid(t) and t.is_inside_tree() and not t.dead and not dead:
			combat.feedback.play(&"hit_light")
			FxArt.spark_hit(combat.feedback, t.center(), "cold", Vector2.UP, 6)
			FxArt.flash(combat.feedback, t.global_position, "cold", 36.0, 0.7, 0.3)
			combat.damage_text(t.center() + Vector2(0, -18), "回响", Color(0.75, 0.82, 1.0))
			_effect_damage(t, amount, "fx:echo_strike"))


func _lock(m: Monster) -> void:
	var now := Time.get_ticks_msec()
	var n := int(m.get_meta(&"lock_n", 0)) if int(m.get_meta(&"lock_until", 0)) > now else 0
	n = mini(n + 1, LOCK_MAX)
	m.set_meta(&"lock_n", n)
	m.set_meta(&"lock_until", now + int(LOCK_TIME * 1000.0))
	m.apply_vulnerable(LOCK_STACK * n, LOCK_TIME)
	if n == LOCK_MAX:
		FxArt.bits(combat.feedback, m.center(), "phys", "spark", 3, Vector2(60.0, 140.0), Vector2(0.12, 0.25), 0.0, 1.2, - PI / 2.0)


func chill_time() -> float:
	return CHILL_TIME * (RIME_CHILL if has_effect("chill_longer") else 1.0)


func spell_hit(target: Actor, base: float, elem: String, tags: Array, src: Skill = null, knock := 0.0, raw := false,
		piercing := false, source_key := "") -> float:
	if target == null or target.dead:
		return 0.0
	var fx := (src as Spell).fx_elem() if src is Spell else (elem if elem != "" else "magic")
	var amount := base
	var crit := false
	var m := target as Monster
	if not raw:
		amount *= spell_mult(tags)
		if m != null and passive("resonance") > 0:
			var n := m.element_count()
			if n > 0:
				amount *= 1.0 + pval("resonance", "dmg") / 100.0 * n
		if src != null and src == _alt_skill and _alt_left > 0.0:
			amount *= 1.0 + pval("alternation", "dmg") / 100.0
		amount *= power_mult()
		if src != null and src == _star_skill and _star_left > 0.0:
			amount *= STAR_MULT
		var sk_crit := (src as Spell).val("crit") / 100.0 if src is Spell and (src as Spell).has_val("crit") else 0.0
		crit = randf() < float(weapon["crit"]) + sk_crit
		if crit:
			amount *= crit_mult
	var shocked := m != null and m.shock_left > 0.0
	if src != null:
		source_key = "sk:" + src.id
	var dealt := _raw_hit(target, amount, elem, crit, fx, source_key, piercing)
	if crit and dealt > 0.0:
		_triggers.rules.dispatch(&"spell_crit", target, dealt)
	var dir := (target.global_position - global_position).normalized()
	if src is Spell and (src as Spell).hit_fx and dealt > 0.0:
		FxSpell.hit(combat.feedback, target, fx, dir, (src as Spell).hit_heavy)
	if knock > 0.0 and not target.dead:
		target.knockback(dir, knock * combat.options.f(&"knockback_mult"))
	if shocked and not raw:
		_conduct(target, dealt)
	if src != null and src == _tri_skill and _tri_left > 0.0 and m != null and not m.dead:
		_tri_mark(m, (src as Spell).elem)
	if src != null and src == _star_skill and _star_left > 0.0 and m != null and not m.dead:
		_tri_mark(m, "")
	if not raw and dealt > 0.0 and stats != null:
		_triggers.rules.dispatch(&"impact", target, dealt)
	if dealt > 0.0:
		_leech(dealt, life_steal())
	if m != null and m.dead:
		var paid := elem == "fire" and _triggers.rules.dispatch(&"fire_kill") > 0
		if not paid and src != null and src.id in WATCH_SKILLS:
			_triggers.rules.dispatch(&"watch_kill")
	if crit:
		FxArt.crit(combat.feedback, target, dir)
	return dealt


func _ember_mana(full := true) -> void:
	if _ember_gate.allow(_frame_key(), EMBER_PER_STRIKE):
		gain_resource(resource_cap() * (EMBER_MANA if full else EMBER_MANA_WEAK))


func dot_hit(target: Actor, amount: float, elem: String, source_key := "") -> void:
	_raw_hit(target, amount, elem, false, elem, source_key if source_key != "" else "dot:" + elem)


func _raw_hit(target: Actor, amount: float, elem: String, crit := false, fx := "",
		source_key := "", piercing := false) -> float:
	var m := target as Monster
	if elem == "fire" and m != null and m.is_frozen():
		m.thaw()
	var shocked := m != null and m.shock_left > 0.0
	var was_alive := not target.dead
	var look := fx if fx != "" else (elem if elem != "" else "magic")
	var hit := Hit.new(source_key, self, elem, look, piercing)
	var dealt := target.receive_hit(hit, amount, crit, global_position)
	combat.on_friend_hit(self, target, dealt)
	_since_combat = 0.0
	if was_alive and target.dead:
		var kdir := (target.global_position - global_position).normalized()
		killing_hit.emit(kdir, true)
		_on_kill(target)
		var tp: Skill = skills.get("teleport")
		if shocked and tp != null and tp.cd_left > 0.0:
			tp.cd_left = 0.0
			combat.damage_text(global_position + Vector2(0, - body_height - 8), "传送", Color(0.8, 0.7, 1.0))
	return dealt


func _conduct(from: Actor, dealt: float) -> void:
	if _conducting or dealt <= 0.0:
		return
	_conducting = true
	var near := combat.in_circle(from.global_position, CONDUCT_RANGE).filter( func(e): return e != from and combat.awake(e))
	var at := from.global_position
	near.sort_custom( func(a, b): return at.distance_to(a.global_position) < at.distance_to(b.global_position))
	for i in mini(1 + int(mstat("shock_jumps")), near.size()):
		var e: Actor = near[i]
		FxBolt.link(combat.feedback, from, Vector2(0, - from.body_height * 0.5), e, 0.12)
		FxSpell.hit(combat.feedback, e, "light", (e.global_position - from.global_position).normalized())
		_raw_hit(e, dealt * CONDUCT_MULT, "light", false, "", "导电")
	_conducting = false


func ignite(target: Actor, stacks: int) -> void:
	var m := target as Monster
	if m == null or m.dead:
		return
	var pct := BURN_PCT * (1.0 + (mstat("burn_dmg") + mstat("dot_dmg") + mstat("spell_dmg")) / 100.0)
	m.ignite(stacks, spell_avg() * pct / 100.0, BURN_TIME)


func try_freeze(target: Actor, chance_pct: float, seconds: float) -> bool:
	var m := target as Monster
	if m == null or m.dead:
		return false
	var c := (chance_pct + mstat("freeze_chance")) / 100.0
	if m.heavy():
		c *= HEAVY_FREEZE_CHANCE
	if randf() < c and m.freeze(seconds):
		combat.feedback.play(&"freeze", -6.0, 0.1)
		FxSpell.hit(combat.feedback, m, "cold", Vector2.UP, true)
		combat.damage_text(m.center() + Vector2(0, -12), "冻住", FxSpell.main("cold"))
		return true
	m.chill(CHILL_SLOW, chill_time())
	return false


func on_reanimate(m: Monster) -> void:
	var s := skills.get("reanimate") as NecroCurse
	if s != null and not dead:
		s.rise(m)


func on_monster_died(m: Monster) -> void:
	if dead or global_position.distance_to(m.global_position) > SOUL_RANGE:
		return
	_triggers.rules.dispatch(&"nearby_death", m)


func effect_damage(target: Actor, amount: float, src := "") -> void:
	_effect_damage(target, amount, src)


func has_effect(id: String) -> bool:
	return stats != null and stats.has(id)


func effect_level(id: String) -> int:
	return stats.effect_level(id) if stats != null else 0


func _leech(dealt: float, pct: float) -> void:
	if pct <= 0.0 or dealt <= 0.0:
		return
	if _leech_gate.allow(_frame_key(), LEECH_TARGETS):
		life = Damage.leech(life, max_life, dealt, minf(pct, STEAL_CAP))


func life_steal() -> float:
	var steal := stats.life_steal if stats != null else 0.0
	if armor_break_left > 0.0 and has_effect("fury_break_steal"):
		steal += BREAK_STEAL
	if steal > 0.0 and life < max_life * HALF_LIFE and has_effect("low_life_steal"):
		steal *= 2.0
	return steal


func on_elem_death(m: Monster, frozen: bool, burn: Array) -> void:
	if dead or not is_instance_valid(m) or stats == null:
		return
	if frozen:
		_triggers.rules.dispatch(&"shatter", m)
	if int(burn[0]) > 0:
		_triggers.rules.dispatch(&"burn_death", [m, burn])


func shatter_corpse(m: Monster) -> void:
	var at := m.global_position
	FxArt.shatter(combat.feedback, m.center(), at, 16)
	FxSpell.burst(combat.feedback, at, SHATTER_RADIUS, "cold", 2)
	var base := spell_avg() * SHATTER_MULT
	for e in combat.in_circle(at, SHATTER_RADIUS):
		if e == m or e.dead:
			continue
		spell_hit(e, base, "cold", ["范围"], null, 0.0, false, false, "fx:frozen_shatter")
		if e is Monster and not e.dead:
			(e as Monster).chill(CHILL_SLOW, chill_time())


func spread_burn(m: Monster, burn: Array) -> void:
	var at := m.global_position
	var near := combat.in_circle(at, SPREAD_RANGE).filter( func(e): return e != m and not e.dead and e is Monster and combat.awake(e))
	if not near.is_empty():
		near.sort_custom( func(a, b): return at.distance_to(a.global_position) < at.distance_to(b.global_position))
		var to: Monster = near[0]
		FxBolt.link(combat.feedback, m, Vector2(0, - m.body_height * 0.5), to, 0.2, "fire")
		FxSpell.hit(combat.feedback, to, "fire", (to.global_position - at).normalized())
		to.ignite(int(burn[0]), float(burn[1]), maxf(float(burn[2]), SPREAD_TIME), maxi(int(burn[0]), Monster.BURN_MAX))


func _tick_dig(delta: float) -> void:
	_dig_t -= delta
	if _dig_t > 0.0:
		return
	_dig_t = DIG_TIME
	if not combat.corpses_near(global_position, DIG_RANGE).is_empty():
		return
	var at := combat.clamp_walkable(global_position, global_position + Vector2(facing * 14.0, 6.0))
	var pile := BonePile.new()
	pile.corpse_life = Progression.monster_life(level) * DIG_LIFE
	combat.add_ground(pile, at)
	FxArt.explode(combat.feedback, at, 12.0, "bone", 0)
	combat.damage_text(at + Vector2(0, -14), "掘出尸体", Color(0.8, 0.9, 0.75))


func _effects_on_hit(target: Actor, amount: float, _dir: Vector2, _knock_px: float) -> void:
	if stats == null or stats.effects.is_empty():
		return
	_triggers.rules.dispatch(&"impact", target, amount)
	if _forms.active(&"spirit", Time.get_ticks_msec()) and Time.get_ticks_msec() >= _spirit_ghost_at:
		_spirit_ghost_at = Time.get_ticks_msec() + int(SPIRIT_GHOST * 1000.0)
		FxAfterimage.snapshot(combat.feedback, self, SPIRIT_COLOR)
	_triggers.rules.dispatch(&"melee", target, amount, _frame_key())


static func _frame_key() -> Vector2i:
	return Vector2i(Engine.get_process_frames(), Engine.get_physics_frames())


func _new_strike() -> bool:
	return _rage_gate.allow(_frame_key())


func _effect_damage(target: Actor, amount: float, src := "") -> void:
	if target != null and not target.dead:
		combat.hit_as(src, target, amount, false, global_position, self)


func _lightning(target: Actor, amount: float, src := "") -> void:
	FxBolt.link(combat.feedback, target.global_position + Vector2(0, -120), Vector2.ZERO, target, 0.18, "light")
	FxArt.zaps(combat.feedback, target.center(), "light", 2, 6.0)
	FxArt.flash(combat.feedback, target.global_position, "light", 44.0, 0.9, 0.3)
	_effect_damage(target, amount, src)


func _on_kill(target: Actor) -> void:
	_triggers.rules.dispatch(&"kill", target)


func _spirit_frenzy() -> void:
	var now := Time.get_ticks_msec()
	if _forms.refresh(&"spirit", now, SPIRIT_TIME):
		spirit_started.emit()


func sword_swing(targets: Array, mult: float, dir: Vector2) -> void:
	if targets.is_empty() or weapon_kind() != "sword" or passive("m_sword") <= 0:
		return
	_sword_n += 1
	if _sword_n % maxi(int(pval("m_sword", "every")), 1) == 0:
		_echoes.append([SWORD_ECHO, targets.duplicate(), mult, dir])


func _tick_echoes(delta: float) -> void:
	var keep: Array = []
	for e in _echoes:
		e[0] -= delta
		if e[0] > 0.0:
			keep.append(e)
			continue
		var dir: Vector2 = e[3]
		FxArt.slash(combat.feedback, global_position + Vector2(0, -10), dir.rotated(-0.35), false, true, false)
		combat.feedback.play(&"swing_light", 2.0, 0.15)
		for t in e[1]:
			if not is_instance_valid(t):
				continue
			var a := t as Actor
			if a != null and not a.dead:
				deal_damage(a, float(e[2]), 4.0, dir, 0.0, false, "sk:m_sword")
				FxArt.melee_hit(combat.feedback, a, dir, false, "rage")
	_echoes = keep


func _on_block(from: Vector2) -> void:
	_triggers.rules.dispatch(&"block", from)


func _tick_chain(delta: float) -> void:
	_chain_t -= delta
	if _chain_t > 0.0:
		return
	var full := effect_level("whirlwind_chain_lightning") >= StatBlock.FULL
	_chain_t = CHAIN_TICK if full else CHAIN_TICK_WEAK
	var from: Node2D = self
	var dmg_range: Vector2 = weapon["dmg"]
	var hit := 0
	for e in combat.in_circle(global_position, CHAIN_RANGE):
		if hit >= (CHAIN_TARGETS if full else CHAIN_TARGETS_WEAK):
			break
		FxBolt.link(combat.feedback, from, Vector2(0, -10), e, 0.15, "light")
		FxArt.zaps(combat.feedback, e.center(), "light", 1, 4.0)
		_effect_damage(e, (dmg_range.x + dmg_range.y) * 0.5 * CHAIN_MULT, "fx:whirlwind_chain_lightning")
		from = e
		hit += 1


func drink_potion() -> void:
	if dead or potions <= 0 or potion_cd > 0.0:
		return
	potions -= 1
	potion_cd = POTION_COOLDOWN
	life = minf(life + max_life * 0.3, max_life)
	var r: Dictionary = cdef.resource
	gain_resource(float(r.potion) * (resource_cap() / 100.0 if r.pct else 1.0))
	FxArt.potion(combat.feedback, self)
	for a in combat.allies:
		if is_instance_valid(a) and not a.dead:
			a.heal_ratio(0.15)


func revive() -> void:
	dead = false
	death_cause = ""
	life = max_life
	resource = resource_cap() * float(cdef.resource.start)
	stagger_left = 0.0
	_buffs.clear()
	_echoes.clear()
	_ward.clear()
	_echo_cd = 0.0
	anim.tint = Color.WHITE
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	set_pose(&"")
	rig.visible = true


func _tide_form() -> void:
	var now := Time.get_ticks_msec()
	_forms.refresh(&"tide", now, TIDE_TIME)
	_forms.refresh(&"tide_cd", now, TIDE_CD)
	tide_started.emit()
	for e in combat.in_circle(global_position, TIDE_PUSH * MapGrid.TILE):
		if e.dead:
			continue
		var away: Vector2 = e.global_position - global_position
		e.knockback(away.normalized() if away.length() > 1.0 else Vector2.RIGHT, 1.5 * MapGrid.TILE)
		if e is Monster:
			(e as Monster).chill(0.4, 3.0)


func status_list() -> Array:
	var out := []
	var now := Time.get_ticks_msec()
	if _forms.active(&"spirit", now):
		out.append({"key": "spirit", "left": _forms.remaining(&"spirit", now)})
	if _forms.active(&"tide", now):
		out.append({"key": "tide", "left": _forms.remaining(&"tide", now)})
	elif _forms.active(&"tide_cd", now) and has_effect("tide_form"):
		out.append({"key": "tide_cd", "left": _forms.remaining(&"tide_cd", now)})
	if frenzy_stacks > 0:
		out.append({"key": "frenzy", "left": frenzy_left, "count": frenzy_stacks})
	if armor_break_left > 0.0:
		out.append({"key": "armor_break", "left": armor_break_left})
	if taunt_left > 0.0:
		out.append({"key": "taunt_armor", "left": taunt_left})
	if unbroken_cd > 0.0 and passive("unbroken") > 0:
		out.append({"key": "unbroken", "left": unbroken_cd})
	if mana_shield_left > 0.0:
		out.append({"key": "mana_shield", "left": mana_shield_left})
	if _abyss_left > 0.0:
		out.append({"key": "abyss", "left": _abyss_left})
	var wards := _ward.snapshot(now)
	for el in wards:
		out.append({"key": "ward_" + String(el), "left": wards[el]})
	var ailment := get_node_or_null(^"Poison") as Poison
	if ailment != null and ailment.left > 0.0 and not ailment.is_queued_for_deletion():
		out.append(ailment.status())
	var storm := skills.get("thunderstorm") as Thunderstorm
	if storm != null and storm.time_left() > 0.0:
		out.append({"key": "storm", "left": storm.time_left()})
	var plague := PlagueMark.of(self)
	if plague != null:
		out.append(plague.status())
	return out


var _attack_move := 1.0


func _physics_process(delta: float) -> void:
	if dead:
		move_with(Vector2.ZERO, delta)
		return
	_executor.tick_cooldowns(skills, delta)
	potion_cd = maxf(potion_cd - delta, 0.0)
	_tick_buffs(delta)
	_tick_resource(delta)
	_triggers.tick(delta)
	if _potion_requested:
		_potion_requested = false
		drink_potion()

	var speed := combat.options.f(&"move_speed") * speed_mult * move_factor()
	var moving := not caged and riding == null and input_move.length() > 0.2
	var move := input_move.normalized() if moving else Vector2.ZERO
	var desired := Vector2.ZERO
	var repeat: Skill = null
	var chase: Actor = null

	if stagger_left > 0.0:
		stagger_left -= delta
		_executor.clear_requests()
	else:
		_handle_requests(delta)
		var hold := _held_of(Skill.Aim.HOLD)
		if hold != null and action != hold and (action == null or action.recovering):
			_start(hold, held_aim.get(hold.id))
		repeat = _held_repeat()

		chase = _melee_chase(repeat, moving)
		var reach_ok := chase == null or _in_reach(chase)

		if action == null and repeat != null and repeat.can_use() and reach_ok:
			_start(repeat, held_aim.get(repeat.id))
		if action != null:
			_executor.update(delta)

		desired = move * speed


		var want := 1.0
		if action != null:
			want = action.move_mult()
		elif repeat != null and repeat.can_use() and chase == null:
			want = repeat.move_mult()
		_attack_move = move_toward(_attack_move, want, delta * 4.0)
		desired *= _attack_move
		if chase != null and action == null and not _in_reach(chase):
			_attack_move = 1.0
			desired = (chase.global_position - global_position).normalized() * speed
		if action != null and action.steering():
			desired = action.move_velocity

	var steering := action != null and action.steering()

	var repeating := repeat != null and repeat.can_use()
	if action == null and ( not repeating or chase != null) and absf(desired.x) > 1.0:
		set_facing(desired.x)
	if caged or riding != null:
		desired = Vector2.ZERO
	anim.move_ratio = 0.0 if steering else desired.length() / BASE_SPEED
	desired = _ice_slide(desired, delta, steering)
	move_with(desired, delta)
	if _ice_vel != Vector2.ZERO:
		for i in get_slide_collision_count():
			var n := get_slide_collision(i).get_normal()
			if _ice_vel.dot(n) < 0.0:
				_ice_vel = _ice_vel.slide(n)
	if riding != null and is_instance_valid(riding):
		global_position = riding.seat()


var _ice_vel := Vector2.ZERO
var _skid_t := 0.0
func _ice_slide(desired: Vector2, delta: float, steering: bool) -> Vector2:
	var fr := combat.frost
	var gr := fr.grip(global_position) if fr != null and fr.ice_lake and not steering else -1.0
	if gr <= 0.0:
		_ice_vel = desired
		return desired
	_ice_vel = _ice_vel.lerp(desired, 1.0 - exp( - gr * delta))
	if (_ice_vel - desired).length() > 50.0 and _ice_vel.length() > 30.0:
		_skid_t -= delta
		if _skid_t <= 0.0:
			_skid_t = 0.08
			FxLib.dust(combat.feedback, global_position, 1, 3.0, - _ice_vel.normalized() * 0.4)
	return _ice_vel


func board(f: Node2D) -> void:
	riding = f
	collision_mask = LAYER_ENEMY
	if action != null and action.steering():
		_executor.cancel()
	global_position = f.seat()


func unboard(at: Vector2) -> void:
	riding = null
	collision_mask = LAYER_WORLD | LAYER_ENEMY
	global_position = at


func paralyze(seconds: float, color := Color(0.85, 0.95, 1.0)) -> void:
	if dead:
		return
	stagger_left = maxf(stagger_left, seconds)
	_executor.clear_requests()
	_executor.cancel()
	set_pose(&"hurt", seconds)
	anim.flash(seconds, color)


func _melee_chase(repeat: Skill, moving: bool) -> Actor:
	if repeat == null or moving or caged or repeat is Spell or not SkillDefs.is_basic(repeat.id):
		return null
	if action != null and action != repeat:
		return null
	var r := combat.feedback.melee_chase_range
	if r <= 0.0:
		return null
	var t := current_target(r)
	if t == null or t.dead or global_position.distance_to(t.global_position) > r:
		return null
	return t


func _in_reach(t: Actor) -> bool:
	return global_position.distance_to(t.global_position) <= float(weapon["reach"]) + t.radius - 4.0


func _held_of(kind: int) -> Skill:
	return _executor.held_skill(skills, held, kind) as Skill


func _held_repeat() -> Skill:
	return _executor.held_skill(skills, held, Skill.Aim.TAP, true) as Skill


func _handle_requests(delta: float) -> void:
	_executor.dispatch(skills, delta, _start)


func _start(s: Skill, aim: Variant) -> bool:
	if riding != null and s.id in RIDE_BLOCKED:
		ride_refused.emit(String(SkillDefs.info(s.id).get("name", s.id)))
		return false
	return _executor.start(s, aim, _before_skill)


func _before_skill(s: Skill, aim: Variant) -> void:
	last_skill = s.id
	skill_started.emit(s, aim)


func _tick_resource(delta: float) -> void:
	if combat.options.b(&"infinite_rage"):
		resource = resource_cap()
		return
	var r: Dictionary = cdef.resource
	if float(r.regen) > 0.0:
		var regen := float(r.regen)
		if passive("warmth") > 0:
			regen *= 1.0 + pval("warmth", "regen") / 100.0
		regen *= 1.0 + mstat("regen_pct") / 100.0
		gain_resource(resource_cap() * regen * delta)
	if stats != null and stats.resource_regen > 0.0:
		gain_resource(stats.resource_regen * delta)
	_since_combat += delta
	if float(r.decay) > 0.0 and _since_combat > float(r.decay_delay) and not has_effect("rage_no_decay"):
		resource = maxf(resource - float(r.decay) * delta, 0.0)


func _tick_buffs(delta: float) -> void:
	if stats != null and stats.life_regen > 0.0 and not dead and life < max_life:
		life = minf(life + stats.life_regen * delta, max_life)
	var was_broken := armor_break_left > 0.0
	_buffs.advance(delta, BEFORE_ECHO)
	if was_broken:
		armor_break_changed.emit(armor_break_left)
	if not _echoes.is_empty():
		_tick_echoes(delta)
	_buffs.advance(delta, AFTER_ECHO)
	unbroken_cd = maxf(unbroken_cd - delta, 0.0)
	mana_shield_flash = maxf(mana_shield_flash - delta, 0.0)
	_echo_cd = maxf(_echo_cd - delta, 0.0)
	if stats == null:
		_sandbox_t -= delta
		if _sandbox_t <= 0.0:
			_sandbox_t = 0.5
			_sandbox = SkillDefs.passive_mods( func(id): return passive(id), weapon_kind(), session.class_id() if session != null else ClassDefs.DEFAULT)
			var m := BASE_LIFE * (1.0 + float(_sandbox.get("life_pct", 0.0)) / 100.0)
			if not is_equal_approx(m, max_life):
				life = life * m / max_life
				max_life = m


func _ignores_damage() -> bool:
	return combat.options.b(&"god_mode")


func _number_color(_crit: bool) -> Color:
	return Combat.ELEM_COLORS.get(_hurt_elem, Color(1.0, 0.35, 0.3))


func _on_damaged(dmg: float, _crit: bool, from: Vector2) -> void:
	_since_combat = 0.0
	var ratio := dmg / max_life
	_triggers.rules.dispatch(&"injury", null, ratio)
	var heavy_hit_taken := dmg > max_life * STAGGER_RATIO
	var stagger := heavy_hit_taken and not has_effect("stagger_immune")
	injury.emit(ratio, from, _hurt_elem, heavy_hit_taken, stagger)
	if stagger:
		stagger_left = STAGGER_TIME
		_executor.cancel()


func _on_died() -> void:
	_executor.cancel()
	aim_preview = {}
	_executor.clear_requests()
	anim.tint = Color(0.55, 0.5, 0.5)
	anim.pose_lean = -4.0
	anim.pose_stretch = -10.0
	set_pose(&"hurt")
	rig.visible = false
