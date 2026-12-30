class_name Shallows
extends Node2D


signal flood_over

enum Phase{NONE, WARN, RISE, FULL, FALL}

const DIR := "res://assets/tiles/basin/"
const WATER_SHADER := preload("res://game/world/act7/water.gdshader")
const FALL_SHADER := preload("res://game/world/act7/waterfall.gdshader")
const FALL_TEXTURE := preload(DIR + "fall.png")
const RAFT_TEXTURE := preload(DIR + "raft.png")
const DECK := Rect2(1, 1, 76, 44)
const DECK_CENTER := Vector2(39, 23)
const ON_MARGIN := 3.0

const RAFT_SPOTS := [Vector2(0.17, 0.3), Vector2(0.47, 0.2), Vector2(0.8, 0.28), Vector2(0.22, 0.76), Vector2(0.58, 0.8),
	Vector2(0.86, 0.7)]
const EDGE := 26.0
const RAFT_GLOW := Color(1.0, 0.84, 0.4)
const RAFT_SAFE := Color(0.75, 1.0, 0.95)


var stage: BossStage
var level := 0.0
var phase := Phase.NONE
var rafts: Array = []
var _times := {}
var _drift := 40.0
var _t := 0.0
var _clock := 0.0
var _rumble_t := 0.0
var _drown_at := 0
var _water_mat: ShaderMaterial
var _edge: FloodEdge
var _raft_layer: RaftLayer
var _wading: Wading


class Raft:
	var pos := Vector2.ZERO
	var vel := Vector2.ZERO
	var target := Vector2.ZERO
	var retarget := 0.0
	var flip := false
	var phase := 0.0
	var ring_t := 0.0

	func deck() -> Rect2:
		return Rect2(pos - DECK.size * 0.5, DECK.size)


static func attach(p_stage: BossStage, actors: Node2D, wading_parent: Node = null) -> Shallows:
	var s := Shallows.new()
	s.name = "Shallows"
	s.stage = p_stage
	p_stage.add_child(s)
	s._build(actors, wading_parent)
	return s


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.shallows = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.shallows == self:
		ctx.shallows = null


func _build(actors: Node2D, wading_parent: Node = null) -> void:
	var size := stage.size_px()
	var water := ColorRect.new()
	water.name = "Water"
	water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	water.size = size
	_water_mat = ShaderMaterial.new()
	_water_mat.shader = WATER_SHADER
	_water_mat.set_shader_parameter(&"size_px", size)
	water.material = _water_mat
	stage.add_child(water)
	stage.move_child(water, stage.get_node("Under").get_index() + 1)
	_edge = FloodEdge.new()
	_edge.name = "FloodEdge"
	_edge.setup(stage)
	stage.add_child(_edge)
	var k := 0
	for f: Array in stage.map_data.get("falls", []):
		var body := float(f[2])
		var s := Sprite2D.new()
		s.name = "Fall%d" % k
		s.texture = FALL_TEXTURE
		s.centered = false
		s.position = Vector2(float(f[0]), float(f[1]))
		s.region_enabled = true
		s.region_rect = Rect2(0, 0, FALL_TEXTURE.get_width(), minf(body + 12.0, FALL_TEXTURE.get_height()))
		var fm := ShaderMaterial.new()
		fm.shader = FALL_SHADER
		fm.set_shader_parameter(&"body_px", body)
		fm.set_shader_parameter(&"tex_px", Vector2(FALL_TEXTURE.get_size()))
		fm.set_shader_parameter(&"phase", k * 1.7)
		s.material = fm
		stage.add_child(s)
		k += 1
	for i in RAFT_SPOTS.size():
		var r := Raft.new()
		r.pos = _settle(stage.point(RAFT_SPOTS[i]))
		r.target = r.pos
		r.flip = i % 2 == 1
		r.phase = randf() * TAU
		rafts.append(r)
	_raft_layer = RaftLayer.new()
	_raft_layer.name = "Rafts"
	_raft_layer.shallows = self
	stage.add_child(_raft_layer)
	_wading = Wading.new()
	_wading.actors = actors
	_wading.shallows = self
	if wading_parent != null:
		wading_parent.add_child(_wading)
		wading_parent.move_child(_wading, stage.get_index() + 1)
	else:
		Combat.of(self).fx_ground.add_child(_wading)
		Combat.of(self).fx_ground.move_child(_wading, 0)


func _settle(at: Vector2) -> Vector2:
	var mid := stage.playable.get_center()
	for i in 20:
		if _fits(at):
			return at
		at = at.move_toward(mid, 12.0)
	return at


