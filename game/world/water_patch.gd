class_name WaterPatch
extends Node2D


const Q := Tide.Q

var cells: Array[Vector2i] = []
var flood_time := 5.0
var _set := {}
var _phase := 0
var _t := 0.0
var _warn := 1.0
var _layer: TileMapLayer


func setup(cs: Array[Vector2i]) -> void:
	cells = cs
	for c in cs:
		_set[c] = true
	_layer = TileMapLayer.new()
	_layer.tile_set = Tide.make_tileset()
	_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = MapPainter.WATER_SHADER
	_layer.material = mat
	add_child(_layer)
	set_process(false)


func has_cell(c: Vector2i) -> bool:
	return _set.has(c)


func is_flooded() -> bool:
	return _phase == 2


func is_warning() -> bool:
	return _phase == 1


func idle() -> bool:
	return _phase == 0


func drowns(c: Vector2i) -> bool:
	return _phase == 2 and _set.has(c)


func warn(sec: float) -> void:
	_warn = sec
	_t = 0.0
	_phase = 1
	_paint(Tide.ROW_SHALLOW)
	set_process(true)


func drain() -> void:
	_phase = 0
	_layer.clear()
	_layer.modulate.a = 1.0
	set_process(false)


func _process(delta: float) -> void:
	if Combat.of(self).player == null or Combat.of(self).player.dead:
		drain()
		return
	_t += delta
	if _phase == 1:
		_layer.modulate.a = 0.45 + 0.35 * float(int(_t * 8.0) % 2)
		if _t >= _warn:
			_phase = 2
			_t = 0.0
			_layer.modulate.a = 1.0
			_paint(Tide.ROW_DEEP)
			FxLib.splash(SceneFeedback.of(self), _mid(), 1.4)
			SceneFeedback.of(self).play(&"water_splash", -2.0, 0.1)
	elif _phase == 2:
		if _t >= flood_time:
			drain()
			SceneFeedback.of(self).play(&"water_jet", -10.0, 0.1)


func _mid() -> Vector2:
	var s := Vector2.ZERO
	for c in cells:
		s += MapGrid.center(c)
	return s / maxf(cells.size(), 1)


func _paint(row: int) -> void:
	_layer.clear()
	for c in cells:
		for q in 4:
			var at := c * 2 + Vector2i(q % 2, q / 2)
			var flip := TileSetAtlasSource.TRANSFORM_FLIP_H if q % 2 == 1 else 0
			_layer.set_cell(at, 0, Vector2i(Tide.COL_FULL, row), flip)
