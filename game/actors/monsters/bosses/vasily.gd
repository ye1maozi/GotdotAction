extends Boss


const AXE_TEX := preload("res://assets/tiles/shared/act6_axe.png")
const SITTER_TEX := preload("res://assets/tiles/shared/act6_sitter.png")
const MOTHER_TEX := preload("res://assets/tiles/shared/act6_mother.png")
const KID_SIT_TEX := preload("res://assets/tiles/shared/act6_kid_sit.png")
const KID_ICE_TEX := preload("res://assets/tiles/shared/act6_kid_ice.png")
const KID_TEX := preload("res://assets/tiles/shared/act6_kid.png")
const ROOM := Rect2i(10, 3, 13, 9)
const LAMP_COL := Color(1.0, 0.68, 0.32)
const LAMP_AT := Vector2(9, -26)
const FETCH_GAP := 3.0
const FEED_TIME := 1.6
const MIN_PILLARS := 3
const SMASH_GIVE_UP := 3.5
const SWEEP_HALF := 0.95

var _g: MapGrid
var _built := false
var _door := Vector2i(-1, -1)
var _out := Vector2i(-1, -1)
var _hearth_cell := Vector2i(-1, -1)
var _sitter_cells: Array[Vector2i] = []
var _mother_cell := Vector2i(-1, -1)
var _hearth: Campfire
var _lamp: LightSource
var _kids: Array = []
var _axes: Array = []
var _smashed: Array = []

var _phase := 1
var _cd := 0.0
var _axe_cd := 0.0
var _feed_t := 0.0
var _fetch_cd := 0.0
var _dir := Vector2.RIGHT
var _carry := -1
var _target := -1
var _carry_dmg := 0.0
var _gone := false
var _kneel_until := -1.0
var _saved := 0
var _tug_t := 0.0
var _prev_storm := &"calm"
var _smash_due := false
var _smash: IcePillar
var _route: Array[Vector2i] = []
var _route_goal := Vector2i(-99, -99)
var _route_t := 0.0


func setup_arena(g: MapGrid, _greats: Variant = null) -> void:
	_g = g
	for m in g.markers:
		var c: Vector2i = m.cell
		match String(m.type):
			"Door": _door = c
			"Out": _out = c
			"Hearth": _hearth_cell = c
			"Sitter": _sitter_cells.append(c)
			"Mother": _mother_cell = c
			"Kid": _kids.append({"cell": c, "state": "sit"})
	if _door.x >= 0 and _out.x >= 0:
		arena_center = (MapGrid.center(_door) + MapGrid.center(_out)) * 0.5
		arena_radius = 22.0 * TILE
	_build.call_deferred()


func _build() -> void:
	if _built or not is_inside_tree():
		return
	_built = true
	var actors := get_parent()
	if _hearth_cell.x >= 0:
		_hearth = Campfire.new()
		_hearth.position = MapGrid.center(_hearth_cell)
		_hearth.statue_n = 0
		_hearth.takers_left = 0
		_hearth.add_to_group(&"shelter_hearth")
		actors.add_child(_hearth)
		_block(_hearth_cell)
	for c in _sitter_cells:
		_prop(SITTER_TEX, c, true)
	if _mother_cell.x >= 0:
		_prop(MOTHER_TEX, _mother_cell, true)
	for k in _kids:
		k.sit = _prop(KID_SIT_TEX, k.cell, false)
	_lamp = LightSource.attach(self, LAMP_COL, tiles("lamp_r", 4.0), 1.0, 0.15, LAMP_AT)
	var fr := combat.frost
	if fr != null:
		fr.lamp = _lamp
		fr.lamp_r = tiles("lamp_r", 4.0)


func _prop(tex: Texture2D, c: Vector2i, frozen: bool) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.centered = false
	s.offset = Vector2( - tex.get_width() * 0.5, - tex.get_height() + 4.0).round()
	s.position = MapGrid.center(c)
	s.flip_h = _hearth_cell.x >= 0 and c.x > _hearth_cell.x
	get_parent().add_child(s)
	s.add_to_group(&"shelter_frozen")
	if frozen:
		_block(c)
	return s


func _block(c: Vector2i) -> void:
	if _g == null:
		return
	_g.block(c)
	if _g.astar != null:
		_g.astar.set_point_solid(c)


func _in_room(pos: Vector2) -> bool:
	return ROOM.has_point(MapGrid.cell_of(pos))


