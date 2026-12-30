class_name Monster
extends Actor


const EffectSet = preload("res://framework/combat/effect_set.gd")
const Overlay = preload("res://game/ui/world/monster_overlay.gd")
const EliteRing = preload("res://game/ui/world/elite_ring.gd")

const TILE := 32.0
const BASE_LIFE := 30.0
const REMAINS_TIME := 30.0
const REVIVE_WINDOW := 6.0
const RESPAWN_AFTER := 6.0
const REVIVE_TIME := 0.5
const SLEEP_DIST := 960.0
const LEASH := 2.5
const ALERT_RADIUS := 4.0
const SEPARATION := 60.0
const EMERGE_TIME := 1.0
const MAX_SHOOTERS := 4
const SCREEN_HALF := Vector2(330.0, 190.0)


const STATE_POSES := {&"warn": &"crouch", &"bite_windup": &"crouch", &"slam_warn": &"crouch", &"charge": &"charge",
	&"slam": &"raise", &"leap": &"leap"}
const POSE_NAMES: Array[StringName] = [&"crouch", &"charge", &"raise", &"leap"]
static var _pose_cache := {}

signal freeze_changed(frozen: bool, shattered: bool)
signal shield_absorbed(origin: Vector2, broken: bool)
signal element_scaled(element: StringName, weak: bool)

var kind: StringName
var def: Dictionary
var _offset := 0
var _next_push := -1
var _push_at := Vector2.ZERO
var _push := Vector2.ZERO
var _next_nav := -1
var _clear_from := Vector2.ZERO
var _clear_to := Vector2.ZERO
var _ordinary := false
var _steering_stride := 1
var family: StringName
var elite := false
var champion := false
var affixes: Array[StringName] = []
var damage_mult := 1.0
var attack_speed := 1.0
var move_speed := 64.0
var aggro := 256.0
var returning_home := false
var level := 1
var home := Vector2.ZERO
var respawn_delay := -1.0
var aware := false
var statue := false
var emerge_left := 0.0
var rig: WeaponRig
var state: StringName = &"idle"
var state_t := 0.0
var stun_left := 0.0
var fear_left := 0.0
var fear_from := Vector2.ZERO
var rally_left := 0.0
var stranded := false


var heavy_cd := 0.0
var _heavy_dir := Vector2.RIGHT
var _heavy_at := Vector2.ZERO
var _heavy_from := Vector2.ZERO
var _heavy_hits := {}
var _heavy_dashing := false
var shield_hp := 0.0
var remains_left := 0.0
var revivable := true
var hover := 0.0
var float_amp := 0.0
var walks := true
var turn_to_move := true
var head_bar := true

const ELEMENT_ORDER := [&"curse", &"curse2", &"burn", &"chill", &"shock", &"prison", &"freeze"]
var _effects: EffectSet
var _tint0 := Color.WHITE


func _elements() -> EffectSet:
	if _effects == null:
		_effects = EffectSet.new()
	return _effects


func _duration(slot: StringName) -> float:
	return _effects.remaining(slot) if _effects != null else 0.0


func _set_duration(slot: StringName, seconds: float) -> void:
	if seconds > 0.0 or _effects != null:
		_elements().replace(slot, seconds)


var burn_stacks: int:
	get: return _effects.layers(&"burn") if _effects != null else 0
	set(value):
		if value == 0:
			_set_duration(&"burn", 0.0)
var burn_left: float:
	get: return _duration(&"burn")
var burn_dps: float:
	get: return _effects.power(&"burn") if _effects != null else 0.0
var chill_left: float:
	get: return _duration(&"chill")
	set(value): _set_duration(&"chill", value)
var freeze_left: float:
	get: return _duration(&"freeze")
	set(value): _set_duration(&"freeze", value)
var shock_left: float:
	get: return _duration(&"shock")
	set(value): _set_duration(&"shock", value)
var prison_left: float:
	get: return _duration(&"prison")
	set(value): _set_duration(&"prison", value)
var curse: StringName:
	get: return _effects.identity(&"curse") if _effects != null else &""
var curse_left: float:
	get: return _duration(&"curse")
var curse_power: float:
	get: return _effects.power(&"curse") if _effects != null else 0.0
var curse2: StringName:
	get: return _effects.identity(&"curse2") if _effects != null else &""
var curse2_left: float:
	get: return _duration(&"curse2")
var curse2_power: float:
	get: return _effects.power(&"curse2") if _effects != null else 0.0

var _teles: Array = []
var _remains: MonsterRemains
var _dead_t := 0.0
var _revive_t := -1.0
var _wander_to := Vector2.ZERO
var _wander_wait := 0.0
var _clock := 0.0
var _affix_cd := 0.0


func set_level(lv: int) -> void:
	level = lv
	max_life = Progression.monster_life(lv) * float(prm("life", 1.0)) * combat.mob_mult.x
	life = max_life


func prm(key: String, default: Variant = null) -> Variant:
	if key.ends_with("_damage") and def.has("skill_x"):
		var sx: Dictionary = def.skill_x
		if sx.has(key):
			return skill_base() * float(sx[key])
	var v: Variant = def.get(key, default)
	if attack_speed != 1.0 and (key == "cooldown" or key.ends_with("_cd")):
		return float(v) / attack_speed
	return v


func tiles(key: String, default := 1.0) -> float:
	return float(def.get(key, default)) * TILE


func _ready() -> void:
	collision_layer = LAYER_ENEMY
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	family = prm("family", &"demon")
	elite = prm("elite", false)
	radius = prm("radius", 6.0)
	max_life = BASE_LIFE * float(prm("life", 1.0))
	move_speed = tiles("speed", 2.0)
	aggro = tiles("aggro", 8.0)
	knockback_resist = prm("knock_resist", 0.0)
	revivable = prm("revivable", true)
	if def.has("heavy"):
		heavy_cd = float(def.heavy.get("cd", 8.0)) * randf_range(0.4, 0.7)
	build_body(load(MonsterDefs.texture_path(kind)), prm("art_height", 24.0), prm("shadow", 14.0))
	_load_poses(MonsterDefs.texture_path(kind))
	anim.walk_scale = prm("walk_scale", 1.0)
	if def.has("tint"):
		anim.tint = def["tint"]
	_tint0 = anim.tint
	if def.has("part"):
		rig = WeaponRig.new()
		rig.setup(self, prm("hand", Vector2(6, -10)), false)
		rig.set_part(load(MonsterDefs.part_path(def["part"])), prm("grip", Vector2(2, 2)), prm("part_idle", -40.0))
	for a in prm("innate", []):
		affixes.append(a)
	if elite:
		ensure_ring()
	var overlay := Overlay.new()
	overlay.m = self
	add_child(overlay)
	home = global_position
	_clock = randf() * 10.0
	set_notify_local_transform(true)
	add_to_group(&"enemies")
	combat.index_dirty = true
	_setup()
	_ordinary = not (self is Boss or elite or def.has("heavy") or has_meta(&"stage_boss"))
	anim.offset = _offset