func _fits(center: Vector2) -> bool:
	var d := Rect2(center - DECK.size * 0.5, DECK.size).grow(2.0)
	for c in [d.position, Vector2(d.end.x, d.position.y), d.end, Vector2(d.position.x, d.end.y)]:
		if not Geometry2D.is_point_in_polygon(c, stage.walkable):
			return false
	return true


func raft_under(pos: Vector2) -> Raft:
	for r: Raft in rafts:
		if r.deck().grow(ON_MARGIN).has_point(pos):
			return r
	return null


func flooding() -> bool:
	return phase != Phase.NONE


func flood(warn: float, rise: float, hold: float, fall: float, drift_tiles: float) -> void:
	_times = {"warn": warn, "rise": rise, "hold": hold, "fall": fall}
	_drift = drift_tiles * Monster.TILE
	_t = 0.0
	phase = Phase.WARN
	for r: Raft in rafts:
		r.retarget = 0.0


func stop_flood() -> void:
	phase = Phase.NONE
	_set_level(0.0)
	for r: Raft in rafts:
		r.vel = Vector2.ZERO


func _process(delta: float) -> void:
	_clock += delta
	if phase == Phase.NONE:
		return
	_t += delta
	match phase:
		Phase.WARN:
			if _t >= _times.warn:
				_next(Phase.RISE)
				SceneFeedback.of(self).play(&"water_intro", 0.0, 0.0)
		Phase.RISE:
			var k := clampf(_t / maxf(_times.rise, 0.01), 0.0, 1.0)
			_set_level(1.0 - (1.0 - k) * (1.0 - k))
			_rumble(delta, 0.05 + 0.2 * k)
			_drift_rafts(delta, lerpf(0.35, 1.0, k))
			if k >= 1.0:
				_next(Phase.FULL)
				SceneFeedback.of(self).play(&"wave_charge", 0.0, 0.0)
				_check_drown()
		Phase.FULL:
			_rumble(delta, 0.12)
			_drift_rafts(delta, 1.0)
			_check_drown()
			if _t >= _times.hold:
				_next(Phase.FALL)
				SceneFeedback.of(self).play(&"water_burst", -6.0, 0.0)
		Phase.FALL:
			var k := clampf(_t / maxf(_times.fall, 0.01), 0.0, 1.0)
			_set_level(1.0 - k)
			_drift_rafts(delta, 1.0 - k)
			if k >= 1.0:
				phase = Phase.NONE
				_set_level(0.0)
				for r: Raft in rafts:
					r.vel = Vector2.ZERO
				flood_over.emit()


func _next(p: Phase) -> void:
	phase = p
	_t = 0.0


func _set_level(v: float) -> void:
	level = v
	_water_mat.set_shader_parameter(&"flood", v)
	_edge.level = v
	_edge.queue_redraw()


func _rumble(delta: float, power: float) -> void:
	_rumble_t -= delta
	if _rumble_t > 0.0:
		return
	_rumble_t = 0.6
	SceneFeedback.of(self).shake(power)
	SceneFeedback.of(self).vignette(Color(0.2, 0.55, 0.75), 0.15 + power)


