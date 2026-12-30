class_name Minion
extends Ally


const TINT := Color(0.8, 1.0, 0.82)
const GOLEM_TAUNT_CD := 5.0
const GOLEM_TAUNT_TIME := 3.0
const GOLEM_TAUNT_RANGE := 3.0 * TILE
const ARROW_SPEED := 8.0 * TILE
const SHIELD_TAKE := 0.5
const ARROW_SLOW := 0.35
const ARROW_SLOW_TIME := 1.5
const ANVIL_SPARK := 1.5
const ANVIL_BLAST := 4.0
const ANVIL_BLAST_RANGE := 2.5 * TILE
const REBIRTH_DELAY := 3.0
const REBIRTH_GAP := 4.0

const STONE_TIME := 3.0
const STONE_GAP := 4.0
const STONE_SIZE := 2.0
const STONE_LIFE := 2.0
const STONE_DMG := 1.5
const STONE := Color(0.62, 0.62, 0.66)
var grown := false


const KINDS := {
	"warrior": {"texture": "res://assets/placeholder/monsters/skeleton.png", "art_height": 29.0, "part": "rusty_sword",
		"grip": Vector2(2, 3), "hand": Vector2(5, -13), "idle": -50.0, "reach": 16.0, "interval": 1.1, "speed": 105.0, "armor": 18.0},
	"archer": {"texture": "res://assets/placeholder/monsters/skeleton_archer.png", "art_height": 29.0, "part": "bow",
		"grip": Vector2(5, 10), "hand": Vector2(5, -14), "idle": -15.0, "range": 6.0, "keep": 3.0, "interval": 1.4, "speed": 100.0, "armor": 8.0},
	"golem": {"texture": "res://assets/placeholder/characters/bone_golem.png", "art_height": 34.0, "reach": 22.0, "interval": 1.6,
		"speed": 80.0, "armor": 40.0, "radius": 9.0, "shadow": 22.0, "tint": Color(0.94, 1.0, 0.92)},
	"risen": {"texture": "res://assets/placeholder/monsters/skeleton.png", "art_height": 29.0, "part": "rusty_sword",
		"grip": Vector2(2, 3), "hand": Vector2(5, -13), "idle": -50.0, "reach": 16.0, "interval": 1.0, "speed": 115.0, "armor": 12.0,
		"tint": Color(0.6, 1.0, 0.7)},
}

var kind := "warrior"
var kdef: Dictionary = KINDS["warrior"]
var skill: Skill
var dmg := 5.0
var armor := 0.0
var lifetime := -1.0
var born := 0
var rig: WeaponRig
var interval := 1.0

var _atk_t := 0.0
var _collapsing := false
var _shield: Node2D = null
var _swing_t := -1.0
var _howl_n := 0
const HOWL_EVERY := 6
const HOWL_R := 2.0 * 32.0
const HOWL_STUN := 0.8
const HOWL_DMG := 1.0
var _taunt_t := 1.0


const VOLLEY_CD := 10.0
const VOLLEY_ROUNDS := 3
const VOLLEY_ARROWS := 3
const VOLLEY_GAP := 0.22
const VOLLEY_HALF := 0.3
const THUNDER_CD := 10.0
const THUNDER_X := 2.5
const THUNDER_R := 2.5 * TILE
const THUNDER_WINDUP := 0.45
var _skill_t := 1.5
var _volley_left := 0
var _volley_t := 0.0
var _volley_dir := Vector2.RIGHT
var _thunder_t := -1.0


func setup(p_kind: String, p_skill: Skill, life_max: float, p_dmg: float, p_lifetime := -1.0) -> Minion:
	kind = p_kind
	kdef = KINDS[kind]
	skill = p_skill
	max_life = life_max
	life = life_max
	dmg = p_dmg
	lifetime = p_lifetime
	born = Time.get_ticks_msec()
	return self


