class_name Merc
extends Ally


const NEAR_TILES := 1.5

const BASH_CD := 6.0
const BASH_STUN := 1.0
const BASH_MULT := 1.2
const TAUNT_CD := 12.0
const TAUNT_TIME := 3.0
const TAUNT_RANGE := 3.0 * TILE
const WALL_BONUS := 15.0
const WALL_COUNT := 3
const VOLLEY_CD := 5.0
const VOLLEY_GAP := 0.14
const PIN_CD := 4.0
const PIN_SLOW := 0.45
const PIN_TIME := 2.0
const HOP_CD := 5.0
const HOP_DIST := 3.0 * TILE
const FIREBALL_CD := 4.0
const FIREBALL_MULT := 1.3
const FIREBALL_SPLASH := 0.6
const FIREBALL_RADIUS := 1.2 * TILE
const NOVA_CD := 8.0
const NOVA_RANGE := 2.5 * TILE
const NOVA_SLOW := 0.5
const NOVA_TIME := 3.0
const NOVA_MULT := 0.4
const BLINK_CD := 7.0
const BLINK_DIST := 3.5 * TILE
const ARROW_SPEED := 9.0 * TILE
const BOLT_SPEED := 7.0 * TILE
const ICE := Color(0.6, 0.85, 1.0)

var kind := "guard"
var kdef: Dictionary = MercDefs.KINDS["guard"]
var equipped: Dictionary = {}
var stats: StatBlock
var rig: WeaponRig
var dmg := Vector2(1, 3)
var crit := 0.05
var crit_mult := 1.5
var interval := 1.0
var armor := 0.0
var block := 0.0

var _atk_t := 0.0
var _cd := {}
var _swing_t := -1.0
var _swing_bash := false
var _burst := 0
var _burst_t := 0.0
var _weapon_id := ""
var _ward := {}
var _echo_cd := 0.0


func setup(p_kind: String, p_level: int, p_equipped: Dictionary) -> Merc:
	kind = p_kind
	kdef = MercDefs.KINDS[kind]
	level = p_level
	equipped = p_equipped
	return self


func _ready() -> void:
	radius = 6.0
	collision_layer = LAYER_PLAYER
	collision_mask = LAYER_WORLD
	build_body(load(kdef.texture), float(kdef.art_height), 14.0)
	rig = WeaponRig.new()
	rig.setup(self, kdef.hand, kdef.get("shield", false))
	if kdef.has("part"):
		rig.set_part(load(MonsterDefs.part_path(kdef.part)), kdef.grip, float(kdef.idle))
	if kdef.get("shield", false):
		rig.set_shield("tower_shield")
	apply_equipment()
	life = max_life
	_cd = {"a": 0.0, "b": 0.0, "c": 0.0}


func apply_equipment() -> void:
	stats = MercDefs.compute(combat.session, kind, equipped, level)
	var ratio := life / max_life if max_life > 0.0 else 1.0
	max_life = stats.life
	life = 0.0 if dead else clampf(max_life * ratio, 1.0, max_life)
	dmg = Vector2(stats.dmg_min + stats.elem, stats.dmg_max + stats.elem)
	crit = stats.crit
	crit_mult = stats.crit_mult
	interval = 1.0 / maxf(stats.base_aps * stats.atk_speed, 0.1)
	armor = stats.armor
	block = stats.block
	if not kdef.has("part"):
		var look := "%s#%d" % [stats.weapon_art, stats.weapon_tier]
		if look != _weapon_id:
			_weapon_id = look
			rig.set_weapon(_weapon_look())


func _weapon_look() -> Dictionary:
	var def: Dictionary = WeaponDefs.LIST[0]
	for d in WeaponDefs.LIST:
		if d.id == stats.weapon_art:
			def = d
	def = def.duplicate()
	if stats.weapon_tier > 1:
		var tiered := String(def.tex).replace(".png", "_%d.png" % stats.weapon_tier)
		if ResourceLoader.exists(tiered):
			def.tex = tiered
	return def


func revive() -> void:
	dead = false
	life = max_life
	anim.tint = Color.WHITE
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	rig.visible = true
	collision_layer = LAYER_PLAYER
	target = null
	_since_combat = 99.0


func _busy() -> bool:
	return _swing_t >= 0.0 or (_burst > 0 and is_instance_valid(target))


func _leads() -> bool:
	return kind == "guard"


