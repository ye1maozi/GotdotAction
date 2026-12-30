class_name Cabin
extends Node2D


signal opened(cabin: Cabin)

const ATLAS := "res://assets/tiles/shared/cabin.png"
const LAMP := "res://assets/quest/cabin_lamp.png"
const Q := 16
const PIECE := {"deck": 0, "hull_h": 1, "hull_v": 2, "corner": 3, "sill": 4, "hull_in": 5}
const NEAR := 2.2 * 32.0
const MARK := Color(1.0, 0.82, 0.4)

var kind := "empty"
var atlas := ATLAS
var with_lamp := true
var cells_wall: Array[Vector2i] = []
var cells_in: Array[Vector2i] = []
var door := Vector2i.ZERO
var lamp_cell := Vector2i.ZERO
var player: Node2D
var _tex: Texture2D
var _glow: SoftGlow
var _sprung := false


func setup(walls: Array[Vector2i], inside: Array[Vector2i], p_door: Vector2i, p_lamp: Vector2i, p_kind: String) -> void:
	cells_wall = walls
	cells_in = inside
	door = p_door
	lamp_cell = p_lamp
	kind = p_kind
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_tex = load(atlas)
	if not with_lamp:
		return
	set_meta(&"mark_color", MARK)
	add_to_group(&"map_marks")
	var lamp := Sprite2D.new()
	lamp.texture = load(LAMP)
	lamp.position = MapGrid.center(lamp_cell) + (MapGrid.center(door) - MapGrid.center(lamp_cell)) * 0.45 + Vector2(0, -10)
	add_child(lamp)
	_glow = SoftGlow.new()
	_glow.color = Color(1.0, 0.78, 0.38)
	_glow.radius = 26.0
	_glow.strength = 0.45
	_glow.flicker = 0.12
	_glow.position = lamp.position
	add_child(_glow)
	set_process(kind == "ambush")


func center() -> Vector2:
	return MapGrid.center(door)


func _process(_delta: float) -> void:
	if _sprung or player == null or not is_instance_valid(player):
		return
	if player.global_position.distance_to(MapGrid.center(door)) < NEAR:
		_sprung = true
		set_process(false)
		opened.emit(self)


func _draw() -> void:
	if _tex == null:
		return
	var walls := {}
	for c in cells_wall:
		walls[c] = true
	var all: Array[Vector2i] = cells_wall.duplicate()
	all.append_array(cells_in)
	all.append(door)
	var lo := all[0]
	var hi := all[0]
	for c in all:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	for c in cells_in:
		_cell(c, "deck", "deck", "deck", "deck")
	_cell(door, "sill", "sill", "sill", "sill")
	for c in cells_wall:
		var left := c.x == lo.x
		var right := c.x == hi.x
		var top := c.y == lo.y
		var bottom := c.y == hi.y
		if (left or right) and (top or bottom):
			_corner(c, right, bottom)
		elif top or bottom:
			_wall_h(c, bottom)
		else:
			_wall_v(c, right)


func _cell(c: Vector2i, a: String, b: String, cc: String, d: String, fx := false, fy := false) -> void:
	var o := Vector2(c) * MapGrid.TILE
	var names := [a, b, cc, d]
	for k in 4:
		_quad(o + Vector2((k % 2) * Q, (k / 2) * Q), String(names[k]), fx, fy)


func _wall_h(c: Vector2i, bottom: bool) -> void:
	if bottom:
		_cell(c, "hull_in", "hull_in", "hull_h", "hull_h", false, true)
	else:
		_cell(c, "hull_h", "hull_h", "hull_in", "hull_in")


func _wall_v(c: Vector2i, right: bool) -> void:
	if right:
		_cell(c, "hull_in", "hull_v", "hull_in", "hull_v", true, false)
	else:
		_cell(c, "hull_v", "hull_in", "hull_v", "hull_in")


func _corner(c: Vector2i, fx: bool, fy: bool) -> void:
	var o := Vector2(c) * MapGrid.TILE
	for k in 4:
		var qx := k % 2
		var qy := k / 2
		var outer_x := (qx == 0) != fx
		var outer_y := (qy == 0) != fy
		var piece := "corner" if outer_x and outer_y else ("hull_v" if outer_x else ("hull_h" if outer_y else "hull_in"))
		_quad(o + Vector2(qx * Q, qy * Q), piece, fx, fy)


func _quad(at: Vector2, piece: String, fx: bool, fy: bool) -> void:
	var src := Rect2(int(PIECE[piece]) * Q, 0, Q, Q)
	var dst := Rect2(at, Vector2(Q, Q))
	if fx:
		dst.position.x += Q
		dst.size.x = - Q
	if fy:
		dst.position.y += Q
		dst.size.y = - Q
	draw_texture_rect_region(_tex, dst, src)