func _ready() -> void:
	radius = float(kdef.get("radius", 6.0))
	collision_layer = LAYER_PLAYER
	collision_mask = LAYER_WORLD
	build_body(load(String(kdef.texture)), float(kdef.art_height), float(kdef.get("shadow", 14.0)))
	anim.tint = kdef.get("tint", TINT)
	rig = WeaponRig.new()
	rig.setup(self, kdef.get("hand", Vector2(6, -12)), false)
	if kdef.has("part"):
		rig.set_part(load(MonsterDefs.part_path(String(kdef.part))), kdef.grip, float(kdef.idle))
	else:
		rig.visible = false
	move_speed = float(kdef.speed)
	interval = float(kdef.interval)
	if kind == "warrior":
		_shield = ShieldBit.new()
		bob.add_child(_shield)
		_shield.visible = _crowned()
	var hero := combat.player
	level = hero.level if hero is Player else 1
	armor = float(kdef.armor) * level
	var a := randf() * TAU
	follow_offset = Vector2(-18.0 - randf() * 22.0, sin(a) * 18.0)
	_since_combat = 0.0

	FxShards.assemble(combat.feedback, self, 0.35, anim.tint)
	FxArt.dust(combat.feedback, global_position, 2, 6.0)


func apply(life_max: float, p_dmg: float) -> void:
	var ratio := life / max_life if max_life > 0.0 else 1.0
	max_life = life_max * (STONE_LIFE if grown else 1.0)
	life = clampf(max_life * ratio, 1.0, max_life)
	dmg = p_dmg * (STONE_DMG if grown else 1.0)
	var hero := combat.player
	if hero is Player:
		level = hero.level
		armor = float(kdef.armor) * level
	if _shield != null:
		_shield.visible = _crowned()


func _leads() -> bool:
	return kind != "archer"


func _physics_process(delta: float) -> void:
	if dead:
		return
	var hero := combat.player
	if hero == null or hero.dead:
		collapse()
		return
	peaceful = combat.town
	super (delta)


func src_key() -> String:
	return "ally:" + kind


func _tick_timers(delta: float) -> void:
	super (delta)
	_atk_t = maxf(_atk_t - delta, 0.0)
	_taunt_t = maxf(_taunt_t - delta, 0.0)
	_skill_t = maxf(_skill_t - delta, 0.0)
	if _volley_left > 0:
		_volley_t -= delta
		if _volley_t <= 0.0:
			_volley_round()
	if _thunder_t >= 0.0:
		_thunder_t -= delta
		if _thunder_t < 0.0:
			_thunder_land()
	if _swing_t >= 0.0:
		_swing_t -= delta
		if _swing_t < 0.0:
			_land_swing()
	if lifetime > 0.0:
		lifetime -= delta
		if lifetime <= 0.0:
			collapse()


func _busy() -> bool:
	return _swing_t >= 0.0 or _volley_left > 0 or _thunder_t >= 0.0


func _fight() -> Vector2:
	if kind == "archer":
		return _fight_archer()
	if kind == "golem" and _taunt_t <= 0.0 and _close > 0:
		_taunt()
	if kind == "golem" and _skill_t <= 0.0 and _foes_near(THUNDER_R) > 0:
		_thunder_start()
		return Vector2.ZERO
	var d := global_position.distance_to(target.global_position)
	if d > float(kdef.reach) + radius + target.radius:
		return dir_to(target.global_position) * move_speed
	if _atk_t <= 0.0:
		_atk_t = _interval()
		_swing_t = 0.18 if kind == "golem" else 0.14
		if kind == "golem":
			anim.kick(2.0, 2.0)
		else:
			rig.play([[0.1, -115.0, Vector2(-2, 0)], [0.16, 45.0, Vector2(3, 0)], [0.4, rig.idle_angle, Vector2.ZERO]])
		combat.feedback.play(&"skeleton_attack" if kind != "golem" else &"swing_heavy", -9.0, 0.15)
	return Vector2.ZERO