func _drift_rafts(delta: float, k: float) -> void:
	for r: Raft in rafts:
		r.retarget -= delta
		if r.retarget <= 0.0 or r.pos.distance_to(r.target) < 16.0:
			r.retarget = randf_range(2.5, 4.5)
			r.target = _random_spot(r.pos)
		var want := (r.target - r.pos).normalized() * _drift * k
		r.vel = r.vel.lerp(want, clampf(delta * 0.9, 0.0, 1.0))
		for o: Raft in rafts:
			if o == r:
				continue
			var d := r.pos - o.pos
			if d.length() < 96.0:
				r.vel += (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * 60.0 * delta
		var next := r.pos + r.vel * delta
		if _fits(next):
			r.pos = next
		else:
			r.vel = - r.vel * 0.4
			r.target = _random_spot(stage.playable.get_center())
			r.retarget = randf_range(2.0, 3.0)


func _random_spot(near: Vector2) -> Vector2:
	var b := stage.playable
	for i in 10:
		var p := near + Vector2.from_angle(randf() * TAU) * randf_range(3.0, 7.0) * Monster.TILE
		p = Vector2(clampf(p.x, b.position.x, b.end.x), clampf(p.y, b.position.y, b.end.y))
		if _fits(p):
			return p
	return near


func _check_drown() -> void:
	var p := Combat.of(self).player as Player
	if p == null or p.dead or p.invulnerable:
		return
	if - (p.visual.position.y + p.bob.position.y) > 2.0:
		return
	if raft_under(p.global_position) != null:
		return
	var now := Time.get_ticks_msec()
	if now < _drown_at:
		return
	_drown_at = now + 1000
	Combat.of(self).damage_text(p.global_position + Vector2(0, - p.body_height - 10), "淹死", Color(0.55, 0.9, 1.0))
	WaterFx.splash(SceneFeedback.of(self), p.global_position, 44, 12.0, 1.3)
	SceneFeedback.of(self).play(&"water_burst", 0.0, 0.05)
	SceneFeedback.of(self).shake(0.5)
	if p._ignores_damage():
		return
	p.death_cause = "被水淹死"
	p.life = 0.0
	p.die()


class FloodEdge extends Node2D:
	const DEEP := Color(0.04, 0.17, 0.22)
	var level := 0.0
	var _in := PackedVector2Array()
	var _out := PackedVector2Array()
	var _t := 0.0

	func setup(st: BossStage) -> void:
		var pts := BossStage._points(st.map_data["shore"][0])
		var n := pts.size()
		for i in n:
			var tang := pts[(i + 1) % n] - pts[(i - 1 + n) % n]
			var nrm := tang.orthogonal().normalized()
			if Geometry2D.is_point_in_polygon(pts[i] + nrm * 4.0, pts):
				nrm = - nrm
			_out.append(nrm)
			_in.append(pts[i] - nrm * 2.0)

	func _process(delta: float) -> void:
		if level > 0.0:
			_t += delta
			queue_redraw()


	func _reach(i: int) -> float:
		var wob := 0.82 + 0.18 * sin(i * 1.9 + _t * 2.4) * sin(i * 0.7 - _t * 1.3)
		return roundf(Shallows.EDGE * level * wob) + 2.0

	func _draw() -> void:
		if level <= 0.0:
			return
		var a := minf(level * 2.5, 1.0)
		var n := _in.size()
		var body := Color(DEEP, 0.78 * a)
		var line := Color(WaterFx.WATER_LIGHT, 0.55 * a)
		var foam := Color(WaterFx.FOAM, 0.8 * a)
		var outer := PackedVector2Array()
		for i in n:
			outer.append((_in[i] + _out[i] * _reach(i)).round())
		for i in n:
			var j := (i + 1) % n
			PrimDraw.fill(self, PackedVector2Array([_in[i], _in[j], outer[j], outer[i]]), body)
		for i in n:
			var j := (i + 1) % n
			PrimDraw.seg(self, outer[i] - _out[i] * 2.0, outer[j] - _out[j] * 2.0, line, 1.0)
			if (i + int(_t * 5.0)) % 3 != 0:
				PrimDraw.seg(self, outer[i], outer[j], foam, 1.0)


class RaftLayer extends Node2D:
	var shallows: Shallows
	var _rings: Array = []

	func _process(delta: float) -> void:
		var floating := shallows.flooding() and shallows.phase != Shallows.Phase.WARN
		for r in shallows.rafts:
			r.ring_t -= delta
			if floating and r.ring_t <= 0.0:
				r.ring_t = randf_range(0.5, 0.8)
				_rings.append([r.pos, 0.0])
		for g: Array in _rings:
			g[1] += delta
		_rings = _rings.filter( func(g: Array) -> bool: return g[1] < 1.2)
		queue_redraw()

	func _draw() -> void:
		var sh := shallows
		var lvl := sh.level
		var sc := Vector2(1.0, 0.55)
		for g: Array in _rings:
			var f: float = g[1] / 1.2
			PrimDraw.arc(self, g[0], roundf(30.0 + f * 18.0), 0.0, TAU, 36, Color(WaterFx.FOAM, 0.5 * (1.0 - f)), 1.0, sc)
		var p := Combat.of(self).player
		var mine: Shallows.Raft = sh.raft_under(p.global_position) if p != null and not p.dead else null
		var warn := sh.phase in [Shallows.Phase.WARN, Shallows.Phase.RISE, Shallows.Phase.FULL]
		var pulse := 0.5 + 0.5 * sin(sh._clock * (12.0 if sh.phase == Shallows.Phase.FULL else 8.0))
		for r in sh.rafts:
			var bob := roundf(sin(sh._clock * 2.2 + r.phase) * lvl)
			var at: Vector2 = (r.pos - DECK_CENTER).round() + Vector2(0, bob)

			PrimDraw.disc(self, r.pos + Vector2(0, 4 + bob), 30.0, Color(WaterFx.WATER_DEEP, 0.35), sc, 24)
			if r.flip:
				draw_set_transform(at + Vector2(RAFT_TEXTURE.get_width(), 0), 0.0, Vector2(-1, 1))
				draw_texture(RAFT_TEXTURE, Vector2.ZERO)
				draw_set_transform(Vector2.ZERO)
			else:
				draw_texture(RAFT_TEXTURE, at)
			if warn:
				var col := RAFT_SAFE if r == mine else Color(RAFT_GLOW, 0.55 + 0.45 * pulse)
				_outline(Rect2(at + DECK.position - Vector2.ONE, DECK.size + Vector2(2, 2)), col)


	func _outline(r: Rect2, col: Color) -> void:
		draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), col)
		draw_rect(Rect2(r.position + Vector2(0, r.size.y - 1), Vector2(r.size.x, 1)), col)
		draw_rect(Rect2(r.position, Vector2(1, r.size.y)), col)
		draw_rect(Rect2(r.position + Vector2(r.size.x - 1, 0), Vector2(1, r.size.y)), col)


