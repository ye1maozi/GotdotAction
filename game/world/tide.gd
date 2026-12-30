class_name Tide
extends Node2D


signal warned
signal flooded
signal ebbed

const PERIOD := 20.0
const FLOOD := 5.0
const WARN := 3.0
const FIRST_DRY := 6.0
const DEPTH := 3
const ATLAS := "res://assets/tiles/shared/tide_water.png"
const Q := 16
const ROW_DEEP := 0
const ROW_SHALLOW := 1
const ROW_DAMP := 2
const COL_FULL := 0
const COL_TOP := 1
const COL_LEFT := 4
const COL_OUTER := 7
const COL_INNER := 10
const FOAM_FRAME := 0.22
const EBB_FADE := 1.2
const DEEP_FADE := 0.8
const PONTOON_ATLAS := "res://assets/tiles/shared/pontoon.png"
const TEACH_NEAR := 4
const TEACH_RATE := 0.5
const TEACH_LINE := "湿沙上涨潮会淹死"

static var force := false

var player: Player
var depth := DEPTH
var safe := {}
var cells := {}
var pontoon := {}
var links: Array = []
var tutorial := false
var holding := false
var teaching := false
var _rate := 1.0
var bell_delay := 0.0
var extra := ""
var _damp: TileMapLayer
var _shallow: TileMapLayer
var _deep: TileMapLayer
var _float: TileMapLayer
var _sunk: TileMapLayer
var _t := - FIRST_DRY
var _phase := 0


static func wanted(region: StringName, g: MapGrid) -> bool:
	return (force or RegionDefs.get_def(region).get("tide", false)) and not g.tide_links.is_empty()


func setup(g: MapGrid, def: Dictionary = {}) -> void:
	z_index = 0
	depth = int(def.get("tide_depth", DEPTH))
	process_mode = Node.PROCESS_MODE_ALWAYS
	var prng := RandomNumberGenerator.new()
	prng.seed = hash([g.seed, "pontoons"])
	var order := range(g.tide_links.size())
	for i in range(order.size() - 1, 0, -1):
		var j := prng.randi_range(0, i)
		var tmp: int = order[i]
		order[i] = order[j]
		order[j] = tmp
	var n_pont := 0
	if float(def.get("pontoons", 0.0)) > 0.0 and g.tide_links.size() >= 2:
		n_pont = clampi(roundi(g.tide_links.size() * float(def.pontoons)), 1, g.tide_links.size() - 1)
	var pont_ids := {}
	for k in n_pont:
		pont_ids[order[k]] = true
	for li in g.tide_links.size():
		var link: Array = g.tide_links[li]
		var c: Vector2i = link[0]
		var di: int = link[1]
		var half := int(link[2]) / 2 + 1
		var mine: Array[Vector2i] = []
		var sum := Vector2.ZERO
		for a in range( - half, half):
			for b in range( - depth, depth):
				var cell: Vector2i
				if di == 1:
					cell = Vector2i((c.x + 1) * MapGenerator.BLOCK + b, c.y * MapGenerator.BLOCK + MapGenerator.BLOCK / 2 + a)
				else:
					cell = Vector2i(c.x * MapGenerator.BLOCK + MapGenerator.BLOCK / 2 + a, (c.y + 1) * MapGenerator.BLOCK + b)
				if g.walkable(cell) and not cells.has(cell) and not safe.has(cell):
					cells[cell] = true
					mine.append(cell)
					sum += MapGrid.center(cell)
					if pont_ids.has(li):
						pontoon[cell] = di
		if not mine.is_empty():
			links.append({"cells": mine, "center": sum / mine.size(), "pontoon": pont_ids.has(li), "blocks": [c, c + (Vector2i(1, 0) if di == 1 else Vector2i(0, 1))]})
	tutorial = bool(def.get("tide_tutorial", false))
	holding = tutorial
	var ts := make_tileset()
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = MapPainter.WATER_SHADER
	_damp = _layer(ts, ROW_DAMP, null)
	_shallow = _layer(ts, ROW_SHALLOW, mat)
	_deep = _layer(ts, ROW_DEEP, mat)
	if not pontoon.is_empty():
		var pts := _pontoon_tileset()
		_float = _plank_layer(pts, 0)
		_sunk = _plank_layer(pts, 1)
	_apply_alpha()


func _pontoon_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(MapGrid.TILE, MapGrid.TILE)
	var src := TileSetAtlasSource.new()
	src.texture = load(PONTOON_ATLAS)
	src.texture_region_size = Vector2i(MapGrid.TILE, MapGrid.TILE)
	ts.add_source(src, 0)
	for col in 2:
		src.create_tile(Vector2i(col, 0))
	return ts


func _plank_layer(ts: TileSet, col: int) -> TileMapLayer:
	var l := TileMapLayer.new()
	l.tile_set = ts
	l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(l)
	for c: Vector2i in pontoon:
		var alt := TileSetAtlasSource.TRANSFORM_TRANSPOSE if int(pontoon[c]) == 1 else 0
		l.set_cell(c, 0, Vector2i(col, 0), alt)
	return l


static func make_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(Q, Q)
	var src := TileSetAtlasSource.new()
	src.texture = load(ATLAS)
	src.texture_region_size = Vector2i(Q, Q)
	ts.add_source(src, 0)
	for row in [ROW_DEEP, ROW_SHALLOW, ROW_DAMP]:
		for col in [COL_FULL, COL_TOP, COL_LEFT, COL_OUTER, COL_INNER]:
			var at := Vector2i(col, row)
			src.create_tile(at)
			if col != COL_FULL and row != ROW_DAMP:
				src.set_tile_animation_frames_count(at, 3)
				for i in 3:
					src.set_tile_animation_frame_duration(at, i, FOAM_FRAME)
				src.set_tile_animation_mode(at, TileSetAtlasSource.TILE_ANIMATION_MODE_RANDOM_START_TIMES)
	return ts