func _update_awareness(p: Actor) -> void:
	if p != null and not aware and _in_room(p.global_position):
		notice(false)


func _on_notice() -> void:
	super._on_notice()
	var fr := combat.frost
	if fr != null and _phase < 3:
		fr.light_scale = float(prm("room_light", 0.45))
	big_warning("p1")


func _setup() -> void:
	_phase = 1
	_cd = 1.0
	_axe_cd = 2.0
	_feed_t = float(prm("feed_every", 7.0))
	_fetch_cd = 0.0
	_carry = -1
	_target = -1
	_carry_dmg = 0.0
	_kneel_until = -1.0
	_saved = 0
	_prev_storm = &"calm"
	_smash_due = false
	_smash = null
	_route.clear()
	_route_goal = Vector2i(-99, -99)


func _fight(delta: float, p: Actor) -> Vector2:
	_cd -= delta
	_axe_cd -= delta
	_feed_t -= delta
	_fetch_cd -= delta
	_tick_kids(delta)
	var fr := combat.frost
	if fr != null and _phase == 3:
		if fr.state == &"warn" and _prev_storm != &"warn":
			_smash_due = true
		elif fr.state == &"calm":
			_smash_due = false
		_prev_storm = fr.state
	match state:
		&"sweep_warn":
			if state_t >= float(prm("windup", 0.7)):
				combat.feedback.play(StringName(prm("sfx_attack", "")), 0.0, 0.05)
				hit_cone(_dir, _sweep_r(), SWEEP_HALF, float(prm("damage", 0.12)), 14.0, &"sweep")
				FxLib.dust(combat.feedback, global_position + _dir * TILE, 5, 8.0, _dir)
				go(&"recover")
			return Vector2.ZERO
		&"axe_warn":
			if state_t >= float(prm("axe_warn", 0.6)):
				_throw()
				go(&"recover")
			return Vector2.ZERO
		&"recover":
			if state_t >= 0.5:
				go(&"idle")
			return Vector2.ZERO
		&"feed":
			anim.pose(&"crouch")
			if int(state_t * 6.0) % 3 == 0 and _hearth != null:
				FxLib.dust(combat.feedback, _hearth.global_position, 1, 5.0)
			if state_t >= FEED_TIME:
				go(&"idle")
			return Vector2.ZERO
		&"fetch":
			return _fetch_step(delta)
		&"carry":
			return _carry_step(delta)
		&"gone":
			return _gone_step()
		&"leave":
			return _leave_step(delta)
		&"smash_run":
			return _smash_step(delta)
	if p == null:
		return Vector2.ZERO
	var ratio := life / max_life
	if _phase == 1 and ratio <= 0.7 + 0.001:
		_phase = 2
		_fetch_cd = 0.8
		big_warning("p2")
		_toast("“带上他。”", Color(1.0, 0.78, 0.5))
	if _phase == 2:
		if ratio <= 0.35 + 0.001 and _kids_done():
			_begin_leave()
			return Vector2.ZERO
		if _fetch_cd <= 0.0 and not _ice_waiting():
			var k := _next_kid()
			if k >= 0:
				_target = k
				_route.clear()
				go(&"fetch")
				return Vector2.ZERO
	if _phase == 3:
		if _smash_due:
			_smash_due = false
			if _start_smash(p):
				return Vector2.ZERO
		if _saved > 0:
			_tug_t -= delta
			if _tug_t <= 0.0:
				_tug_t = float(prm("tug_every", 10.0)) / _saved
				_tug()
				return Vector2.ZERO
	if _phase == 1 and _feed_t <= 0.0 and _hearth != null:
		if global_position.distance_to(_hearth.global_position) < 2.6 * TILE:
			_feed_t = float(prm("feed_every", 7.0))
			face(_hearth.global_position)
			combat.feedback.play(&"body_thud", -10.0, 0.1)
			go(&"feed")
			anim.pose(&"crouch")
			return Vector2.ZERO
		_feed_t = 1.0
	var d := dist_to(p)
	if d <= _sweep_r() + p.radius and _cd <= 0.0:
		_cd = float(prm("cooldown", 2.0))
		_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		telegraph_cone(_dir, _sweep_r(), SWEEP_HALF, float(prm("windup", 0.7)))
		go(&"sweep_warn")
		anim.pose(&"crouch")
		return Vector2.ZERO
	if d > 3.0 * TILE and d < tiles("axe_len", 8.0) and _axe_cd <= 0.0:
		_axe_cd = float(prm("axe_cd", 3.5))
		_dir = (p.global_position - global_position).normalized()
		face(p.global_position)
		telegraph_line(_dir, tiles("axe_len", 8.0), TILE * 0.8, float(prm("axe_warn", 0.6)))
		go(&"axe_warn")
		anim.pose(&"raise")
		return Vector2.ZERO
	if d <= _sweep_r() * 0.8:
		face(p.global_position)
		return Vector2.ZERO
	return _steer(p.global_position, move_speed, delta)