class Wading extends Node2D:
	const RIPPLE_LIFE := 1.1
	const STAND_EVERY := 1.3
	const WALK_EVERY := 0.32
	const SPLASH_SPEED := 170.0
	const SPLASH_EVERY := 0.1
	const MAX_RIPPLES := 300
	const FOAM := Color(0.85, 0.96, 0.95)
	const LIGHT := Color(0.45, 0.75, 0.8)
	const DARK := Color(0.2, 0.45, 0.52)

	var actors: Node2D
	var shallows: Shallows
	var _rings: Array = []
	var _state := {}

	func _process(delta: float) -> void:
		var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
		view = view.grow(32.0)
		var seen := {}
		var lvl := shallows.level
		for a in actors.get_children():
			if not (a is Actor) or a.dead or not a.visible or a.body == null:
				continue
			var id: int = a.get_instance_id()
			seen[id] = true
			var st: Dictionary = _state.get(id, {})
			if st.is_empty():
				st = {"t": randf() * STAND_EVERY, "pos": a.global_position, "air": false, "splash": 0.0}
				_state[id] = st
			var pos: Vector2 = a.global_position
			var on_raft := lvl > 0.0 and shallows.raft_under(pos) != null
			var h: float = - (a.visual.position.y + a.bob.position.y)
			var depth := clampf(roundf(a.body_height * 0.1), 2.0, 5.0) + lvl * maxf(a.body_height * 0.5, 8.0)
			var mat := a.body.material as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter(&"wade", 0.0 if on_raft else maxf(depth - h, 0.0))
			var speed: float = pos.distance_to(st["pos"]) / maxf(delta, 0.001)
			st["pos"] = pos
			var air := h > 2.0
			var landed: bool = st["air"] and not air
			st["air"] = air
			if on_raft or not view.has_point(pos):
				continue
			var size: float = a.radius + 3.0
			if landed:
				_ring(pos, size * 1.6)
				_splash(pos, size, 14, 1.4)
			if air:
				continue
			st["t"] -= delta
			if st["t"] <= 0.0:
				st["t"] = (WALK_EVERY if speed > 10.0 else STAND_EVERY) * randf_range(0.85, 1.15)
				_ring(pos, size * (1.0 + lvl * 0.6))
			if speed > SPLASH_SPEED:
				st["splash"] -= delta
				if st["splash"] <= 0.0:
					st["splash"] = SPLASH_EVERY
					_splash(pos, size * 0.6, 4, 0.8)
		for id in _state.keys():
			if not seen.has(id):
				_state.erase(id)
		for r: Array in _rings:
			r[1] += delta
		_rings = _rings.filter( func(r: Array) -> bool: return r[1] < RIPPLE_LIFE)
		queue_redraw()

	func _ring(pos: Vector2, size: float) -> void:
		if _rings.size() < MAX_RIPPLES:
			_rings.append([pos, 0.0, size])


	func _splash(pos: Vector2, size: float, count: int, power: float) -> void:
		var p := FxParticles.new()
		p.gravity = 380.0
		p.drag = 1.5
		p.bounce = 0.0
		for i in FxLib.n(SceneFeedback.of(self), count):
			var ang := randf() * TAU
			var dir := Vector2(cos(ang), sin(ang) * 0.5)
			p.emit(dir * size * 0.5, dir * randf_range(20.0, 60.0) * power, randf_range(0.25, 0.45),
				FOAM if i % 2 == 0 else LIGHT, DARK, 2.0 if i % 4 == 0 else 1.0, randf_range(40.0, 90.0) * power)
		Combat.of(self).add_air(p, pos)

	func _draw() -> void:
		var sc := Vector2(1.0, 0.45)
		for r: Array in _rings:
			var f: float = r[1] / RIPPLE_LIFE
			var rad := roundf(r[2] * (0.5 + f * 1.1))
			var a := 0.45 * (1.0 - f)
			PrimDraw.arc(self, r[0], rad, 0.0, TAU, 24, Color(FOAM, a), 1.0, sc)
			if f < 0.5:
				PrimDraw.arc(self, r[0], rad - 2.0, 0.0, TAU, 20, Color(DARK, a * 0.6), 1.0, sc)