func _fight() -> Vector2:
	match kind:
		"guard": return _fight_guard()
		"archer": return _fight_archer()
		"mage": return _fight_mage()
	return Vector2.ZERO


func _tick_timers(delta: float) -> void:
	super (delta)
	_atk_t = maxf(_atk_t - delta, 0.0)
	for k in _cd:
		_cd[k] = maxf(float(_cd[k]) - delta, 0.0)
	if stats != null and stats.life_regen > 0.0 and life < max_life:
		life = minf(life + stats.life_regen * delta, max_life)
	_echo_cd = maxf(_echo_cd - delta, 0.0)
	if _swing_t >= 0.0:
		_swing_t -= delta
		if _swing_t < 0.0:
			_land_swing()
	if _burst > 0:
		_burst_t -= delta
		if _burst_t <= 0.0:
			_burst_t = VOLLEY_GAP
			_burst -= 1
			if is_instance_valid(target) and not target.dead:
				_shoot_arrow(target, 1.0)


func _can_use(id: String) -> bool:
	return float(_cd[id]) <= 0.0


func _roll(mult := 1.0) -> Array:
	var amount := randf_range(dmg.x, dmg.y) * mult
	var is_crit := randf() < crit
	return [amount * crit_mult if is_crit else amount, is_crit]


func _deal(e: Actor, mult: float) -> void:
	var r: Array = _roll(mult)
	strike(e, r[0], r[1])


func on_hit(e: Actor, dealt: float) -> void:
	if stats == null or dealt <= 0.0 or dead:
		return
	if stats.life_steal > 0.0:
		life = Damage.leech(life, max_life, dealt, stats.life_steal)
	if stats.has("echo_strike") and _echo_cd <= 0.0 and e != null and not e.dead:
		_echo_cd = Player.ECHO_STRIKE_CD if stats.effect_level("echo_strike") >= StatBlock.FULL else Player.ECHO_STRIKE_CD_WEAK
		var amount := dealt * Player.ECHO_STRIKE_MULT
		FxArt.spark_hit(combat.feedback, e.center(), "cold", Vector2.UP, 3)
		get_tree().create_timer(Player.ECHO_STRIKE_DELAY, false).timeout.connect( func():
			if is_instance_valid(e) and not e.dead and not dead:
				combat.feedback.play(&"hit_light")
				FxArt.spark_hit(combat.feedback, e.center(), "cold", Vector2.UP, 6)
				FxArt.flash(combat.feedback, e.global_position, "cold", 36.0, 0.7, 0.3)
				combat.damage_text(e.center() + Vector2(0, -18), "回响", Color(0.75, 0.82, 1.0))
				combat.hit_as("ally:merc", e, amount, false, global_position))


func _fight_guard() -> Vector2:
	var d := global_position.distance_to(target.global_position)
	if _can_use("b") and _near_d <= TAUNT_RANGE:
		_taunt()
	if d > float(kdef.reach) + radius + target.radius:
		return dir_to(target.global_position) * SPEED
	if _atk_t <= 0.0:
		_atk_t = interval
		_swing_bash = _can_use("a")
		if _swing_bash:
			_cd.a = BASH_CD
		_swing_t = 0.16
		rig.play([[0.1, -115.0, Vector2(-2, 0)], [0.17, 45.0, Vector2(3, 0)], [0.42, rig.idle_angle, Vector2.ZERO]])
		combat.feedback.play(&"swing_light", -6.0, 0.12)
	return Vector2.ZERO


func _land_swing() -> void:
	if not is_instance_valid(target) or target.dead:
		return
	var to := target.global_position - global_position
	if to.length() > float(kdef.reach) + radius + target.radius + 8.0:
		return
	var dir := to.normalized()
	FxArt.slash(combat.feedback, global_position + Vector2(0, -10), dir)
	if _swing_bash:
		_deal(target, BASH_MULT)
		target.stun(BASH_STUN)
		FxArt.spark_hit(combat.feedback, target.center(), "phys", - dir, 8)
		FxArt.dust(combat.feedback, target.global_position, 2, 5.0, - dir)
		combat.feedback.play(&"body_thud", -3.0, 0.1)
		combat.damage_text(target.center() + Vector2(0, -10), "盾击", Color(0.8, 0.88, 1.0))
	else:
		_deal(target, 1.0)
		target.knockback(dir, 6.0)
		FxArt.spark_hit(combat.feedback, target.center(), "phys", dir)
		combat.feedback.play(&"hit_light", -6.0, 0.12)