func _sweep_r() -> float:
	return tiles("reach", 1.5) + radius


func _throw() -> void:
	var a := ThrownAxe.new()
	a.boss = self
	a.dir = _dir
	a.speed = tiles("axe_speed", 8.0)
	a.length = tiles("axe_len", 8.0)
	a.damage = float(prm("axe_damage", 0.1))
	a.position = global_position + Vector2(0, -2)
	get_parent().add_child(a)
	_axes.append(a)
	combat.feedback.play(&"hook_throw", -4.0, 0.1)


class ThrownAxe extends Node2D:
	var boss: Monster
	var dir := Vector2.RIGHT
	var speed := 256.0
	var length := 256.0
	var damage := 0.1
	var _went := 0.0
	var _t := 0.0
	var _hit := false

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		z_index = 2

	func _physics_process(delta: float) -> void:
		_t += delta
		var step := dir * speed * delta
		position += step
		_went += step.length()
		queue_redraw()
		var p := Combat.of(self).player
		if not _hit and p != null and not p.dead and is_instance_valid(boss) and p.global_position.distance_to(global_position) < p.radius + 10.0:
			_hit = true
			boss.hit_player(p, damage, 8.0, dir, &"axe")
			FxLib.sparks(SceneFeedback.of(self), global_position + Vector2(0, -10), dir, 4)
			queue_free()
			return
		var blocked := Combat.of(self).map != null and not Combat.of(self).map.walkable(MapGrid.cell_of(global_position))
		if _went >= length or blocked:
			FxLib.dust(SceneFeedback.of(self), global_position, 4, 5.0)
			SceneFeedback.of(self).play(&"brute_swing", -12.0, 0.2)
			queue_free()

	func _draw() -> void:
		var turns := int(_t * 14.0) % 4
		draw_set_transform(Vector2(0, -12), turns * PI * 0.5, Vector2.ONE)
		draw_texture(AXE_TEX, - Vector2(AXE_TEX.get_size()) * 0.5)


func _next_kid() -> int:
	var best := -1
	for i in _kids.size():
		if _kids[i].state == "sit" and (best < 0 or global_position.distance_to(MapGrid.center(_kids[i].cell)) < global_position.distance_to(MapGrid.center(_kids[best].cell))):
			best = i
	return best


func _ice_waiting() -> bool:
	for k in _kids:
		if k.state == "ice":
			return true
	return false


func _kids_done() -> bool:
	for k in _kids:
		if k.state in ["sit", "carried", "ice"]:
			return false
	return _carry < 0


func _fetch_step(delta: float) -> Vector2:
	if _target < 0 or _kids[_target].state != "sit":
		go(&"idle")
		return Vector2.ZERO
	var at := MapGrid.center(_kids[_target].cell)
	if global_position.distance_to(at) < 12.0:
		_carry = _target
		_target = -1
		_carry_dmg = 0.0
		_kids[_carry].state = "carried"
		_kids[_carry].sit.visible = false
		combat.feedback.play(&"body_thud", -8.0, 0.1)
		_route.clear()
		go(&"carry")
		anim.pose(&"raise")
		return Vector2.ZERO
	return _steer(at, move_speed, delta)


func _carry_step(delta: float) -> Vector2:
	anim.pose(&"raise")
	var at := MapGrid.center(_door) + Vector2(0, TILE * 0.5)
	if global_position.distance_to(at) < 10.0:
		_taken()
		return Vector2.ZERO
	return _steer(at, tiles("carry_speed", 1.2), delta)