func _land_swing() -> void:
	if not is_instance_valid(target) or target.dead:
		return
	var to := target.global_position - global_position
	if to.length() > float(kdef.reach) + radius + target.radius + 8.0:
		return
	var dir := to.normalized()
	var crit := _crit()
	strike(target, dmg * randf_range(0.85, 1.15) * (_hero_crit_mult() if crit else 1.0) * _hero_power(), crit)
	if kind == "warrior" and _hero_has("pack_howl"):
		_howl_n += 1
		if _howl_n >= HOWL_EVERY:
			_howl_n = 0
			_howl()
	if kind == "golem":
		target.knockback(dir, 10.0)
		FxArt.spark_hit(combat.feedback, target.center(), "bone", dir, 6)
		FxArt.dust(combat.feedback, target.global_position, 2, 5.0, dir)
		combat.feedback.play(&"hit_heavy", -8.0, 0.1)
	else:
		FxArt.spark_hit(combat.feedback, target.center(), "bone", dir, 3)


func _interval() -> float:
	var hero := combat.player as Player
	return interval / (1.0 + (hero.mstat("minion_speed") / 100.0 if hero != null else 0.0))


func _crit() -> bool:
	var hero := combat.player as Player
	return hero != null and hero.stats != null and randf() < hero.stats.crit


func _hero_crit_mult() -> float:
	var hero := combat.player as Player
	return hero.stats.crit_mult if hero != null and hero.stats != null else 1.0


func _hero_power() -> float:
	var hero := combat.player as Player
	return hero.power_mult() if hero != null else 1.0


func _taunt() -> void:
	_taunt_t = GOLEM_TAUNT_CD
	var n := 0
	for e in combat.in_circle(global_position, GOLEM_TAUNT_RANGE):
		if e is Monster and not e.heavy():
			e.taunt(self, GOLEM_TAUNT_TIME)
			n += 1
	if _hero_has("golem_sparks"):
		_anvil_sparks()
	if n == 0:
		return
	anim.kick(0.0, 3.0)
	FxArt.ring(combat.feedback, global_position, "bone", GOLEM_TAUNT_RANGE * 0.6, 8.0, 0.0, 16.0)
	FxArt.cracks(combat.feedback, global_position, "stone", 30.0, 5)
	FxArt.dust_ring(combat.feedback, global_position, 6, 22.0)
	FxArt.flash(combat.feedback, global_position, "bone", 48.0, 0.6, 0.3)
	combat.feedback.play(&"golem_slam", -6.0, 0.1)


func _fight_archer() -> Vector2:
	var desired := _ranged_move(float(kdef.range), float(kdef.keep))
	if desired != Vector2.ZERO and global_position.distance_to(target.global_position) > float(kdef.range) * TILE:
		return desired
	if not _line_clear(target.global_position):
		return desired
	var dir := (target.global_position - global_position).normalized()
	if _skill_t <= 0.0:
		_skill_t = VOLLEY_CD
		_volley_left = VOLLEY_ROUNDS
		_volley_t = 0.0
		_volley_dir = dir
		_atk_t = maxf(_atk_t, VOLLEY_GAP * VOLLEY_ROUNDS + 0.3)
		FxArt.flash(combat.feedback, global_position + Vector2(0, -14), "bone", 22.0, 0.6, 0.3)
		return Vector2.ZERO
	if _atk_t > 0.0:
		return desired
	_atk_t = _interval()
	rig.play([[0.06, _aim_angle(dir), Vector2(-1, 0)], [0.3, _aim_angle(dir), Vector2.ZERO], [0.5, rig.idle_angle, Vector2.ZERO]])
	combat.feedback.play(&"arrow_shoot", -10.0, 0.12)
	_arrow(dir)
	return desired


func _arrow(dir: Vector2) -> void:
	var pr := Projectile.new()
	pr.friendly = true
	pr.kind = Projectile.Kind.ARROW
	pr.dir = dir
	pr.speed = ARROW_SPEED
	pr.range_px = (float(kdef.range) + 2.0) * TILE
	pr.height = 12.0
	pr.crit = _crit()
	pr.damage = dmg * randf_range(0.85, 1.15) * (_hero_crit_mult() if pr.crit else 1.0) * _hero_power()
	pr.source = self
	pr.art = "p_arrow_bone"
	var hero := combat.player as Player
	if hero != null and hero.has_effect("archer_pierce_slow"):
		pr.pierce_left = 1
		pr.on_hit = _arrow_slow
	combat.add_air(pr, global_position + dir * (radius + 4.0))