func _taunt() -> void:
	_cd.b = TAUNT_CD
	var n := 0
	for e in combat.in_circle(global_position, TAUNT_RANGE):
		if e is Monster and not e.heavy():
			e.taunt(self, TAUNT_TIME)
			n += 1
	if n == 0:
		return
	combat.feedback.play(&"captain_shout", -8.0, 0.1)
	FxArt.ring(combat.feedback, global_position, "gold", TAUNT_RANGE, 8.0, 0.0, 16.0)
	FxArt.proc(combat.feedback, self, "gold")
	combat.damage_text(center() + Vector2(0, -16), "挑衅", Color(1.0, 0.82, 0.4))


func _fight_archer() -> Vector2:
	if _can_use("c") and _near != null and is_instance_valid(_near) and _near_d <= NEAR_TILES * TILE:
		_hop_away(_near)
		return Vector2.ZERO
	var desired := _ranged_move(float(kdef.range), float(kdef.keep))
	if desired != Vector2.ZERO and global_position.distance_to(target.global_position) > float(kdef.range) * TILE:
		return desired
	if not _line_clear(target.global_position) or _atk_t > 0.0:
		return desired
	_atk_t = interval
	var dir := (target.global_position - global_position).normalized()
	rig.play([[0.06, _aim_angle(dir), Vector2(-1, 0)], [0.32, _aim_angle(dir), Vector2.ZERO], [0.55, rig.idle_angle, Vector2.ZERO]])
	if _can_use("a"):
		_cd.a = VOLLEY_CD
		_burst = 2
		_burst_t = VOLLEY_GAP
		_shoot_arrow(target, 1.0)
	elif _can_use("b"):
		_cd.b = PIN_CD
		_shoot_arrow(target, 0.9, _pin_hit)
		combat.damage_text(center() + Vector2(0, -14), "钉射", Color(0.7, 0.85, 1.0))
	else:
		_shoot_arrow(target, 1.0)
	return desired


func _shoot_arrow(e: Actor, mult: float, cb := Callable()) -> void:
	var dir := (e.global_position - global_position).normalized()
	combat.feedback.play(&"arrow_shoot", -8.0, 0.12)
	_launch(Projectile.Kind.ARROW, dir, ARROW_SPEED, mult, cb)


func _pin_hit(e: Actor, _at: Vector2) -> void:
	e.apply_slow(PIN_SLOW, PIN_TIME)
	FxArt.spark_hit(combat.feedback, e.global_position + Vector2(0, -8), "cold", Vector2.UP, 3)


func _launch(k: Projectile.Kind, dir: Vector2, speed: float, mult: float, cb := Callable()) -> void:
	var pr := Projectile.new()
	pr.friendly = true
	pr.kind = k
	pr.dir = dir
	pr.speed = speed
	pr.range_px = (float(kdef.range) + 2.0) * TILE
	pr.height = 12.0
	var r: Array = _roll(mult)
	pr.damage = r[0]
	pr.crit = r[1]
	pr.on_hit = cb
	pr.source = self
	combat.add_air(pr, global_position + dir * (radius + 4.0))


func _hop_away(from: Actor) -> void:
	var away := (global_position - from.global_position).normalized()
	if away == Vector2.ZERO or not combat.is_walkable(global_position + away * TILE):
		return
	_cd.c = HOP_CD
	yank(away, HOP_DIST)
	launch(90.0)
	FxArt.dust(combat.feedback, global_position, 2, 4.0, - away)
	combat.feedback.play(&"swing_light", -8.0, 0.1)
	combat.damage_text(center() + Vector2(0, -14), "后跳", Color(0.8, 0.9, 0.7))


func _fight_mage() -> Vector2:
	if _can_use("c") and _near != null and is_instance_valid(_near) and _near_d <= NEAR_TILES * TILE and _blink_away(_near):
		return Vector2.ZERO
	if _can_use("b") and _near_d <= NOVA_RANGE:
		_nova()
	var desired := _ranged_move(float(kdef.range), float(kdef.keep))
	if desired != Vector2.ZERO and global_position.distance_to(target.global_position) > float(kdef.range) * TILE:
		return desired
	if not _line_clear(target.global_position) or _atk_t > 0.0:
		return desired
	_atk_t = interval
	var dir := (target.global_position - global_position).normalized()
	rig.play([[0.1, -110.0, Vector2(-1, 0)], [0.2, _aim_angle(dir), Vector2(2, 0)], [0.55, rig.idle_angle, Vector2.ZERO]])
	if _can_use("a"):
		_cd.a = FIREBALL_CD
		combat.feedback.play(&"fireball_cast", -6.0, 0.1)
		_launch(Projectile.Kind.FIREBALL, dir, BOLT_SPEED, FIREBALL_MULT, _fireball_hit)
	else:
		combat.feedback.play(&"spark_crack", -10.0, 0.15)
		_launch(Projectile.Kind.SPARK, dir, BOLT_SPEED, 1.0)
	return desired


