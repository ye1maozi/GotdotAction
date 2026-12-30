extends Boss


const RING_OUT := 30.0
const STEP_ANGLES := [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3, PI]

var _fires: Array = []
var _made := false
var _pounce_cd := 0.0
var _howl_cd := 0.0
var _howls := 0
var _dir := Vector2.RIGHT
var _from := Vector2.ZERO
var _hit := false
var _angle := 0.0
var _cornered := false
var _said_dark := false
var _ting_t := 0.0


func _setup() -> void:
	_pounce_cd = 3.0
	_howl_cd = float(prm("howl_cd", 14.0))
	_howls = 0
	_angle = randf() * TAU
	if not _made:
		_make_fires.call_deferred()


func _make_fires() -> void:
	_made = true
	var fr := combat.frost
	if fr == null or not is_inside_tree():
		return
	for i in 4:
		var f := fr.add_fire(arena_point(PI * 0.25 + PI * 0.5 * i, 0.72), get_parent())
		if f != null:
			_fires.append(f)


func _lit_fires() -> int:
	var n := 0
	for f in _fires:
		if is_instance_valid(f) and f.lit:
			n += 1
	return n


func _fight(delta: float, p: Actor) -> Vector2:
	_pounce_cd -= delta
	_howl_cd -= delta
	_ting_t -= delta
	var fr := combat.frost
	if fr != null:
		fr.mark_eyes(global_position + Vector2(facing * 15.0, -24.0), 4.0)
	match state:
		&"pounce_warn":
			anim.pose_lean = -3.0
			anim.pose_stretch = -2.0
			if state_t >= float(prm("pounce_warn", 0.8)):
				anim.pose_lean = 4.0
				anim.pose_stretch = 0.0
				_from = global_position
				_hit = false
				collision_mask = LAYER_WORLD
				combat.feedback.play(&"hound_charge", 0.0, 0.05)
				go(&"pounce")
			return Vector2.ZERO
		&"pounce":
			if not _hit and p != null and dist_to(p) <= radius + p.radius + 4.0:
				_hit = true
				hit_player(p, float(prm("pounce_damage", 0.12)), 0.0, _dir, &"pounce")
				combat.feedback.shake(0.25)
				_end_pounce()
				_start_drag(p)
				return Vector2.ZERO
			if global_position.distance_to(_from) >= tiles("pounce_len", 7.0) or state_t > tiles("pounce_len", 7.0) / tiles("pounce_speed", 11.0) + 0.3:
				_end_pounce()
				go(&"recover")
				return Vector2.ZERO
			if int(state_t * 30.0) % 2 == 0:
				FxLib.dust(combat.feedback, global_position, 1, 4.0, - _dir)
			return _dir * tiles("pounce_speed", 11.0)
		&"drag":
			return _drag_step(delta, p)
		&"howl":
			anim.jitter(1.5, 0.05)
			if state_t >= 0.9:
				_howl()
			return Vector2.ZERO
		&"recover":
			anim.pose_lean = 0.0
			if state_t >= float(prm("recover", 0.7)):
				go(&"idle")
			return Vector2.ZERO
	if p == null:
		return Vector2.ZERO
	if not _said_dark:
		_said_dark = true
		big_warning("dark")
	var ratio := life / max_life
	if (_howls == 0 and ratio <= 0.7) or (_howls == 1 and ratio <= 0.4) or _howl_cd <= 0.0:
		if _howl_cd > 0.0:
			_howls += 1
		_howl_cd = float(prm("howl_cd", 14.0))
		face(p.global_position)
		combat.feedback.play(&"hellhound_howl", 0.0, 0.05)
		FxLib.rally(combat.feedback, self, arena_radius * 0.5, Color(0.7, 0.85, 1.0))
		go(&"howl")
		return Vector2.ZERO
	var d := dist_to(p)
	if _pounce_cd <= 0.0 and d < tiles("pounce_len", 7.0) * 0.9 and d > 2.0 * TILE:
		_pounce_cd = float(prm("pounce_cd", 4.0)) * (0.6 if _cornered else 1.0) * randf_range(0.9, 1.15)
		_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		big_warning("pounce")
		telegraph_line(_dir, tiles("pounce_len", 7.0), TILE * 1.2, float(prm("pounce_warn", 0.8)))
		combat.feedback.play(&"hound_growl", 0.0, 0.05)
		go(&"pounce_warn")
		return Vector2.ZERO
	return _prowl(delta, p)


