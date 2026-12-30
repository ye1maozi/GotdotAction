class_name Currents
extends Node2D


const ATLAS := "res://assets/tiles/shared/current.png"
const Q := 16
const SPEED := 55.0
const FRAME := 0.16
const BAND := 2
const MARGIN := 1


var flow := {}
var _layer: TileMapLayer


func at(p: Vector2) -> Vector2:
	return flow.get(MapGrid.cell_of(p), Vector2.ZERO)


func setup(g: MapGrid, tide: Tide, frac: float) -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.seed, "currents"])
	var bl := MapGenerator.BLOCK
	var pool: Array = g.route.slice(1, g.route.size() - 1)
	pool.append_array(g.forks)
	MapGenerator._shuffle(pool, rng)
	var n := clampi(roundi(pool.size() * frac), 1, pool.size())
	for b: Vector2i in pool.slice(0, n):
		var dir: Vector2i = MapGenerator.DIRS[rng.randi() % 4]
		var perp := Vector2i(dir.y, dir.x)
		var mid := b * bl + Vector2i(bl / 2, bl / 2)
		for t in range( - bl / 2 + 1, bl / 2 - 1):
			for w in range( - BAND, BAND):
				var c := mid + dir * t + perp * w
				if g.walkable(c) and not _near_tide(c, tide):
					flow[c] = Vector2(dir) * SPEED
	var ts := TileSet.new()
	ts.tile_size = Vector2i(Q, Q)
	var src := TileSetAtlasSource.new()
	src.texture = load(ATLAS)
	src.texture_region_size = Vector2i(Q, Q)
	ts.add_source(src, 0)
	for row in 2:
		var at := Vector2i(0, row)
		src.create_tile(at)
		src.set_tile_animation_frames_count(at, 3)
		for i in 3:
			src.set_tile_animation_frame_duration(at, i, FRAME)
	_layer = TileMapLayer.new()
	_layer.tile_set = ts
	_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_layer)
	for c: Vector2i in flow:
		var v: Vector2 = flow[c]
		var row := 0 if v.x != 0.0 else 1
		var alt := 0
		if v.x < 0.0:
			alt = TileSetAtlasSource.TRANSFORM_FLIP_H
		elif v.y < 0.0:
			alt = TileSetAtlasSource.TRANSFORM_FLIP_V
		for q in 4:
			_layer.set_cell(c * 2 + Vector2i(q % 2, q / 2), 0, Vector2i(0, row), alt)


func _near_tide(c: Vector2i, tide: Tide) -> bool:
	if tide == null:
		return false
	for dy in range( - MARGIN, MARGIN + 1):
		for dx in range( - MARGIN, MARGIN + 1):
			if tide.cells.has(c + Vector2i(dx, dy)):
				return true
	return false


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.currents = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.currents == self:
		ctx.currents = null
