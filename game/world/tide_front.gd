class_name TideFront
extends Node2D


signal warned
signal swept
signal passed

const PERIOD := 20.0
const WARN := 3.0
const FIRST_DRY := 8.0
const SPEED := 6.0
const BAND := 4.0
const SAFE_REACH := 5
const Q := Tide.Q
const STACK_TEX := "res://assets/quest/salt_stack.png"

static var force := false

var player: Player
var safe := {}
var ground := {}
var rows := 0
var _t := - FIRST_DRY
var _phase := 0
var _period := PERIOD
var _deep: TileMapLayer
var _foam: TileMapLayer
var _shown := Vector2i(-1, -1)


static func wanted(region: StringName) -> bool:
	return force or RegionDefs.get_def(region).get("tide_front", false)


func setup(g: MapGrid) -> void:
	z_index = 0
	process_mode = Node.PROCESS_MODE_ALWAYS
	rows = g.size.y
	_period = maxf(PERIOD, WARN + (rows + BAND) / SPEED + 4.0)
	var ts := Tide.make_tileset()
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = MapPainter.WATER_SHADER
	_deep = TileMapLayer.new()
	_deep.tile_set = ts
	_deep.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_deep.material = mat
	add_child(_deep)
	_foam = TileMapLayer.new()
	_foam.tile_set = ts
	_foam.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_foam.material = mat
	add_child(_foam)


func add_stack(t: Vector2i) -> void:
	for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		safe[t + d] = true
	var s := Sprite2D.new()
	s.texture = load(STACK_TEX)
	s.centered = false
	s.position = Vector2(t * MapGrid.TILE)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)


func set_ground(g: MapGrid) -> void:
	for y in g.size.y:
		for x in g.size.x:
			var c := Vector2i(x, y)
			if g.walkable(c) and not safe.has(c):
				ground[c] = true


func _process(delta: float) -> void:
	if get_tree().paused and not (player != null and player.dead):
		return
	_t += delta
	if _t >= _period:
		_t -= _period
	var p := _phase_at(_t)
	if p != _phase:
		_phase = p
		match p:
			1: warned.emit()
			2: swept.emit()
			0: passed.emit()
	_redraw()


func _phase_at(t: float) -> int:
	var sweep_at := _period - (rows + BAND) / SPEED - 1.0
	if t < sweep_at - WARN:
		return 0
	if t < sweep_at:
		return 1
	return 2 if _front_row(t) > - BAND else 0


func _front_row(t: float) -> float:
	var sweep_at := _period - (rows + BAND) / SPEED - 1.0
	if t < sweep_at:
		return float(rows)
	return rows - (t - sweep_at) * SPEED


func front_row() -> float:
	return _front_row(_t)


func is_sweeping() -> bool:
	return _phase == 2


func is_warning() -> bool:
	return _phase == 1


func drowns(c: Vector2i) -> bool:
	if _phase != 2 or not ground.has(c):
		return false
	var f := front_row()
	return c.y + 1 > f and c.y < f + BAND


func until_hits(row: int) -> float:
	var sweep_at := _period - (rows + BAND) / SPEED - 1.0
	var hit := sweep_at + (rows - row - 1) / SPEED
	var d := hit - _t
	if _phase == 2 and front_row() < row + 1:
		d += _period
	return maxf(d, 0.0)


func revive_wait(c: Vector2i) -> float:
	if not ground.has(c) or _phase != 2:
		return 0.0
	var f := front_row()
	if c.y + 1 > f and c.y < f + BAND:
		return (c.y + 1 - (f - BAND)) / SPEED + 0.3
	return 0.0


func hud_text(c: Vector2i) -> Array:
	if safe.has(c):
		return ["站在盐垛上 · 浪淹不到", Color(0.85, 0.9, 0.85)]
	var s := until_hits(c.y)
	if _phase == 2 and s <= 0.0:
		return ["潮头！", Color(0.55, 0.85, 1.0)]
	if _phase >= 1 or s < WARN + 2.0:
		return ["潮头要来了！%d · 站上盐垛" % ceili(s), Color(1.0, 0.55, 0.35)]
	return ["潮头 · %d 秒后到" % ceili(s), Color(0.75, 0.85, 0.8)]


func _redraw() -> void:
	var want := Vector2i(-1, -1)
	if _phase == 2:
		var f := front_row()
		want = Vector2i(maxi(floori(f * 2.0), 0), mini(ceili((f + BAND) * 2.0), rows * 2))
	elif _phase == 1:
		want = Vector2i(rows * 2 - 1, rows * 2)
	if want == _shown:
		return
	_shown = want
	_deep.clear()
	_foam.clear()
	if want.x < 0 or want.y <= want.x:
		return
	for qy in range(want.x, want.y):
		var cy := qy / 2
		for x in _width():
			var c := Vector2i(x, cy)
			if not ground.has(c):
				continue
			for qx in 2:
				var at := Vector2i(x * 2 + qx, qy)
				var flip := TileSetAtlasSource.TRANSFORM_FLIP_H if qx == 1 else 0
				if qy == want.x:
					_foam.set_cell(at, 0, Vector2i(Tide.COL_TOP, Tide.ROW_SHALLOW), flip)
				elif qy == want.y - 1 and _phase == 2:
					_foam.set_cell(at, 0, Vector2i(Tide.COL_TOP, Tide.ROW_SHALLOW), flip | TileSetAtlasSource.TRANSFORM_FLIP_V)
				else:
					_deep.set_cell(at, 0, Vector2i(Tide.COL_FULL, Tide.ROW_DEEP), flip)


var _w := 0


func _width() -> int:
	if _w == 0:
		for c: Vector2i in ground:
			_w = maxi(_w, c.x + 1)
	return _w