func _drop() -> void:
	var k: int = _carry
	_carry = -1
	var kid: Dictionary = _kids[k]
	kid.state = "ice"
	var cell := MapGrid.cell_of(global_position)
	if combat.map != null:
		cell = MapGrid.cell_of(combat.map.nearest_walkable(global_position + Vector2(facing * TILE * 0.6, 0)))
	var ice := Sprite2D.new()
	ice.texture = KID_ICE_TEX
	ice.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ice.centered = false
	ice.offset = Vector2( - KID_ICE_TEX.get_width() * 0.5, - KID_ICE_TEX.get_height() + 4.0).round()
	ice.position = MapGrid.center(cell)
	get_parent().add_child(ice)
	ice.add_to_group(&"shelter_frozen")
	kid.ice = ice
	kid.cell_ice = cell
	FxLib.glow(combat.feedback, ice.position + Vector2(0, -8), 18.0, Color(0.7, 0.88, 1.0))
	FxLib.dust(combat.feedback, ice.position, 6, 6.0)
	combat.feedback.play(&"freeze", -4.0, 0.05)
	var fr := combat.frost
	var f: Campfire = fr.add_fire(ice.position + Vector2(TILE, 0), get_parent()) if fr != null else null
	if f == null:
		_save(k)
	else:
		f.set_meta(&"quiet", true)
		kid.fire = f
		big_warning("drop")
		_toast("孩子掉下来冻成了冰 · 在旁边点着火", Color(0.75, 0.9, 1.0))
	anim.pose(&"")
	_fetch_cd = FETCH_GAP
	go(&"recover")


func _save(k: int) -> void:
	var kid: Dictionary = _kids[k]
	kid.state = "saved"
	_saved += 1
	var s: Sprite2D = kid.get("ice")
	if s != null and is_instance_valid(s):
		s.texture = KID_TEX
		s.offset = Vector2( - KID_TEX.get_width() * 0.5, - KID_TEX.get_height() + 4.0).round()
		FxLib.ice_shatter(combat.feedback, s.position + Vector2(0, -6), true, 8.0)
	_fetch_cd = FETCH_GAP
	if _gone or dead:
		return
	_toast("冰化开了，孩子站了起来 · 他跪下了", Color(1.0, 0.8, 0.5))
	_carry_stop()
	stun(float(prm("kneel", 4.0)))
	_kneel_until = _clock + float(prm("kneel", 4.0))
	anim.pose(&"crouch")


func _tick_kids(_delta: float) -> void:
	for i in _kids.size():
		var k: Dictionary = _kids[i]
		if k.state == "ice":
			var f: Campfire = k.get("fire")
			if f != null and is_instance_valid(f) and f.lit:
				_save(i)
		elif k.state == "saved" and _phase == 3:
			var s: Sprite2D = k.get("ice")
			if s != null and is_instance_valid(s):
				var n := _kids.filter( func(x): return x.state == "saved").find(k)
				var spot := global_position + Vector2( - facing * (20.0 + n * 14.0), 6.0 + n * 4.0)
				s.position = s.position.move_toward(spot, 70.0 * get_physics_process_delta_time())
				s.flip_h = spot.x < s.position.x - 2.0 or (absf(spot.x - s.position.x) <= 2.0 and s.flip_h)


func _carry_stop() -> void:
	if _carry >= 0:
		_drop()


func _taken() -> void:
	var kid: Dictionary = _kids[_carry]
	kid.state = "taken"
	_carry = -1
	anim.pose(&"")
	_set_gone(true)
	go(&"gone")
	combat.feedback.play(&"coffin_open", -2.0, 0.05)
	FxLib.dust(combat.feedback, global_position, 10, 10.0, Vector2.DOWN)
	var fr := combat.frost
	if fr != null:
		fr.light_scale = maxf(fr.light_scale - float(prm("taken_dark", 0.07)), 0.15)
		fr.lamp_r *= 0.85
	if _lamp != null:
		_lamp.radius *= 0.85
	_toast("他背着孩子走进了风雪 · 屋里又暗了一截", Color(0.75, 0.82, 0.95))


func _gone_step() -> Vector2:
	if state_t >= float(prm("out_time", 6.0)):
		_set_gone(false)
		global_position = MapGrid.center(_door) + Vector2(0, - TILE * 0.5)
		FxLib.dust(combat.feedback, global_position, 8, 8.0)
		combat.feedback.play(&"coffin_open", -4.0, 0.05)
		_toast("“天亮就回来……”", Color(1.0, 0.78, 0.5))
		_fetch_cd = FETCH_GAP
		go(&"idle")
	return Vector2.ZERO