func _physics_process(delta: float) -> void:
	if dead:
		_tick_dead(delta)
		return
	var p := _player()
	var nav := combat.streamed_map
	var before := global_position
	var owner := nav.level_at(home) if nav != null else null
	var here := nav.level_at(before) if nav != null else null
	if owner != null and p != null:
		var target_area := nav.level_at(p.global_position)
		var can_follow := _walks_across_regions() and nav.road_open(owner, target_area, true) \
			and p.global_position.distance_squared_to(home) <= pow(aggro * LEASH, 2.0)
		if target_area != owner and not can_follow:
			p = null
		if here != owner and (p == null or not aware or not can_follow and target_area != here):
			returning_home = true
	if returning_home and global_position.distance_squared_to(home) <= 24.0 * 24.0:
		returning_home = false
	if returning_home:
		p = null
	if p != null and not returning_home and global_position.distance_squared_to(p.global_position) > SLEEP_DIST * SLEEP_DIST:
		return
	if stranded:
		return
	_clock += delta
	if combat.beacon != null:
		var shown := combat.beacon.lit(global_position)
		modulate.a = 1.0 if shown else Beacon.DARK_ALPHA
		if shown and has_meta(&"flee_light") and fear_left <= 0.0:
			fear(1.2, combat.beacon.origin)
	_update_awareness(p)
	var t := _fight_target(p, delta)
	if nav != null and t != null and not combat.allows_hostile_hit(before, t.global_position):
		t = null
	if not affixes.is_empty():
		_tick_affixes(delta, p)
	if _effects != null and not _effects.is_empty():
		_tick_elements(delta)
		if dead:
			return
	rally_left = maxf(rally_left - delta, 0.0)
	var ai_delta := delta if _effects == null else delta * (1.0 - curse_pow(&"decrepify"))
	state_t += ai_delta
	var desired := Vector2.ZERO
	if emerge_left > 0.0:
		emerge_left = maxf(emerge_left - delta, 0.0)
		anim.pose_stretch = - roundf((body_height - 2.0) * emerge_left / EMERGE_TIME)
		if int(_clock * 10.0) % 3 == 0:
			FxLib.dust(combat.feedback, global_position, 1, 6.0)
	elif stun_left > 0.0:
		stun_left -= delta
		anim.pose_lean = -1.0
		if stun_left <= 0.0:
			anim.pose_lean = 0.0
			go(&"idle")
	elif returning_home:
		_stop_region_attack()
		desired = dir_to(home) * move_speed
	elif fear_left > 0.0:
		fear_left -= delta
		desired = _flee()
		if fear_left <= 0.0:
			go(&"idle")
	elif state == &"heavy" or state == &"heavy_dash" or state == &"heavy_recover":
		desired = _heavy_step(t)
	else:
		if _heavy_dashing:
			_heavy_stop_dash()
		var special := def.has("heavy")
		if special:
			heavy_cd -= ai_delta
		if special and _heavy_ready(t):
			_heavy_start(t)
		else:
			desired = _think(ai_delta, t)
	var walk := desired.length()
	if rally_left > 0.0:
		desired *= 1.3
	_steering_stride = combat.crowd_stride if _ordinary and not champion and not elite and affixes.is_empty() else 1
	anim.stride = _steering_stride
	desired += _separation()
	move_with(desired, delta)
	_after_move(delta)
	if nav != null and owner != null:
		var arrived := nav.level_at(global_position)
		if arrived != here:
			var following := here == owner and _walks_across_regions() and aware and not returning_home \
				and global_position.distance_squared_to(home) <= pow(aggro * LEASH, 2.0)
			var permitted := nav.road_open(here, arrived, true) and (arrived == owner or following)
			if not permitted:
				global_position = before
				velocity = Vector2.ZERO
	anim.move_ratio = clampf(walk / 64.0, 0.0, 1.5) if walks and walk > 4.0 else 0.0
	if turn_to_move and walk > 4.0 and absf(desired.x) > 4.0:
		set_facing(desired.x)
	if (hover > 0.0 or float_amp > 0.0) and not is_airborne():
		visual.position.y = - roundf(hover + sin(_clock * 3.0) * float_amp)
		shadow.lift = hover


func _walks_across_regions() -> bool:
	return not self is Boss and has_meta(&"block") and not has_meta(&"script_wave") and move_speed > 0.0


func _stop_region_attack() -> void:
	aware = false
	if state != &"idle":
		clear_telegraphs()
		_heavy_stop_dash()
		go(&"idle")


func strand() -> void:
	stranded = true
	revivable = false
	head_bar = false
	body.flip_v = true
	anim.pose_lean = 0.0


func _setup() -> void:
	pass


func _think(_delta: float, _p: Actor) -> Vector2:
	return Vector2.ZERO


func _after_move(_delta: float) -> void:
	pass


func _on_notice() -> void:
	combat.feedback.play(StringName(prm("sfx_notice", "")), -2.0)


func _on_ally_died(_ally: Monster) -> void:
	pass


func _on_hurt(_dmg: float) -> void:
	pass


func _reset_ai() -> void:
	pass


func _draw_overlay(o: Node2D) -> void:
	(o as Overlay).custom_draw = false


func needs_overlay() -> bool:
	return not dead and ((life < max_life and head_bar) or shield_hp > 0.0 or stun_left > 0.0 or fear_left > 0.0
		or is_vulnerable() or is_slowed() or (_effects != null and not _effects.is_empty()))


func go(s: StringName) -> void:
	state = s
	state_t = 0.0
	if not anim.poses.is_empty():
		anim.pose(STATE_POSES.get(s, &""))


func _load_poses(tex_path: String) -> void:
	if not _pose_cache.has(tex_path):
		var found := {}
		for pose in POSE_NAMES:
			var path := tex_path.replace(".png", "_%s.png" % pose)
			if ResourceLoader.exists(path):
				found[pose] = load(path)
		_pose_cache[tex_path] = found
	var d: Dictionary = _pose_cache[tex_path]
	for pose in d:
		anim.poses[pose] = d[pose]


func stun(seconds: float) -> void:
	_reset_ai()
	clear_telegraphs()
	anim.pose_stretch = 0.0
	stun_left = seconds
	go(&"stunned")


