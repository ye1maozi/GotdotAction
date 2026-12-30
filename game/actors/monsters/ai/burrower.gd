extends Monster


const RISE_TIME := 0.25
const SINK_TIME := 0.5
const STAGGER_MS := 400


var _under := true
var _cd := 0.0
var _wait := 0.0
var _chase_t := 0.0
var _surface_t := 0.0
var _dust_t := 0.0


func _setup() -> void:
	_cd = randf() * 0.5
	_wait = randf()
	_chase_t = 0.0
	_set_under(true)
	go(&"hide")


func targetable() -> bool:
	return super.targetable() and not _under


func _on_notice() -> void:
	pass


func _think(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_wait -= delta
	if not _under:
		_surface_t += delta
	match state:
		&"hide":
			return _think_under(delta, p)
		&"warn":
			if int(state_t * 10.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 2, 8.0)
			if state_t >= float(prm("warn", 0.8)):
				_erupt(p)
			return Vector2.ZERO
		&"rise":
			anim.pose_stretch = - roundf((body_height - 2.0) * (1.0 - clampf(state_t / RISE_TIME, 0.0, 1.0)))
			if state_t >= RISE_TIME:
				anim.pose_stretch = 0.0
				go(&"recover")
			return Vector2.ZERO
		&"sink":
			anim.pose_stretch = - roundf((body_height - 2.0) * clampf(state_t / SINK_TIME, 0.0, 1.0))
			if state_t >= SINK_TIME:
				anim.pose_stretch = 0.0
				_set_under(true)
				_wait = randf_range(0.8, 1.6)
				_chase_t = 0.0
				go(&"hide")
			return Vector2.ZERO
		&"windup":
			anim.pose_lean = -2.0
			if state_t >= float(prm("windup", 0.35)):
				_strike(p)
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.25:
				go(&"idle")
			return Vector2.ZERO
	return _think_surface(delta, p)


func _think_under(delta: float, p: Actor) -> Vector2:
	if not aware or p == null:
		return Vector2.ZERO
	_chase_t += delta
	_dust_t -= delta
	if _dust_t <= 0.0:
		_dust_t = 0.2
		FxLib.dust(combat.feedback, global_position, 2, 5.0)
	var near := dist_to(p) <= tiles("erupt_range", 1.5)
	if _wait <= 0.0 and (near or _chase_t >= float(prm("chase", 3.5))) and on_screen() and _begin_warn():
		return Vector2.ZERO
	return dir_to(p.global_position) * tiles("dig", 3.0)


func _begin_warn() -> bool:
	var now := Time.get_ticks_msec()
	if now - combat.last_erupt < STAGGER_MS:
		return false
	combat.last_erupt = now
	combat.feedback.play(&"burrow_rumble", -4.0, 0.1)
	telegraph_circle(global_position, tiles("erupt_radius", 1.3), float(prm("warn", 0.8)))
	var cracks := FxCracks.new()
	cracks.radius = tiles("erupt_radius", 1.3) * 0.8
	cracks.count = 5
	cracks.width = 1.0
	cracks.hold = float(prm("warn", 0.8))
	combat.add_ground(cracks, global_position)
	go(&"warn")
	return true


func _erupt(p: Actor) -> void:
	_set_under(false)
	var r := tiles("erupt_radius", 1.3)
	anim.pose_stretch = - (body_height - 2.0)
	combat.feedback.play(StringName(prm("sfx_notice", "")), -3.0)
	FxLib.dust_ring(combat.feedback, global_position, 12, 6.0, 70.0)
	FxLib.sparks(combat.feedback, global_position + Vector2(0, -6), Vector2.UP, 10, 1.2)
	_surface_t = 0.0
	_cd = float(prm("cooldown", 1.2)) * 0.6
	go(&"rise")
	if p != null and p.global_position.distance_to(global_position) <= r + p.radius:
		hit_player(p, float(prm("erupt_damage", 0.09)), 14.0)


func _think_surface(_delta: float, p: Actor) -> Vector2:
	if _surface_t >= float(prm("surface_time", 5.0)) or not aware or p == null:
		_begin_sink()
		return Vector2.ZERO
	if in_reach(p, tiles("reach", 0.5)):
		face(p.global_position)
		if _cd <= 0.0:
			go(&"windup")
		return Vector2.ZERO
	return chase(p)


func _strike(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(5.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
	_cd = float(prm("cooldown", 1.2))
	go(&"recover")
	if p != null and in_reach(p, tiles("reach", 0.5) + 6.0):
		hit_player(p, float(prm("damage", 0.05)), 6.0)


func _begin_sink() -> void:
	FxLib.dust_ring(combat.feedback, global_position, 8, 6.0, 40.0)
	go(&"sink")


func _set_under(on: bool) -> void:
	_under = on
	head_bar = not on
	visual.visible = not on
	shadow.visible = not on
	collision_layer = 0 if on else LAYER_ENEMY
	collision_mask = 0 if on else (LAYER_WORLD | LAYER_PLAYER)


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if not _under:
		go(&"idle")


func stun(seconds: float) -> void:
	if state == &"rise" or state == &"sink":
		return
	super.stun(seconds)


func fear(seconds: float, from: Vector2) -> void:
	if state == &"rise" or state == &"sink":
		return
	super.fear(seconds, from)


func _draw_overlay(o: Node2D) -> void:
	if dead or not _under or not aware:
		return

	var bump := float(int(_clock * 8.0) % 2)
	var hot := state == &"warn"
	o.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	o.draw_circle(Vector2(0, -2.0 - bump), 8.0, Color(0.5, 0.2, 0.08) if hot else Color(0.2, 0.17, 0.16))
	o.draw_circle(Vector2(-2, -4.0 - bump), 4.0, Color(0.95, 0.45, 0.12) if hot else Color(0.32, 0.27, 0.25))
	o.draw_set_transform(Vector2.ZERO)