func _set_gone(on: bool) -> void:
	_gone = on
	visible = not on
	invulnerable = on
	collision_layer = 0 if on else LAYER_ENEMY


func targetable() -> bool:
	return super.targetable() and not _gone


func stun(seconds: float) -> void:
	if _gone or state == &"leave":
		return
	super.stun(seconds)


func _reset_ai() -> void:
	clear_telegraphs()
	if _carry >= 0 and not dead:
		_drop.call_deferred()


func _begin_leave() -> void:
	_phase = 3
	clear_telegraphs()
	big_warning("p3")
	_toast("他推开门走进了风雪 · 风灌进来，屋里的火全灭了", Color(0.75, 0.88, 1.0))
	var fr := combat.frost
	for k in _kids:
		var f: Campfire = k.get("fire")
		if f != null and is_instance_valid(f):
			if fr != null:
				fr.fires.erase(f)
			if _g != null:
				_g.unblock(MapGrid.cell_of(f.position))
			FxLib.dust(combat.feedback, f.global_position, 6, 6.0, Vector2.UP)
			f.queue_free()
		k.erase("fire")
	_route.clear()
	go(&"leave")


func _leave_step(delta: float) -> Vector2:
	var at := MapGrid.center(_out)
	if _out.x < 0 or global_position.distance_to(at) < 1.5 * TILE or state_t > 8.0:
		_storm_on()
		go(&"idle")
		return Vector2.ZERO
	return _steer(at, move_speed * 1.4, delta)


func _storm_on() -> void:
	var fr := combat.frost
	_tug_t = float(prm("tug_every", 10.0)) / maxi(_saved, 1)
	if fr == null:
		return
	fr.light_scale = 1.0
	fr.storm_off = false
	fr.storm_k = 0.5
	fr.state = &"calm"
	fr.timer = 3.0
	_prev_storm = &"calm"
	_smash_due = false


func _start_smash(p: Actor) -> bool:
	var fr := combat.frost
	if fr == null:
		return false
	var left: Array = fr.pillars.filter( func(x): return is_instance_valid(x) and x.visible)
	if left.size() <= MIN_PILLARS:
		return false
	var near: IcePillar = null
	for pl in left:
		if near == null or pl.global_position.distance_to(p.global_position) < near.global_position.distance_to(p.global_position):
			near = pl
	var best: IcePillar = null
	for pl in left:
		if pl == near:
			continue
		if best == null or pl.global_position.distance_to(global_position) < best.global_position.distance_to(global_position):
			best = pl
	if best == null:
		return false
	_smash = best
	_route.clear()
	face(best.global_position)
	combat.feedback.play(StringName(prm("sfx_notice", "")), -4.0, 0.05)
	go(&"smash_run")
	return true


func _smash_step(delta: float) -> Vector2:
	if _smash == null or not is_instance_valid(_smash) or state_t > SMASH_GIVE_UP:
		_smash = null
		go(&"idle")
		return Vector2.ZERO
	if global_position.distance_to(_smash.global_position) < 1.5 * TILE:
		_break_pillar(_smash)
		_smash = null
		go(&"recover")
		return Vector2.ZERO
	if int(state_t * 20.0) % 2 == 0:
		FxLib.dust(combat.feedback, global_position, 1, 4.0)
	return _steer(_smash.global_position, tiles("smash_speed", 7.0), delta)


func _break_pillar(pl: IcePillar) -> void:
	var fr := combat.frost
	pl.visible = false
	if fr != null:
		fr.pillars.erase(pl)
		fr.queue_redraw()
	if _g != null:
		_g.unblock(pl.cell)
	_smashed.append(pl)
	face(pl.global_position)
	combat.feedback.play(StringName(prm("sfx_attack", "")), 0.0, 0.05)
	FxLib.ice_shatter(combat.feedback, pl.global_position + Vector2(0, -20), true, 24.0)
	FxLib.dust_ring(combat.feedback, pl.global_position, 12, 20.0, 70.0)
	combat.feedback.shake(0.35)
	hit_circle(pl.global_position, TILE * 1.3, float(prm("smash_damage", 0.24)), 16.0, &"smash")


