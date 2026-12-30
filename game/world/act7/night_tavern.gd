class_name NightTavern
extends Node2D


const FLAME := preload("res://assets/tiles/nighttavern/bonfire_flame.png")
const FLAME_FRAMES := 4
const FLAME_W := 24
const FLAME_H := 30
const FLAME_X := -11
const FLAME_LIFT := 8
const FRAME_T := Vector2(0.09, 0.15)
const EMBER_EVERY := 0.16
const SMOKE_EVERY := 0.5
const MIST_EVERY := 1.4
const FLIES := 16
const FLY_SPEED := Vector2(5.0, 12.0)
const FLY := Color(0.86, 1.0, 0.56)
const SMOKE := [Color(0.34, 0.27, 0.22, 0.42), Color(0.25, 0.23, 0.25, 0.3), Color(0.19, 0.19, 0.22, 0.0)]
const MIST := [Color(0.55, 0.6, 0.76, 0.0), Color(0.55, 0.6, 0.76, 0.2), Color(0.5, 0.55, 0.7, 0.0)]

var fire := Vector2.INF
var _flame: Sprite2D
var _grid: MapGrid
var _frame_left := 0.0
var _ember_t := 0.0
var _smoke_t := 0.0
var _mist_t := 0.0
var _edge: Array[Vector2] = []
var _flies: Array = []
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func setup(actors: Node2D, g: MapGrid) -> void:
	_grid = g
	_rng.seed = hash([g.seed, "tavern"])
	z_as_relative = false
	z_index = Lighting.OVERLAY_Z + 1
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = add
	for m in g.markers:
		if String(m.type) == "Prop" and String(m.arg) == "bonfire":
			fire = Vector2((m.cell.x + 1.5) * MapGrid.TILE, (m.cell.y + 1) * MapGrid.TILE)
	if fire != Vector2.INF:
		_flame = Sprite2D.new()
		_flame.texture = FLAME
		_flame.hframes = FLAME_FRAMES
		_flame.centered = false
		_flame.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_flame.offset = Vector2(FLAME_X, - FLAME_H - FLAME_LIFT)
		_flame.position = fire + Vector2(0, 1)
		actors.add_child(_flame)
	for y in g.size.y:
		for x in g.size.x:
			var c := Vector2i(x, y)
			if g.walkable(c) and _near_wall(c):
				_edge.append(MapGrid.center(c))
	for i in FLIES:
		_flies.append(_new_fly())


func _near_wall(c: Vector2i) -> bool:
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if _grid.at(c + Vector2i(dx, dy)) == MapGrid.WALL:
				return true
	return false


func _new_fly() -> Array:
	var p: Vector2 = _edge[_rng.randi() % _edge.size()] if not _edge.is_empty() else Vector2.ZERO
	p += Vector2(_rng.randf_range(-14, 14), _rng.randf_range(-24, -4))
	var v := Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(FLY_SPEED.x, FLY_SPEED.y)
	return [p, v, _rng.randf() * TAU, _rng.randf_range(1.2, 2.6), _rng.randf_range(1.0, 3.0)]


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	_t += delta
	if _flame != null:
		_frame_left -= delta
		if _frame_left <= 0.0:
			_flame.frame = (_flame.frame + 1 + (1 if _rng.randf() < 0.2 else 0)) % FLAME_FRAMES
			_frame_left = _rng.randf_range(FRAME_T.x, FRAME_T.y)
		_ember_t -= delta
		if _ember_t <= 0.0:
			_ember_t = EMBER_EVERY * _rng.randf_range(0.6, 1.4)
			FxAtmos.motes(SceneFeedback.of(self), fire + Vector2(0, -4), 8.0, 1, "fire", 0.1, 34.0, 18.0)
		_smoke_t -= delta
		if _smoke_t <= 0.0:
			_smoke_t = SMOKE_EVERY * _rng.randf_range(0.7, 1.3)
			FxAtmos.smoke(SceneFeedback.of(self), fire + Vector2(_rng.randf_range(-4, 4), -2), 5.0, 1, 0.2, SMOKE, 30.0)
	_mist_t -= delta
	if _mist_t <= 0.0 and not _edge.is_empty():
		_mist_t = MIST_EVERY * _rng.randf_range(0.6, 1.4)
		FxAtmos.mist(SceneFeedback.of(self), _edge[_rng.randi() % _edge.size()], 20.0, 2, MIST, 0.6, 5.0)
	for f: Array in _flies:
		f[4] -= delta
		if f[4] <= 0.0:
			f[4] = _rng.randf_range(1.0, 3.0)
			f[1] = (f[1] as Vector2).rotated(_rng.randf_range(-1.6, 1.6))
		var p: Vector2 = f[0] + (f[1] as Vector2) * delta
		if not _grid.walkable_at(p + Vector2(0, 16)):
			f[1] = - (f[1] as Vector2)
			p = f[0]
		f[0] = p
	queue_redraw()


func _draw() -> void:
	for f: Array in _flies:
		var a := sin(_t * float(f[3]) + float(f[2]))
		if a <= 0.0:
			continue
		var p := (f[0] as Vector2).round()
		draw_rect(Rect2(p - Vector2(1, 1), Vector2(3, 3)), Color(FLY, a * 0.22))
		draw_rect(Rect2(p, Vector2(1, 1)), Color(FLY, a))
