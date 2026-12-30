class_name RiverLanterns
extends Node2D


const COUNT := 80
const LIT := 10
const REDRAW := 0.12
const DRIFT := 6.0

var _spots: Array = []
var _t := 0.0
var _draw_t := 0.0


func setup(g: MapGrid) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("river_lanterns")
	var cells: Array[Vector2i] = []
	for y in g.size.y:
		for x in g.size.x:
			var c := Vector2i(x, y)
			if g.at(c) == MapGrid.WALL and g.at(c + Vector2i.LEFT) == MapGrid.WALL and g.at(c + Vector2i.RIGHT) == MapGrid.WALL\
			and g.at(c + Vector2i.DOWN) == MapGrid.WALL and g.at(c + Vector2i.UP) == MapGrid.WALL:
				cells.append(c)
	for i in mini(COUNT, cells.size()):
		var c: Vector2i = cells[rng.randi_range(0, cells.size() - 1)]
		var at := MapGrid.center(c) + Vector2(rng.randf_range(-12.0, 12.0), rng.randf_range(-12.0, 12.0))
		_spots.append([at, rng.randf() * TAU])
		if i < LIT:
			LightSource.attach(self, Color(1.0, 0.72, 0.4), 40.0, 0.7, 0.1, at)


func _process(delta: float) -> void:
	_t += delta
	_draw_t -= delta
	if _draw_t <= 0.0:
		_draw_t = REDRAW
		queue_redraw()


func _draw() -> void:
	for s: Array in _spots:
		var ph: float = s[1]
		var at: Vector2 = (s[0] + Vector2(sin(_t * 0.25 + ph) * DRIFT, sin(_t * 0.9 + ph) * 1.0)).round()
		draw_rect(Rect2(at + Vector2(-3, 0), Vector2(7, 2)), Color(0.5, 0.36, 0.24))
		draw_rect(Rect2(at + Vector2(-2, -2), Vector2(5, 2)), Color(0.86, 0.78, 0.6))
		var fl := 1.0 if sin(_t * 7.0 + ph * 3.0) > 0.0 else 2.0
		draw_rect(Rect2(at + Vector2(0, -2.0 - fl), Vector2(1, fl)), Color(1.0, 0.8, 0.35))
		draw_rect(Rect2(at + Vector2(-5, 3), Vector2(11, 1)), Color(1.0, 0.7, 0.35, 0.28))
