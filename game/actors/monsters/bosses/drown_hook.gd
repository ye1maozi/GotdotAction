extends Boss


const CALLS := [0.66, 0.33]
const ROAR := 1.0
const JUMP_TIME := 0.4
const JUMP_HEIGHT := 40.0
const UNDER_TIME := 0.8
const SWING_HALF := 0.87

var _cd := 0.0
var _hook_cd := 0.0
var _dive_cd := 0.0
var _call := 0
var _dir := Vector2.RIGHT
var _hook: ChainHook
var _under := false
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _water: Array[Vector2] = []
var _bubble_t := 0.0
var _swing_quick := false


func _setup() -> void:
	_cd = 0.5
	_hook_cd = 3.0
	_dive_cd = float(prm("dive_cd", 11.0)) * 0.6
	_call = 0
	_swing_quick = false
	_set_under(false)
	visual.position.y = 0.0
	shadow.lift = 0.0


func targetable() -> bool:
	return super.targetable() and not _under


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_hook_cd -= delta
	_dive_cd -= delta
	match state:
		&"swing":
			anim.pose_lean = -3.0
			var w := float(prm("windup", 0.5)) * (0.5 if _swing_quick else 1.0)
			if state_t >= w:
				_swing(p)
			return Vector2.ZERO
		&"hook_warn":
			anim.pose_lean = -3.0
			if state_t >= float(prm("hook_warn", 0.8)):
				_throw()
			return Vector2.ZERO
		&"hook_out":
			if not is_instance_valid(_hook):
				anim.pose_lean = 0.0
				_rest()
			elif _hook.caught and p != null and dist_to(p) <= radius + p.radius + 44.0:
				_start_swing(p, true)
			return Vector2.ZERO
		&"jump_in":
			if _arc():
				FxLib.splash(combat.feedback, global_position, 2.0)
				_set_under(true)
				go(&"under")
			return Vector2.ZERO
		&"under":
			if state_t >= UNDER_TIME and p != null:
				_begin_rise(p)
			return Vector2.ZERO
		&"rise_warn":
			_bubble_t -= delta
			if _bubble_t <= 0.0:
				_bubble_t = 0.09
				FxLib.bubbles(combat.feedback, _from, 6, 12.0)
			if state_t >= float(prm("dive_warn", 1.1)):
				_set_under(false)
				collision_layer = 0
				collision_mask = 0
				FxLib.splash(combat.feedback, _from, 1.6)
				go(&"jump_out")
			return Vector2.ZERO
		&"jump_out":
			if _arc():
				_burst(p)
			return Vector2.ZERO
		&"pant":
			anim.pose_stretch = -1.0 if int(state_t * 3.0) % 2 == 0 else 0.0
			if state_t >= float(prm("pant", 1.3)):
				anim.pose_stretch = 0.0
				go(&"idle")
			return Vector2.ZERO
		&"roar":
			anim.jitter(2.0, 0.05)
			if state_t >= ROAR:
				_spawn_lurkers()
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	var ratio := life / max_life
	if _call < CALLS.size() and ratio <= CALLS[_call]:
		_call += 1
		go(&"roar")
		combat.feedback.play(StringName(prm("sfx_notice", "")))
		FxLib.rally(combat.feedback, self, arena_radius * 0.7, Color(0.4, 0.85, 0.95))
		return Vector2.ZERO
	if _dive_cd <= 0.0 and _start_dive():
		return Vector2.ZERO
	var d := dist_to(p)
	if in_reach(p, tiles("reach", 1.6)):
		face(p.global_position)
		if _cd <= 0.0:
			_start_swing(p, false)
		return Vector2.ZERO
	if _hook_cd <= 0.0 and d >= TILE * 3.0 and d <= tiles("hook_len", 8.0) and on_screen():
		_start_hook(p)
		return Vector2.ZERO
	return chase(p)


func _start_swing(p: Actor, quick: bool) -> void:
	_swing_quick = quick
	_dir = (p.global_position - global_position).normalized()
	face(p.global_position)
	var w := float(prm("windup", 0.5)) * (0.5 if quick else 1.0)
	telegraph_cone(_dir, tiles("reach", 1.6) + radius, SWING_HALF, w)
	part_raise(w)
	go(&"swing")


func _swing(p: Actor) -> void:
	anim.pose_lean = 0.0
	anim.kick(8.0, -2.0)
	part_swing(70.0)
	combat.feedback.play(StringName(prm("sfx_attack", "")))
	var r := tiles("reach", 1.6) + radius
	FxLib.enemy_cleave(combat.feedback, global_position, _dir, r, SWING_HALF)
	_cd = float(prm("cooldown", 1.6))
	go(&"idle")
	hit_cone(_dir, r, SWING_HALF + 0.15, float(prm("damage", 0.07)), 12.0)


func _start_hook(p: Actor) -> void:
	var h := _player()
	var at := (h if h != null else p).global_position
	_dir = (at - global_position).normalized()
	face(at)
	telegraph_line(_dir, tiles("hook_len", 8.0), TILE, float(prm("hook_warn", 0.8)))
	part_raise(float(prm("hook_warn", 0.8)), -130.0)
	big_warning("hook")
	go(&"hook_warn")


