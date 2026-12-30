class_name AimPreview
extends Node2D


const LINGER := 0.4
const FADE := 0.1
const POP := 0.08
const LINE := Color(0.6, 1.0, 0.45, 0.9)
const GLOW := Color(0.6, 1.0, 0.45, 0.32)
const FILL := Color(0.5, 1.0, 0.38, 0.13)
const DASH := 4.0
const GAP := 3.0
const MARCH := 16.0

enum Keep{LINGER, UNTIL_RELEASE, HELD}

var player: Player


var _marks := {}
var _t := 0.0


func _ready() -> void:
	_connect()


func _connect() -> void:
	if player != null and not player.skill_started.is_connected(_on_skill_started):
		player.skill_started.connect(_on_skill_started)


func _on_skill_started(s: Skill, aim: Variant) -> void:
	if aim != null or SkillDefs.is_basic(s.id):
		_marks.erase(s.id)
		return
	var shape := s.aim_shape(aim)
	if shape.is_empty():
		return
	if String(shape.kind) == "self":
		_marks.erase(s.id)
	else:
		_marks[s.id] = {"shape": shape, "left": LINGER, "age": 0.0, "keep": Keep.LINGER}


func _winding_up(s: Skill) -> bool:
	return is_instance_valid(s) and s.active and not s.recovering and player.action == s


func _shows_held(s: Skill) -> bool:
	if s.aim == Skill.Aim.HOLD:
		return s.active
	return s.aim == Skill.Aim.TAP and s.current_cooldown() <= 0.0


func clear() -> void:
	_marks.clear()


func _process(delta: float) -> void:
	_t += delta
	if player == null:
		return
	_connect()
	for id in _marks.keys():
		var m: Dictionary = _marks[id]
		m.age += delta
		match int(m.keep):
			Keep.LINGER:
				m.left -= delta
				if m.left <= 0.0:
					_marks.erase(id)
			Keep.UNTIL_RELEASE:
				if not _winding_up(m.skill):
					_marks.erase(id)
			Keep.HELD:
				_marks.erase(id)
	if not player.dead:
		var dragging := String(player.aim_preview.get("skill", ""))
		for id in player.held:
			var s: Skill = player.skills.get(id)
			if s == null or not _shows_held(s) or id == dragging or SkillDefs.is_basic(id):
				continue
			var shape := s.aim_shape(null)
			if shape.is_empty():
				continue
			var old: Dictionary = _marks.get(id, {})
			var age := float(old.get("age", 0.0))
			if String(shape.kind) == "self":
				if s.active and s.time >= Hud.LONG_PRESS:
					_marks[id] = {"shape": shape, "left": 0.0, "age": age, "keep": Keep.HELD}
			else:
				_marks[id] = {"shape": shape, "left": LINGER, "age": age, "keep": Keep.LINGER}
	queue_redraw()


func _draw() -> void:
	if player == null or player.dead:
		return
	var from := player.global_position
	var dragging := String(player.aim_preview.get("skill", ""))
	for id in _marks:
		if id == dragging:
			continue
		var m: Dictionary = _marks[id]
		var a := clampf(m.left / FADE, 0.0, 1.0) if int(m.keep) == Keep.LINGER else 1.0
		_shape(m.shape, from, a, clampf(m.age / POP, 0.0, 1.0))
	if dragging != "":
		var s: Skill = player.skills.get(dragging)
		if s != null:
			var vec: Vector2 = player.aim_preview["vec"]
			var aim: Variant = vec if vec.length() * Hud.AIM_DRAG_MAX >= Hud.AIM_DEADZONE else null
			_shape(s.aim_shape(aim), from, 1.0, 1.0)


func _shape(sh: Dictionary, from: Vector2, a: float, pop: float) -> void:
	if sh.is_empty():
		return
	var grow := 0.8 + 0.2 * (1.0 - (1.0 - pop) * (1.0 - pop))
	match String(sh.kind):
		"ring":
			var at: Vector2 = sh.at
			var r: float = sh.r * grow
			_ring(at, r, a, true)
			_dashes(from, at, r, a)
		"self":
			_ring(from, float(sh.r) * grow, a, false)
		"cone":
			var dir: Vector2 = sh.dir
			var r: float = sh.r * grow
			_cone(from, dir, r, sh.half, a)
			_dashes(from, from + dir * r, 0.0, a)
		"lane":
			for d: Vector2 in sh.dirs:
				var length: float = sh["len"] * grow
				_lane(from, d, length, sh.w, a)
				_dashes(from, from + d * (length - 3.0), 0.0, a)
				_arrow(from + d * length, d, a)


func _ring(at: Vector2, r: float, a: float, center: bool) -> void:
	var segs := clampi(int(r * 0.6), 16, 64)
	draw_circle(at, r, _fade(FILL, a))
	draw_arc(at, r, 0.0, TAU, segs, _fade(LINE, a), 1.0)
	if r > 8.0:
		draw_arc(at, r - 2.0, 0.0, TAU, segs, _fade(GLOW, a), 1.0)
	if center:
		var c := at.round()
		draw_rect(Rect2(c + Vector2(-2, 0), Vector2(5, 1)), _fade(LINE, a))
		draw_rect(Rect2(c + Vector2(0, -2), Vector2(1, 5)), _fade(LINE, a))


func _cone(from: Vector2, dir: Vector2, r: float, half: float, a: float) -> void:
	var pts := PackedVector2Array([from])
	for k in 17:
		pts.append(from + Vector2.from_angle(dir.angle() - half + 2.0 * half * k / 16.0) * r)
	draw_colored_polygon(pts, _fade(FILL, a))
	pts.append(from)
	draw_polyline(pts, _fade(LINE, a), 1.0)


func _lane(from: Vector2, dir: Vector2, length: float, w: float, a: float) -> void:
	var side := dir.orthogonal() * w * 0.5
	var start := from + dir * 4.0
	var tip := from + dir * length
	var pts := PackedVector2Array([start + side, tip + side, tip - side, start - side])
	draw_colored_polygon(pts, _fade(FILL, a))
	pts.append(start + side)
	draw_polyline(pts, _fade(LINE, a), 1.0)


func _arrow(tip: Vector2, dir: Vector2, a: float) -> void:
	draw_line(tip, tip - dir.rotated(0.55) * 6.0, _fade(LINE, a), 1.0)
	draw_line(tip, tip - dir.rotated(-0.55) * 6.0, _fade(LINE, a), 1.0)


func _dashes(from: Vector2, to: Vector2, stop_r: float, a: float) -> void:
	var d := to - from
	var dist := d.length()
	if dist < 6.0:
		return
	var dir := d / dist
	var end := dist - stop_r if dist > stop_r + 6.0 else dist
	var start := 5.0
	var step := DASH + GAP
	var s := start - step + fmod(_t * MARCH, step)
	var col := _fade(LINE, a)
	while s < end:
		var a0 := maxf(s, start)
		var a1 := minf(s + DASH, end)
		if a1 > a0:
			draw_line(from + dir * a0, from + dir * a1, col, 1.0)
		s += step


static func _fade(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)