func make_statue() -> void:
	statue = true
	anim.still = true
	anim.tint = ICE_TINT
	anim.apply_tint()
	var glow := LightSource.attach(self, Color(0.6, 0.85, 1.0), 34.0, 0.45, 0.0, Vector2(0, -10))
	glow.name = "StatueGlow"
	process_mode = Node.PROCESS_MODE_DISABLED


func wake_statue() -> void:
	if not statue:
		return
	statue = false
	anim.still = false
	anim.tint = _tint0
	var glow := get_node_or_null(^"StatueGlow")
	if glow != null:
		glow.queue_free()
	process_mode = Node.PROCESS_MODE_INHERIT
	FxLib.glow(combat.feedback, global_position + Vector2(0, -10), 18.0, Color(0.75, 0.9, 1.0))
	FxLib.dust_ring(combat.feedback, global_position, 8, 6.0, 40.0)
	notice(false)


func emerge() -> void:
	if state == &"buried":
		return
	emerge_left = EMERGE_TIME
	anim.pose_stretch = - (body_height - 2.0)
	FxLib.dust_ring(combat.feedback, global_position, 8, 4.0, 40.0)


func is_stunned() -> bool:
	return stun_left > 0.0 and not dead


func heavy() -> bool:
	return elite or self is Boss or knockback_resist >= 1.0


func fear(seconds: float, from: Vector2) -> void:
	if dead or heavy() or rally_left > 0.0 or not targetable() or seconds <= 0.0:
		return
	_reset_ai()
	clear_telegraphs()
	anim.pose_stretch = 0.0
	stun_left = 0.0
	fear_left = maxf(fear_left, seconds)
	fear_from = from
	go(&"feared")


func is_feared() -> bool:
	return fear_left > 0.0 and not dead


func interrupt() -> void:
	if dead:
		return
	_reset_ai()
	clear_telegraphs()
	anim.pose_stretch = 0.0
	if stun_left <= 0.0 and fear_left <= 0.0:
		go(&"idle")


func _flee() -> Vector2:
	var away := global_position - fear_from
	away = away.normalized() if away.length() > 1.0 else Vector2.from_angle(randf() * TAU)
	if not combat.is_walkable(global_position + away * (radius + 10.0)):
		var side := away.orthogonal()
		if not combat.is_walkable(global_position + side * (radius + 10.0)):
			side = - side
		away = side
	return away * maxf(move_speed * 1.15, 48.0)


func _player() -> Actor:
	var p := combat.player
	return p if p != null and not p.dead else null


const RETARGET := 0.5
const SWITCH_RATIO := 0.7
var _fight_t: Actor
var _retarget_t := 0.0
var taunt_by: Actor
var taunt_left := 0.0
const ENRAGE_SPEED := 1.5
var _enraged := false


func _fight_target(p: Actor, delta: float) -> Actor:
	if taunt_left > 0.0:
		taunt_left -= delta
		if taunt_left <= 0.0 and _enraged:
			_enraged = false
			attack_speed /= ENRAGE_SPEED
		if is_instance_valid(taunt_by) and not taunt_by.dead:
			return taunt_by
	if combat.allies.is_empty() or p == null:
		return p
	_retarget_t -= delta
	if _retarget_t > 0.0 and is_instance_valid(_fight_t) and not _fight_t.dead:
		return _fight_t
	_retarget_t = RETARGET
	var best: Actor = _fight_t if is_instance_valid(_fight_t) and not _fight_t.dead else p
	var best_d := global_position.distance_to(best.global_position)
	for f in combat.friends():
		var d := global_position.distance_to(f.global_position)
		if d < best_d * SWITCH_RATIO:
			best = f
			best_d = d
	_fight_t = best
	return best


func taunt(by: Actor, seconds: float, enrage := false) -> void:
	if heavy() or dead:
		return
	taunt_by = by
	taunt_left = maxf(taunt_left, seconds)
	if enrage and not _enraged:
		_enraged = true
		attack_speed *= ENRAGE_SPEED
	if not aware:
		notice(false)


func _update_awareness(p: Actor) -> void:
	if p == null:
		aware = false
		return
	var d := global_position.distance_squared_to(p.global_position)
	if not aware and d <= aggro * aggro:
		notice(true)
	elif aware and d > (aggro * LEASH) * (aggro * LEASH):
		aware = false


func notice(alert_others := false) -> void:
	if aware:
		return
	aware = true
	_on_notice()
	if not alert_others:
		return
	for m in nearby_monsters(ALERT_RADIUS * TILE):
		if m.family == family:
			m.notice(false)


func nearby_monsters(r: float, include_dead := false) -> Array[Monster]:
	var out: Array[Monster] = []
	for n in combat.nearby_candidates(global_position, r):
		var m := n as Monster
		if m == null or m == self or (m.dead and not include_dead):
			continue
		if m.global_position.distance_to(global_position) <= r:
			out.append(m)
	return out


func dist_to(p: Actor) -> float:
	return global_position.distance_to(p.global_position)


func in_reach(p: Actor, reach: float) -> bool:
	var r := reach + radius + p.radius
	return r >= 0.0 and global_position.distance_squared_to(p.global_position) <= r * r


func face(target: Vector2) -> void:
	set_facing(target.x - global_position.x)


func on_screen(pos := Vector2.INF) -> bool:
	var p := _player()
	if p == null:
		return false
	var d := (global_position if pos == Vector2.INF else pos) - p.global_position
	return absf(d.x) < SCREEN_HALF.x and absf(d.y) < SCREEN_HALF.y


func chase(p: Actor, scale := 1.0) -> Vector2:
	return dir_to(p.global_position) * move_speed * scale


func keep_distance(p: Actor, near: float, far: float, back_scale := 0.8) -> Vector2:
	var to := p.global_position - global_position
	var d := to.length()
	if d < near:
		return - to.normalized() * move_speed * back_scale
	if d > far:
		return dir_to(p.global_position) * move_speed
	var side := 1.0 if int(_clock / 2.0) % 2 == 0 else -1.0
	return to.normalized().orthogonal() * side * move_speed * 0.25


func wander(delta: float) -> Vector2:
	_wander_wait -= delta
	if _wander_wait <= 0.0:
		_wander_wait = randf_range(1.5, 3.5)
		_wander_to = home + Vector2.from_angle(randf() * TAU) * randf_range(0.0, 1.5 * TILE)
	var to := _wander_to - global_position
	return to.normalized() * move_speed * 0.35 if to.length() > 4.0 else Vector2.ZERO