func _tug() -> void:
	big_warning("tug")
	for k in _kids:
		if k.state == "saved":
			var s: Sprite2D = k.get("ice")
			if s != null and is_instance_valid(s):
				s.position = s.position.move_toward(global_position, 10.0)
				FxLib.dust(combat.feedback, s.position, 3, 4.0)
			break
	stun(float(prm("stagger", 1.4)))
	_toast("孩子拽住了他的衣角 · 他踉跄了", Color(1.0, 0.8, 0.5), 1.6)


func take_damage(amount: float, crit: bool, from: Vector2) -> float:
	if dead or invulnerable:
		return 0.0
	if state == &"carry" and _carry >= 0:
		_carry_dmg += minf(amount * damage_taken_mult(), max_life * hit_cap)
		if _carry_dmg >= float(prm("drop_hits", 0.08)) * max_life:
			_drop()
	var fl := 0.7 if _phase == 1 else (0.35 if _phase == 2 else 0.0)
	if fl > 0.0:
		var mult := maxf(damage_taken_mult() * (float(prm("kneel_take", 1.5)) if _kneeling() else 1.0), 0.01)
		amount = minf(amount, maxf(life - fl * max_life, 0.0) / mult)
	return super.take_damage(amount, crit, from)


func _kneeling() -> bool:
	return _clock < _kneel_until and is_stunned()


func _modify_incoming(amount: float, _from_pos: Vector2) -> float:
	return amount * (float(prm("kneel_take", 1.5)) if _kneeling() else 1.0)


func _steer(target: Vector2, spd: float, delta: float) -> Vector2:
	if _g == null or _g.astar == null:
		var v := target - global_position
		return v.normalized() * spd if v.length() > 4.0 else Vector2.ZERO
	var gc := MapGrid.cell_of(target)
	_route_t -= delta
	if gc != _route_goal or _route_t <= 0.0 or _route.is_empty():
		_route_goal = gc
		_route_t = 0.5
		_route = _g.astar.get_id_path(MapGrid.cell_of(global_position), gc, true)
		if not _route.is_empty():
			_route.pop_front()
	while not _route.is_empty() and global_position.distance_to(MapGrid.center(_route[0])) < 6.0:
		_route.pop_front()
	var aim := MapGrid.center(_route[0]) if _route.size() > 1 else target
	var to := aim - global_position
	if to.length() < 4.0:
		return Vector2.ZERO
	return to.normalized() * spd


func _toast(text: String, col: Color, secs := 2.4) -> void:
	var fr := combat.frost
	if fr != null and fr.hud != null:
		fr.hud.show_toast(text, secs, col)


func reset_fight() -> void:
	var fr := combat.frost
	_set_gone(false)
	for k in _kids:
		var s: Sprite2D = k.get("ice")
		if s != null and is_instance_valid(s):
			s.queue_free()
		var f: Campfire = k.get("fire")
		if f != null and is_instance_valid(f):
			if fr != null:
				fr.fires.erase(f)
			if _g != null:
				_g.unblock(MapGrid.cell_of(f.position))
			f.queue_free()
		k.erase("ice")
		k.erase("fire")
		k.state = "sit"
		if k.has("sit") and is_instance_valid(k.sit):
			k.sit.visible = true
	for a in _axes:
		if is_instance_valid(a):
			a.queue_free()
	_axes.clear()
	for pl in _smashed:
		if is_instance_valid(pl):
			pl.visible = true
			if fr != null and not fr.pillars.has(pl):
				fr.pillars.append(pl)
			_block(pl.cell)
	_smashed.clear()
	if fr != null:
		fr.light_scale = 1.0
		fr.storm_off = true
		fr.state = &"calm"
		fr.timer = Frost.FIRST_CALM
		fr.lamp_r = tiles("lamp_r", 4.0)
		if is_instance_valid(fr.overlay):
			fr.overlay.state = &"calm"
		fr.queue_redraw()
	if _lamp != null:
		_lamp.radius = tiles("lamp_r", 4.0)
	anim.pose(&"")
	super.reset_fight()


func _on_died() -> void:
	_set_gone(false)
	for a in _axes:
		if is_instance_valid(a):
			a.queue_free()
	_axes.clear()
	var fr := combat.frost
	if fr != null:
		fr.storm_off = true
		fr.state = &"calm"
		fr.light_scale = 1.0
		if is_instance_valid(fr.overlay):
			fr.overlay.state = &"calm"
		fr.queue_redraw()
		if fr.lamp == _lamp:
			fr.lamp = null
	super._on_died()
