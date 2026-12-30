extends Monster


const LEAP_TIME := 0.38
const LEAP_HEIGHT := 26.0
const DIVE_TIME := 0.3
const WATER_SEARCH := 8
const NEAR_PLAYER := 5
const STAGGER_MS := 350


var _hidden := true
var _placed := false
var _puddle := false
var _cd := 0.0
var _wait := 0.0
var _shore_t := 0.0
var _bubble_t := 0.0
var _retarget := 0.0
var _swim_to := Vector2.INF
var _from := Vector2.ZERO
var _to := Vector2.ZERO


func _setup() -> void:
	_cd = randf() * 0.5
	_wait = randf()
	_shore_t = 0.0
	_placed = false
	_puddle = false
	_swim_to = Vector2.INF
	_submerge()
	go(&"hide")


func targetable() -> bool:
	return super.targetable() and not _hidden


func _on_notice() -> void:
	pass


func _think(delta: float, p: Actor) -> Vector2:
	if not _placed:
		_place()
	_cd -= delta
	_wait -= delta
	match state:
		&"hide":
			return _think_hidden(delta, p)
		&"warn":
			_bubble_t -= delta
			if _bubble_t <= 0.0:
				_bubble_t = 0.1
				FxLib.bubbles(combat.feedback, global_position, 4, 7.0)
			if state_t >= float(prm("warn", 0.7)):
				_leap_out()
			return Vector2.ZERO
		&"leap":
			if _arc(LEAP_TIME):
				_land(p)
			return Vector2.ZERO
		&"dive":
			if _arc(DIVE_TIME):
				FxLib.splash(combat.feedback, global_position, 0.7)
				_submerge()
				home = global_position
				_wait = randf_range(1.0, 2.5)
				go(&"hide")
			return Vector2.ZERO
		&"windup":
			anim.pose_lean = -2.0
			anim.pose_stretch = 1.0
			if state_t >= float(prm("windup", 0.35)):
				_strike(p)
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.25:
				go(&"idle")
			return Vector2.ZERO
	return _think_shore(delta, p)


func _think_hidden(delta: float, p: Actor) -> Vector2:
	_bubble_t -= delta
	if not aware or p == null:
		if _bubble_t <= 0.0:
			_bubble_t = randf_range(1.5, 3.5)
			if on_screen():
				FxLib.bubbles(combat.feedback, global_position, 2, 4.0)
		return Vector2.ZERO
	if _wait <= 0.0 and dist_to(p) <= tiles("leap", 4.0) and on_screen() and _begin_warn(p):
		return Vector2.ZERO
	if _puddle:
		return Vector2.ZERO
	_retarget -= delta
	if _retarget <= 0.0:
		_retarget = 0.5
		if _swim_to == Vector2.INF or _swim_to.distance_to(p.global_position) > TILE * 3.0:
			_swim_to = _water_near(p.global_position, NEAR_PLAYER)
	if _swim_to == Vector2.INF:
		return Vector2.ZERO
	var v := _swim_dir(_swim_to)
	if v != Vector2.ZERO and _bubble_t <= 0.0:
		_bubble_t = 0.22
		FxLib.bubbles(combat.feedback, global_position, 1, 2.0)
	return v * tiles("swim", 4.0)


func _begin_warn(p: Actor) -> bool:
	var now := Time.get_ticks_msec()
	if now - combat.last_leap < STAGGER_MS:
		return false
	var at := p.global_position + (global_position - p.global_position).normalized() * TILE * 0.8
	_to = combat.map.nearest_walkable(at) if combat.map != null else at
	if _to.distance_to(global_position) > tiles("leap", 4.0) * 1.4:
		_wait = 0.5
		return false
	combat.last_leap = now
	telegraph_circle(_to, tiles("bite_radius", 1.0), float(prm("warn", 0.7)))
	FxLib.ripple(combat.feedback, global_position, 18.0)
	combat.feedback.play(&"bubble", -3.0)
	_bubble_t = 0.0
	go(&"warn")
	return true


func _leap_out() -> void:
	_from = global_position
	visual.visible = true
	shadow.visible = true
	face(_to)
	FxLib.splash(combat.feedback, _from, 1.0)
	combat.feedback.play(StringName(prm("sfx_notice", "")), -5.0)
	go(&"leap")