func _enter_tree() -> void:
	super._enter_tree()
	_offset = combat.spawn_sequence
	combat.spawn_sequence += 1
	_next_nav = -1
	_next_push = -1
	add_to_group(combat.group)
	if not get_parent().child_order_changed.is_connected(combat.invalidate_order):
		get_parent().child_order_changed.connect(combat.invalidate_order)
	combat.index_dirty = true


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		remove_from_group(combat.group)
		combat.index_dirty = true
	elif what == NOTIFICATION_LOCAL_TRANSFORM_CHANGED and not combat.index_dirty:
		combat.crowd.moved(self)


func _straight_clear(target: Vector2) -> bool:
	var stride := _steering_stride
	if stride <= 1:
		return super._straight_clear(target)
	var frame := Engine.get_physics_frames()
	if frame < _next_nav and _clear_from.distance_squared_to(global_position) < 64.0 and _clear_to.distance_squared_to(target) < 64.0:
		return true
	var clear := super._straight_clear(target)
	_next_nav = -1
	if clear:
		_clear_from = global_position
		_clear_to = target
		_next_nav = frame + stride
	return clear


func _separation() -> Vector2:
	var stride := _steering_stride
	var frame := Engine.get_physics_frames()
	# Stagger steering, never the actual motion, damage ticks or attack windows.
	if stride > 1 and frame < _next_push and global_position.distance_squared_to(_push_at) < 36.0 and _knock_vel == Vector2.ZERO:
		return _push
	_push_at = global_position
	_push = _push_from(combat.nearby_candidates(_push_at, radius + 2.0))
	_next_push = frame + stride - ((frame + _offset) % stride)
	return _push


func _push_from(candidates: Array) -> Vector2:
	var push := Vector2.ZERO
	var pos := global_position
	var reach := radius + 2.0
	for e: Actor in candidates:
		if not is_instance_valid(e) or e == self or e.dead:
			continue
		var d := pos - e.global_position
		var min_d := reach + e.radius
		if absf(d.x) > min_d or absf(d.y) > min_d:
			continue
		if d.length_squared() >= min_d * min_d:
			continue
		var distance := d.length()
		if distance < min_d and e.targetable():
			push += (d.normalized() if distance > 0.1 else Vector2.from_angle(randf() * TAU)) * (min_d - distance) / min_d
	return push * SEPARATION


func hit_player(p: Actor, ratio: float, knock := 0.0, dir := Vector2.ZERO, move: StringName = &"") -> void:
	if p == null or p.dead or not combat.allows_hostile_hit(global_position, p.global_position):
		return
	ratio *= damage_mult
	if cursed(&"decrepify"):
		ratio *= 1.0 - DECREPIFY_DAMAGE
	combat.hurt_friend(p, ratio, level, global_position, false, elem_of(move), self)
	if def.has("chill") and combat.frost != null and p == combat.frost.player:
		combat.frost.chill(float(def.chill))
	if &"leech" in affixes:
		heal(max_life * 0.05)
		FxLib.glow(combat.feedback, center(), 8.0, MonsterAffixes.COLORS[&"leech"])
	_variant_on_hit(p)
	if knock > 0.0:
		p.knockback(dir if dir != Vector2.ZERO else p.global_position - global_position, knock)


func friends_in(center: Vector2, r: float) -> Array:
	return combat.friends().filter( func(f): return f.global_position.distance_to(center) <= r + f.radius)


func hit_circle(center: Vector2, r: float, ratio: float, knock := 0.0, move: StringName = &"") -> int:
	var hit := friends_in(center, r)
	for f in hit:
		hit_player(f, ratio, knock, (f.global_position - center).normalized(), move)
	return hit.size()


func hit_cone(dir: Vector2, r: float, half: float, ratio: float, knock := 0.0, move: StringName = &"") -> int:
	var n := 0
	for f in combat.friends():
		var to: Vector2 = f.global_position - global_position
		if to.length() <= r + f.radius and absf(dir.angle_to(to)) <= half:
			hit_player(f, ratio, knock, dir, move)
			n += 1
	return n


const AFFIX_ELEM := {&"fire": &"fire", &"lightning": &"light", &"cold": &"cold"}
const FIXED_ELEM := {&"affix_fire": &"fire", &"affix_shock": &"light"}


func elem_of(move: StringName = &"") -> StringName:
	if FIXED_ELEM.has(move):
		return FIXED_ELEM[move]
	var e := StringName(def.get("elem_moves", {}).get(String(move), def.get("elem", "")))
	if e == &"":
		for a in affixes:
			if AFFIX_ELEM.has(a):
				return AFFIX_ELEM[a]
	return e


func elem_into(h: Object, move: StringName = &"") -> void:
	if h.has_method(&"base_elem") and StringName(h.call(&"base_elem")) != &"":
		return
	var e := elem_of(move)
	if e != &"":
		h.set(&"elem", e)


static func elem_hint(d: Dictionary) -> String:
	var es: Array = []
	var all: Array = [String(d.get("elem", ""))]
	all.append_array((d.get("elem_moves", {}) as Dictionary).values())
	all.append_array(d.get("elem_extra", []))
	for x in all:
		var e := String(x)
		if e != "" and not e in es:
			es.append(e)
	if es.is_empty():
		return ""
	return "（带%s伤害）" % "、".join(PackedStringArray(es.map( func(n): return Combat.ELEM_NAMES.get(StringName(n), n))))


func _heavy_def() -> Dictionary:
	return def.get("heavy", {})


func _heavy_ready(t: Actor) -> bool:
	if t == null or not aware or heavy_cd > 0.0 or state != &"idle" or not def.has("heavy"):
		return false
	var h := _heavy_def()
	var d := dist_to(t)
	match String(h.get("shape", "cone")):
		"cone":
			return d <= float(h.get("radius", 2.0)) * TILE * 0.9
		"circle_self":
			return d <= float(h.get("radius", 2.5)) * TILE * 0.85
		"circle_target":
			return d <= float(h.get("range", 7.0)) * TILE
		"charge":
			return d >= 1.5 * TILE and d <= float(h.get("len", 6.0)) * TILE * 0.9
	return false