func _fireball_hit(e: Actor, at: Vector2) -> void:
	FxArt.explode(combat.feedback, at, FIREBALL_RADIUS, "fire", 0)
	for o in combat.in_circle(at, FIREBALL_RADIUS):
		if o != e:
			_deal(o, FIREBALL_SPLASH)


func _nova() -> void:
	_cd.b = NOVA_CD
	FxArt.explode(combat.feedback, global_position, NOVA_RANGE, "cold", 0)
	FxArt.nova(combat.feedback, global_position, NOVA_RANGE)
	combat.feedback.play(&"nun_blink", -7.0, 0.15)
	for e in combat.in_circle(global_position, NOVA_RANGE):
		_deal(e, NOVA_MULT)
		e.apply_slow(NOVA_SLOW, NOVA_TIME)
	combat.damage_text(center() + Vector2(0, -14), "冰霜新星", ICE)


func _blink_away(from: Actor) -> bool:
	var away := (global_position - from.global_position).normalized()
	if away == Vector2.ZERO:
		away = Vector2.from_angle(randf() * TAU)
	var to := combat.clamp_walkable(global_position, global_position + away * BLINK_DIST)
	if to.distance_to(global_position) < TILE:
		return false
	_cd.c = BLINK_CD
	FxArt.blink(combat.feedback, global_position)
	global_position = to
	_path.clear()
	FxArt.blink(combat.feedback, global_position, true)
	combat.feedback.play(&"nun_blink", -6.0, 0.1)
	anim.flash(0.12, Color(0.8, 0.65, 1.0))
	return true


func hurt(ratio: float, attacker_level: int, from: Vector2, pierce := false, elem: StringName = &"") -> void:
	if dead:
		return
	var b := block + (WALL_BONUS if _close >= WALL_COUNT and kind == "guard" else 0.0)
	if not pierce and b > 0.0 and randf() * 100.0 < b:
		combat.damage_text(global_position + Vector2(0, - body_height - 4), "BLOCK", Color(0.75, 0.85, 1.0))
		combat.feedback.play(&"shield_block", -7.0, 0.1)
		return
	var amount := Progression.monster_hit(ratio, attacker_level, combat.player.level if combat.player is Player else attacker_level)
	var physical := elem == &""
	var reduction := Progression.armor_reduction(armor, attacker_level) if physical else 0.0
	amount = Damage.mitigated(amount, reduction, 0.0 if physical else resist(elem))
	take_damage(amount, false, from)
	if elem != &"" and stats != null and stats.has("elem_ward") and not dead:
		if int(_ward.get(elem, 0)) <= Time.get_ticks_msec():
			FxArt.proc(combat.feedback, self, String(elem))
		_ward[elem] = Time.get_ticks_msec() + int(Player.WARD_TIME * 1000.0)


func resist(elem: StringName) -> float:
	var r := float(stats.res.get(String(elem), 0.0)) if stats != null else StatBlock.MERC_RES
	if int(_ward.get(elem, 0)) > Time.get_ticks_msec():
		r = minf(r + (Player.WARD_RES if stats.effect_level("elem_ward") >= StatBlock.FULL else Player.WARD_RES_WEAK), StatBlock.RES_CAP)
	return r


func _number_color(_crit: bool) -> Color:
	return Color(1.0, 0.62, 0.45)


func _on_died() -> void:
	target = null
	_swing_t = -1.0
	_burst = 0
	anim.move_ratio = 0.0
	anim.tint = Color(0.5, 0.46, 0.46)
	anim.pose_lean = -4.0
	anim.pose_stretch = -10.0
	rig.visible = false
	set_deferred("collision_layer", 0)
	FxArt.dust(combat.feedback, global_position, 3, 8.0)
	combat.feedback.play(&"body_thud", -2.0, 0.1)
	combat.damage_text(center() + Vector2(0, -14), "倒下了", Color(0.85, 0.5, 0.45))