func _layer(ts: TileSet, row: int, mat: Material) -> TileMapLayer:
	var l := TileMapLayer.new()
	l.tile_set = ts
	l.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if mat != null:
		l.material = mat
	add_child(l)
	for c: Vector2i in cells:
		for qy in 2:
			for qx in 2:
				var dx := -1 if qx == 0 else 1
				var dy := -1 if qy == 0 else 1
				var h := cells.has(c + Vector2i(dx, 0))
				var v := cells.has(c + Vector2i(0, dy))
				var d := cells.has(c + Vector2i(dx, dy))
				var col := COL_FULL
				if v and h:
					col = COL_FULL if d else COL_INNER
				elif v:
					col = COL_LEFT
				elif h:
					col = COL_TOP
				else:
					col = COL_OUTER
				var alt := 0
				if qx == 1:
					alt |= TileSetAtlasSource.TRANSFORM_FLIP_H
				if qy == 1:
					alt |= TileSetAtlasSource.TRANSFORM_FLIP_V
				l.set_cell(c * 2 + Vector2i(qx, qy), 0, Vector2i(col, row), alt)
	return l


func _process(delta: float) -> void:
	if get_tree().paused and not (player != null and player.dead):
		return
	if holding:
		if player == null or not _player_near():
			return
		holding = false
		teaching = true
		_rate = TEACH_RATE
		_t = PERIOD - FLOOD - WARN
	_t += delta * _rate
	if _t >= PERIOD:
		_t -= PERIOD
	var p := phase_at(_t)
	if p != _phase:
		_phase = p
		match p:
			1: warned.emit()
			2:
				_rate = 1.0
				bell_delay = 0.0
				flooded.emit()
			0:
				ebbed.emit()
				teaching = false
	_apply_alpha()


func _enter_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null:
		ctx.tide = self


func _exit_tree() -> void:
	var ctx := Combat.of(self)
	if ctx != null and ctx.tide == self:
		ctx.tide = null


func delay(sec: float) -> bool:
	if _phase == 2 or holding:
		return false
	_t -= sec
	bell_delay += sec
	_phase = phase_at(_t)
	_apply_alpha()
	return true


func wet(c: Vector2i) -> bool:
	return _phase == 2 and cells.has(c)


func _player_near() -> bool:
	var pc := MapGrid.cell_of(player.global_position)
	for y in range( - TEACH_NEAR, TEACH_NEAR + 1):
		for x in range( - TEACH_NEAR, TEACH_NEAR + 1):
			if cells.has(pc + Vector2i(x, y)) and not pontoon.has(pc + Vector2i(x, y)):
				return true
	return false


static func phase_at(t: float) -> int:
	if t < PERIOD - FLOOD - WARN:
		return 0
	return 1 if t < PERIOD - FLOOD else 2


func is_flooded() -> bool:
	return _phase == 2


func is_warning() -> bool:
	return _phase == 1


func has_cell(c: Vector2i) -> bool:
	return cells.has(c)


func drowns(c: Vector2i) -> bool:
	return cells.has(c) and not pontoon.has(c)


func is_mire(c: Vector2i) -> bool:
	return pontoon.has(c) and _phase != 2


func link_at(c: Vector2i) -> int:
	for i in links.size():
		if c in links[i].cells:
			return i
	return -1


func until_flood() -> float:
	if _phase == 2:
		return 0.0
	return (PERIOD - FLOOD - _t) / _rate


func until_ebb() -> float:
	return PERIOD - _t if _phase == 2 else 0.0


func revive_wait(c: Vector2i) -> float:
	if not drowns(c) or _phase == 0:
		return 0.0
	return PERIOD - _t


func hud_text() -> Array:
	if holding:
		return ["", Color.WHITE]
	var tail := ("\n" + TEACH_LINE) if teaching else ""
	if bell_delay > 0.0 and _phase != 2:
		tail += "\n钟声：推迟 %d 秒" % roundi(bell_delay)
	if extra != "":
		tail += "\n" + extra
	match _phase:
		2:
			return ["涨潮 · %d 秒后退%s" % [ceili(until_ebb()), " · 浮桥能走" if not pontoon.is_empty() else ""] + tail, Color(0.55, 0.85, 1.0)]
		1:
			return ["潮要来了！%d" % ceili(until_flood()) + tail, Color(1.0, 0.55, 0.35)]
	return ["退潮 · %d 秒后涨" % ceili(until_flood()) + tail, Color(0.75, 0.85, 0.8)]


func _apply_alpha() -> void:
	if _deep == null:
		return
	var shallow := 0.0
	var deep := 0.0
	var dry_end := PERIOD - FLOOD - WARN
	if _phase == 1:
		var w := (_t - dry_end) / WARN
		shallow = clampf(w * 1.6, 0.0, 1.0)
		deep = clampf((w - 0.6) / 0.4, 0.0, 1.0) * 0.6
	elif _phase == 2:
		shallow = 1.0
		deep = clampf((PERIOD - _t) / DEEP_FADE, 0.0, 1.0) if PERIOD - _t < DEEP_FADE else 1.0
	elif _t >= 0.0 and _t < EBB_FADE:
		shallow = 1.0 - _t / EBB_FADE
	_shallow.modulate.a = shallow
	_deep.modulate.a = deep
	_shallow.visible = shallow > 0.0
	_deep.visible = deep > 0.0
	if _float != null:
		_float.visible = _phase == 2
		_sunk.visible = _phase != 2