func _heavy_start(t: Actor) -> void:
	var h := _heavy_def()
	var warn := float(h.get("warn", 1.0))
	_heavy_dir = (t.global_position - global_position).normalized()
	if _heavy_dir == Vector2.ZERO:
		_heavy_dir = Vector2(facing, 0)
	face(t.global_position)
	var r := float(h.get("radius", 2.0)) * TILE
	match String(h.get("shape", "cone")):
		"cone":
			telegraph_cone(_heavy_dir, r, deg_to_rad(float(h.get("angle", 120.0)) * 0.5), warn)
			part_raise(warn, -130.0)
		"circle_self":
			telegraph_circle(global_position, r, warn)
			part_raise(warn, -160.0)
		"circle_target":
			_heavy_at = t.global_position
			telegraph_circle(_heavy_at, r, warn)
			part_raise(warn, -160.0)
		"charge":
			telegraph_line(_heavy_dir, float(h.get("len", 6.0)) * TILE, float(h.get("width", 1.0)) * TILE, warn)
	combat.feedback.play(StringName(prm("sfx_notice", "")), -3.0, 0.1)
	go(&"heavy")


func _heavy_step(t: Actor) -> Vector2:
	var h := _heavy_def()
	var warn := float(h.get("warn", 1.0))
	var shape := String(h.get("shape", "cone"))
	match state:
		&"heavy":
			var u := minf(state_t / warn, 1.0)
			if shape == "cone" or shape == "charge":
				anim.pose_lean = - roundf(4.0 * u)
			else:
				anim.pose_stretch = roundf(3.0 * u)
			if state_t >= warn:
				_heavy_resolve()
			return Vector2.ZERO
		&"heavy_dash":
			var speed := float(h.get("speed", 9.0)) * TILE
			if state_t >= float(h.get("len", 6.0)) * TILE / speed or _heavy_hit_wall():
				_heavy_stop_dash()
				_heavy_after(float(h.get("pant", 1.2)), true)
				return Vector2.ZERO
			for f in friends_in(global_position, radius + 4.0):
				if not _heavy_hits.has(f):
					_heavy_hits[f] = true
					hit_player(f, float(h.damage), float(h.get("knock", 2.0)) * TILE, _heavy_dir, &"heavy")
			if int(state_t * 30.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 1, 3.0, - _heavy_dir)
			return _heavy_dir * speed
		&"heavy_recover":
			if state_t >= float(h.get("recover", 0.6)):
				go(&"idle")
			return Vector2.ZERO
	return Vector2.ZERO


func _heavy_resolve() -> void:
	var h := _heavy_def()
	var dmg := float(h.damage)
	var knock := float(h.get("knock", 1.0)) * TILE
	var r := float(h.get("radius", 2.0)) * TILE
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	match String(h.get("shape", "cone")):
		"cone":
			var half := deg_to_rad(float(h.get("angle", 120.0)) * 0.5)
			anim.kick(8.0, -3.0)
			part_swing(80.0)
			FxLib.enemy_cleave(combat.feedback, global_position, _heavy_dir, r, half)
			combat.feedback.shake(0.3)
			combat.feedback.play(StringName(prm("sfx_attack", "")), 0.0, 0.1)
			hit_cone(_heavy_dir, r, half, dmg, knock, &"heavy")
		"circle_self", "circle_target":
			var at := global_position if String(h.shape) == "circle_self" else _heavy_at
			anim.kick(1.0, -5.0)
			part_swing(70.0)
			FxLib.enemy_slam(combat.feedback, at, r)
			combat.feedback.shake(0.35)
			combat.feedback.play(StringName(prm("sfx_attack", "")), 0.0, 0.1)
			hit_circle(at, r, dmg, knock, &"heavy")
		"charge":
			_heavy_hits = {}
			_heavy_from = global_position
			_heavy_dashing = true
			collision_mask = LAYER_WORLD
			anim.pose_lean = 3.0
			combat.feedback.play(StringName(prm("sfx_attack", "")), 0.0, 0.1)
			go(&"heavy_dash")
			return
	_heavy_after(float(h.get("recover", 0.6)), false)


func _heavy_after(rest: float, as_stun: bool) -> void:
	heavy_cd = float(_heavy_def().get("cd", 8.0)) * randf_range(0.9, 1.15) / attack_speed
	if as_stun:
		go(&"idle")
		stun(rest)
	else:
		go(&"heavy_recover")


const FLOW_STUN := 0.9
const FLOW_STUN_CD := 2.5
var _flow_cd := 0.0
func _flow_hit(flow: Vector2, delta: float) -> void:
	_flow_cd -= delta
	if _flow_cd > 0.0 or dead:
		return
	for i in get_slide_collision_count():
		var col := get_slide_collision(i)
		if col.get_collider() is StaticBody2D and col.get_normal().dot(flow.normalized()) < -0.5:
			_flow_cd = FLOW_STUN_CD
			FxLib.stun_hit(combat.feedback, global_position + flow.normalized() * radius, flow.normalized())
			stun(FLOW_STUN)
			return


func _heavy_hit_wall() -> bool:
	for i in get_slide_collision_count():
		if get_slide_collision(i).get_collider() is StaticBody2D:
			FxLib.stun_hit(combat.feedback, global_position + _heavy_dir * radius, _heavy_dir)
			return true
	return false


func _heavy_stop_dash() -> void:
	_heavy_dashing = false
	anim.pose_lean = 0.0
	collision_mask = LAYER_WORLD | LAYER_PLAYER


func claim_shot(seconds: float) -> bool:
	if not on_screen():
		return false
	var now := Time.get_ticks_msec()
	var busy := 0
	for id in combat.shooters.keys():
		if int(combat.shooters[id]) < now or not is_instance_id_valid(id):
			combat.shooters.erase(id)
		elif id != get_instance_id():
			busy += 1
	if busy >= MAX_SHOOTERS:
		return false
	combat.shooters[get_instance_id()] = now + int(seconds * 1000.0)
	return true


func shoot(kind_: Projectile.Kind, dir: Vector2, speed_tiles: float, range_tiles: float, ratio: float, height := 12.0,
		move: StringName = &"") -> Projectile:
	var pr := Projectile.new()
	pr.elem = elem_of(move)
	pr.kind = kind_
	pr.dir = dir.normalized()
	pr.speed = speed_tiles * TILE
	pr.range_px = range_tiles * TILE
	pr.damage_ratio = ratio * damage_mult
	pr.level = level
	pr.height = height + hover
	pr.pierce = prm("pierce", false)
	pr.burn = prm("burn_arrow", false)
	combat.add_air(pr, global_position + pr.dir * (radius + 2.0))
	if &"multishot" in affixes:
		affixes.erase(&"multishot")
		for side in [-1.0, 1.0]:
			shoot(kind_, dir.rotated(deg_to_rad(15.0) * side), speed_tiles, range_tiles, ratio, height, move)
		affixes.append(&"multishot")
	return pr


func ensure_ring() -> void:
	if has_node(^"Ring"):
		return
	var ring := EliteRing.new()
	ring.name = &"Ring"
	ring.m = self
	add_child(ring)
	move_child(ring, 0)