func _volley_round() -> void:
	_volley_left -= 1
	_volley_t = VOLLEY_GAP
	if is_instance_valid(target) and not target.dead:
		_volley_dir = (target.global_position - global_position).normalized()
	var dir := _volley_dir
	rig.play([[0.04, _aim_angle(dir), Vector2(-1, 0)], [0.16, _aim_angle(dir), Vector2.ZERO], [0.3, rig.idle_angle, Vector2.ZERO]])
	combat.feedback.play(&"arrow_shoot", -8.0, 0.15)
	for i in VOLLEY_ARROWS:
		var k := (float(i) / float(VOLLEY_ARROWS - 1) - 0.5) * 2.0 if VOLLEY_ARROWS > 1 else 0.0
		_arrow(dir.rotated(k * VOLLEY_HALF + randf_range(-0.04, 0.04)))


func on_screen() -> bool:
	var p := combat.player
	if p == null:
		return false
	var d := global_position - p.global_position
	return absf(d.x) < Monster.SCREEN_HALF.x + 40.0 and absf(d.y) < Monster.SCREEN_HALF.y + 40.0


func _foes_near(r: float) -> int:
	var n := 0
	for e in combat.in_circle(global_position, r):
		if not e.dead and e.targetable():
			n += 1
	return n


func _thunder_start() -> void:
	_skill_t = THUNDER_CD
	_thunder_t = THUNDER_WINDUP
	_atk_t = maxf(_atk_t, THUNDER_WINDUP + 0.4)
	anim.kick(0.0, -4.0)
	anim.pose_stretch = 2.0
	if on_screen():
		FxArt.zaps(combat.feedback, global_position + Vector2(0, -24), "light", 4, 12.0, 0.1)
	combat.feedback.play(&"spark_crack", -8.0, 0.1)


func _thunder_land() -> void:
	anim.pose_stretch = 0.0
	anim.kick(0.0, 4.0)
	var at := global_position
	var hit := 0
	for e in combat.in_circle(at, THUNDER_R):
		if e.dead or not e.targetable():
			continue
		var crit := _crit()
		strike(e, dmg * THUNDER_X * randf_range(0.85, 1.15) * (_hero_crit_mult() if crit else 1.0) * _hero_power(), crit)
		e.knockback(e.global_position - at, 8.0)
		if hit < 6 and on_screen():
			FxBolt.link(combat.feedback, self, Vector2(0, -20), e, 0.18)
		hit += 1
	combat.feedback.play(&"thunder_strike", -6.0, 0.1)
	if not on_screen():
		return
	FxBolt.link(combat.feedback, at + Vector2(randf_range(-6.0, 6.0), -150.0), Vector2.ZERO, self, 0.22)
	FxArt.flash(combat.feedback, at + Vector2(0, -10), "light", THUNDER_R * 0.8, 1.2, 0.35)
	FxArt.ring(combat.feedback, at, "light", THUNDER_R, 8.0, 0.0, 18.0)
	FxArt.cracks(combat.feedback, at, "light", THUNDER_R * 0.55, 6)
	FxArt.zaps(combat.feedback, at, "light", 8, THUNDER_R * 0.6, 0.15)
	FxArt.dust_ring(combat.feedback, at, 6, 24.0)
	combat.feedback.shake(0.3)


