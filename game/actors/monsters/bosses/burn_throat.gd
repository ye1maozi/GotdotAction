extends Boss


const CALLS := [0.66, 0.33]
const ROAR := 1.0
const SINK := 0.5
const SWING_HALF := 0.87
const SPIT_GAP := 0.05
const SPIT_STEP := 1.2

var _cd := 0.0
var _spit_cd := 0.0
var _dive_cd := 0.0
var _call := 0
var _dir := Vector2.RIGHT
var _under := false
var _dust_t := 0.0


func _setup() -> void:
	_cd = 0.5
	_spit_cd = 2.5
	_dive_cd = float(prm("dive_cd", 10.0)) * 0.5
	_call = 0
	_set_under(false)
	anim.pose_stretch = 0.0


func targetable() -> bool:
	return super.targetable() and not _under


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_spit_cd -= delta
	_dive_cd -= delta
	match state:
		&"bite":
			anim.pose_lean = -3.0
			if state_t >= float(prm("windup", 0.5)):
				_bite(p)
			return Vector2.ZERO
		&"spit_warn":
			anim.pose_lean = -3.0
			if state_t >= float(prm("spit_warn", 0.8)):
				_spit()
			return Vector2.ZERO
		&"sink":
			anim.pose_stretch = - roundf((body_height - 4.0) * clampf(state_t / SINK, 0.0, 1.0))
			if state_t >= SINK:
				anim.pose_stretch = 0.0
				_set_under(true)
				go(&"tunnel")
			return Vector2.ZERO
		&"tunnel":
			if p == null:
				return Vector2.ZERO
			_dust_t -= delta
			if _dust_t <= 0.0:
				_dust_t = 0.12
				FxLib.dust(combat.feedback, global_position, 3, 8.0)
			if state_t >= float(prm("dig_chase", 3.0)) or dist_to(p) < TILE * 0.6:
				combat.feedback.play(&"burrow_rumble", 0.0, 0.0)
				telegraph_circle(global_position, tiles("burst_radius", 2.0), float(prm("dive_warn", 1.0)))
				big_warning("dive")
				go(&"rise_warn")
				return Vector2.ZERO
			return dir_to(p.global_position) * tiles("dig_speed", 4.0)
		&"rise_warn":
			if int(state_t * 10.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 3, 16.0)
			if state_t >= float(prm("dive_warn", 1.0)):
				_burst(p)
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -1.0 if int(state_t * 3.0) % 2 == 0 else 0.0
			if state_t >= float(prm("pant", 1.4)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"roar":
			anim.jitter(2.0, 0.05)
			if state_t >= ROAR:
				_spawn_worms()
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	var ratio := life / max_life
	if _call < CALLS.size() and ratio <= CALLS[_call]:
		_call += 1
		go(&"roar")
		combat.feedback.play(StringName(prm("sfx_notice", "")))
		FxLib.rally(combat.feedback, self, arena_radius * 0.7, Color(1.0, 0.5, 0.15))
		return Vector2.ZERO
	if _dive_cd <= 0.0:
		_dive_cd = float(prm("dive_cd", 10.0))
		combat.feedback.play(&"burrow_down", -2.0)
		FxLib.dust_ring(combat.feedback, global_position, 14, radius, 50.0)
		go(&"sink")
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 1.6)):
		face(p.global_position)
		if _cd <= 0.0:
			_dir = (p.global_position - global_position).normalized()
			telegraph_cone(_dir, tiles("reach", 1.6) + radius, SWING_HALF, float(prm("windup", 0.5)))
			go(&"bite")
		return Vector2.ZERO
	if _spit_cd <= 0.0 and on_screen():
		_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		telegraph_line(_dir, tiles("spit_len", 8.0), TILE * 1.4, float(prm("spit_warn", 0.8)))
		big_warning("spit")
		go(&"spit_warn")
		return Vector2.ZERO
	return chase(p)


func _bite(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.6) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.08)), 12.0)


func _spit() -> void:
	_spit_cd = float(prm("spit_cd", 5.0))
	anim.pose_lean = 0.0
	anim.kick(-6.0, 2.0)
	combat.feedback.play(&"fire_whoosh", 0.0, 0.05)
	combat.feedback.shake(0.3)
	go(&"pant")
	state_t = float(prm("pant", 1.4)) - 0.4
	var once := {}
	var n := int(tiles("spit_len", 8.0) / (TILE * SPIT_STEP))
	for i in n:
		var at := global_position + _dir * (TILE * SPIT_STEP * (i + 1))
		if combat.map != null and not combat.map.walkable_at(at):
			break
		var b := DelayedBlast.new()
		b.level = level
		b.radius = TILE * 0.8
		b.delay = SPIT_GAP * i + 0.05
		b.damage_ratio = float(prm("spit_damage", 0.1)) * damage_mult
		b.style = "fire"
		b.once = once
		combat.add_ground(b, at)


func _burst(p: Actor) -> void:
	_set_under(false)
	anim.kick(0.0, -6.0)
	combat.feedback.play(&"worm_burst", 0.0, 0.05)
	combat.feedback.shake(0.6)
	var r := tiles("burst_radius", 2.0)
	FxLib.enemy_slam(combat.feedback, global_position, r)
	FxLib.fire_burst(combat.feedback, global_position, r)
	FxBoss.throat_erupt(combat.feedback, global_position, r)
	hit_circle(global_position, r, float(prm("burst_damage", 0.18)), 20.0)
	apply_vulnerable(0.5, float(prm("pant", 1.4)))
	go(&"pant")


func _spawn_worms() -> void:
	for i in int(prm("call_count", 3)):
		var at := arena_point(randf() * TAU, randf_range(0.3, 0.7))
		FxLib.dust_ring(combat.feedback, at, 8, 4.0, 40.0)
		call_minion(&"lava_worm", at, int(prm("call_cap", 5)))


func _set_under(on: bool) -> void:
	_under = on
	invulnerable = on
	visual.visible = not on
	shadow.visible = not on
	collision_layer = 0 if on else LAYER_ENEMY
	collision_mask = 0 if on else (LAYER_WORLD | LAYER_PLAYER)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if _under:
		_set_under(false)
	go(&"idle")


func stun(seconds: float) -> void:
	if _under or state in [&"sink", &"tunnel", &"rise_warn", &"roar"]:
		return
	super.stun(seconds)


func _draw_overlay(o: Node2D) -> void:
	if dead or not _under:
		return
	var bump := float(int(_clock * 8.0) % 2)
	var hot := state == &"rise_warn"
	o.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	o.draw_circle(Vector2(0, -3.0 - bump), 18.0, Color(0.5, 0.2, 0.08) if hot else Color(0.2, 0.17, 0.16))
	o.draw_circle(Vector2(-4, -6.0 - bump), 9.0, Color(0.95, 0.45, 0.12) if hot else Color(0.32, 0.27, 0.25))
	o.draw_set_transform(Vector2.ZERO)