func skill_base() -> float:
	var d: Dictionary = MonsterDefs.DEFS.get(def.skill_of, def) if def.has("skill_of") else def
	return float(d.get(String(d.get("skill_base", "damage")), 0.1))


func summon(k: StringName, pos: Vector2) -> Monster:
	var m := MonsterDefs.create(k)
	var parent := get_parent() as Node2D
	var at := combat.navigation.nearest_walkable(pos) if combat.navigation != null else pos
	m.position = parent.to_local(at)
	get_parent().add_child(m)
	m.set_level(level)
	m.notice(false)
	FxLib.dust(combat.feedback, m.global_position, 6, 6.0)
	if combat.on_summon.is_valid():
		combat.on_summon.call(m)
	return m


func telegraph_circle(pos: Vector2, r: float, duration: float) -> FxTelegraph:
	var t := FxTelegraph.new()
	t.radius = r
	t.duration = duration
	return _add_tele(t, pos)


func telegraph_cone(dir: Vector2, r: float, half_angle: float, duration: float) -> FxTelegraph:
	var t := FxTelegraph.new()
	t.shape = FxTelegraph.Shape.CONE
	t.radius = r
	t.half_angle = half_angle
	t.dir_angle = dir.angle()
	t.duration = duration
	return _add_tele(t, global_position)


func telegraph_line(dir: Vector2, length: float, width: float, duration: float) -> FxTelegraph:
	var t := FxTelegraph.new()
	t.shape = FxTelegraph.Shape.LINE
	t.radius = length
	t.width = width
	t.dir_angle = dir.angle()
	t.duration = duration
	return _add_tele(t, global_position)


func _add_tele(t: FxTelegraph, pos: Vector2) -> FxTelegraph:
	combat.add_ground(t, pos)
	_teles = _teles.filter( func(x: Variant) -> bool: return is_instance_valid(x))
	_teles.append(t)
	return t


func clear_telegraphs() -> void:
	for t in _teles:
		if is_instance_valid(t):
			t.queue_free()
	_teles.clear()


func part_raise(time: float, angle := -110.0) -> void:
	if rig != null:
		rig.play([[time, angle, Vector2(-2, 0)]])


func part_swing(angle := 50.0) -> void:
	if rig != null:
		rig.play([[0.07, angle, Vector2(3, 0)], [0.35, rig.idle_angle, Vector2.ZERO]])


func part_aim(dir: Vector2, time := 0.15) -> void:
	if rig != null:
		var a := rad_to_deg(atan2(dir.y, absf(dir.x)))
		rig.play([[time, a, Vector2.ZERO]])


func hand_pos() -> Vector2:
	return rig.global_position if rig != null else center()


func targetable() -> bool:
	return not dead and not statue and (combat.beacon == null or combat.beacon.lit(global_position)) \
		and (combat.streamed_map == null or get_parent() != null and get_parent().process_mode != Node.PROCESS_MODE_DISABLED)


func center() -> Vector2:
	return global_position + Vector2(0, - body_height * 0.5 - _z - hover)


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead or statue:
		return 0.0
	amount *= combat.options.f(&"test_damage")
	if stranded:
		shield_hp = 0.0
		return super.take_damage(maxf(amount, life + 1.0), crit, from)
	var piercing := incoming_hit != null and incoming_hit.piercing
	var a := amount if piercing else _modify_incoming(amount, from)
	a = _elem_scale(a)
	if shield_hp > 0.0 and not piercing:
		var absorbed := minf(shield_hp, a)
		shield_hp -= absorbed
		a -= absorbed
		if a <= 0.0:
			shield_absorbed.emit(from, shield_hp <= 0.0)
			return 0.0
	return super.take_damage(a, crit, from)


func _elem_scale(a: float) -> float:
	if incoming_hit == null or incoming_hit.element == "":
		return a
	var em: Dictionary = prm("elem_mult", {})
	var k := float(em.get(incoming_hit.element, 1.0))
	if k == 1.0:
		return a
	element_scaled.emit(StringName(incoming_hit.element), k > 1.0)
	return a * k


func _modify_incoming(amount: float, _from: Vector2) -> float:
	return amount


func heal(amount: float) -> void:
	if dead:
		return
	life = minf(life + amount, max_life)


func _on_damaged(dmg: float, _crit: bool, _from: Vector2) -> void:
	if not aware:
		notice(true)
	_on_hurt(dmg)
	if not affixes.is_empty() and not dead:
		_affix_on_hurt()


func _on_died() -> void:
	if cursed(&"reanimate") and combat.player != null and combat.player.has_method("on_reanimate") and revivable:
		combat.player.on_reanimate.call_deferred(self)
	var burning := burn_stacks > 0 and burn_left > 0.0
	if (freeze_left > 0.0 or burning) and combat.player != null and combat.player.has_method("on_elem_death"):
		combat.player.on_elem_death.call_deferred(self, freeze_left > 0.0, [burn_stacks if burning else 0, burn_dps, burn_left])
	if freeze_left > 0.0:
		freeze_changed.emit(false, false)
	if _effects != null:
		_effects.clear()
	_begin_death()
	combat.add_corpse(self)
	_finish_death(true)
	_affix_on_death()
	_variant_on_death()


func _variant_on_hit(p: Actor) -> void:
	if def.has("hit_slow"):
		p.apply_slow(float(def.hit_slow[0]), float(def.hit_slow[1]))
		FxLib.glow(combat.feedback, p.global_position + Vector2(0, -12), 7.0, Color(0.6, 0.9, 1.0))
	if def.has("hit_poison"):
		Poison.apply(p, float(def.hit_poison[0]), float(def.hit_poison[1]), level)
	if def.has("hit_burn"):
		Poison.apply(p, float(def.hit_burn[0]), float(def.hit_burn[1]), level, Poison.FIRE)
	if def.has("hit_leech"):
		heal(max_life * float(def.hit_leech))
		FxLib.glow(combat.feedback, center(), 8.0, MonsterAffixes.COLORS[&"leech"])


func _variant_on_death() -> void:
	if def.has("death_cloud"):
		var c: Dictionary = def.death_cloud
		var pool := BloodPool.new()
		pool.poison = not c.get("fire", false) and not c.get("shock", false)
		pool.fire = c.get("fire", false)
		pool.shock = c.get("shock", false)
		pool.salt = c.get("salt", false)
		if pool.salt:
			pool.poison = false
		pool.level = level
		pool.radius = float(c.get("radius", 1.2)) * TILE
		pool.duration = float(c.get("time", 3.0))
		pool.damage_ratio = float(c.get("damage", 0.02))
		combat.add_ground(pool, global_position)
	if def.has("death_blast"):
		var b: Dictionary = def.death_blast
		var blast := DelayedBlast.new()
		blast.level = level
		blast.radius = float(b.get("radius", 1.4)) * TILE
		blast.delay = float(b.get("delay", 0.7))
		blast.damage_ratio = float(b.get("damage", 0.1))
		elem_into(blast, &"death_blast")
		combat.add_ground(blast, global_position)