func _throw() -> void:
	_hook_cd = float(prm("hook_cd", 6.0))
	anim.kick(8.0, -2.0)
	part_swing(40.0)
	combat.feedback.play(&"hook_throw")
	_hook = ChainHook.new()
	_hook.owner_m = self
	_hook.dir = _dir
	_hook.length = tiles("hook_len", 8.0)
	_hook.speed = tiles("hook_speed", 16.0)
	_hook.damage_ratio = float(prm("hook_damage", 0.1)) * damage_mult
	combat.add_air(_hook, global_position)
	go(&"hook_out")


func _rest() -> void:
	apply_vulnerable(0.5, float(prm("pant", 1.3)))
	go(&"pant")


func _start_dive() -> bool:
	var w := _nearest_water(global_position)
	if w == Vector2.INF:
		_dive_cd = 999.0
		return false
	_dive_cd = float(prm("dive_cd", 11.0))
	_from = global_position
	_to = w
	face(_to)
	collision_layer = 0
	collision_mask = 0
	anim.pose_stretch = 3.0
	FxLib.dust(combat.feedback, global_position, 8, 8.0)
	go(&"jump_in")
	return true


func _begin_rise(p: Actor) -> void:
	var w := _nearest_water(p.global_position)
	_from = w if w != Vector2.INF else global_position
	global_position = _from
	var at := p.global_position + (_from - p.global_position).normalized() * TILE
	_to = combat.map.nearest_walkable(at) if combat.map != null else at
	telegraph_circle(_to, tiles("burst_radius", 2.0), float(prm("dive_warn", 1.1)))
	FxLib.ripple(combat.feedback, _from, 24.0)
	combat.feedback.play(&"bubble", -1.0)
	big_warning("dive")
	_bubble_t = 0.0
	go(&"rise_warn")


func _arc() -> bool:
	var u := clampf(state_t / JUMP_TIME, 0.0, 1.0)
	global_position = _from.lerp(_to, u)
	var h := roundf(sin(u * PI) * JUMP_HEIGHT)
	visual.position.y = - h
	shadow.lift = h
	return u >= 1.0


func _burst(p: Actor) -> void:
	visual.position.y = 0.0
	shadow.lift = 0.0
	anim.pose_stretch = 0.0
	collision_layer = LAYER_ENEMY
	collision_mask = LAYER_WORLD | LAYER_PLAYER
	anim.kick(0.0, -6.0)
	combat.feedback.shake(0.6)
	var r := tiles("burst_radius", 2.0)
	FxLib.enemy_slam(combat.feedback, global_position, r)
	FxLib.splash(combat.feedback, global_position, 1.8)
	FxBoss.hook_burst(combat.feedback, global_position, r)
	hit_circle(global_position, r, float(prm("burst_damage", 0.18)), 20.0, &"burst")
	_rest()


func _set_under(on: bool) -> void:
	_under = on
	invulnerable = on
	visual.visible = not on
	shadow.visible = not on
	if rig != null:
		rig.visible = not on
	if not on:
		collision_layer = LAYER_ENEMY
		collision_mask = LAYER_WORLD | LAYER_PLAYER
	else:
		collision_layer = 0
		collision_mask = 0


func _nearest_water(pos: Vector2) -> Vector2:
	if _water.is_empty():
		_find_water()
	var best := Vector2.INF
	var best_d := INF
	for w in _water:
		var d := w.distance_squared_to(pos)
		if d < best_d:
			best_d = d
			best = w
	return best


func _find_water() -> void:
	var map := combat.map
	if map == null:
		return
	var c := MapGrid.cell_of(arena_center)
	var r := int(arena_radius / TILE)
	for y in range( - r, r + 1):
		for x in range( - r, r + 1):
			var at := c + Vector2i(x, y)
			if map.is_water(at) and MapGrid.center(at).distance_to(arena_center) <= arena_radius:
				_water.append(MapGrid.center(at))


func _spawn_lurkers() -> void:
	var p := _player()
	var at: Vector2 = p.global_position if p != null else global_position
	for i in int(prm("call_count", 3)):
		var w := _nearest_water(at + Vector2.from_angle(randf() * TAU) * TILE * 3.0)
		if w == Vector2.INF:
			w = arena_point(randf() * TAU, 0.6)
		FxLib.splash(combat.feedback, w, 1.0)
		call_minion(&"lurker", w, int(prm("call_cap", 5)))


func _reset_ai() -> void:
	anim.pose_lean = 0.0
	anim.pose_stretch = 0.0
	if state == &"jump_in" or state == &"jump_out" or state == &"under" or state == &"rise_warn":
		visual.position.y = 0.0
		shadow.lift = 0.0
		_set_under(false)
	go(&"idle")


func stun(seconds: float) -> void:
	if _under or state in [&"jump_in", &"jump_out", &"rise_warn", &"under", &"roar"]:
		return
	super.stun(seconds)
