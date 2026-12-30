class_name BellowsWorks
extends Node2D


const REDRAW := 0.12
const FRAME_CELL := Vector2i(18, 10)
const PIPE_FROM := Vector2i(19, 9)
const PIPE_TO := Vector2i(42, 9)
const CAGE_CELL := Vector2i(16, 5)
const CAGE_SWING := 70.0
const PUMP := 0.4
const VENTS: Array[Vector2i] = [Vector2i(30, 9), Vector2i(42, 9)]
const WARM_VENTS: Array[Vector2i] = [Vector2i(15, 12), Vector2i(36, 15), Vector2i(10, 24)]
const FIRES: Array[Vector2i] = [Vector2i(20, 16), Vector2i(29, 14), Vector2i(6, 12), Vector2i(40, 13), Vector2i(16, 22), Vector2i(30, 22)]

var _actors: Node2D
var _frame: Sprite2D
var _cage: Sprite2D
var _tex_off: Texture2D
var _tex_on: Texture2D
var _pipe_tex: Texture2D
var _pipes := false
var _moving := false
var _turning := false
var _warm := false
var _warm_lit := false
var _fires: Array[Vector2] = []
var _t := 0.0
var _draw_t := 0.0


func setup(actors: Node2D) -> void:
	_actors = actors
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex_off = load("res://assets/quest/bellows_frame.png")
	_tex_on = load("res://assets/quest/bellows_frame_on.png")
	_pipe_tex = load("res://assets/quest/steam_pipe.png")
	_frame = _sprite(_tex_off, MapGrid.center(FRAME_CELL))
	_cage = _sprite(load("res://assets/quest/lift_cage.png"), MapGrid.center(CAGE_CELL))
	refresh()


func _sprite(tex: Texture2D, at: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.offset = Vector2( - tex.get_width() * 0.5, - tex.get_height() + 4.0)
	s.position = at
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_actors.add_child(s)
	return s


func refresh() -> void:
	_frame.visible = Combat.session_of(self).quests.flag("bellows_0")
	_pipes = Combat.session_of(self).quests.flag("bellows_1")
	_moving = Combat.session_of(self).quests.flag("bellows_2")
	_turning = Combat.session_of(self).quests.flag("bellows_3")
	var ended := Combat.session_of(self).quests.done(&"furnace_lord")
	_warm = ended and _turning
	var cold := ended and not _turning
	if cold and _fires.is_empty():
		var wood: Texture2D = load("res://assets/quest/firewood.png")
		for c in FIRES:
			var at := MapGrid.center(c)
			_sprite(wood, at).set_meta(&"fire", true)
			_fires.append(at)
			LightSource.attach(self, Color(1.0, 0.62, 0.3), 70.0, 0.75, 0.15, at + Vector2(0, -8))
	elif not cold and not _fires.is_empty():
		_fires.clear()
		for n in _actors.get_children():
			if n.has_meta(&"fire"):
				n.queue_free()
		for n in get_children():
			n.queue_free()
	if _warm and not _warm_lit:
		_warm_lit = true
		for c in WARM_VENTS:
			LightSource.attach(self, Color(1.0, 0.82, 0.62), 60.0, 0.5, 0.05, MapGrid.center(c))
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if _turning:
		_frame.texture = _tex_on if int(_t / PUMP) % 2 == 0 else _tex_off
	if _moving:
		_cage.position.y = MapGrid.center(CAGE_CELL).y + sin(_t * 0.6) * CAGE_SWING
	_draw_t -= delta
	if _draw_t <= 0.0:
		_draw_t = REDRAW
		queue_redraw()


func _draw() -> void:
	var cx := MapGrid.center(CAGE_CELL).x
	draw_rect(Rect2(cx - 1.0, 0.0, 2.0, _cage.position.y - 36.0), Color(0.3, 0.3, 0.34))
	if _pipes:
		var a := MapGrid.center(PIPE_FROM) + Vector2(0, -10)
		var b := MapGrid.center(PIPE_TO) + Vector2(0, -10)
		draw_texture_rect(_pipe_tex, Rect2(a, Vector2(b.x - a.x, 12.0)), true)
		for c in VENTS:
			_steam(MapGrid.center(c) + Vector2(0, -12))
	if _warm:
		for c in WARM_VENTS:
			_steam(MapGrid.center(c))
	for at in _fires:
		_flame(at + Vector2(0, -6))


func _steam(at: Vector2) -> void:
	for i in 5:
		var k := fposmod(_t * 0.45 + float(i) * 0.2, 1.0)
		var p := at + Vector2(sin(k * 5.0 + float(i)) * 6.0 * k, - k * 38.0)
		var s := 3.0 + k * 7.0
		draw_rect(Rect2((p - Vector2(s, s) * 0.5).round(), Vector2(s, s)), Color(0.92, 0.92, 0.9, (1.0 - k) * 0.42))


func _flame(at: Vector2) -> void:
	var fl := 1.0 if sin(_t * 9.0 + at.x) > 0.0 else 0.0
	draw_rect(Rect2(at + Vector2(-4, -4.0 - fl), Vector2(9, 6.0 + fl)), Color(0.95, 0.42, 0.12))
	draw_rect(Rect2(at + Vector2(-2, -7.0 - fl), Vector2(5, 6.0 + fl)), Color(1.0, 0.72, 0.25))
	draw_rect(Rect2(at + Vector2(-1, -3.0), Vector2(3, 3)), Color(1.0, 0.92, 0.6))