func _begin_death() -> void:
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	clear_telegraphs()
	_reset_ai()
	stun_left = 0.0
	fear_left = 0.0
	shield_hp = 0.0
	_dead_t = 0.0
	combat.shooters.erase(get_instance_id())


func _finish_death(with_fx: bool) -> void:
	if with_fx:
		_death_fx()
	visible = false
	for m in nearby_monsters(3.0 * TILE):
		m._on_ally_died(self)
	remains_left = REMAINS_TIME if revivable else 0.0
	if revivable:
		_remains = MonsterRemains.new()
		_remains.setup(self)
		var room := combat.streamed_map.level_at(global_position) if combat.streamed_map != null else null
		if room == null:
			combat.add_ground(_remains, global_position)
		else:
			_remains.position = global_position - room.position
			room.loot.add_child(_remains)
		combat.add_remains(self)


func _death_fx() -> void:
	if incoming_hit != null and incoming_hit.appearance != "":
		FxSpell.death(combat.feedback, self, incoming_hit.appearance)
	var dir := last_hit_dir
	match StringName(prm("death", "shatter")):
		&"bones":
			combat.feedback.play(&"skeleton_collapse", 0.0, 0.1)
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.BONE, FxLib.BONE_DARK], 0.45)
		&"mist":
			FxLib.kill(combat.feedback, self, dir, Color(1.0, 0.55, 0.55), [FxLib.BLOOD, FxLib.BLOOD_DARK], 0.6)
			FxLib.blood_mist(combat.feedback, center(), 22)
		&"blood":
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.BLOOD, FxLib.BLOOD_DARK])
		&"ember":
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.EMBER, FxLib.EMBER_DARK])
		&"drown":
			FxLib.drown_kill(combat.feedback, self, dir)
		&"drown_bones":
			combat.feedback.play(&"skeleton_collapse", 0.0, 0.1)
			FxLib.drown_kill(combat.feedback, self, dir, true)
		&"flies":
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.FLY, FxLib.FLY_DARK], 0.8)
		&"cinder":
			FxLib.cinder_kill(combat.feedback, self, dir)
		&"cinder_bones":
			combat.feedback.play(&"skeleton_collapse", 0.0, 0.1)
			FxLib.cinder_kill(combat.feedback, self, dir, 0.45)
		&"void":
			FxLib.void_kill(combat.feedback, self, dir)
		&"ice":
			combat.feedback.play(&"ice_shard", -4.0, 0.1)
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.ICE, FxLib.ICE_DARK], 0.5)
		_:
			FxLib.kill(combat.feedback, self, dir, anim.tint, [FxLib.GORE, FxLib.GORE_DARK])


func _tick_dead(delta: float) -> void:
	if _revive_t >= 0.0:
		_revive_t -= delta
		if _revive_t < 0.0:
			_come_back()
		return
	_dead_t += delta
	if remains_left > 0.0:
		remains_left -= delta
		if remains_left <= 0.0:
			_clear_remains()
	if respawn_delay >= 0.0:
		if _dead_t >= RESPAWN_AFTER + respawn_delay:
			respawn()
	elif remains_left <= 0.0:
		queue_free()


func can_revive() -> bool:
	return dead and remains_left > 0.0 and _revive_t < 0.0 and _dead_t <= REVIVE_WINDOW


func has_corpse() -> bool:
	return dead and remains_left > 0.0 and _revive_t < 0.0 and is_instance_valid(_remains)


func consume_corpse() -> void:
	_clear_remains()
	remains_left = 0.0
	if respawn_delay < 0.0:
		queue_free()


func revive() -> void:
	if not can_revive():
		return
	_clear_remains()
	remains_left = 0.0
	FxShards.assemble(combat.feedback, self, REVIVE_TIME, anim.tint)
	_revive_t = REVIVE_TIME


func respawn() -> void:
	_clear_remains()
	global_position = home
	aware = false
	_come_back()
	FxLib.dust(combat.feedback, home, 8, 6.0)


func _come_back() -> void:
	_revive_t = -1.0
	dead = false
	life = max_life
	visible = true
	_z = 0.0
	_vz = 0.0
	visual.position.y = 0.0
	shadow.lift = 0.0
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.flash(0.15, Color(1.0, 0.95, 0.8))
	collision_layer = LAYER_ENEMY
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	go(&"idle")
	_setup()


func _clear_remains() -> void:
	if is_instance_valid(_remains):
		_remains.queue_free()
	_remains = null


func _exit_tree() -> void:
	_clear_remains()
	clear_telegraphs()


const BURN_MAX := 5
const BURN_TICK := 0.5
const HEAVY_FREEZE := 0.4
const ICE_TINT := Color(0.62, 0.88, 1.0)


func ignite(stacks: int, dps: float, seconds: float, max_stacks := BURN_MAX) -> void:
	if dead or not targetable():
		return
	_elements().stack(&"burn", stacks, max_stacks, seconds, dps, BURN_TICK, _burn_tick)


func consume_burn() -> Array:
	return _effects.consume(&"burn") if _effects != null else [0, 0.0]


func _burn_tick(amount: float) -> void:
	var p := combat.player
	if p != null and p.has_method("dot_hit"):
		p.dot_hit(self, amount, "fire")
	else:
		take_damage(amount, false, global_position)


func chill(amount: float, seconds: float) -> void:
	if dead:
		return
	apply_slow(amount, seconds)
	chill_left = maxf(chill_left, seconds)


func freeze(seconds: float) -> bool:
	if dead or not targetable() or seconds <= 0.0:
		return false
	if heavy():
		seconds *= HEAVY_FREEZE
	var got := _hold_still(seconds)
	if got <= 0.0:
		return false
	freeze_left = maxf(freeze_left, got)
	chill_left = maxf(chill_left, freeze_left)
	freeze_changed.emit(true, false)
	return true


func is_frozen() -> bool:
	return freeze_left > 0.0 and stun_left > 0.0 and not dead


func thaw() -> void:
	if freeze_left <= 0.0:
		return
	freeze_left = 0.0
	freeze_changed.emit(false, true)
	if prison_left > 0.0:
		stun_left = prison_left
	elif stun_left > 0.0:
		stun_left = 0.0
		anim.pose_lean = 0.0
		go(&"idle")