func _prowl(delta: float, p: Actor) -> Vector2:
	var fr := combat.frost
	var ring := (fr.light_radius() * Frost.LIT_K if fr != null else 120.0) + RING_OUT
	ring = clampf(ring, 3.0 * TILE, arena_radius * 0.9)
	_angle += delta * 0.35
	var spot := Vector2.INF
	for a in STEP_ANGLES:
		var q: Vector2 = p.global_position + Vector2.from_angle(_angle + a) * ring
		if q.distance_to(arena_center) > arena_radius * 0.95 or (combat.map != null and not combat.map.walkable(MapGrid.cell_of(q))):
			continue
		if fr == null or not fr.lit_by_fire(q):
			spot = q
			_angle += a
			break
	_cornered = spot == Vector2.INF or (_fires.size() > 0 and _lit_fires() >= _fires.size())
	if _cornered:
		face(p.global_position)
		anim.pose_stretch = -1.0
		return Vector2.ZERO
	anim.pose_stretch = 0.0
	var to := spot - global_position
	if to.length() < 6.0:
		face(p.global_position)
		return Vector2.ZERO
	return to.normalized() * move_speed


func _end_pounce() -> void:
	anim.pose_lean = 0.0
	collision_mask = LAYER_WORLD | LAYER_PLAYER


var _drag_dir := Vector2.ZERO
var _drag_tick := 0.0
func _start_drag(p: Actor) -> void:
	if p == null or p.dead:
		go(&"recover")
		return
	big_warning("drag")
	var away := global_position - arena_center
	var best: Node2D = null
	for f in _fires:
		if is_instance_valid(f) and f.lit and (best == null or f.global_position.distance_to(global_position) < best.global_position.distance_to(global_position)):
			best = f
	if best != null:
		away = global_position - best.global_position
	_drag_dir = away.normalized() if away != Vector2.ZERO else Vector2(facing, 0)
	_drag_tick = 0.0
	if p.has_method(&"paralyze"):
		p.call(&"paralyze", float(prm("drag_time", 1.2)), Color(0.75, 0.82, 0.9))
	combat.feedback.play(&"hound_bite", 0.0, 0.05)
	go(&"drag")


func _drag_step(delta: float, p: Actor) -> Vector2:
	if p == null or p.dead or state_t >= float(prm("drag_time", 1.2)):
		go(&"recover")
		return Vector2.ZERO
	face(global_position - _drag_dir)
	var to := global_position - _drag_dir * (radius + p.radius) - p.global_position
	var step := to.limit_length(tiles("drag_speed", 3.5) * delta * 1.2)
	if combat.map == null or combat.map.walkable(MapGrid.cell_of(p.global_position + step)):
		p.global_position += step
	_drag_tick -= delta
	if _drag_tick <= 0.0:
		_drag_tick = 0.4
		hit_player(p, float(prm("drag_dps", 0.05)) * 0.4, 0.0, Vector2.ZERO, &"drag")
		FxLib.dust(combat.feedback, p.global_position, 3, 4.0, _drag_dir)
	return _drag_dir * tiles("drag_speed", 3.5)


func _howl() -> void:
	go(&"recover")
	var p := _player()
	for i in int(prm("howl_count", 3)):
		var at := arena_point(randf() * TAU, 0.85)
		var fr := combat.frost
		for k in 6:
			if fr == null or not fr.in_light(at):
				break
			at = arena_point(randf() * TAU, 0.85)
		var m := call_minion(&"snow_wolf", at, int(prm("howl_cap", 5)))
		if m != null and p != null:
			m.notice(false)


func _modify_incoming(amount: float, _from_pos: Vector2) -> float:
	var fr := combat.frost
	if fr == null or _cornered or state in [&"pounce", &"drag", &"pounce_warn"] or fr.in_light(global_position):
		return amount
	if _ting_t <= 0.0:
		_ting_t = 0.4
		FxLib.dust(combat.feedback, center(), 4, 6.0)
	return amount * float(prm("dark_take", 0.35))


func reset_fight() -> void:
	super.reset_fight()
	_end_pounce()
	_setup()


func _draw_overlay(o: Node2D) -> void:
	if dead or not _cornered:
		return
	var top := - body_height + visual.position.y - 6.0
	var k := 0.5 + 0.5 * sin(_clock * 8.0)
	o.draw_rect(Rect2(Vector2(-1, top - 3), Vector2(2, 5)), Color(1.0, 0.85, 0.4, 0.6 + 0.4 * k))
	o.draw_rect(Rect2(Vector2(-1, top + 3), Vector2(2, 2)), Color(1.0, 0.85, 0.4, 0.6 + 0.4 * k))