func _arc(seconds: float) -> bool:
	var u := clampf(state_t / seconds, 0.0, 1.0)
	global_position = _from.lerp(_to, u)
	var h := roundf(sin(u * PI) * LEAP_HEIGHT)
	visual.position.y = - h
	shadow.lift = h
	return u >= 1.0


func _land(p: Actor) -> void:
	shadow.lift = 0.0
	visual.position.y = 0.0
	_surface()
	anim.kick(5.0, -2.0)
	FxLib.splash(combat.feedback, global_position, 0.7)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
	_shore_t = 0.0
	_cd = float(prm("cooldown", 1.1)) * 0.6
	go(&"recover")
	if p != null and p.global_position.distance_to(global_position) <= tiles("bite_radius", 1.0) + p.radius:
		hit_player(p, float(prm("bite_damage", 0.07)), 8.0)


func _think_shore(delta: float, p: Actor) -> Vector2:
	if not _puddle:
		_shore_t += delta
		if _shore_t >= float(prm("shore_time", 7.0)) or not aware:
			var w := _water_near(global_position, int(prm("dive_range", 3)))
			if w != Vector2.INF:
				_dive(w)
				return Vector2.ZERO
	if not aware or p == null:
		return dir_to(home) * move_speed if not _puddle else wander(delta)
	if in_reach(p, tiles("reach", 0.5)):
		face(p.global_position)
		if _cd <= 0.0:
			go(&"windup")
		return Vector2.ZERO
	return chase(p)


func _strike(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	anim.kick(5.0, -2.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")), -3.0, 0.12)
	_cd = float(prm("cooldown", 1.1))
	go(&"recover")
	if p != null and in_reach(p, tiles("reach", 0.5) + 6.0):
		hit_player(p, float(prm("damage", 0.05)), 6.0)


func _dive(to: Vector2) -> void:
	_hidden = true
	head_bar = false
	collision_layer = 0
	collision_mask = 0
	_from = global_position
	_to = to
	face(to)
	FxLib.dust(combat.feedback, global_position, 4, 4.0)
	go(&"dive")


func _place() -> void:
	_placed = true
	var w := _water_near(global_position, WATER_SEARCH)
	_puddle = w == Vector2.INF
	if not _puddle:
		global_position = w
		home = w


func _water_near(p: Vector2, r: int) -> Vector2:
	var map := combat.map
	if map == null or not map.flat_water:
		return Vector2.INF
	var c := MapGrid.cell_of(p)
	if map.is_water(c):
		return MapGrid.center(c)
	for k in range(1, r + 1):
		var ring: Array[Vector2i] = []
		for dy in range( - k, k + 1):
			for dx in range( - k, k + 1):
				if maxi(absi(dx), absi(dy)) == k and map.is_water(c + Vector2i(dx, dy)):
					ring.append(c + Vector2i(dx, dy))
		if not ring.is_empty():
			return MapGrid.center(ring[randi() % ring.size()])
	return Vector2.INF


func _swim_dir(target: Vector2) -> Vector2:
	var to := target - global_position
	if to.length() < 4.0:
		return Vector2.ZERO
	var d := to.normalized()
	for v: Vector2 in [d, Vector2(signf(d.x), 0.0), Vector2(0.0, signf(d.y))]:
		if v != Vector2.ZERO and combat.map.is_water(MapGrid.cell_of(global_position + v * TILE * 0.6)):
			return v
	return Vector2.ZERO


func _submerge() -> void:
	_hidden = true
	head_bar = false
	visual.visible = false
	shadow.visible = false
	visual.position.y = 0.0
	shadow.lift = 0.0
	collision_layer = 0
	collision_mask = 0


func _surface() -> void:
	_hidden = false
	head_bar = true
	visual.visible = true
	shadow.visible = true
	collision_layer = LAYER_ENEMY
	collision_mask = LAYER_WORLD | LAYER_PLAYER


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if not _hidden:
		go(&"idle")


func _draw_overlay(o: Node2D) -> void:
	if dead or not _puddle or not _hidden or state == &"leap" or state == &"dive":
		return

	o.draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.5))
	o.draw_circle(Vector2.ZERO, 10.0, Color(0.12, 0.26, 0.32, 0.75))
	o.draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 20, Color(0.45, 0.7, 0.76, 0.6), 1.0)
	o.draw_set_transform(Vector2.ZERO)