func shock(seconds: float) -> void:
	if not dead:
		shock_left = maxf(shock_left, seconds)


func imprison(seconds: float) -> bool:
	if dead or not targetable() or seconds <= 0.0:
		return false
	if heavy():
		seconds *= HEAVY_FREEZE
	var got := _hold_still(seconds)
	if got <= 0.0:
		return false
	prison_left = maxf(prison_left, got)
	return true


func _hold_still(seconds: float) -> float:
	var before := stun_left
	stun(seconds)
	var got := stun_left
	if before > 0.0:
		stun_left = maxf(stun_left, before)
	if got <= 0.0 or (before > 0.0 and is_equal_approx(got, before)):
		return 0.0
	return got


func element_count() -> int:
	var n := 0
	if burn_stacks > 0:
		n += 1
	if chill_left > 0.0 or freeze_left > 0.0:
		n += 1
	if shock_left > 0.0:
		n += 1
	return n


func _tick_elements(delta: float) -> void:
	if _effects == null:
		return
	var frozen := freeze_left > 0.0
	_effects.advance(delta, ELEMENT_ORDER)
	if frozen and not dead and (freeze_left <= 0.0 or stun_left <= 0.0):
		freeze_left = 0.0
		freeze_changed.emit(false, false)


func _draw_elements(o: Node2D, top: float) -> void:
	Overlay.draw_elements(self, o, top)


const HEAVY_CURSE := 0.5
const DECREPIFY_DAMAGE := 0.35
const CURSE_COLORS := {&"amplify": Color(0.95, 0.25, 0.2), &"decrepify": Color(0.7, 0.68, 0.55), &"thirst": Color(0.85, 0.15, 0.4),
	&"reanimate": Color(0.55, 0.95, 0.6), &"terror": Color(0.75, 0.45, 1.0)}


func status_list() -> Array:
	var out := []
	if curse != &"" and curse_left > 0.0:
		out.append({"key": "curse_" + String(curse), "left": curse_left})
	if curse2 != &"" and curse2_left > 0.0:
		out.append({"key": "curse_" + String(curse2), "left": curse2_left})
	if burn_stacks > 0 and burn_left > 0.0:
		out.append({"key": "burn", "left": burn_left, "count": burn_stacks})
	if freeze_left > 0.0:
		out.append({"key": "freeze", "left": freeze_left})
	elif prison_left > 0.0:
		out.append({"key": "prison", "left": prison_left})
	elif stun_left > 0.0:
		out.append({"key": "stun", "left": stun_left})
	if chill_left > 0.0:
		out.append({"key": "chill", "left": chill_left})
	elif is_slowed():
		out.append({"key": "slow", "left": _slow_left})
	if shock_left > 0.0:
		out.append({"key": "shock", "left": shock_left})
	if fear_left > 0.0 and not cursed(&"terror"):
		out.append({"key": "fear", "left": fear_left})
	if is_vulnerable():
		out.append({"key": "vuln", "left": _vuln_left})
	if taunt_left > 0.0 and is_instance_valid(taunt_by):
		out.append({"key": "taunt", "left": taunt_left})
	return out


func curse_with(id: StringName, seconds: float, power: float, from := Vector2.INF, two := false, two_time := 1.0) -> void:
	if dead or not targetable() or seconds <= 0.0:
		return
	if heavy():
		seconds *= HEAVY_CURSE
	if two and curse != &"" and curse != id:
		_elements().replace(&"curse2", seconds * two_time, id, power)
	else:
		_elements().replace(&"curse", seconds, id, power)
		if curse2 == id:
			_effects.replace(&"curse2", 0.0)
	if id == &"terror":
		fear(seconds, from if from != Vector2.INF else global_position - Vector2(facing, 0))


func damage_taken_mult() -> float:
	var lit := Beacon.LIT_HURT if combat.beacon != null and combat.beacon.lit(global_position) else 1.0
	return super.damage_taken_mult() * (1.0 + curse_pow(&"amplify")) * lit


func slow_factor() -> float:
	var lit := Beacon.LIT_SLOW if combat.beacon != null and combat.beacon.lit(global_position) else 1.0
	return super.slow_factor() * (1.0 - curse_pow(&"decrepify")) * lit


func cursed(id: StringName) -> bool:
	return (curse == id and curse_left > 0.0) or (curse2 == id and curse2_left > 0.0)


func curse_pow(id: StringName) -> float:
	if _effects == null:
		return 0.0
	if curse == id and curse_left > 0.0:
		return curse_power
	if curse2 == id and curse2_left > 0.0:
		return curse2_power
	return 0.0


const COLD_RADIUS := 2.5 * TILE
const SHOCK_RADIUS := 2.0 * TILE
const FIRE_RADIUS := 1.3 * TILE


func _tick_affixes(delta: float, p: Actor) -> void:
	_affix_cd -= delta
	if &"cold" in affixes and p != null and dist_to(p) <= COLD_RADIUS:
		p.apply_slow(0.3, 0.3)


func _affix_on_hurt() -> void:
	if _affix_cd > 0.0:
		return
	var p := _player()
	if p == null:
		return
	if &"lightning" in affixes:
		_affix_cd = 0.6
		FxLib.sparks(combat.feedback, center(), Vector2.UP, 10, PI)
		FxLib.glow(combat.feedback, center(), SHOCK_RADIUS * 0.5, MonsterAffixes.COLORS[&"lightning"])
		if dist_to(p) <= SHOCK_RADIUS:
			hit_player(p, 0.03, 0.0, Vector2.ZERO, &"affix_shock")
	if &"teleport" in affixes and randf() < 0.3:
		_affix_cd = 3.0
		var behind := p.global_position - (global_position - p.global_position).normalized() * TILE * 1.2
		var nav := combat.streamed_map
		var can_land := combat.navigation == null or combat.navigation.walkable_at(behind)
		if nav != null:
			can_land = can_land and nav.level_at(behind) == nav.level_at(global_position)
		if can_land:
			FxLib.glow(combat.feedback, center(), 10.0, Color(0.8, 0.6, 1.0))
			global_position = behind
			anim.flash(0.12, Color(0.8, 0.6, 1.0))


func _affix_on_death() -> void:
	if not &"fire" in affixes:
		return
	var at := global_position
	FxLib.corpse_explode(combat.feedback, at, FIRE_RADIUS)
	var p := _player()
	if p != null and p.global_position.distance_to(at) <= FIRE_RADIUS + p.radius:
		hit_player(p, 0.08, 0.0, Vector2.ZERO, &"affix_fire")