func hurt(ratio: float, attacker_level: int, from: Vector2, pierce := false, _elem: StringName = &"") -> void:
	if dead:
		return
	var amount := Progression.monster_hit(ratio, attacker_level, combat.player.level if combat.player is Player else attacker_level)\
	* (1.0 - Progression.armor_reduction(armor, attacker_level))
	if not pierce and (from.x - global_position.x) * facing > 0.0 and _crowned():
		amount *= SHIELD_TAKE
		FxArt.bits(combat.feedback, center() + Vector2(facing * 6.0, -2.0), "phys", "spark", 3, Vector2(60.0, 140.0), Vector2(0.1, 0.2), 0.0, 1.2, Vector2( - facing, -0.4).angle())
		combat.feedback.play(&"shield_block", -12.0, 0.15)
	take_damage(amount, false, from)


func _crowned() -> bool:
	return kind == "warrior" and _hero_has("skel_shield")


func _hero_has(id: String) -> bool:
	var hero := combat.player as Player
	return hero != null and hero.has_effect(id)


func _stone_rise() -> bool:
	var now := Time.get_ticks_msec()
	if now - combat.stone_at < int(STONE_GAP * 1000.0) or not (skill is NecroRaise):
		return false
	combat.stone_at = now
	var at := global_position
	var sk := skill as NecroRaise
	var statue := Sprite2D.new()
	statue.texture = body.texture
	statue.centered = false
	statue.offset = body.offset
	statue.scale.x = facing
	statue.modulate = STONE
	statue.position = at
	var home := get_parent()
	home.add_child(statue)
	combat.feedback.play(&"rock_spikes", -8.0, 0.1)
	var pts: Array = []
	for i in FxLib.n(SceneFeedback.of(self), 6):
		pts.append(Vector2.from_angle(randf() * TAU) * randf_range(4.0, 10.0))
	FxLib.rocks(combat.feedback, at, pts)
	sk.player.get_tree().create_timer(STONE_TIME, false).timeout.connect( func():
		if is_instance_valid(statue):
			statue.queue_free()
		if not (is_instance_valid(sk) and is_instance_valid(sk.player) and not sk.player.dead and not combat.town
				and sk.player.get_parent() == home):
			return
		var rocks: Array = []
		for i in FxLib.n(SceneFeedback.of(self), 12):
			rocks.append(Vector2.from_angle(randf() * TAU) * randf_range(6.0, 16.0))
		FxLib.rocks(combat.feedback, at, rocks, [], 1.3)
		FxLib.dust_ring(combat.feedback, at, 12, 10.0, 60.0)
		combat.feedback.play(&"rock_spikes", -4.0, 0.1)
		var m := sk.summon(at)
		if m != null:
			m.grow_up())
	return true


func grow_up() -> void:
	grown = true
	bob.scale = Vector2(STONE_SIZE, STONE_SIZE)
	radius *= STONE_SIZE
	body_height *= STONE_SIZE
	shadow.width *= STONE_SIZE
	for c in get_children():
		if c is CollisionShape2D and (c as CollisionShape2D).shape is CircleShape2D:
			((c as CollisionShape2D).shape as CircleShape2D).radius = radius
	max_life *= STONE_LIFE
	life = max_life
	dmg *= STONE_DMG
	anim.flash(0.25, STONE)
	combat.feedback.shake(0.25)


func _rebirth() -> void:
	var now := Time.get_ticks_msec()
	if now - combat.rebirth_at < int(REBIRTH_GAP * 1000.0) or not (skill is NecroRaise):
		return
	combat.rebirth_at = now
	var at := global_position
	var sk := skill as NecroRaise
	var home := get_parent()
	FxArt.sigil(combat.feedback, at, "spirit", 14.0, REBIRTH_DELAY)
	FxArt.flash(combat.feedback, at, "spirit", 36.0, 0.6, REBIRTH_DELAY)
	sk.player.get_tree().create_timer(REBIRTH_DELAY, false).timeout.connect( func():
		if is_instance_valid(sk) and is_instance_valid(sk.player) and not sk.player.dead and not combat.town and sk.player.get_parent() == home:
			sk.summon(at))


func _anvil_sparks() -> void:
	var r := GOLEM_TAUNT_RANGE * 0.7
	FxArt.explode(combat.feedback, global_position, r, "fire", 1)
	for e in combat.in_circle(global_position, r):
		if not e.dead:
			strike(e, dmg * ANVIL_SPARK)


func _anvil_blast() -> void:
	FxArt.explode(combat.feedback, global_position, ANVIL_BLAST_RANGE, "fire", 2)
	combat.feedback.play(&"meteor_impact", -6.0, 0.1)
	combat.feedback.shake(0.4)
	for e in combat.in_circle(global_position, ANVIL_BLAST_RANGE):
		if not e.dead:
			combat.hit_as(src_key(), e, dmg * ANVIL_BLAST, false, global_position, self)
			e.knockback(e.global_position - global_position, 14.0)


func _arrow_slow(e: Actor, _at: Vector2) -> void:
	if is_instance_valid(e) and not e.dead:
		e.apply_slow(ARROW_SLOW, ARROW_SLOW_TIME)
		FxArt.bits(combat.feedback, e.center(), "cold", "spark", 3, Vector2(50.0, 120.0), Vector2(0.1, 0.2), 0.0, 1.2, dir_to(e.global_position).angle())


class ShieldBit extends Node2D:
	func _draw() -> void:
		var dark := Color(0.2, 0.19, 0.17)
		draw_rect(Rect2(2, -20, 6, 9), dark)
		draw_rect(Rect2(3, -11, 4, 1), dark)
		draw_rect(Rect2(4, -10, 2, 1), dark)
		draw_rect(Rect2(3, -19, 4, 8), Color(0.52, 0.56, 0.58))
		draw_rect(Rect2(3, -19, 1, 5), Color(0.82, 0.86, 0.88))
		draw_rect(Rect2(4, -16, 2, 2), Color(0.78, 0.64, 0.3))


func collapse() -> void:
	if not dead:
		_collapsing = true
		life = 0.0
		die()


func _number_color(_crit: bool) -> Color:
	return Color(0.75, 1.0, 0.75)


func _howl() -> void:
	combat.feedback.play(&"hellhound_howl", -10.0, 0.1)
	FxLib.rally(combat.feedback, self, HOWL_R * 0.6, Color(0.7, 0.85, 1.0))
	for e in combat.in_circle(global_position, HOWL_R):
		e.stun(HOWL_STUN)
		combat.hit_as(src_key(), e, dmg * HOWL_DMG * _hero_power(), false, global_position, self)


const ROLL_R := 2.0 * 32.0
const ROLL_DMG := 1.5
func _roll_call() -> void:
	var hero := combat.player as Player
	if hero == null:
		return
	var at := global_position
	FxLib.splash(combat.feedback, at, 1.8)
	FxLib.splash(combat.feedback, at + Vector2(0, -10), 1.2)
	FxLib.glow(combat.feedback, at, ROLL_R, Color(0.6, 0.9, 1.0), true)
	combat.feedback.play(&"water_splash", -4.0, 0.1)
	for e in combat.in_circle(at, ROLL_R):
		e.knockback(e.global_position - at, 16.0)
		hero.spell_hit(e, hero.spell_avg() * ROLL_DMG, "cold", ["范围"], null, 0.0, false, false, src_key())


func _on_died() -> void:
	if kind == "golem" and not _collapsing and not combat.town and _hero_has("golem_sparks"):
		_anvil_blast()
	var stoned := kind in ["warrior", "archer"] and not grown and not _collapsing and not combat.town and _hero_has("stone_rise") and _stone_rise()
	if not stoned and kind in ["warrior", "archer"] and not _collapsing and not combat.town and _hero_has("minion_rebirth"):
		_rebirth()
	if kind in ["warrior", "archer"] and not _collapsing and not combat.town and _hero_has("roll_call"):
		_roll_call()
	target = null
	_swing_t = -1.0
	set_deferred("collision_layer", 0)
	combat.feedback.play(&"skeleton_collapse", -6.0, 0.1)
	FxArt.collapse(combat.feedback, self, last_hit_dir, anim.tint)
	visible = false
	queue_free.call_deferred()
